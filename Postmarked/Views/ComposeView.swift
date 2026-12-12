import SwiftUI
import SwiftData

struct ComposeView: View {
    @EnvironmentObject private var theme: ThemeManager
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase

    @StateObject private var audioService = AudioService()
    @State private var title = ""
    @State private var textContent = ""
    @State private var audioPath = ""
    @State private var unlockAt = ComposeView.initialOpeningDate()
    @State private var showingDiscard = false
    @State private var feedback: Feedback?
    @State private var isSaving = false
    @State private var hasSaved = false

    private var hasDraft: Bool {
        !title.isEmpty || !textContent.isEmpty || !audioPath.isEmpty || audioService.isRecording
    }

    private static func initialOpeningDate() -> Date {
        #if DEBUG
        if let value = ProcessInfo.processInfo.environment["POSTMARKED_TEST_OPENING_TIME"],
           let timestamp = TimeInterval(value), timestamp.isFinite {
            return Date(timeIntervalSince1970: timestamp)
        }
        #endif
        let today = Date()
        return Calendar.current.date(byAdding: .day, value: 30, to: today) ?? today
    }

    var body: some View {
        NavigationStack {
            letterForm
                .disabled(isSaving)
                .font(theme.bodyFont)
                .foregroundStyle(theme.primaryText)
                .tint(theme.accentColor)
                .scrollContentBackground(.hidden)
                .background(theme.backgroundColor)
                .navigationTitle("New letter")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            if hasDraft {
                                showingDiscard = true
                            } else {
                                dismiss()
                            }
                        }
                        .disabled(isSaving)
                    }
                }
                .confirmationDialog("Discard this letter?", isPresented: $showingDiscard, titleVisibility: .visible) {
                    Button("Discard letter", role: .destructive) { dismiss() }
                    Button("Keep writing", role: .cancel) {}
                }
                .alert(item: $feedback) { item in
                    Alert(
                        title: Text(item.title),
                        message: Text(item.message),
                        dismissButton: .default(Text("OK")) {
                            if hasSaved { dismiss() }
                        }
                    )
                }
        }
        .interactiveDismissDisabled(hasDraft || isSaving || audioService.isRequestingRecording)
        .onChange(of: audioService.errorMessage) { _, message in
            if let message {
                feedback = Feedback(title: "Voice message", message: message)
                audioService.errorMessage = nil
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background {
                audioService.cancelRecording(reportFailure: true)
                audioService.stopPlayback()
            }
        }
        .onDisappear {
            audioService.cancelRecordingRequest()
            audioService.cancelRecording()
            audioService.stopPlayback()
            if !hasSaved {
                LetterAudioFiles.remove(audioPath)
            }
        }
    }

    private var letterForm: some View {
        Form {
            Section("Envelope") {
                TextField("Letter title", text: $title)
                DatePicker("Opens on", selection: $unlockAt, displayedComponents: [.date, .hourAndMinute])
            }
            .listRowBackground(theme.cardBackground)

            Section {
                TextEditor(text: $textContent)
                    .frame(minHeight: 160)
                    .scrollContentBackground(.hidden)
                    .accessibilityLabel("Letter body")
                AudioRecorderView(audioPath: $audioPath, audioService: audioService)
            } header: {
                Text("Your letter")
            } footer: {
                Text("Write a message, record one, or do both.")
            }
            .listRowBackground(theme.cardBackground)

            Section {
                Button(action: sealLetter) {
                    Group {
                        if isSaving {
                            ProgressView("Sealing letter")
                        } else {
                            Label("Seal letter", systemImage: "envelope")
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .fontWeight(.semibold)
                .disabled(isSaving || audioService.isRecording || audioService.isRequestingRecording)
            }
            .listRowBackground(theme.cardBackground)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private func sealLetter() {
        guard !isSaving, !audioService.isRecording, !audioService.isRequestingRecording else { return }
        let cleanedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedTitle.isEmpty else {
            feedback = Feedback(title: "Add a title", message: "Give this letter a name so you can find it later.")
            return
        }
        guard !textContent.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || !audioPath.isEmpty else {
            feedback = Feedback(title: "Add a message", message: "Write something or record a voice message before sealing.")
            return
        }

        let openingTime = Calendar.current.dateInterval(of: .minute, for: unlockAt)?.start ?? unlockAt
        guard openingTime > Date() else {
            feedback = Feedback(title: "Choose a future time", message: "Select a date and time after the current minute.")
            return
        }

        isSaving = true
        audioService.stopPlayback()
        let letter = Letter(title: cleanedTitle, unlockAt: openingTime, textContent: textContent, audioPath: audioPath)
        modelContext.insert(letter)
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            isSaving = false
            feedback = Feedback(title: "Letter could not be sealed", message: "Your draft is still here. Try sealing it again.")
            return
        }

        hasSaved = true
        let id = letter.id
        Task {
            if await NotificationService.scheduleNotification(id: id, unlockAt: openingTime) {
                dismiss()
            } else {
                feedback = Feedback(
                    title: "Letter sealed",
                    message: "Your letter is in your mailbox. The opening reminder is unavailable."
                )
            }
        }
    }

    private struct Feedback: Identifiable {
        let id = UUID()
        let title: String
        let message: String
    }
}
