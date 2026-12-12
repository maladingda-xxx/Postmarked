import SwiftUI

struct EnvelopeOpeningView: View {
    @EnvironmentObject private var theme: ThemeManager
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let letter: Letter

    @State private var stage: Stage = .sealed
    @State private var openingRequested = false

    var body: some View {
        Group {
            if stage == .complete || letter.isOpened || !letter.isUnlocked {
                LetterDetailView(letter: letter)
            } else {
                openingView
            }
        }
        .navigationTitle("Letter")
        .navigationBarTitleDisplayMode(.inline)
        .task(id: openingRequested) {
            guard openingRequested else { return }
            await playOpening()
        }
    }

    private var openingView: some View {
        LetterPage(
            title: letter.title,
            date: Text("Available since \(letter.unlockAt, format: .dateTime.year().month(.abbreviated).day().hour().minute())")
        ) {
            VStack(spacing: 20) {
                EnvelopeArtwork(
                    theme: theme.current,
                    date: letter.unlockAt,
                    flapIsOpen: stage != .sealed,
                    paperIsRaised: stage == .revealing,
                    sealIsVisible: !openingRequested
                )
                .frame(maxWidth: 264)
                .animation(reduceMotion ? nil : .easeIn(duration: 0.22), value: openingRequested)

                Button("Open letter") { openingRequested = true }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.capsule)
                    .tint(theme.accentColor)
                    .foregroundStyle(theme.palette.onAccent)
                    .controlSize(.large)
                    .disabled(openingRequested)
                    .opacity(openingRequested ? 0 : 1)
                    .accessibilityHidden(openingRequested)
            }
            .multilineTextAlignment(.center)
            .padding(.top, 18)
            .frame(maxWidth: .infinity)
        }
    }

    private func playOpening() async {
        guard !reduceMotion else {
            stage = .complete
            return
        }

        do {
            try await Task.sleep(for: .milliseconds(220))
            withAnimation(.easeInOut(duration: 0.38)) { stage = .opening }
            try await Task.sleep(for: .milliseconds(380))
            withAnimation(.easeOut(duration: 0.32)) { stage = .revealing }
            try await Task.sleep(for: .milliseconds(420))
            stage = .complete
        } catch {
            openingRequested = false
            stage = .sealed
        }
    }

    private enum Stage {
        case sealed, opening, revealing, complete
    }
}
