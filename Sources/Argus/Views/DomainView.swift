import SwiftUI

struct DomainView: View {
    @EnvironmentObject var state: AppState
    @State private var input = ""
    @State private var busy = false
    @State private var rdap: RDAPReport?
    @State private var dns: [DNSRecord] = []
    @State private var error: String?

    var body: some View {
        VStack(spacing: 0) {
            PageHeader(icon: "network",
                       title: "Domain / IP Intel",
                       subtitle: "RDAP WHOIS · registrar · lifecycle · nameservers · DNS records",
                       accent: Theme.violet)

            HStack(spacing: 10) {
                ScanField(placeholder: "example.com  ·  or  8.8.8.8", text: $input) { run() }
                RunButton(title: "LOOK UP", accent: Theme.violet, busy: busy) { run() }
            }
            .padding(.horizontal, 24).padding(.bottom, 14)

            if let e = error {
                VStack { ErrorNote(text: e).padding(24) }.frame(maxHeight: .infinity, alignment: .top)
            } else if let r = rdap {
                results(r)
            } else {
                Hint(icon: "globe", title: "Look up a domain or IP",
                     subtitle: "Argus queries RDAP (the modern WHOIS) for registrar, registration and expiry dates, status and nameservers — plus live DNS records. All free and keyless.")
            }
        }
    }

    private func run() {
        let q = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty, !busy else { return }
        busy = true; error = nil; rdap = nil; dns = []
        Task {
            do {
                let r = try await RDAPService.lookup(q)
                var records: [DNSRecord] = []
                if r.kind == "Domain" {
                    records = await DNSService.survey(q, types: ["A", "AAAA", "MX", "TXT", "NS"])
                }
                await MainActor.run {
                    rdap = r; dns = records; busy = false
                    state.log(.domain, query: q, summary: "\(r.kind) · \(r.registrar)")
                }
            } catch {
                await MainActor.run {
                    self.error = (error as? LocalizedError)?.errorDescription ?? "Lookup failed."
                    busy = false
                }
            }
        }
    }

    @ViewBuilder private func results(_ r: RDAPReport) -> some View {
        ResultColumn {
            HStack(spacing: 8) {
                Pill(text: r.kind.uppercased(), color: Theme.violet, filled: true)
                ForEach(r.status.prefix(3), id: \.self) { Pill(text: $0.uppercased(), color: Theme.amber) }
            }

            SectionLabel(text: "Registration", accent: Theme.violet)
            Panel {
                VStack(spacing: 9) {
                    KV(key: "Name", value: r.name, valueColor: Theme.violet)
                    KV(key: "Handle", value: r.handle)
                    KV(key: "Registrar", value: r.registrar)
                    if r.kind == "IP Network" { KV(key: "Range", value: r.cidr); KV(key: "Country", value: r.country) }
                    KV(key: "Registered", value: r.registered)
                    KV(key: "Expires", value: r.expires, valueColor: r.expires == "—" ? Theme.text : Theme.amber)
                    KV(key: "Updated", value: r.updated)
                }
            }

            if !r.nameservers.isEmpty {
                SectionLabel(text: "Nameservers", accent: Theme.violet)
                Panel {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(r.nameservers, id: \.self) { ns in
                            HStack(spacing: 8) {
                                Image(systemName: "point.3.connected.trianglepath.dotted")
                                    .font(.system(size: 11)).foregroundStyle(Theme.violet)
                                Text(ns).font(Theme.mono(12.5)).foregroundStyle(Theme.text).textSelection(.enabled)
                            }
                        }
                    }
                }
            }

            if !dns.isEmpty {
                SectionLabel(text: "DNS records", accent: Theme.teal)
                Panel {
                    VStack(spacing: 7) {
                        ForEach(dns) { rec in
                            HStack(alignment: .top, spacing: 10) {
                                Text(rec.type).font(Theme.mono(11, .bold)).foregroundStyle(Theme.teal)
                                    .frame(width: 48, alignment: .leading)
                                Text(rec.value).font(Theme.mono(12)).foregroundStyle(Theme.text)
                                    .frame(maxWidth: .infinity, alignment: .leading).textSelection(.enabled)
                                Text("ttl \(rec.ttl)").font(Theme.mono(9.5)).foregroundStyle(Theme.textFaint)
                            }
                        }
                    }
                }
            }
        }
    }
}
