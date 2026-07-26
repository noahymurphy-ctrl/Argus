import SwiftUI

struct GlobeInspector: View {
    @ObservedObject var model: GlobeModel

    var body: some View {
        VStack(spacing: 0) {
            header
            segmented
            Divider().overlay(Theme.stroke)
            content
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(model.placeName == "Conflict Watch" ? "CONFLICT WATCH" : "SELECTED LOCATION")
                .font(Theme.mono(9.5, .semibold)).tracking(1.6)
                .foregroundStyle(model.placeName == "Conflict Watch" ? Theme.violet : Theme.amberDim)
            Text(model.placeName).font(Theme.ui(18, .bold)).foregroundStyle(Theme.text).lineLimit(2)
            if let c = model.coord {
                Text(String(format: "%.4f, %.4f", c.latitude, c.longitude))
                    .font(Theme.mono(11)).foregroundStyle(Theme.textFaint)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 18).padding(.top, 32).padding(.bottom, 14)
    }

    private var segmented: some View {
        HStack(spacing: 6) {
            ForEach(GlobeModel.Tab.allCases, id: \.self) { t in
                let count: Int = {
                    switch t {
                    case .intel: return 0
                    case .news: return model.news.count
                    case .nearby: return model.pois.count
                    case .cameras: return model.cams.count
                    }
                }()
                Button { model.tab = t } label: {
                    HStack(spacing: 5) {
                        if t == .intel {
                            Image(systemName: "sparkles").font(.system(size: 10, weight: .bold))
                        }
                        Text(t.rawValue).font(Theme.mono(11.5, .semibold))
                        if count > 0 {
                            Text("\(count)").font(Theme.mono(9.5, .bold))
                                .padding(.horizontal, 5).padding(.vertical, 1)
                                .background(Theme.stroke).clipShape(Capsule())
                        }
                    }
                    .foregroundStyle(model.tab == t ? Theme.bg : Theme.textDim)
                    .padding(.horizontal, 12).padding(.vertical, 7)
                    .background(model.tab == t ? (t == .intel ? Theme.violet : Theme.amber) : Color.clear)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
        .padding(.horizontal, 16).padding(.bottom, 12)
    }

    @ViewBuilder private var content: some View {
        if model.coord == nil && model.placeName == "—" {
            Hint(icon: "globe.americas.fill", title: "Investigate anywhere",
                 subtitle: "Click any point on the globe to pull local news, nearby landmarks, and live public cameras. Colored dots are curated cams — violet marks Conflict Watch feeds.")
        } else {
            switch model.tab {
            case .intel:   intelPane
            case .news:    newsList
            case .nearby:  poiList
            case .cameras: camerasPane
            }
        }
    }

    // MARK: Intel (on-device AI situation report)
    private var intelPane: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 7) {
                    Image(systemName: "sparkles").foregroundStyle(Theme.violet)
                    Text("AI SITUATION REPORT").font(Theme.mono(11, .bold)).tracking(1.2).foregroundStyle(Theme.violet)
                    Spacer()
                    Pill(text: "ON-DEVICE", color: Theme.violet)
                }
                if !model.reportZone.isEmpty {
                    Text(model.reportZone).font(Theme.ui(16, .bold)).foregroundStyle(Theme.text)
                }

                if model.aiLoading {
                    HStack(spacing: 9) {
                        ProgressView().controlSize(.small).tint(Theme.violet)
                        Text("Analyzing recent headlines with Apple Intelligence…")
                            .font(Theme.mono(11.5)).foregroundStyle(Theme.textDim)
                    }
                    .padding(.vertical, 8)
                } else if let err = model.aiError {
                    ErrorNote(text: err)
                    generateButton
                } else if let report = model.aiReport {
                    Text(.init(formatReport(report)))
                        .font(Theme.ui(13.5))
                        .foregroundStyle(Theme.text)
                        .textSelection(.enabled)
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Generated on-device from public news headlines. Verify before relying on it.")
                        .font(Theme.mono(9.5)).foregroundStyle(Theme.textFaint)
                        .padding(.top, 2)
                    if !model.news.isEmpty {
                        Divider().overlay(Theme.stroke).padding(.vertical, 4)
                        Text("SOURCES").font(Theme.mono(10, .semibold)).tracking(1).foregroundStyle(Theme.textFaint)
                        ForEach(model.news.prefix(6)) { n in
                            if let link = n.link { Link(destination: link) { sourceRow(n) }.buttonStyle(.plain) }
                            else { sourceRow(n) }
                        }
                    }
                } else {
                    Text("Generate a detailed AI situation report for this location from the latest news. Conflict-zone feeds generate one automatically.")
                        .font(Theme.ui(12.5)).foregroundStyle(Theme.textDim)
                        .fixedSize(horizontal: false, vertical: true)
                    generateButton
                }
            }
            .padding(18)
        }
    }

