import Foundation

struct NewsItem: Identifiable {
    let id = UUID()
    let title: String
    let source: String
    let date: String
    let link: URL?
}

// Local news for a place via Google News RSS search (free, no key).
enum NewsService {
    static func headlines(for place: String) async -> [NewsItem] {
        let query = place.isEmpty ? "world" : place
        guard let enc = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://news.google.com/rss/search?q=\(enc)&hl=en-US&gl=US&ceid=US:en")
        else { return [] }
        guard let data = try? await Net.data(url) else { return [] }
        return RSSParser.parse(data)
    }
}

// Minimal RSS reader for <item> title/pubDate/link/source.
final class RSSParser: NSObject, XMLParserDelegate {
    private var items: [NewsItem] = []
    private var el = ""
    private var title = "", pubDate = "", link = "", source = ""
    private var inItem = false

    static func parse(_ data: Data) -> [NewsItem] {
        let p = RSSParser()
        let parser = XMLParser(data: data)
        parser.delegate = p
        parser.parse()
        return Array(p.items.prefix(20))
    }

    func parser(_ parser: XMLParser, didStartElement elementName: String,
                namespaceURI: String?, qualifiedName qName: String?, attributes: [String: String]) {
        el = elementName
        if elementName == "item" { inItem = true; title = ""; pubDate = ""; link = ""; source = "" }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        guard inItem else { return }
        switch el {
        case "title":   title += string
        case "pubDate": pubDate += string
        case "link":    link += string
        case "source":  source += string
        default: break
        }
    }

    func parser(_ parser: XMLParser, didEndElement elementName: String,
                namespaceURI: String?, qualifiedName qName: String?) {
        if elementName == "item" {
            inItem = false
            let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !cleanTitle.isEmpty else { return }
            items.append(NewsItem(
                title: cleanTitle,
                source: source.trimmingCharacters(in: .whitespacesAndNewlines),
                date: shortDate(pubDate),
                link: URL(string: link.trimmingCharacters(in: .whitespacesAndNewlines))
            ))
        }
        el = ""
    }

    private func shortDate(_ s: String) -> String {
        let f = DateFormatter()
        f.dateFormat = "EEE, dd MMM yyyy HH:mm:ss Z"
        f.locale = Locale(identifier: "en_US_POSIX")
        guard let d = f.date(from: s.trimmingCharacters(in: .whitespacesAndNewlines)) else { return "" }
        let out = DateFormatter()
        out.dateFormat = "MMM d, HH:mm"
        return out.string(from: d)
    }
}
