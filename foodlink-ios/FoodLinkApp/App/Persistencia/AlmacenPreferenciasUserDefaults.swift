import Foundation
import FoodLinkCore

nonisolated class AlmacenPreferenciasUserDefaults: AlmacenPreferencias {
    private let defaults: UserDefaults
    private let key = "foodlink.onboarding.completed"
    private let defaultValue: Bool

    init(defaults: UserDefaults = .standard, defaultOnboardingCompleted: Bool = false) {
        self.defaults = defaults
        self.defaultValue = defaultOnboardingCompleted
    }

    var onboardingCompletado: Bool {
        get {
            guard defaults.object(forKey: key) != nil else { return defaultValue }
            return defaults.bool(forKey: key)
        }
        set { defaults.set(newValue, forKey: key) }
    }
}
