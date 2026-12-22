import Foundation

/// Stable IDs allow the journey to survive app updates and interrupted sessions.
enum SaltDiscoveryStep: String, CaseIterable, Codable, Identifiable {
    case label, crystal, compare, meal, reflection
    var id: String { rawValue }
    var title: String {
        switch self {
        case .label: "Read a label"
        case .crystal: "Decode salt"
        case .compare: "Compare portions"
        case .meal: "Explore a meal"
        case .reflection: "Keep a discovery"
        }
    }
    var symbol: String {
        switch self {
        case .label: "tag"
        case .crystal: "diamond"
        case .compare: "rectangle.on.rectangle"
        case .meal: "fork.knife"
        case .reflection: "book.closed"
        }
    }
}

struct SaltDiscoveryProgress: Codable, Equatable {
    var completed: Set<SaltDiscoveryStep> = []
    var drafts: [String: String] = [:]
    var isComplete: Bool { completed.count == SaltDiscoveryStep.allCases.count }
    static func decode(_ data: Data) -> Self {
        (try? JSONDecoder().decode(Self.self, from: data)) ?? Self()
    }
    var encoded: Data { (try? JSONEncoder().encode(self)) ?? Data() }
    mutating func complete(_ step: SaltDiscoveryStep) { completed.insert(step) }
}

/// Future store campaigns use an explicit UTC interval; no dates are invented.
struct SaltDiscoveryCampaign {
    enum Phase: Equatable { case upcoming, active, ended }
    let startsAt: Date
    let endsAt: Date
    func phase(at date: Date) -> Phase {
        if date < startsAt { return .upcoming }
        return date < endsAt ? .active : .ended
    }
    static func accepts(_ url: URL) -> Bool {
        url.scheme == "sodiumtracker" && url.host == "event" && url.path == "/salt-discovery"
    }
}

struct SaltDiscoveryResult: Equatable {
    let milligrams: Int
    let explanation: String
}

enum SaltDiscoveryMath {
    static func value(_ text: String, salt: Bool = false, locale: Locale = PinchLocalization.locale) -> Int? {
        SodiumConverter.sodiumMilligrams(from: text, unit: salt ? .saltGrams : .sodiumMilligrams,
                                        locale: locale, allowZero: true)
    }
    static func result(step: SaltDiscoveryStep, inputs: [String], locale: Locale = PinchLocalization.locale) -> SaltDiscoveryResult? {
        guard !inputs.isEmpty else { return nil }
        if step == .crystal {
            guard let mg = value(inputs[0], salt: true, locale: locale) else { return nil }
            return .init(milligrams: mg, explanation: "Salt and sodium are different measurements. One gram of salt contains about 393 mg of sodium.")
        }
        let numbers = inputs.compactMap { value($0, locale: locale) }
        guard numbers.count == inputs.count else { return nil }
        switch step {
        case .label:
            guard numbers.count == 2, SodiumConverter.sodiumMilligrams(from: inputs[1], unit: .sodiumMilligrams, locale: locale, requireWhole: true) != nil, (1...100).contains(numbers[1]) else { return nil }
            let (total, overflow) = numbers[0].multipliedReportingOverflow(by: numbers[1])
            guard !overflow else { return nil }
            return .init(milligrams: total, explanation: "Sodium per serving × the number of servings gives the sodium in your portion.")
        case .compare:
            guard numbers.count == 2 else { return nil }
            return .init(milligrams: abs(numbers[0] - numbers[1]), explanation: "This is the difference in sodium. Compare equivalent portions; a smaller number alone does not describe a food’s overall nutrition.")
        case .meal:
            guard numbers.count == 3 else { return nil }
            var total = 0
            for n in numbers {
                let (sum, overflow) = total.addingReportingOverflow(n)
                guard !overflow else { return nil }; total = sum
            }
            return .init(milligrams: total, explanation: "Each item contributes to the meal total. The largest contribution is \(numbers.max() ?? 0) mg. These are your entered estimates.")
        default: return nil
        }
    }
}
