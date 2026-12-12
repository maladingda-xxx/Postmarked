import SwiftUI
import SwiftData

struct LetterDetailView: View {
    @EnvironmentObject private var theme: ThemeManager
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase

    @StateObject private var audioService = AudioService()
    @State private var showingReadError = false

    let letter: Letter

    var body: some View {
        Group {
            if letter.isUnlocked {
                unlockedView
            } else {
                ContentUnavailableView {
                    Label("Letter sealed", systemImage: "lock")
                } description: {
                    Text("Opens \(letter.unlockAt, format: .dateTime.year().month().day().hour().minute())")
                }
            }
        }
        .background(theme.backgroundColor.ignoresSafeArea())
        .alert("Opened status could not be saved", isPresented: $showingReadError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("You can read your letter now. It may still appear as ready to open in your mailbox.")
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { audioService.stopPlayback() }
        }
        .onDisappear { audioService.stopPlayback() }
    }

    private var unlockedView: some View {
        LetterPage(
            title: letter.title,
            date: Text("Written \(letter.createdAt, format: .dateTime.year().month(.abbreviated).day())")
        ) {
            VStack(alignment: .leading, spacing: 16) {
                if !letter.textContent.isEmpty {
                    Text(letter.textContent)
                        .font(theme.bodyFont)
                        .foregroundStyle(theme.primaryText)
                        .lineSpacing(6)
                        .textSelection(.enabled)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if letter.hasAudio {
                    if !letter.textContent.isEmpty {
                        Divider().overlay(theme.palette.line)
                    }
                    audioRow
                }
            }
        }
        .onAppear(perform: markOpened)
    }

    private var audioRow: some View {
        VStack(alignment: .leading, spacing: 4) {
            Button {
                if audioService.isPlaying {
                    audioService.stopPlayback()
                } else {
                    audioService.errorMessage = nil
                    audioService.startPlayback(path: letter.audioPath)
                }
            } label: {
                Label(
                    audioService.isPlaying ? "Stop playback" : "Play voice message",
                    systemImage: audioService.isPlaying ? "stop.circle.fill" : "play.circle.fill"
                )
                .font(.body.weight(.semibold))
                .foregroundStyle(theme.accentColor)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if let message = audioService.errorMessage {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(theme.secondaryText)
            }
        }
    }

    private func markOpened() {
        guard !letter.isOpened else { return }
        letter.isOpened = true
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            showingReadError = true
        }
    }
}