    private var generateButton: some View {
        Button {
            let zone = model.reportZone.isEmpty ? model.placeName : model.reportZone
            model.generateReport(zone: zone)
        } label: {
            HStack(spacing: 7) {
                Image(systemName: "sparkles").font(.system(size: 12, weight: .bold))
                Text("GENERATE REPORT").font(Theme.mono(12, .bold)).tracking(0.6)
            }
            .foregroundStyle(Theme.bg)
            .padding(.horizontal, 16).padding(.vertical, 10)
            .background(Theme.violet).clipShape(RoundedRectangle(cornerRadius: 9))
        }
        .buttonStyle(.plain)
    }

    private func sourceRow(_ n: NewsItem) -> some View {
        HStack(alignment: .top, spacing: 7) {
            Image(systemName: "link").font(.system(size: 9)).foregroundStyle(Theme.teal).padding(.top, 3)
            Text(n.title).font(Theme.ui(11.5)).foregroundStyle(Theme.textDim).lineLimit(2)
        }
    }

    // Turn "1. CURRENT SITUATION" style section leads into bold markdown headings.
    private func formatReport(_ text: String) -> String {
        var out = text
        let heads = ["CURRENT SITUATION", "KEY DEVELOPMENTS", "ACTORS",
                     "HUMANITARIAN & CIVILIAN IMPACT", "HUMANITARIAN AND CIVILIAN IMPACT",
                     "HUMANITARIAN IMPACT", "OUTLOOK"]
        for h in heads {
            out = out.replacingOccurrences(of: h, with: "**\(h)**")
        }
        return out
    }

