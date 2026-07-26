import SwiftUI

struct CasesView: View {
    @EnvironmentObject var state: AppState
    @Binding var section: Section

    var body: some View {
        VStack(spacing: 0) {
            PageHeader(icon: "tray.full",
                       title: "Case Log",
                       subtitle: "\(state.cases.count) saved lookups · stored locally on this Mac",
                       accent: Theme.amber)

            if state.cases.isEmpty {
                Hint(icon: "tray", title: "No cases yet",
                     subtitle: "Every trace, parse, lookup and map pin you run is recorded here so you can revisit your investigation trail.")
            } else {
                HStack {
                    Spacer()
                    Button { state.clearAll() } label: {
                        Label("Clear all", systemImage: "trash")
                            .font(Theme.mono(11, .medium)).foregroundStyle(Theme.coral)
                    }.buttonStyle(.plain)
                }
                .padding(.horizontal, 24).padding(.bottom, 6)

                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(state.cases) { rec in row(rec) }
                    }
                    .padding(.horizontal, 24).padding(.bottom, 24)
                }
            }
        }
    }

    private func row(_ rec: CaseRecord) -> some View {
        HStack(spacing: 12) {
            Image(systemName: rec.kind.icon)
                .font(.system(size: 14)).foregroundStyle(rec.kind.color)
                .frame(width: 34, height: 34)
                .background(rec.kind.color.opacity(0.12)).clipShape(RoundedRectangle(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 2) {
                Text(rec.query).font(Theme.mono(13, .medium)).foregroundStyle(Theme.text).lineLimit(1)
                Text(rec.summary).font(Theme.ui(11.5)).foregroundStyle(Theme.textDim).lineLimit(1)
            }
            Spacer()
            Text(rec.date.formatted(date: .abbreviated, time: .shortened))
                .font(Theme.mono(10)).foregroundStyle(Theme.textFaint)
            Button { state.delete(rec) } label: {
                Image(systemName: "xmark").font(.system(size: 10, weight: .bold)).foregroundStyle(Theme.textFaint)
            }.buttonStyle(.plain)
        }
        .padding(12)
        .background(Theme.bgRaised).clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Theme.stroke, lineWidth: 1))
    }
}
