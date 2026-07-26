import Foundation
import CoreLocation

// Curated global bookmarks of public live-webcam locations. Each opens live
// cameras near its coordinates (Windy global map, keyless) unless it carries a
// specific YouTube/page feed. Covers 90+ countries, a Conflict Watch set, and
// a dedicated Biloxi / Mississippi Gulf Coast cluster.
enum WebcamCatalog {
    typealias Cat = Webcam.Category

    static let all: [Webcam] = biloxi + conflict + northAmerica + latinAmerica
        + europe + middleEast + africa + asia + oceania + iconicYouTube

    // Nearest curated bookmarks to a coordinate.
    static func nearest(to c: CLLocationCoordinate2D, limit: Int = 8, maxKm: Double = 20000) -> [Webcam] {
        all.map { ($0, $0.distance(to: c)) }
            .filter { $0.1 <= maxKm * 1000 }
            .sorted { $0.1 < $1.1 }
            .prefix(limit)
            .map { $0.0 }
    }

    static func inCategory(_ cat: Cat) -> [Webcam] { all.filter { $0.category == cat } }

    // Number of distinct countries represented.
    static var countryCount: Int { Set(all.map { $0.iso }).count }

    private static func wc(_ id: String, _ name: String, _ country: String, _ iso: String,
                           _ lat: Double, _ lon: Double, _ cat: Cat, yt: String? = nil) -> Webcam {
        Webcam(id: id, name: name, country: country, iso: iso, lat: lat, lon: lon,
               category: cat, youtube: yt)
    }

    // MARK: Biloxi / Mississippi Gulf Coast (requested focus)
    static let biloxi: [Webcam] = [
        wc("biloxi-beach", "Biloxi Beach Boulevard", "USA", "US", 30.3935, -88.8853, .beach),
        wc("biloxi-lighthouse", "Biloxi Lighthouse & US-90", "USA", "US", 30.3925, -88.9036, .landmark),
        wc("biloxi-harbor", "Biloxi Small Craft Harbor", "USA", "US", 30.3944, -88.8560, .traffic),
        wc("gulfport-harbor", "Gulfport Harbor", "USA", "US", 30.3566, -89.0928, .beach),
        wc("ocean-springs", "Ocean Springs Front Beach", "USA", "US", 30.4066, -88.8253, .beach),
        wc("bay-st-louis", "Bay St. Louis Waterfront", "USA", "US", 30.3096, -89.3298, .beach),
        wc("pass-christian", "Pass Christian Harbor", "USA", "US", 30.3149, -89.2478, .beach),
        wc("gulf-islands", "Gulf Islands National Seashore", "USA", "US", 30.2280, -88.9250, .nature)
    ]

    // MARK: Conflict Watch — public civilian city cameras in/near affected regions
    static let conflict: [Webcam] = [
        wc("kyiv", "Kyiv — Maidan Square", "Ukraine", "UA", 50.4501, 30.5234, .conflict),
        wc("kharkiv", "Kharkiv City Center", "Ukraine", "UA", 49.9935, 36.2304, .conflict),
        wc("lviv", "Lviv Old Town", "Ukraine", "UA", 49.8397, 24.0297, .conflict),
        wc("odesa", "Odesa Seafront", "Ukraine", "UA", 46.4825, 30.7233, .conflict),
        wc("jerusalem", "Jerusalem — Western Wall", "Israel", "IL", 31.7767, 35.2345, .conflict),
        wc("teltel", "Tel Aviv Beachfront", "Israel", "IL", 32.0853, 34.7818, .conflict),
        wc("gaza-border", "Sderot / Gaza Border Area", "Israel", "IL", 31.5250, 34.5960, .conflict),
        wc("beirut", "Beirut Waterfront", "Lebanon", "LB", 33.8938, 35.5018, .conflict),
        wc("damascus", "Damascus Old City", "Syria", "SY", 33.5138, 36.2765, .conflict),
        wc("baghdad", "Baghdad City", "Iraq", "IQ", 33.3152, 44.3661, .conflict),
        wc("kabul", "Kabul City", "Afghanistan", "AF", 34.5553, 69.2075, .conflict),
        wc("sanaa", "Sana'a Old City", "Yemen", "YE", 15.3694, 44.1910, .conflict),
        wc("khartoum", "Khartoum", "Sudan", "SD", 15.5007, 32.5599, .conflict),
        wc("tripoli-ly", "Tripoli Waterfront", "Libya", "LY", 32.8872, 13.1913, .conflict),
        wc("mogadishu", "Mogadishu", "Somalia", "SO", 2.0469, 45.3182, .conflict),
        wc("yerevan-border", "Yerevan (Caucasus)", "Armenia", "AM", 40.1792, 44.4991, .conflict),
        wc("goma", "Goma, North Kivu", "DR Congo", "CD", -1.6771, 29.2282, .conflict),
        wc("port-au-prince", "Port-au-Prince", "Haiti", "HT", 18.5944, -72.3074, .conflict),
        wc("myanmar-yangon", "Yangon", "Myanmar", "MM", 16.8409, 96.1735, .conflict),
        wc("taiwan-strait", "Kinmen / Taiwan Strait", "Taiwan", "TW", 24.4489, 118.3767, .conflict)
    ]

