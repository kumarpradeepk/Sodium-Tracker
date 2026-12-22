import Testing
import Foundation
@testable import Sodium_Tracker

struct SaltDiscoveryTests {
    let locale = Locale(identifier: "en_US")
    @Test func completionPersistsAndIsIdempotent() {
        var progress = SaltDiscoveryProgress()
        progress.drafts["reflection.0"] = "Serving sizes matter"
        for step in SaltDiscoveryStep.allCases { progress.complete(step); progress.complete(step) }
        #expect(progress.completed.count == 5)
        #expect(progress.isComplete)
        #expect(SaltDiscoveryProgress.decode(progress.encoded) == progress)
        #expect(SaltDiscoveryProgress.decode(Data("bad".utf8)).completed.isEmpty)
    }
    @Test func datesUseExclusiveEnd() {
        let start = Date(timeIntervalSince1970: 100)
        let campaign = SaltDiscoveryCampaign(startsAt: start, endsAt: start.addingTimeInterval(100))
        #expect(campaign.phase(at: start.addingTimeInterval(-1)) == .upcoming)
        #expect(campaign.phase(at: start) == .active)
        #expect(campaign.phase(at: start.addingTimeInterval(100)) == .ended)
    }
    @Test func routeRequiresExactDestination() {
        #expect(SaltDiscoveryCampaign.accepts(URL(string: "sodiumtracker://event/salt-discovery")!))
        for url in ["https://event/salt-discovery", "sodiumtracker://event/other", "sodiumtracker://paywall"] {
            #expect(!SaltDiscoveryCampaign.accepts(URL(string: url)!))
        }
    }
    @Test func unitsAndLocalizedDecimals() {
        #expect(SaltDiscoveryMath.result(step: .crystal, inputs: ["1,5"], locale: Locale(identifier: "de_DE"))?.milligrams == 590)
        #expect(SaltDiscoveryMath.result(step: .label, inputs: ["200", "3"], locale: locale)?.milligrams == 600)
        #expect(SaltDiscoveryMath.result(step: .label, inputs: ["0", "2"], locale: locale)?.milligrams == 0)
        #expect(SaltDiscoveryMath.result(step: .label, inputs: ["200", "1.5"], locale: locale) == nil)
        #expect(SodiumConverter.sodiumMilligrams(from: "0", unit: .sodiumMilligrams, locale: locale) == nil)
    }
    @Test func calculationsDoNotInventInput() {
        #expect(SaltDiscoveryMath.result(step: .compare, inputs: ["350", "500"], locale: locale)?.milligrams == 150)
        #expect(SaltDiscoveryMath.result(step: .meal, inputs: ["100", "200", "300"], locale: locale)?.milligrams == 600)
        for inputs in [["", "2"], ["-1", "2"], ["NaN", "2"], ["1e99", "2"], ["200", "101"]] {
            #expect(SaltDiscoveryMath.result(step: .label, inputs: inputs, locale: locale) == nil)
        }
        #expect(SaltDiscoveryMath.result(step: .meal, inputs: ["100", "200"], locale: locale) == nil)
    }
}
