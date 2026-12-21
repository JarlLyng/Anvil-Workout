//
//  DiagnosticsServiceTests.swift
//  Anvil WorkoutTests
//
//  The recipe's own tests (the shared user, no device IDs, the container path, the pinned
//  installation file, the environment) live in the IAMJARLDiagnostics package (#140). These
//  check that Anvil's switch, counts, breadcrumbs and ignored errors go through it.
//

import Testing
import Foundation
import IAMJARLDiagnostics
import Sentry
@testable import Iron_Workout

@Suite("DiagnosticsService")
struct DiagnosticsServiceTests {

    /// A throwaway defaults domain, so the tests never touch the real switch.
    private func makeDefaults() -> (UserDefaults, String) {
        let suite = "DiagnosticsServiceTests-\(UUID().uuidString)"
        return (UserDefaults(suiteName: suite)!, suite)
    }

    @Test("The switch keeps its key, so installs that turned it off stay off")
    func switchKeepsItsKey() {
        #expect(DiagnosticsService.preferenceKey == "crashReportingEnabled")
        #expect(DiagnosticsService.diagnostics.options.preferenceKey == "crashReportingEnabled")
    }

    @Test("Crash reporting is on when the user has never touched the switch")
    func defaultsToEnabled() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }

        // Opt-out, not opt-in: existing installs keep reporting until someone turns it off.
        #expect(DiagnosticsService.isEnabled(in: defaults))
    }

    @Test("Turning the switch off is respected")
    func respectsOptOut() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }

        defaults.set(false, forKey: DiagnosticsService.preferenceKey)
        #expect(!DiagnosticsService.isEnabled(in: defaults))

        defaults.set(true, forKey: DiagnosticsService.preferenceKey)
        #expect(DiagnosticsService.isEnabled(in: defaults))
    }

    @Test(
        "Workout breadcrumbs carry no program or exercise names and no numbers",
        arguments: ["Workout started", "Set completed", "Workout ended"]
    )
    func workoutBreadcrumbsCarryNoData(message: String) {
        let crumb = DiagnosticsService.workoutBreadcrumb(message)

        #expect(crumb.category == "workout")
        #expect(crumb.message == message)
        // The privacy policy promises reports never include workout data. These three
        // breadcrumbs once carried program names, exercise names, set counts and duration;
        // this is the guard against that coming back.
        #expect(crumb.data == nil)
    }

    @Test("Counts do nothing when Sentry isn't running")
    func countsAreSilentWhenOff() {
        // In tests no DSN starts the SDK, as when the user has turned the switch off.
        #expect(!SentrySDK.isEnabled)
        DiagnosticsService.countWorkoutFinished()
        DiagnosticsService.countSetCompleted(from: .watch)
        DiagnosticsService.countImportFinished(from: .hevy)
    }
}

@Suite("Anvil's counts")
struct AnvilCountTests {

    @Test("Exactly three counts, with the names the privacy policy lists")
    func names() {
        #expect(AnvilCount.workoutFinished.name == "workout.finished")
        #expect(AnvilCount.setCompleted(.phone).name == "set.completed")
        #expect(AnvilCount.importFinished(.strong).name == "import.finished")
    }

    @Test("The only attribute of Anvil's own is source, with fixed values")
    func attributes() {
        #expect(AnvilCount.attributeKeys == ["source"])
        #expect(AnvilCount.workoutFinished.attributes.isEmpty)
        #expect(AnvilCount.setCompleted(.phone).attributes == ["source": "phone"])
        #expect(AnvilCount.setCompleted(.watch).attributes == ["source": "watch"])
        #expect(AnvilCount.importFinished(.strong).attributes == ["source": "strong"])
        #expect(AnvilCount.importFinished(.hevy).attributes == ["source": "hevy"])
    }
}

@Suite("What Anvil's builds send")
struct AnvilSentryOptionsTests {

    private let options = DiagnosticsService.diagnostics.makeSentryOptions(
        dsn: "https://abc123@o123.ingest.de.sentry.io/456"
    )

    @Test("Sessions and MetricKit are on, and test and simulator builds aren't production")
    func sessionsAndEnvironment() {
        #expect(options.enableAutoSessionTracking)
        #expect(options.enableMetricKit)
        #expect(options.environment == "development")
    }

    @Test("Every event goes out as the shared user")
    func sharedUser() throws {
        let event = Event()
        event.user = User(userId: "installation-id")
        let sent = try #require(options.beforeSend?(event))
        #expect(sent.user?.userId == "anonymous")
    }

    @Test(
        "System errors Anvil can't act on are dropped on the device",
        arguments: [
            ("_UIViewServiceHostSessionErrorDomain", "Code: 1"),
            ("FBSOpenApplicationServiceErrorDomain", "Code: 1"),
            ("FBSOpenApplicationErrorDomain", "Code: 1"),
            ("com.apple.healthkit", "Code: 11"),
            ("com.apple.ActivityKit.ActivityAuthorization", "unsupportedTarget"),
            ("WCErrorDomain", "Code: 7005"),
            ("WCErrorDomain", "Code: 7006"),
            ("WCErrorDomain", "Code: 7007"),
            ("WCErrorDomain", "Code: 7014"),
        ]
    )
    func ignoredErrorsAreDropped(type: String, value: String) {
        let event = Event()
        event.exceptions = [Exception(value: value, type: type)]
        #expect(options.beforeSend?(event) == nil)
    }

    @Test(
        "Other errors in the same domains still come through",
        arguments: [
            ("com.apple.healthkit", "Code: 5"),
            ("com.apple.ActivityKit.ActivityAuthorization", "denied"),
            ("WCErrorDomain", "Code: 7001"),
            ("NSCocoaErrorDomain", "Code: 11"),
        ]
    )
    func otherErrorsComeThrough(type: String, value: String) {
        let event = Event()
        event.exceptions = [Exception(value: value, type: type)]
        #expect(options.beforeSend?(event) != nil)
    }
}