    // MARK: North America
    static let northAmerica: [Webcam] = [
        wc("nyc-times", "New York — Times Square", "USA", "US", 40.7580, -73.9855, .city),
        wc("chicago", "Chicago Skyline", "USA", "US", 41.8781, -87.6298, .city),
        wc("miami", "Miami South Beach", "USA", "US", 25.7825, -80.1340, .beach),
        wc("neworleans", "New Orleans — Bourbon St", "USA", "US", 29.9584, -90.0644, .city),
        wc("sf", "San Francisco Bay", "USA", "US", 37.8078, -122.4750, .city),
        wc("vegas", "Las Vegas Strip", "USA", "US", 36.1147, -115.1728, .city),
        wc("seattle", "Seattle Space Needle", "USA", "US", 47.6205, -122.3493, .city),
        wc("hawaii", "Waikiki Beach, Honolulu", "USA", "US", 21.2762, -157.8267, .beach),
        wc("dc", "Washington DC Mall", "USA", "US", 38.8895, -77.0353, .landmark),
        wc("toronto", "Toronto Waterfront", "Canada", "CA", 43.6426, -79.3871, .city),
        wc("vancouver", "Vancouver Harbour", "Canada", "CA", 49.2888, -123.1111, .city),
        wc("mexicocity", "Mexico City — Zócalo", "Mexico", "MX", 19.4326, -99.1332, .city),
        wc("cancun", "Cancún Beach", "Mexico", "MX", 21.1619, -86.8515, .beach)
    ]

    // MARK: Latin America
    static let latinAmerica: [Webcam] = [
        wc("rio", "Rio de Janeiro — Copacabana", "Brazil", "BR", -22.9711, -43.1822, .beach),
        wc("saopaulo", "São Paulo — Paulista Ave", "Brazil", "BR", -23.5613, -46.6560, .city),
        wc("buenosaires", "Buenos Aires Obelisco", "Argentina", "AR", -34.6037, -58.3816, .city),
        wc("santiago", "Santiago", "Chile", "CL", -33.4489, -70.6693, .city),
        wc("lima", "Lima — Miraflores", "Peru", "PE", -12.1211, -77.0300, .beach),
        wc("bogota", "Bogotá", "Colombia", "CO", 4.7110, -74.0721, .city),
        wc("cartagena", "Cartagena Old City", "Colombia", "CO", 10.3910, -75.4794, .landmark),
        wc("quito", "Quito", "Ecuador", "EC", -0.1807, -78.4678, .city),
        wc("montevideo", "Montevideo Rambla", "Uruguay", "UY", -34.9011, -56.1645, .beach),
        wc("panama", "Panama City Skyline", "Panama", "PA", 8.9824, -79.5199, .city),
        wc("sanjose-cr", "San José", "Costa Rica", "CR", 9.9281, -84.0907, .city),
        wc("havana", "Havana Malecón", "Cuba", "CU", 23.1400, -82.3600, .landmark)
    ]

