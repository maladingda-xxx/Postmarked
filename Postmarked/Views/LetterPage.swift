import SwiftUI

struct LetterPage<Content: View>: View {
    @EnvironmentObject private var theme: ThemeManager

    let title: String
    let date: Text
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.system(.title, design: theme.current.typeDesign, weight: .semibold))
                        .foregroundStyle(theme.primaryText)
                        .accessibilityAddTraits(.isHeader)

                    date
                        .font(.subheadline)
                        .foregroundStyle(theme.secondaryText)
                }
                .fixedSize(horizontal: false, vertical: true)

                Divider()
                    .overlay(theme.palette.line)
                    .padding(.top, 18)

                content
                    .padding(.top, 20)
            }
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 32)
            .frame(maxWidth: 640, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .background(theme.backgroundColor.ignoresSafeArea())
    }
}
