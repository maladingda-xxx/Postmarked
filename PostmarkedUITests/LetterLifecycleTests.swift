import Foundation
import XCTest

final class LetterLifecycleTests: XCTestCase {
    @MainActor
    func testLetterStaysSealedUntilOpeningTimeAndCanBeReadAgainAfterRelaunch() throws {
        continueAfterFailure = false

        let app = XCUIApplication()
        let title = "Acceptance letter \(UUID().uuidString.prefix(8))"
        let message = "A message for my future self."
        let currentMinute = try XCTUnwrap(Calendar.current.dateInterval(of: .minute, for: Date()))
        let openingTime = currentMinute.start.addingTimeInterval(3 * 60)
        app.launchArguments = ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launchEnvironment["POSTMARKED_TEST_OPENING_TIME"] = String(openingTime.timeIntervalSince1970)
        app.launch()

        showSettings(in: app)
        app.buttons["Postmark Archive"].tap()
        app.navigationBars.buttons.firstMatch.tap()

        let writeButton = app.buttons["Write a letter"]
        XCTAssertTrue(writeButton.waitForExistence(timeout: 15))
        writeButton.tap()

        let sealButton = app.buttons["Seal letter"]
        reveal(sealButton, in: app)
        sealButton.tap()
        acceptAlert("Add a title", in: app)

        let titleField = app.textFields["Letter title"]
        if !titleField.isHittable { app.swipeDown() }
        titleField.tap()
        titleField.typeText(title)

        reveal(sealButton, in: app)
        sealButton.tap()
        acceptAlert("Add a message", in: app)
        if !titleField.isHittable { app.swipeDown() }
        XCTAssertEqual(titleField.value as? String, title)

        let bodyField = app.textViews.firstMatch
        if !bodyField.isHittable { app.swipeDown() }
        XCTAssertTrue(bodyField.waitForExistence(timeout: 5))
        bodyField.tap()
        bodyField.typeText(message)

        reveal(sealButton, in: app)
        sealButton.tap()
        dismissNotificationPromptIfNeeded(app)

        let sealed = section("Sealed", in: app)
        let ready = section("Ready to open", in: app)
        let opened = section("Opened", in: app)
        let body = app.staticTexts[message]
        let openButton = app.buttons["Open letter"]
        let row = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH %@", title))
            .firstMatch

        XCTAssertTrue(sealed.waitForExistence(timeout: 12))
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        XCTAssertTrue(row.label.contains("Opens"))
        row.tap()
        XCTAssertFalse(body.exists)
        XCTAssertFalse(openButton.exists)

        row.swipeLeft()
        let deleteAction = app.buttons["Delete"]
        XCTAssertTrue(deleteAction.waitForExistence(timeout: 5))
        deleteAction.tap()
        let confirmation = app.sheets["Delete this letter?"]
        XCTAssertTrue(confirmation.waitForExistence(timeout: 5))
        XCTAssertTrue(confirmation.buttons["Delete letter"].exists)

        app.terminate()
        app.launch()
        XCTAssertTrue(sealed.waitForExistence(timeout: 10))
        XCTAssertTrue(row.exists)

        let remaining = max(5, openingTime.timeIntervalSinceNow + 15)
        let availableRow = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", title)).firstMatch
        XCTAssertTrue(availableRow.waitForExistence(timeout: remaining), "A foreground mailbox should update when the letter becomes available.")
        XCTAssertTrue(ready.exists)
        capture("Postmark Archive – Mailbox", in: app)
        availableRow.tap()
        let letterBar = app.navigationBars["Letter"]
        let openingDate = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", "Available since ")).firstMatch
        let writtenDate = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", "Written ")).firstMatch
        XCTAssertTrue(openButton.waitForExistence(timeout: 5))
        XCTAssertTrue(letterBar.exists)
        XCTAssertTrue(app.staticTexts[title].exists)
        XCTAssertTrue(openingDate.exists)
        XCTAssertFalse(writtenDate.exists)
        XCTAssertFalse(body.exists)
        capture("Postmark Archive – Opening", in: app)
        openButton.tap()
        XCTAssertTrue(body.waitForExistence(timeout: 10))
        XCTAssertTrue(letterBar.exists)
        XCTAssertTrue(app.staticTexts[title].exists)
        XCTAssertTrue(writtenDate.exists)
        XCTAssertFalse(openingDate.exists)
        capture("Postmark Archive – Reading", in: app)

        let backButton = app.navigationBars.buttons.firstMatch
        XCTAssertTrue(backButton.waitForExistence(timeout: 5))
        backButton.tap()
        XCTAssertTrue(opened.waitForExistence(timeout: 5))
        row.tap()
        XCTAssertTrue(body.waitForExistence(timeout: 5))
        XCTAssertFalse(openButton.exists)
        XCTAssertTrue(writtenDate.exists)

        app.terminate()
        app.launch()
        XCTAssertTrue(opened.waitForExistence(timeout: 12))
        row.tap()
        XCTAssertTrue(body.waitForExistence(timeout: 5))
        XCTAssertFalse(openButton.exists)
    }

