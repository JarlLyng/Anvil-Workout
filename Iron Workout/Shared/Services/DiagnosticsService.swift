//
//  DiagnosticsService.swift
//  Anvil Workout
//
//  Everything the app sends to Sentry, and the user's switch to turn it off (#91).
//
//  Anonymous diagnostics only (#129, #130): crash, hang and error reports, MetricKit's
//  diagnostics, crash-free sessions, and three counts of features being used. The recipe
//  that makes them anonymous lives in the shared IAMJARLDiagnostics package (#140): one
//  shared user, `anonymous`, on every install, no device ID or vendor-ID hash, no
//  per-install container path, and no installation ID on sessions. What stays here is
//  Anvil's own: its switch, its three counts, its breadcrumbs and the system errors it
//  can't act on.
//
//  No performance tracing on real users, no screenshots or view hierarchy in release
//  builds, and nothing from the user's own data: no program or exercise names, weights,
//  reps or notes, in breadcrumbs, events or counts.
//
//  The privacy policy (docs/privacy.html) and PrivacyInfo.xcprivacy promise exactly what
//  this file and the package send. Change them together, and change the site only once the
//  release carrying the change is live.
//

import Foundation
import IAMJARLDiagnostics
import Sentry

enum DiagnosticsService {

    /// UserDefaults key behind the Settings switch. It still says crash reporting because it
    /// predates the counts; one switch covers all of it. Never rename it: installs that
    /// turned diagnostics off would start sending again.
    nonisolated static let preferenceKey = "crashReportingEnabled"

    /// The app's diagnostics, built on the shared recipe.
    nonisolated static let diagnostics = Diagnostics<AnvilCount>(DiagnosticsOptions(
        preferenceKey: preferenceKey,
        isDebugBuild: isDebugBuild,
        sessions: true,
        metricKit: true,
        ignoredErrors: ignoredErrors
    ))

    /// Passed to the package, which isn't always compiled with the app's configuration.
    nonisolated static var isDebugBuild: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }

    /// Whether the user allows diagnostics. Unset means on: the switch is an opt-out, so
    /// existing installs keep reporting until someone turns it off.
    nonisolated static func isEnabled(in defaults: UserDefaults = .standard) -> Bool {
        diagnostics.isEnabled(in: defaults)
    }

    /// Called once at launch. Starts Sentry only if a DSN is configured and the user has
    /// not turned reporting off.
    @MainActor
    static func startIfAllowed() {
        diagnostics.startIfAllowed()
    }

    /// Applies the Settings switch straight away rather than at the next launch, so turning
    /// it off stops reporting in the session where the user made the choice.
    @MainActor
    static func apply(enabled: Bool) {
        diagnostics.apply(enabled: enabled)
    }

    /// A breadcrumb for workout state changes. It deliberately carries no data: no program
    /// or exercise names and no counts, so a report says what the app was doing, not what
    /// the user was lifting.
    nonisolated static func workoutBreadcrumb(_ message: String) -> Breadcrumb {
        DiagnosticsRecipe.breadcrumb(message, category: "workout")
    }

    // MARK: - Feature counts

    /// Which device a set was logged from. Fixed values only.
    enum SetSource: String {
        case phone, watch
    }

    /// A finished workout, counted once it is saved. No program name, duration or volume.
    nonisolated static func countWorkoutFinished() {
        diagnostics.count(.workoutFinished)
    }

    /// A set marked done, with only the device it came from. No weight, reps or exercise.
    nonisolated static func countSetCompleted(from source: SetSource) {
        diagnostics.count(.setCompleted(source))
    }

    /// An import from Strong or Hevy that was saved. Not how many workouts it held.
    nonisolated static func countImportFinished(from format: WorkoutCSVFormat) {
        diagnostics.count(.importFinished(format))
    }

    // MARK: - Errors the app can't act on

    /// Auto-captured system NSErrors that aren't actionable, dropped on the device. Each
    /// entry has a corresponding Sentry issue (IOS-N) confirmed not to be a bug but a system
    /// signal the app can't act on.
    nonisolated static let ignoredErrors: [IgnoredError] = [
        // IOS-4: Guided Access blocking UIApplication.open.
        .domain("_UIViewServiceHostSessionErrorDomain"),
        .domain("FBSOpenApplicationServiceErrorDomain"),
        .domain("FBSOpenApplicationErrorDomain"),
        // IOS-1: HealthKit code 11 = HKErrorAuthorizationDenied. Expected user behaviour
        // (declined permission), not a bug. Other HealthKit errors, such as authorization
        // changes mid-workout, still come through.
        .codes([11], in: "com.apple.healthkit"),
        // IOS-2: ActivityKit.ActivityAuthorization unsupportedTarget. Live Activities aren't
        // supported on the device or in the current iOS region: nothing to fix in the app.
        .value(containing: "unsupportedTarget", in: "com.apple.ActivityKit.ActivityAuthorization"),
        // IOS-6/IOS-7: WatchConnectivity errors on devices with no usable watch:
        // deviceNotPaired (7005), watchAppNotInstalled (7006), notReachable (7007),
        // deliveryFailed (7014). The send paths already guard on isPaired and
        // isWatchAppInstalled; this catches any that slip through (e.g. unpair mid-send).
        .codes([7005, 7006, 7007, 7014], in: "WCErrorDomain"),
    ]
}

/// Anvil's three counts. The only attribute of its own a count may carry is `source`, always
/// one of the fixed values below.
nonisolated enum AnvilCount: DiagnosticsCount {
    case workoutFinished
    case setCompleted(DiagnosticsService.SetSource)
    case importFinished(WorkoutCSVFormat)

    static let attributeKeys: Set<String> = ["source"]

    var name: String {
        switch self {
        case .workoutFinished: "workout.finished"
        case .setCompleted: "set.completed"
        case .importFinished: "import.finished"
        }
    }

    var attributes: [String: String] {
        switch self {
        case .workoutFinished: [:]
        case .setCompleted(let source): ["source": source.rawValue]
        case .importFinished(let format): ["source": format == .strong ? "strong" : "hevy"]
        }
    }
}
