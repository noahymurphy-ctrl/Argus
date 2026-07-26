import SwiftUI

struct RootView: View {
    @EnvironmentObject var state: AppState
    @State private var section: Section = .globe

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            Divider().overlay(Theme.stroke)
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Theme.bg)
        }
        .background(Theme.bg)
        .ignoresSafeArea()
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 0) {
            brand
            Divider().overlay(Theme.stroke).padding(.vertical, 4)
            ForEach(Section.allCases) { s in
                NavItem(section: s, selected: section == s) { section = s }
            }
            Spacer()
            footer
        }
        .frame(width: 236)
        .padding(.horizontal, 12)
        .padding(.top, 40)
        .padding(.bottom, 16)
        .background(Theme.bgInset)
    }

    private var brand: some View {
        HStack(spacing: 11) {
            ZStack {
                Circle().fill(Theme.amber.opacity(0.14)).frame(width: 40, height: 40)
                Circle().strokeBorder(Theme.amber, lineWidth: 1.5).frame(width: 40, height: 40)
                Image(systemName: "eye")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Theme.amber)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text("ARGUS").font(Theme.mono(18, .bold)).tracking(3).foregroundStyle(Theme.text)
                Text("OSINT CONSOLE").font(Theme.mono(8.5, .medium)).tracking(2.2).foregroundStyle(Theme.amberDim)
            }
        }
        .padding(.horizontal, 6).padding(.bottom, 10)
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Circle().fill(Theme.teal).frame(width: 6, height: 6)
                Text("\(WebcamCatalog.all.count) cams · \(WebcamCatalog.countryCount) countries")
                    .font(Theme.mono(9.5)).foregroundStyle(Theme.textFaint)
            }
            Text("Ethical, keyless OSINT primitives")
                .font(Theme.mono(9)).foregroundStyle(Theme.textFaint)
        }
        .padding(.horizontal, 6)
    }

    @ViewBuilder private var content: some View {
        switch section {
        case .email:    EmailView()
        case .phone:    PhoneView()
        case .domain:   DomainView()
        case .globe:    GlobeView()
        case .cases:    CasesView(section: $section)
        case .settings: SettingsView()
        }
    }
}

private struct NavItem: View {
    let section: Section
    let selected: Bool
    let action: () -> Void
    @State private var hover = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 11) {
                Image(systemName: section.icon)
                    .font(.system(size: 14, weight: .medium))
                    .frame(width: 20)
                    .foregroundStyle(selected ? Theme.amber : Theme.textDim)
                Text(section.title)
                    .font(Theme.ui(13.5, selected ? .semibold : .regular))
                    .foregroundStyle(selected ? Theme.text : Theme.textDim)
                Spacer()
            }
            .padding(.horizontal, 12).padding(.vertical, 9)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(selected ? Theme.amber.opacity(0.12) : (hover ? Theme.stroke.opacity(0.4) : .clear))
            )
            .overlay(alignment: .leading) {
                if selected {
                    RoundedRectangle(cornerRadius: 2).fill(Theme.amber)
                        .frame(width: 3, height: 18).offset(x: -12)
                }
            }
        }
        .buttonStyle(.plain)
        .onHover { hover = $0 }
    }
}