    @MainActor
    func testMailboxRefreshesWhenReturningFromBackgroundAfterOpeningTime() throws {
        continueAfterFailure = false

        let app = XCUIApplication()
        let title = "Background letter \(UUID().uuidString.prefix(8))"
        let message = "Read this after returning to the mailbox."
        let currentMinute = try XCTUnwrap(Calendar.current.dateInterval(of: .minute, for: Date()))
        let openingTime = currentMinute.start.addingTimeInterval(2 * 60)
        app.launchArguments = ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launchEnvironment["POSTMARKED_TEST_OPENING_TIME"] = String(openingTime.timeIntervalSince1970)
        app.launch()

        let writeButton = app.buttons["Write a letter"]
        XCTAssertTrue(writeButton.waitForExistence(timeout: 15))
        writeButton.tap()

        let titleField = app.textFields["Letter title"]
        titleField.tap()
        titleField.typeText(title)
        let bodyField = app.textViews.firstMatch
        bodyField.tap()
        bodyField.typeText(message)

        let sealButton = app.buttons["Seal letter"]
        reveal(sealButton, in: app)
        sealButton.tap()
        dismissNotificationPromptIfNeeded(app)

        let row = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH %@", title))
            .firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        XCTAssertTrue(row.label.contains("Opens"))
        XCTAssertGreaterThan(openingTime.timeIntervalSinceNow, 0)
        let settings = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
        settings.launch()
        XCTAssertTrue(settings.wait(for: .runningForeground, timeout: 10))
        let mailboxBackgrounded = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in
            app.state == .runningBackground || app.state == .runningBackgroundSuspended
        }, object: nil)
        wait(for: [mailboxBackgrounded], timeout: 10)

        let deadlineReached = expectation(description: "Reach the opening time while the mailbox is in the background")
        let waitTime = max(0, openingTime.timeIntervalSinceNow) + 2
        DispatchQueue.global().asyncAfter(deadline: .now() + waitTime) { deadlineReached.fulfill() }
        wait(for: [deadlineReached], timeout: waitTime + 10)

        app.activate()
        XCTAssertTrue(section("Ready to open", in: app).waitForExistence(timeout: 10))
        row.tap()
        let openButton = app.buttons["Open letter"]
        XCTAssertTrue(openButton.waitForExistence(timeout: 5))
        openButton.tap()
        XCTAssertTrue(app.staticTexts[message].waitForExistence(timeout: 10))
    }

    @MainActor
    func testAppearanceChoicesUpdatePreviewAndPersistAfterRelaunch() {
        continueAfterFailure = false

        let app = XCUIApplication()
        let language = ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launchArguments = language + ["-appTheme", "Vintage"]
        app.launch()
        showSettings(in: app)

        let preview = app.descendants(matching: .any)["theme-preview"].firstMatch
        XCTAssertTrue(preview.waitForExistence(timeout: 5))
        XCTAssertEqual(preview.label, "Preview of Postmark Archive")

        for name in ["Morning Stationery", "Postmark Archive", "Midnight Letters"] {
            let option = app.buttons[name]
            XCTAssertTrue(option.waitForExistence(timeout: 5))
            option.tap()
            XCTAssertTrue(option.isSelected)
            XCTAssertEqual(preview.label, "Preview of \(name)")
        }

        app.terminate()
        app.launchArguments = language
        app.launch()
        showSettings(in: app)
        XCTAssertTrue(preview.waitForExistence(timeout: 5))
        XCTAssertEqual(preview.label, "Preview of Midnight Letters")
        XCTAssertTrue(app.buttons["Midnight Letters"].isSelected)
    }

    @MainActor
    private func showSettings(in app: XCUIApplication) {
        let settings = app.buttons["Settings"]
        XCTAssertTrue(settings.waitForExistence(timeout: 12))
        settings.tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 5))
    }

    @MainActor
    private func capture(_ name: String, in app: XCUIApplication) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    @MainActor
    private func section(_ name: String, in app: XCUIApplication) -> XCUIElement {
        app.staticTexts.matching(NSPredicate(format: "label ==[c] %@", name)).firstMatch
    }

    @MainActor
    private func reveal(_ element: XCUIElement, in app: XCUIApplication) {
        for _ in 0..<3 {
            if element.isHittable { return }
            app.swipeUp()
        }
        XCTAssertTrue(element.isHittable)
    }

    @MainActor
    private func acceptAlert(_ title: String, in app: XCUIApplication) {
        let alert = app.alerts.containing(.staticText, identifier: title).firstMatch
        XCTAssertTrue(alert.waitForExistence(timeout: 7))
        alert.buttons["OK"].tap()
    }

    @MainActor
    private func dismissNotificationPromptIfNeeded(_ app: XCUIApplication) {
        #if !targetEnvironment(macCatalyst)
        let systemPrompt = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let denyButton = systemPrompt.alerts.buttons.matching(NSPredicate(
            format: "label IN %@", ["Don’t Allow", "Don't Allow", "不允许", "不允許"]
        )).firstMatch
        if denyButton.waitForExistence(timeout: 4) {
            denyButton.tap()
        }
        #endif

        let unavailableReminder = app.alerts.containing(.staticText, identifier: "Letter sealed").firstMatch
        if unavailableReminder.waitForExistence(timeout: 8) {
            unavailableReminder.buttons["OK"].tap()
        }
        XCTAssertTrue(app.navigationBars["New letter"].waitForNonExistence(timeout: 10))
    }
}