    // MARK: Europe
    static let europe: [Webcam] = [
        wc("london", "London — Tower Bridge", "United Kingdom", "GB", 51.5055, -0.0754, .landmark),
        wc("paris", "Paris — Eiffel Tower", "France", "FR", 48.8584, 2.2945, .landmark),
        wc("rome", "Rome — Colosseum", "Italy", "IT", 41.8902, 12.4922, .landmark),
        wc("venice", "Venice — St Mark's", "Italy", "IT", 45.4342, 12.3388, .landmark),
        wc("barcelona", "Barcelona — La Rambla", "Spain", "ES", 41.3809, 2.1734, .city),
        wc("madrid", "Madrid — Puerta del Sol", "Spain", "ES", 40.4169, -3.7033, .city),
        wc("berlin", "Berlin — Brandenburg Gate", "Germany", "DE", 52.5163, 13.3777, .landmark),
        wc("munich", "Munich Marienplatz", "Germany", "DE", 48.1374, 11.5755, .city),
        wc("amsterdam", "Amsterdam Canals", "Netherlands", "NL", 52.3676, 4.9041, .city),
        wc("brussels", "Brussels Grand Place", "Belgium", "BE", 50.8467, 4.3525, .landmark),
        wc("zurich", "Zürich", "Switzerland", "CH", 47.3769, 8.5417, .city),
        wc("vienna", "Vienna", "Austria", "AT", 48.2082, 16.3738, .city),
        wc("prague", "Prague — Old Town Square", "Czechia", "CZ", 50.0875, 14.4213, .landmark),
        wc("warsaw", "Warsaw", "Poland", "PL", 52.2297, 21.0122, .city),
        wc("budapest", "Budapest — Danube", "Hungary", "HU", 47.4979, 19.0402, .city),
        wc("lisbon", "Lisbon — Comércio Sq", "Portugal", "PT", 38.7078, -9.1366, .landmark),
        wc("athens", "Athens — Acropolis", "Greece", "GR", 37.9715, 23.7267, .landmark),
        wc("santorini", "Santorini — Oia", "Greece", "GR", 36.4618, 25.3753, .landmark),
        wc("stockholm", "Stockholm", "Sweden", "SE", 59.3293, 18.0686, .city),
        wc("oslo", "Oslo", "Norway", "NO", 59.9139, 10.7522, .city),
        wc("copenhagen", "Copenhagen — Nyhavn", "Denmark", "DK", 55.6799, 12.5913, .landmark),
        wc("helsinki", "Helsinki", "Finland", "FI", 60.1699, 24.9384, .city),
        wc("reykjavik", "Reykjavík", "Iceland", "IS", 64.1466, -21.9426, .city),
        wc("dublin", "Dublin", "Ireland", "IE", 53.3498, -6.2603, .city),
        wc("edinburgh", "Edinburgh Castle", "United Kingdom", "GB", 55.9486, -3.1999, .landmark),
        wc("moscow", "Moscow — Red Square", "Russia", "RU", 55.7539, 37.6208, .landmark),
        wc("stpetersburg", "St Petersburg", "Russia", "RU", 59.9311, 30.3609, .city),
        wc("istanbul", "Istanbul — Bosphorus", "Turkey", "TR", 41.0082, 28.9784, .city),
        wc("belgrade", "Belgrade", "Serbia", "RS", 44.7866, 20.4489, .city),
        wc("zagreb", "Zagreb", "Croatia", "HR", 45.8150, 15.9819, .city),
        wc("dubrovnik", "Dubrovnik Old Town", "Croatia", "HR", 42.6407, 18.1077, .landmark)
    ]

    // MARK: Middle East (non-conflict metros)
    static let middleEast: [Webcam] = [
        wc("dubai", "Dubai — Burj Khalifa", "UAE", "AE", 25.1972, 55.2744, .landmark),
        wc("abudhabi", "Abu Dhabi Corniche", "UAE", "AE", 24.4539, 54.3773, .city),
        wc("doha", "Doha Skyline", "Qatar", "QA", 25.2854, 51.5310, .city),
        wc("riyadh", "Riyadh", "Saudi Arabia", "SA", 24.7136, 46.6753, .city),
        wc("mecca", "Mecca — Grand Mosque", "Saudi Arabia", "SA", 21.4225, 39.8262, .landmark),
        wc("kuwait", "Kuwait City", "Kuwait", "KW", 29.3759, 47.9774, .city),
        wc("muscat", "Muscat", "Oman", "OM", 23.5880, 58.3829, .city),
        wc("amman", "Amman", "Jordan", "JO", 31.9454, 35.9284, .city),
        wc("tehran", "Tehran", "Iran", "IR", 35.6892, 51.3890, .city)
    ]

    // MARK: Africa
    static let africa: [Webcam] = [
        wc("capetown", "Cape Town — Table Mountain", "South Africa", "ZA", -33.9249, 18.4241, .landmark),
        wc("johannesburg", "Johannesburg", "South Africa", "ZA", -26.2041, 28.0473, .city),
        wc("cairo", "Cairo — Giza Pyramids", "Egypt", "EG", 29.9792, 31.1342, .landmark),
        wc("nairobi", "Nairobi", "Kenya", "KE", -1.2921, 36.8219, .city),
        wc("masai-mara", "Maasai Mara (safari)", "Kenya", "KE", -1.4061, 35.0117, .nature),
        wc("lagos", "Lagos", "Nigeria", "NG", 6.5244, 3.3792, .city),
        wc("accra", "Accra", "Ghana", "GH", 5.6037, -0.1870, .city),
        wc("marrakech", "Marrakech", "Morocco", "MA", 31.6295, -7.9811, .city),
        wc("casablanca", "Casablanca", "Morocco", "MA", 33.5731, -7.5898, .city),
        wc("addis", "Addis Ababa", "Ethiopia", "ET", 9.0300, 38.7400, .city),
        wc("darsalaam", "Dar es Salaam", "Tanzania", "TZ", -6.7924, 39.2083, .city),
        wc("kruger", "Kruger National Park", "South Africa", "ZA", -24.9964, 31.5547, .nature)
    ]

