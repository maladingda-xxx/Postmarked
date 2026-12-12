import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var theme: ThemeManager

    var body: some View {
        List {
            Section("Appearance") {
                ForEach(AppTheme.allCases, id: \.self) { option in
                    themeOption(option)
                }
                .listRowBackground(theme.cardBackground)
            }

            Section("Theme preview") {
                preview
                    .listRowBackground(theme.cardBackground)
            }
        }
        .scrollContentBackground(.hidden)
        .background(theme.backgroundColor.ignoresSafeArea())
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func themeOption(_ option: AppTheme) -> some View {
        Button {
            theme.set(option)
        } label: {
            HStack(spacing: 12) {
                themeSwatch(option)

                Text(option.name)
                    .font(theme.bodyFont)
                    .foregroundStyle(theme.primaryText)

                Spacer()

                if theme.current == option {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(theme.accentColor)
                        .accessibilityHidden(true)
                }
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(theme.current == option ? .isSelected : [])
    }

    private func themeSwatch(_ option: AppTheme) -> some View {
        Circle()
            .fill(option.palette.envelope)
            .overlay(
                alignment: .bottomTrailing
            ) {
                Circle()
                    .fill(option.palette.accent)
                    .frame(width: 10, height: 10)
            }
            .overlay { Circle().strokeBorder(option.palette.accent.opacity(0.45)) }
            .frame(width: 24, height: 24)
            .accessibilityHidden(true)
    }

    private var preview: some View {
        VStack(spacing: 8) {
            EnvelopeArtwork(theme: theme.current)
                .frame(maxWidth: 165)

            Text("A letter to your future self")
                .font(theme.titleFont)
                .foregroundStyle(theme.primaryText)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Preview of \(Text(theme.current.name))"))
        .accessibilityIdentifier("theme-preview")
    }
}
