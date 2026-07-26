import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        VStack(spacing: 0) {
            PageHeader(icon: "gearshape",
                       title: "Settings",
                       subtitle: "Optional API keys · Argus works fully without any of these",
                       accent: Theme.textDim)

            ResultColumn {
                SectionLabel(text: "Optional keys")
                keyCard(
                    tag: "UNLOCKS CAMERAS",
                    tagColor: Theme.teal,
                    title: "Windy Webcams",
                    desc: "Paste your Windy key HERE to make the globe show thousands of live cameras worldwide, by proximity to any clicked point. Free key at api.windy.com/keys.",
                    placeholder: "windy-api-key",
                    text: $state.windyKey,
                    link: URL(string: "https://api.windy.com/keys")!)
                keyCard(
                    tag: "UNLOCKS BREACH CHECK",
                    tagColor: Theme.coral,
                    title: "HaveIBeenPwned",
                    desc: "A different service — only for the breach-exposure card in Email Recon. Do not put your Windy key here. Get a key at haveibeenpwned.com/API/Key.",
                    placeholder: "hibp-api-key",
                    text: $state.hibpKey,
                    link: URL(string: "https://haveibeenpwned.com/API/Key")!)

                SectionLabel(text: "About")
                Panel {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Argus is an ethical OSINT console.")
                            .font(Theme.ui(14, .semibold)).foregroundStyle(Theme.text)
                        Text("It uses only publicly documented, keyless primitives — Gravatar, DNS-over-HTTPS, RDAP, Wikipedia, public news feeds and public webcams. It does not scrape data brokers or build dossiers on private individuals.")
                            .font(Theme.ui(12.5)).foregroundStyle(Theme.textDim)
                            .fixedSize(horizontal: false, vertical: true)
                        HStack(spacing: 14) {
                            stat("\(WebcamCatalog.all.count)", "cameras")
                            stat("\(WebcamCatalog.countryCount)", "countries")
                            stat("\(WebcamCatalog.inCategory(.conflict).count)", "conflict feeds")
                        }
                        .padding(.top, 4)
                    }
                }
            }
        }
    }

    private func keyCard(tag: String, tagColor: Color, title: String, desc: String,
                         placeholder: String, text: Binding<String>, link: URL) -> some View {
        Panel {
            VStack(alignment: .leading, spacing: 10) {
                Pill(text: tag, color: tagColor)
                HStack {
                    Text(title).font(Theme.ui(15, .semibold)).foregroundStyle(Theme.text)
                    Spacer()
                    Pill(text: text.wrappedValue.isEmpty ? "NOT SET" : "ACTIVE",
                         color: text.wrappedValue.isEmpty ? Theme.textFaint : Theme.teal,
                         filled: !text.wrappedValue.isEmpty)
                }
                Text(desc).font(Theme.ui(12)).foregroundStyle(Theme.textDim)
                    .fixedSize(horizontal: false, vertical: true)
                SecureField(placeholder, text: text)
                    .textFieldStyle(.plain).font(Theme.mono(12.5)).foregroundStyle(Theme.text)
                    .padding(.horizontal, 12).padding(.vertical, 9)
                    .background(Theme.bgInset).clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Theme.stroke, lineWidth: 1))
                LinkChip(title: "Get a free key", url: link)
            }
        }
    }

    private func stat(_ n: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(n).font(Theme.mono(18, .bold)).foregroundStyle(Theme.amber)
            Text(label.uppercased()).font(Theme.mono(9)).tracking(1).foregroundStyle(Theme.textFaint)
        }
        .padding(.horizontal, 14).padding(.vertical, 8)
        .background(Theme.bgInset).clipShape(RoundedRectangle(cornerRadius: 8))
    }
}