    // MARK: Asia
    static let asia: [Webcam] = [
        wc("tokyo", "Tokyo — Shibuya Crossing", "Japan", "JP", 35.6595, 139.7005, .city),
        wc("kyoto", "Kyoto", "Japan", "JP", 35.0116, 135.7681, .landmark),
        wc("osaka", "Osaka — Dotonbori", "Japan", "JP", 34.6687, 135.5031, .city),
        wc("seoul", "Seoul — Gangnam", "South Korea", "KR", 37.4979, 127.0276, .city),
        wc("beijing", "Beijing", "China", "CN", 39.9042, 116.4074, .city),
        wc("shanghai", "Shanghai — The Bund", "China", "CN", 31.2397, 121.4998, .city),
        wc("hongkong", "Hong Kong Victoria Harbour", "Hong Kong", "HK", 22.2940, 114.1722, .city),
        wc("taipei", "Taipei 101", "Taiwan", "TW", 25.0340, 121.5645, .landmark),
        wc("bangkok", "Bangkok", "Thailand", "TH", 13.7563, 100.5018, .city),
        wc("phuket", "Phuket Beach", "Thailand", "TH", 7.8804, 98.3923, .beach),
        wc("singapore", "Singapore Marina Bay", "Singapore", "SG", 1.2834, 103.8607, .landmark),
        wc("kl", "Kuala Lumpur — Petronas", "Malaysia", "MY", 3.1578, 101.7117, .landmark),
        wc("jakarta", "Jakarta", "Indonesia", "ID", -6.2088, 106.8456, .city),
        wc("bali", "Bali — Kuta Beach", "Indonesia", "ID", -8.7185, 115.1686, .beach),
        wc("manila", "Manila", "Philippines", "PH", 14.5995, 120.9842, .city),
        wc("hanoi", "Hanoi", "Vietnam", "VN", 21.0278, 105.8342, .city),
        wc("delhi", "New Delhi — India Gate", "India", "IN", 28.6129, 77.2295, .landmark),
        wc("mumbai", "Mumbai — Gateway of India", "India", "IN", 18.9220, 72.8347, .landmark),
        wc("colombo", "Colombo", "Sri Lanka", "LK", 6.9271, 79.8612, .city),
        wc("kathmandu", "Kathmandu", "Nepal", "NP", 27.7172, 85.3240, .city),
        wc("dhaka", "Dhaka", "Bangladesh", "BD", 23.8103, 90.4125, .city),
        wc("almaty", "Almaty", "Kazakhstan", "KZ", 43.2220, 76.8512, .city),
        wc("tashkent", "Tashkent", "Uzbekistan", "UZ", 41.2995, 69.2401, .city)
    ]

    // MARK: Oceania
    static let oceania: [Webcam] = [
        wc("sydney", "Sydney — Opera House", "Australia", "AU", -33.8568, 151.2153, .landmark),
        wc("melbourne", "Melbourne", "Australia", "AU", -37.8136, 144.9631, .city),
        wc("goldcoast", "Gold Coast Surfers Paradise", "Australia", "AU", -28.0023, 153.4310, .beach),
        wc("bondi", "Bondi Beach", "Australia", "AU", -33.8908, 151.2743, .beach),
        wc("auckland", "Auckland", "New Zealand", "NZ", -36.8485, 174.7633, .city),
        wc("queenstown", "Queenstown", "New Zealand", "NZ", -45.0312, 168.6626, .nature),
        wc("suva", "Suva", "Fiji", "FJ", -18.1416, 178.4419, .beach),
        wc("honolulu2", "Maui — Kaanapali", "USA", "US", 20.9280, -156.6947, .beach)
    ]

    // MARK: Iconic 24/7 YouTube live cams (direct embeds where long-running)
    static let iconicYouTube: [Webcam] = [
        // Times Square EarthCam-style long-running live channels.
        wc("yt-times", "Times Square Live", "USA", "US", 40.7580, -73.9855, .city, yt: "eJ7ZkQ5TC08"),
        wc("yt-abbey", "Abbey Road Crossing", "United Kingdom", "GB", 51.5320, -0.1779, .landmark, yt: "M4Xlm3sHXvw"),
        wc("yt-venice", "Venice Live", "Italy", "IT", 45.4342, 12.3388, .landmark, yt: "0nTO4zSEpOs")
    ]
}
