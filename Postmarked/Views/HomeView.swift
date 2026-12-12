import SwiftUI
import SwiftData
import UIKit

struct HomeView: View {
    @EnvironmentObject private var theme: ThemeManager
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \Letter.unlockAt) private var letters: [Letter]
    @ScaledMetric(relativeTo: .subheadline) private var statusIconWidth = 22.0

    @State private var now = Date()
    @State private var showingCompose = false
    @State private var letterToDelete: Letter?
    @State private var showingDeleteConfirmation = false
    @State private var showingDeleteError = false

    private let iconSpacing: CGFloat = 12

    private var nextOpening: Date? {
        letters.first { $0.unlockAt > now }?.unlockAt
    }

    var body: some View {
        NavigationStack {
            Group {
                if letters.isEmpty {
                    emptyState
                } else {
                    mailbox
                }
            }
            .background(theme.backgroundColor.ignoresSafeArea())
            .navigationTitle("Mailbox")
            .navigationBarTitleDisplayMode(.large)
            .navigationDestination(for: Letter.self) { letter in
                EnvelopeOpeningView(letter: letter)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    NavigationLink {
                        SettingsView()
                    } label: {
                        Label("Settings", systemImage: "gearshape")
                    }
                }

                if !letters.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Write a letter", systemImage: "square.and.pencil") {
                            showingCompose = true
                        }
                    }
                }
            }
            .tint(theme.accentColor)
            .sheet(isPresented: $showingCompose) {
                ComposeView()
            }
            .confirmationDialog("Delete this letter?", isPresented: $showingDeleteConfirmation, titleVisibility: .visible, presenting: letterToDelete) { letter in
                Button("Delete letter", role: .destructive) { delete(letter) }
                Button("Keep letter", role: .cancel) {}
            }
            .alert("Letter could not be deleted", isPresented: $showingDeleteError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("The letter is still in your mailbox. Try deleting it again.")
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { now = Date() }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
                now = Date()
            }
            .task(id: nextOpening) {
                guard let nextOpening else { return }
                do {
                    try await Task.sleep(for: .seconds(max(0, nextOpening.timeIntervalSinceNow)))
                    now = Date()
                } catch {
                    return
                }
            }
        }
    }

    private var mailbox: some View {
        List {
            letterSection(.ready, letters: letters.filter { $0.unlockAt <= now && !$0.isOpened })
            letterSection(.sealed, letters: letters.filter { $0.unlockAt > now })
            letterSection(.opened, letters: letters.reversed().filter { $0.unlockAt <= now && $0.isOpened })
        }
        .listStyle(.plain)
        .listSectionSpacing(8)
        .scrollContentBackground(.hidden)
        .environment(\.defaultMinListHeaderHeight, 28)
        .navigationLinkIndicatorVisibility(.hidden)
    }

    @ViewBuilder
    private func letterSection(_ status: MailboxStatus, letters: [Letter]) -> some View {
        if !letters.isEmpty {
            Section {
                ForEach(letters) { letter in
                    letterRow(letter, status: status)
                        .listRowInsets(.vertical, 0)
                        .listRowBackground(theme.backgroundColor)
                        .listRowSeparatorTint(theme.palette.line)
                        .alignmentGuide(.listRowSeparatorLeading) { dimensions in
                            dimensions[.leading] + statusIconWidth + iconSpacing
                        }
                        .swipeActions(allowsFullSwipe: false) {
                            Button("Delete", systemImage: "trash", role: .destructive) {
                                confirmDeletion(of: letter)
                            }
                        }
                        .accessibilityAction(named: Text("Delete letter")) {
                            confirmDeletion(of: letter)
                        }
                }
            } header: {
                Text(status.title)
                    .font(.subheadline.weight(.semibold))
                    .textCase(nil)
                    .foregroundStyle(status == .ready ? theme.accentColor : theme.secondaryText)
                    .padding(.vertical, 5)
                    .listRowInsets(.vertical, 0)
                    .listRowBackground(theme.backgroundColor)
            }
            .listSectionSeparator(.hidden)
        }
    }

    @ViewBuilder
    private func letterRow(_ letter: Letter, status: MailboxStatus) -> some View {
        if status == .sealed {
            letterLabel(letter, status: status)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(rowAccessibilityLabel(letter, status: status))
        } else {
            NavigationLink(value: letter) {
                letterLabel(letter, status: status)
            }
            .accessibilityLabel(rowAccessibilityLabel(letter, status: status))
        }
    }

    private func letterLabel(_ letter: Letter, status: MailboxStatus) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: iconSpacing) {
            Image(systemName: status.icon)
                .font(.subheadline)
                .foregroundStyle(status == .ready ? theme.accentColor : theme.secondaryText)
                .frame(width: statusIconWidth, alignment: .leading)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                Text(letter.title)
                    .font(.system(.headline, design: theme.current.typeDesign, weight: status == .ready ? .semibold : .regular))
                    .foregroundStyle(theme.primaryText)

                dateText(letter.unlockAt, status: status)
                    .font(.subheadline)
                    .foregroundStyle(theme.secondaryText)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
    }

    private func dateText(_ date: Date, status: MailboxStatus) -> Text {
        let format = Date.FormatStyle.dateTime.year().month(.abbreviated).day().hour().minute()
        switch status {
        case .sealed: return Text("Opens \(date, format: format)")
        case .ready, .opened: return Text(date, format: format)
        }
    }

    private func rowAccessibilityLabel(_ letter: Letter, status: MailboxStatus) -> Text {
        Text("\(letter.title), \(dateText(letter.unlockAt, status: status))")
    }

    private var emptyState: some View {
        ScrollView {
            VStack(spacing: 16) {
                EnvelopeArtwork(theme: theme.current)
                    .frame(maxWidth: 202)

                Text("A letter to your future self")
                    .font(theme.titleFont)
                    .foregroundStyle(theme.primaryText)
                    .accessibilityAddTraits(.isHeader)

                Text("Write a note or record your voice, then choose when to open it.")
                    .font(theme.bodyFont)
                    .foregroundStyle(theme.secondaryText)

                Button("Write a letter") { showingCompose = true }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .tint(theme.accentColor)
                    .foregroundStyle(theme.palette.onAccent)
            }
            .multilineTextAlignment(.center)
            .padding(28)
            .frame(maxWidth: 420)
            .frame(maxWidth: .infinity)
        }
        .defaultScrollAnchor(.center, for: .alignment)
    }

    private func confirmDeletion(of letter: Letter) {
        letterToDelete = letter
        showingDeleteConfirmation = true
    }

    private func delete(_ letter: Letter) {
        let id = letter.id
        let path = letter.audioPath
        modelContext.delete(letter)
        do {
            try modelContext.save()
            NotificationService.cancelNotification(id: id)
            LetterAudioFiles.remove(path)
        } catch {
            modelContext.rollback()
            showingDeleteError = true
        }
    }

    private enum MailboxStatus {
        case ready, sealed, opened

        var title: LocalizedStringKey {
            switch self {
            case .ready: "Ready to open"
            case .sealed: "Sealed"
            case .opened: "Opened"
            }
        }

        var icon: String {
            switch self {
            case .ready: "envelope"
            case .sealed: "lock"
            case .opened: "envelope.open"
            }
        }
    }
}
