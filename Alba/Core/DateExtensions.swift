import Foundation

extension Date {
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    func addingDays(_ days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: self) ?? self
    }

    static func lastDays(_ count: Int, endingOn end: Date = Date()) -> [Date] {
        let base = end.startOfDay
        return (0..<count).reversed().map { base.addingDays(-$0) }
    }

    var italianGreeting: String {
        let hour = Calendar.current.component(.hour, from: self)
        switch hour {
        case 5..<12: return "Buongiorno"
        case 12..<18: return "Buon pomeriggio"
        case 18..<23: return "Buonasera"
        default: return "Notte serena"
        }
    }

    var italianShortDate: String {
        AlbaDateFormatters.shortDate.string(from: self)
    }

    var italianMediumDate: String {
        AlbaDateFormatters.mediumDate.string(from: self)
    }

    var italianDateTime: String {
        AlbaDateFormatters.dateTime.string(from: self)
    }

    var italianWeekdayShort: String {
        AlbaDateFormatters.weekdayShort.string(from: self).capitalized
    }

    var italianMonthYear: String {
        AlbaDateFormatters.monthYear.string(from: self).capitalized
    }

    var italianTime: String {
        AlbaDateFormatters.timeOnly.string(from: self)
    }

    var currentWeekInterval: DateInterval {
        var cal = Calendar(identifier: .gregorian)
        cal.locale = Locale(identifier: "it_IT")
        cal.firstWeekday = 2 // Lunedì
        if let interval = cal.dateInterval(of: .weekOfYear, for: self) {
            return interval
        }
        return DateInterval(start: self.addingDays(-6).startOfDay, end: self)
    }
}

enum AlbaDateFormatters {
    static let shortDate: DateFormatter = {
        let df = DateFormatter()
        df.locale = Locale(identifier: "it_IT")
        df.dateFormat = "d MMM"
        return df
    }()

    static let mediumDate: DateFormatter = {
        let df = DateFormatter()
        df.locale = Locale(identifier: "it_IT")
        df.dateFormat = "d MMMM yyyy"
        return df
    }()

    static let dateTime: DateFormatter = {
        let df = DateFormatter()
        df.locale = Locale(identifier: "it_IT")
        df.dateFormat = "d MMM, HH:mm"
        return df
    }()

    static let weekdayShort: DateFormatter = {
        let df = DateFormatter()
        df.locale = Locale(identifier: "it_IT")
        df.dateFormat = "EEE"
        return df
    }()

    static let monthYear: DateFormatter = {
        let df = DateFormatter()
        df.locale = Locale(identifier: "it_IT")
        df.dateFormat = "MMMM yyyy"
        return df
    }()

    static let timeOnly: DateFormatter = {
        let df = DateFormatter()
        df.locale = Locale(identifier: "it_IT")
        df.dateFormat = "HH:mm"
        return df
    }()
}
