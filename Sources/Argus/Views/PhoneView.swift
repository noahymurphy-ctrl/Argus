import SwiftUI

struct PhoneView: View {
    @EnvironmentObject var state: AppState
    @State private var input = ""
    @State private var report: PhoneReport?

    var body: some View {
        VStack(spacing: 0) {
            PageHeader(icon: "phone.badge.waveform",
                       title: "Phone Recon",
                       subtitle: "Offline parse · country · region · timezone · line type",
                       accent: Theme.amber)

            HStack(spacing: 10) {
                ScanField(placeholder: "+1 228 555 0134  ·  or a local number", text: $input) { run() }
                RunButton(title: "PARSE", accent: Theme.amber) { run() }
            }
            .padding(.horizontal, 24).padding(.bottom, 14)

            if let r = report { results(r) } else {
                Hint(icon: "phone.arrow.up.right", title: "Parse a phone number",
                     subtitle: "Fully offline. Argus decodes the country, geographic region, timezone, formatting and line type. No lookups, no third-party APIs — just structured numbering data.")
            }
        }
    }

    private func run() {
        let q = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return }
        let r = PhoneParser.parse(q)
        report = r
        state.log(.phone, query: r.e164.isEmpty ? q : r.e164,
                  summary: "\(r.flag) \(r.country) · \(r.region)")
    }

    @ViewBuilder private func results(_ r: PhoneReport) -> some View {
        ResultColumn {
            HStack(spacing: 8) {
                Pill(text: r.valid ? "PARSED" : "UNPARSEABLE", color: r.valid ? Theme.teal : Theme.coral, filled: true)
                Pill(text: r.lineType.contains("Toll-free") ? "TOLL-FREE" :
                        (r.lineType.contains("Premium") ? "PREMIUM" : "GEOGRAPHIC"), color: Theme.amber)
            }

            Panel {
                HStack(spacing: 16) {
                    Text(r.flag).font(.system(size: 46))
                    VStack(alignment: .leading, spacing: 3) {
                        Text(r.national.isEmpty ? r.input : r.national)
                            .font(Theme.mono(22, .bold)).foregroundStyle(Theme.text)
                        Text(r.country).font(Theme.ui(14, .medium)).foregroundStyle(Theme.amber)
                    }
                    Spacer()
                }
            }

            SectionLabel(text: "Breakdown", accent: Theme.amber)
            Panel {
                VStack(spacing: 9) {
                    KV(key: "E.164", value: r.e164.isEmpty ? "—" : r.e164, valueColor: Theme.teal)
                    KV(key: "National", value: r.national.isEmpty ? "—" : r.national)
                    KV(key: "Country code", value: r.countryCode.isEmpty ? "—" : "\(r.countryCode) (\(r.iso))")
                    KV(key: "Region", value: r.region)
                    KV(key: "Timezone", value: r.timezone)
                    KV(key: "Line type", value: r.lineType, mono: false)
                }
            }

            if !r.notes.isEmpty {
                SectionLabel(text: "Notes", accent: Theme.textDim)
                Panel {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(r.notes, id: \.self) { n in
                            HStack(alignment: .top, spacing: 7) {
                                Image(systemName: "info.circle").font(.system(size: 11)).foregroundStyle(Theme.textFaint)
                                Text(n).font(Theme.mono(11.5)).foregroundStyle(Theme.textDim)
                            }
                        }
                    }
                }
            }
        }
    }
}
