import XCTest

final class FolderUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testAddMemberFlow() throws {
        let app = XCUIApplication()
        app.launch()

        // Open the add-member sheet (works from empty state or member list).
        let addButton = app.buttons["addMemberButton"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5), "Add member button should be on the home screen")
        addButton.tap()

        // Type a name.
        let nameField = app.textFields["memberNameField"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 5), "Member form should show the name field")
        nameField.tap()
        nameField.typeText("Maya UITest")

        // Save.
        let saveButton = app.buttons["saveMemberButton"]
        XCTAssertTrue(saveButton.isEnabled, "Save should enable once a name is entered")
        saveButton.tap()

        // The new member card should appear on the home screen.
        let memberCard = app.staticTexts["Maya UITest"]
        XCTAssertTrue(memberCard.waitForExistence(timeout: 5), "New member should appear on the home screen")
    }

    func testKeyboardDismissesOnTapOutside() throws {
        let app = XCUIApplication()
        app.launch()

        let addButton = app.buttons["addMemberButton"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        addButton.tap()

        let nameField = app.textFields["memberNameField"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 5))
        nameField.tap()
        nameField.typeText("Test")

        XCTAssertGreaterThan(app.keyboards.count, 0, "Keyboard should be up while editing")

        // Tap on empty space well below the fields (inside the scroll content).
        let window = app.windows.firstMatch
        let emptySpot = window.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.42))
        emptySpot.tap()

        // Keyboard should be gone.
        let gone = NSPredicate(format: "count == 0")
        expectation(for: gone, evaluatedWith: app.keyboards, handler: nil)
        waitForExpectations(timeout: 5)
        XCTAssertEqual(app.keyboards.count, 0, "Tapping outside a field must dismiss the keyboard")
    }
}
