import SwiftUI

struct EnvelopeArtwork: View {
    let theme: AppTheme
    var date: Date? = nil
    var flapIsOpen = false
    var paperIsRaised = false
    var sealIsVisible = true

    private var palette: ThemePalette { theme.palette }

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let envelopeHeight = width * 0.54
            let baseline = width * 0.13

            ZStack {
                paper
                    .frame(width: width * 0.83, height: width * 0.48)
                    .offset(y: paperIsRaised ? -width * 0.23 : baseline)
                    .zIndex(paperIsRaised ? 2 : 0)

                ZStack(alignment: .top) {
                    RoundedRectangle(cornerRadius: width * 0.035)
                        .fill(palette.envelope)

                    EnvelopeFold()
                        .stroke(palette.accent.opacity(0.30), lineWidth: 1)

                    EnvelopeFlap()
                        .fill(palette.fold)
                        .overlay {
                            EnvelopeFlap().stroke(palette.accent.opacity(0.22), lineWidth: 1)
                        }
                        .frame(height: envelopeHeight * 0.59)
                        .rotation3DEffect(.degrees(flapIsOpen ? -180 : 0), axis: (x: 1, y: 0, z: 0), anchor: .top)

                    if let date, theme == .archive {
                        Text(date, format: .dateTime.month(.abbreviated).day().year())
                            .font(.system(size: width * 0.041, weight: .semibold, design: .monospaced))
                            .padding(width * 0.024)
                            .overlay { Rectangle().strokeBorder(palette.accent, lineWidth: 1) }
                            .foregroundStyle(palette.accent)
                            .rotationEffect(.degrees(-7))
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                            .padding(width * 0.06)
                    }
                }
                .frame(height: envelopeHeight)
                .offset(y: baseline)
                .zIndex(1)

                Image(systemName: theme.sealSymbol)
                    .font(.system(size: width * 0.055, weight: .medium))
                    .foregroundStyle(palette.onAccent)
                    .frame(width: width * 0.15, height: width * 0.15)
                    .background(palette.accent, in: Circle())
                    .overlay {
                        Circle().strokeBorder(palette.onAccent.opacity(0.55), lineWidth: 1)
                            .padding(width * 0.014)
                    }
                    .offset(y: baseline + envelopeHeight * 0.065)
                    .scaleEffect(sealIsVisible ? 1 : 0.65)
                    .opacity(sealIsVisible ? 1 : 0)
                    .zIndex(3)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1.24, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private var paper: some View {
        VStack(alignment: .leading, spacing: 7) {
            Capsule()
                .fill(palette.accent.opacity(0.35))
                .frame(width: 36, height: 3)

            Capsule()
                .fill(palette.line)
                .frame(maxWidth: 88)
                .frame(height: 2)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(12)
        .background(palette.paper, in: RoundedRectangle(cornerRadius: 6))
        .overlay { RoundedRectangle(cornerRadius: 6).strokeBorder(palette.line) }
        .shadow(color: .black.opacity(0.12), radius: 6, y: 3)
    }
}

private struct EnvelopeFlap: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: .zero)
        path.addLine(to: CGPoint(x: rect.maxX, y: 0))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

private struct EnvelopeFold: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.height * 0.31))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        return path
    }
}
