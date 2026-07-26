import SwiftUI

// MARK: - "Watchfire" palette
// Argus Panoptes, the hundred-eyed watchman. A dark intelligence-console
// identity: near-black slate, a watchful amber-gold accent, teal for verified
// data, coral for breaches / alerts.
enum Theme {
    // Backgrounds
    static let bg        = Color(hex: 0x0A0D12)   // deep slate, near-black
    static let bgRaised  = Color(hex: 0x121722)   // panels / cards
    static let bgInset   = Color(hex: 0x0E131B)   // wells / fields
    static let stroke    = Color(hex: 0x232C3A)   // hairline borders
    static let strokeHot = Color(hex: 0x3A4658)

    // Accents
    static let amber     = Color(hex: 0xE8B84B)   // primary — the watchful eye
    static let amberDim  = Color(hex: 0x9A7B2E)
    static let teal      = Color(hex: 0x3FB8AF)   // verified / positive
    static let coral     = Color(hex: 0xFF6B6B)   // breach / alert
    static let violet    = Color(hex: 0x8C7CFF)   // conflict / watch category

    // Text
    static let text      = Color(hex: 0xE7ECF3)
    static let textDim   = Color(hex: 0x8B96A7)
    static let textFaint = Color(hex: 0x5A6474)

    // Fonts
    static func mono(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
    static func ui(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }
}

// MARK: - Reusable surfaces

struct Panel<Content: View>: View {
    var padding: CGFloat = 16
    @ViewBuilder var content: Content
    var body: some View {
        content
            .padding(padding)
            .background(Theme.bgRaised)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(Theme.stroke, lineWidth: 1)
            )
    }
}

struct SectionLabel: View {
    let text: String
    var accent: Color = Theme.amber
    var body: some View {
        HStack(spacing: 8) {
            Rectangle().fill(accent).frame(width: 3, height: 13)
            Text(text.uppercased())
                .font(Theme.mono(11, .semibold))
                .tracking(1.6)
                .foregroundStyle(Theme.textDim)
            Rectangle().fill(Theme.stroke).frame(height: 1)
        }
    }
}

struct Pill: View {
    let text: String
    var color: Color = Theme.teal
    var filled: Bool = false
    var body: some View {
        Text(text)
            .font(Theme.mono(10.5, .semibold))
            .foregroundStyle(filled ? Theme.bg : color)
            .padding(.horizontal, 8).padding(.vertical, 3)
            .background(filled ? color : color.opacity(0.14))
            .clipShape(Capsule())
            .overlay(Capsule().strokeBorder(color.opacity(filled ? 0 : 0.5), lineWidth: 1))
    }
}

// A field with a subtle recessed look and an amber focus glow.
struct ScanField: View {
    let placeholder: String
    @Binding var text: String
    var mono: Bool = true
    var onSubmit: () -> Void = {}
    @FocusState private var focused: Bool
    var body: some View {
        TextField(placeholder, text: $text)
            .textFieldStyle(.plain)
            .font(mono ? Theme.mono(14) : Theme.ui(14))
            .foregroundStyle(Theme.text)
            .focused($focused)
            .onSubmit(onSubmit)
            .padding(.horizontal, 14).padding(.vertical, 11)
            .background(Theme.bgInset)
            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .strokeBorder(focused ? Theme.amber : Theme.stroke,
                                  lineWidth: focused ? 1.5 : 1)
            )
            .shadow(color: focused ? Theme.amber.opacity(0.25) : .clear, radius: 8)
            .animation(.easeOut(duration: 0.15), value: focused)
    }
}

struct RunButton: View {
    let title: String
    var accent: Color = Theme.amber
    var busy: Bool = false
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 7) {
                if busy {
                    ProgressView().controlSize(.small).tint(Theme.bg)
                } else {
                    Image(systemName: "scope").font(.system(size: 12, weight: .bold))
                }
                Text(busy ? "SCANNING" : title)
                    .font(Theme.mono(12, .bold)).tracking(0.8)
            }
            .foregroundStyle(Theme.bg)
            .padding(.horizontal, 16).padding(.vertical, 10)
            .background(accent)
            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            .shadow(color: accent.opacity(0.4), radius: 10, y: 2)
        }
        .buttonStyle(.plain)
        .disabled(busy)
    }
}

// Faint horizontal scan lines — used sparingly as a texture behind headers.
struct Scanlines: View {
    var body: some View {
        GeometryReader { geo in
            Canvas { ctx, size in
                var y: CGFloat = 0
                while y < size.height {
                    ctx.fill(Path(CGRect(x: 0, y: y, width: size.width, height: 1)),
                             with: .color(Theme.amber.opacity(0.05)))
                    y += 4
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .allowsHitTesting(false)
    }
}
