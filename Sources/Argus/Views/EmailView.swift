import SwiftUI

struct EmailView: View {
    @EnvironmentObject var state: AppState
    @State private var input = ""
    @State private var busy = false
    @State private var report: EmailReport?

    var body: some View {
        VStack(spacing: 0) {
            PageHeader(icon: "envelope.badge.shield.half.filled",
                       title: "Email Recon",
                       subtitle: "Gravatar profile · MX / deliverability · classification · breach check",
                       accent: Theme.teal)

            HStack(spacing: 10) {
                ScanField(placeholder: "name@example.com", text: $input) { run() }
                RunButton(title: "TRACE", accent: Theme.teal, busy: busy) { run() }
            }
            .padding(.horizontal, 24).padding(.bottom, 14)

            if let r = report { results(r) } else {
                Hint(icon: "at", title: "Trace an email address",
                     subtitle: "Argus pulls the public Gravatar profile, checks mail servers and deliverability, flags disposable/role accounts, and (with a key) known breaches.")
            }
        }
    }

    private func run() {
        let q = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty, !busy else { return }
        busy = true
        Task {
            let r = await EmailRecon.run(q, hibpKey: state.hibpKey)
            await MainActor.run {
                report = r; busy = false
                let summary = "\(r.deliverable ? "deliverable" : "no MX")" +
                    (r.gravatar?.displayName.map { " · \($0)" } ?? "") +
                    (r.breaches.isEmpty ? "" : " · \(r.breaches.count) breaches")
                state.log(.email, query: r.address, summary: summary)
            }
        }
    }

    @ViewBuilder private func results(_ r: EmailReport) -> some View {
        ResultColumn {
            // Verdict row
            HStack(spacing: 8) {
                Pill(text: r.valid ? "VALID SYNTAX" : "INVALID", color: r.valid ? Theme.teal : Theme.coral, filled: true)
                Pill(text: r.deliverable ? "DELIVERABLE" : "NO MAIL SERVER",
                     color: r.deliverable ? Theme.teal : Theme.coral)
                if r.isRole { Pill(text: "ROLE ACCOUNT", color: Theme.amber) }
                if r.isDisposable { Pill(text: "DISPOSABLE", color: Theme.coral) }
            }

            SectionLabel(text: "Address", accent: Theme.teal)
            Panel {
                VStack(spacing: 9) {
                    KV(key: "Address", value: r.address)
                    KV(key: "Local part", value: r.localPart)
                    KV(key: "Domain", value: r.domain)
                }
            }

            SectionLabel(text: "Mail infrastructure", accent: Theme.teal)
            Panel {
                if r.mxHosts.isEmpty {
                    Text("No MX records — this domain cannot receive mail (or blocks lookups).")
                        .font(Theme.mono(12)).foregroundStyle(Theme.textDim)
                } else {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(r.mxHosts, id: \.self) { h in
                            HStack(spacing: 8) {
                                Image(systemName: "server.rack").font(.system(size: 11)).foregroundStyle(Theme.teal)
                                Text(h).font(Theme.mono(12.5)).foregroundStyle(Theme.text).textSelection(.enabled)
                            }
                        }
                    }
                }
            }

            SectionLabel(text: "Gravatar public profile", accent: Theme.amber)
            if let g = r.gravatar {
                Panel {
                    VStack(alignment: .leading, spacing: 9) {
                        if let n = g.displayName { KV(key: "Display name", value: n, valueColor: Theme.amber) }
                        if let l = g.location { KV(key: "Location", value: l) }
                        if let a = g.aboutMe, !a.isEmpty { KV(key: "About", value: a, mono: false) }
                        if !g.accounts.isEmpty {
                            Divider().overlay(Theme.stroke)
                            Text("LINKED ACCOUNTS").font(Theme.mono(10, .semibold)).tracking(1).foregroundStyle(Theme.textFaint)
                            FlowChips(items: g.accounts.map { ($0.service, URL(string: $0.url)) })
                        }
                        if let gu = r.gravatarURL { LinkChip(title: "Open Gravatar profile", url: gu) }
                    }
                }
            } else {
                Panel {
                    Text("No public Gravatar profile for this address.")
                        .font(Theme.mono(12)).foregroundStyle(Theme.textDim)
                }
            }

            SectionLabel(text: "Breach exposure", accent: Theme.coral)
            if let err = r.breachError {
                Panel { Text(err).font(Theme.mono(12)).foregroundStyle(Theme.textDim) }
            } else if r.breaches.isEmpty {
                Panel {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.shield.fill").foregroundStyle(Theme.teal)
                        Text("No known breaches for this address.").font(Theme.mono(12.5)).foregroundStyle(Theme.text)
                    }
                }
            } else {
                VStack(spacing: 8) {
                    ForEach(r.breaches) { b in
                        Panel(padding: 12) {
                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    Text(b.name).font(Theme.ui(14, .semibold)).foregroundStyle(Theme.coral)
                                    Spacer()
                                    Text(b.date).font(Theme.mono(11)).foregroundStyle(Theme.textFaint)
                                }
                                Text("\(b.count.formatted()) accounts exposed").font(Theme.mono(11)).foregroundStyle(Theme.textDim)
                                FlowChips(items: b.dataClasses.map { ($0, nil) }, tint: Theme.coral)
                            }
                        }
                    }
                }
            }
        }
    }
}

// Wrapping chips row.
struct FlowChips: View {
    let items: [(String, URL?)]
    var tint: Color = Theme.teal
    var body: some View {
        FlexWrap(spacing: 6, lineSpacing: 6) {
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                if let url = item.1 {
                    Link(destination: url) { chip(item.0) }.buttonStyle(.plain)
                } else { chip(item.0) }
            }
        }
    }
    private func chip(_ t: String) -> some View {
        Text(t).font(Theme.mono(10.5)).foregroundStyle(tint)
            .padding(.horizontal, 8).padding(.vertical, 3)
            .background(tint.opacity(0.12)).clipShape(Capsule())
    }
}