    // MARK: News
    private var newsList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                if model.loadingNews { loading("Pulling headlines…") }
                else if model.news.isEmpty { empty("No headlines for this location.") }
                ForEach(model.news) { n in
                    if let link = n.link {
                        Link(destination: link) { newsRow(n) }.buttonStyle(.plain)
                    } else { newsRow(n) }
                }
            }
            .padding(16)
        }
    }

    private func newsRow(_ n: NewsItem) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(n.title).font(Theme.ui(13, .medium)).foregroundStyle(Theme.text)
                .lineLimit(3).multilineTextAlignment(.leading)
            HStack(spacing: 8) {
                if !n.source.isEmpty { Text(n.source).font(Theme.mono(10)).foregroundStyle(Theme.teal) }
                if !n.date.isEmpty { Text(n.date).font(Theme.mono(10)).foregroundStyle(Theme.textFaint) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Theme.bgRaised).clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Theme.stroke, lineWidth: 1))
    }

    // MARK: Nearby POIs
    private var poiList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                if model.loadingPOIs { loading("Scanning nearby landmarks…") }
                else if model.pois.isEmpty { empty("No mapped landmarks within 10 km.") }
                ForEach(model.pois) { p in
                    if let url = p.pageURL {
                        Link(destination: url) { poiRow(p) }.buttonStyle(.plain)
                    } else { poiRow(p) }
                }
            }
            .padding(16)
        }
    }

    private func poiRow(_ p: POI) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "mappin.circle.fill").foregroundStyle(Theme.amber)
            Text(p.title).font(Theme.ui(13)).foregroundStyle(Theme.text).lineLimit(1)
            Spacer()
            Text(p.distanceText).font(Theme.mono(10.5)).foregroundStyle(Theme.textFaint)
        }
        .padding(11)
        .background(Theme.bgRaised).clipShape(RoundedRectangle(cornerRadius: 9))
        .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Theme.stroke, lineWidth: 1))
    }

    // MARK: Cameras
    private var camerasPane: some View {
        VStack(spacing: 0) {
            if let cam = model.selectedCam {
                VStack(alignment: .leading, spacing: 0) {
                    Group {
                        // Play clean streams inline. Otherwise show a chrome-free
                        // satellite preview; while we look for a nearby live feed,
                        // or when none exists, the overlay explains the state.
                        if cam.hasInlinePlayer, let url = cam.embedURL {
                            WebView(url: url)
                        } else {
                            ZStack {
                                CamSnapshot(cam: cam)
                                if model.resolvingFeed {
                                    VStack(spacing: 7) {
                                        ProgressView().controlSize(.small).tint(Theme.amber)
                                        Text("Finding a live feed nearby…")
                                            .font(Theme.mono(10)).foregroundStyle(.white)
                                    }
                                    .padding(10).background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 8))
                                } else if model.liveFeedUnavailable {
                                    VStack(spacing: 6) {
                                        Image(systemName: "video.slash.fill").foregroundStyle(Theme.coral)
                                        Text("No public live camera in this area")
                                            .font(Theme.mono(10.5, .medium)).foregroundStyle(.white)
                                        Text("Common in conflict zones — cameras are taken offline")
                                            .font(Theme.mono(9)).foregroundStyle(.white.opacity(0.7))
                                    }
                                    .padding(12).background(.black.opacity(0.6), in: RoundedRectangle(cornerRadius: 8))
                                }
                            }
                        }
                    }
                    .frame(height: 240)
                    .background(Color.black)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Theme.stroke, lineWidth: 1))
                    .padding(.horizontal, 16).padding(.top, 4)

                    HStack(spacing: 8) {
                        Image(systemName: cam.category == .conflict ? "exclamationmark.triangle.fill" : "video.fill")
                            .font(.system(size: 12))
                            .foregroundStyle(cam.category == .conflict ? Theme.violet : Theme.teal)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(cam.name).font(Theme.ui(13, .semibold)).foregroundStyle(Theme.text).lineLimit(1)
                            Text("\(cam.country) · \(cam.category.label)")
                                .font(Theme.mono(10)).foregroundStyle(Theme.textFaint)
                        }
                        Spacer()
                        // Only offer a browser link when there's actually something to open.
                        if cam.hasInlinePlayer, let ext = cam.externalURL {
                            LinkChip(title: "Open", url: ext)
                        } else if !model.liveFeedUnavailable && !model.resolvingFeed, let ext = cam.externalURL {
                            LinkChip(title: "Watch live", url: ext)
                        }
                    }
                    .padding(.horizontal, 18).padding(.vertical, 11)
                }
            } else {
                empty("No camera selected.").padding(16)
            }

            Divider().overlay(Theme.stroke)
            ScrollView {
                VStack(spacing: 6) {
                    if model.loadingCams { loading("Finding cameras…") }
                    ForEach(model.cams) { cam in camRow(cam) }
                }
                .padding(14)
            }
        }
    }

    private func camRow(_ cam: Webcam) -> some View {
        Button { model.select(cam) } label: {
            HStack(spacing: 10) {
                Image(systemName: cam.category == .conflict ? "exclamationmark.triangle.fill" : "video.fill")
                    .font(.system(size: 11))
                    .foregroundStyle(cam.category == .conflict ? Theme.violet : Theme.teal)
                VStack(alignment: .leading, spacing: 1) {
                    Text(cam.name).font(Theme.ui(12.5, .medium)).foregroundStyle(Theme.text).lineLimit(1)
                    Text("\(cam.country) · \(cam.category.label)").font(Theme.mono(9.5)).foregroundStyle(Theme.textFaint)
                }
                Spacer()
                if model.selectedCam?.id == cam.id {
                    Circle().fill(Theme.amber).frame(width: 6, height: 6)
                }
            }
            .padding(10)
            .background(model.selectedCam?.id == cam.id ? Theme.amber.opacity(0.1) : Theme.bgRaised)
            .clipShape(RoundedRectangle(cornerRadius: 9))
            .overlay(RoundedRectangle(cornerRadius: 9)
                .strokeBorder(model.selectedCam?.id == cam.id ? Theme.amber.opacity(0.5) : Theme.stroke, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    // MARK: helpers
    private func loading(_ t: String) -> some View {
        HStack(spacing: 8) {
            ProgressView().controlSize(.small).tint(Theme.amber)
            Text(t).font(Theme.mono(11.5)).foregroundStyle(Theme.textDim)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 6)
    }
    private func empty(_ t: String) -> some View {
        Text(t).font(Theme.mono(11.5)).foregroundStyle(Theme.textFaint)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
