import Foundation

// Offline phone-number metadata parser. Fully local — parses a number into
// country, region, timezone, formatting and a line-type note. No lookups.
struct PhoneReport {
    var input: String
    var valid: Bool
    var e164: String
    var national: String
    var countryCode: String
    var country: String
    var flag: String
    var iso: String
    var region: String
    var timezone: String
    var lineType: String
    var notes: [String]
}

enum PhoneParser {
    static func parse(_ raw: String, assumeUS: Bool = true) -> PhoneReport {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let hasPlus = trimmed.hasPrefix("+") || trimmed.hasPrefix("00")
        let digits = trimmed.filter { $0.isNumber }

        var report = PhoneReport(
            input: raw, valid: false, e164: "", national: "", countryCode: "",
            country: "Unknown", flag: "🌐", iso: "", region: "—",
            timezone: "—", lineType: "Undetermined", notes: []
        )
        guard digits.count >= 6 else {
            report.notes.append("Too few digits to parse.")
            return report
        }

        var working = digits
        if trimmed.hasPrefix("00") { working = String(digits.dropFirst(2)) }

        // Determine country code.
        var matched: (code: String, iso: String, name: String, flag: String)?
        if hasPlus {
            matched = matchCallingCode(working)
        } else if assumeUS && (working.count == 10 || (working.count == 11 && working.hasPrefix("1"))) {
            matched = PhoneData.callingCodes.first { $0.code == "1" }
            if working.count == 10 { working = "1" + working }
        } else {
            matched = matchCallingCode(working)
        }

        guard let cc = matched else {
            report.notes.append("Could not identify a country code. Prefix with + and the country code (e.g. +44).")
            return report
        }

        let national = String(working.dropFirst(cc.code.count))
        report.valid = national.count >= 4
        report.countryCode = "+" + cc.code
        report.country = cc.name
        report.flag = cc.flag
        report.iso = cc.iso
        report.e164 = "+" + working
        report.national = national

        if cc.code == "1" {
            enrichNANP(&report, national: national)
        } else {
            report.region = cc.name
            report.timezone = "See country zone"
            report.national = formatGrouped(national)
            report.lineType = "Geographic/mobile — national numbering (offline)"
            report.notes.append("Line-type and carrier require a live HLR lookup; Argus stays offline for phone data.")
        }
        return report
    }

    private static func matchCallingCode(_ digits: String) -> (code: String, iso: String, name: String, flag: String)? {
        // Longest prefix wins (3-digit before 2 before 1).
        for len in stride(from: 3, through: 1, by: -1) {
            guard digits.count > len else { continue }
            let prefix = String(digits.prefix(len))
            if let hit = PhoneData.callingCodes.first(where: { $0.code == prefix }) { return hit }
        }
        return nil
    }

    private static func enrichNANP(_ report: inout PhoneReport, national: String) {
        guard national.count == 10 else {
            report.valid = false
            report.notes.append("NANP numbers are 10 digits after the country code.")
            return
        }
        let area = String(national.prefix(3))
        let exch = String(national.dropFirst(3).prefix(3))
        let line = String(national.suffix(4))
        report.national = "(\(area)) \(exch)-\(line)"

        if let info = PhoneData.nanpAreaCodes[area] {
            report.region = info.region
            report.timezone = info.tz
            if info.tz == "—" {
                report.lineType = info.region.contains("Premium") ? "Premium-rate" : "Toll-free (non-geographic)"
            } else {
                report.lineType = "Geographic line (mobile/landline share NANP ranges)"
            }
        } else {
            report.region = "United States / Canada (area code \(area))"
            report.timezone = "—"
            report.notes.append("Area code \(area) not in the offline table.")
        }
    }

    // Light international grouping for readability.
    private static func formatGrouped(_ s: String) -> String {
        var out = ""
        for (i, ch) in s.enumerated() {
            if i > 0 && i % 3 == 0 { out.append(" ") }
            out.append(ch)
        }
        return out
    }
}
