import SwiftUI
import WebKit

// Embedded browser used for live camera feeds and webcam pages.
struct WebView: NSViewRepresentable {
    let url: URL
    func makeNSView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsAirPlayForMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        let web = WKWebView(frame: .zero, configuration: config)
        web.setValue(false, forKey: "drawsBackground") // transparent under load
        web.load(URLRequest(url: url))
        return web
    }
    func updateNSView(_ web: WKWebView, context: Context) {
        if web.url != url { web.load(URLRequest(url: url)) }
    }
}

// A label/value row for readouts.
struct KV: View {
    let key: String
    let value: String
    var valueColor: Color = Theme.text
    var mono: Bool = true
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(key.uppercased())
                .font(Theme.mono(10.5, .medium)).tracking(0.6)
                .foregroundStyle(Theme.textFaint)
                .frame(width: 128, alignment: .leading)
            Text(value)
                .font(mono ? Theme.mono(12.5) : Theme.ui(13))
                .foregroundStyle(valueColor)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// Empty-state / prompt inside a result column.
struct Hint: View {
    let icon: String
    let title: String
    let subtitle: String
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 34, weight: .light))
                .foregroundStyle(Theme.textFaint)
            Text(title).font(Theme.ui(15, .semibold)).foregroundStyle(Theme.textDim)
            Text(subtitle)
                .font(Theme.ui(12.5)).foregroundStyle(Theme.textFaint)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 320)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct ErrorNote: View {
    let text: String
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
            Text(text).font(Theme.mono(12))
        }
        .foregroundStyle(Theme.coral)
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.coral.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 9))
    }
}

// A tappable external link chip.
struct LinkChip: View {
    let title: String
    let url: URL
    var icon: String = "arrow.up.right"
    var body: some View {
        Link(destination: url) {
            HStack(spacing: 6) {
                Text(title).font(Theme.mono(11.5, .medium)).lineLimit(1)
                Image(systemName: icon).font(.system(size: 9, weight: .bold))
            }
            .foregroundStyle(Theme.teal)
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(Theme.teal.opacity(0.1))
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// Large page header with a title, subtitle and scan-line texture band.
struct PageHeader: View {
    let icon: String
    let title: String
    let subtitle: String
    var accent: Color = Theme.amber
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(accent)
                .frame(width: 40, height: 40)
                .background(accent.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Theme.ui(21, .bold)).foregroundStyle(Theme.text)
                Text(subtitle).font(Theme.ui(12.5)).foregroundStyle(Theme.textDim)
            }
            Spacer()
        }
        .padding(.horizontal, 24).padding(.top, 30).padding(.bottom, 18)
        .background(alignment: .trailing) { Scanlines().frame(width: 220).opacity(0.6) }
    }
}

// Wrapping flow layout for chips/tags.
struct FlexWrap: Layout {
    var spacing: CGFloat = 6
    var lineSpacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxW = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, lineH: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x + s.width > maxW && x > 0 { x = 0; y += lineH + lineSpacing; lineH = 0 }
            x += s.width + spacing
            lineH = max(lineH, s.height)
        }
        return CGSize(width: maxW == .infinity ? x : maxW, height: y + lineH)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let maxW = bounds.width
        var x: CGFloat = bounds.minX, y: CGFloat = bounds.minY, lineH: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x - bounds.minX + s.width > maxW && x > bounds.minX {
                x = bounds.minX; y += lineH + lineSpacing; lineH = 0
            }
            v.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(s))
            x += s.width + spacing
            lineH = max(lineH, s.height)
        }
    }
}

// Vertical scroll column with consistent inset used by result panes.
struct ResultColumn<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) { content }
                .padding(22)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
