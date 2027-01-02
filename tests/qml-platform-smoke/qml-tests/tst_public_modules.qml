import QtQuick

import QtQuick.Window

import QtQuick.Layouts

import QtQuick.Controls as QtControls

import QtTest

import N0metry.Components 1.0 as Components

import N0metry.Effects 1.0 as Effects

import N0metry.Geometry 1.0 as Geometry

import N0metry.Icons 1.0 as Icons

import N0metry.Layouts 1.0 as Layouts

import N0metry.Motion 1.0 as Motion

import N0metry.Primitives 1.0 as Primitives

import N0metry.Runtime 1.0 as Runtime

import N0metry.Theme 1.0 as Theme

Item {
    id: testScene
    width: 420
    height: 420
    visible: true

    Components.Button {
        id: testButton
        x: 12
        y: 332
        width: 180
        height: 44
        text: "Execute"
    }

    Primitives.Surface {
        id: standaloneSurface
        x: 12
        y: 12
        width: 180
        height: 96
        role: "n0.surface.background.panel"

        Text {
            text: "Surface content"
            width: 132
        }
    }

    Primitives.DialogSurface {
        id: dialogSurface
        width: 160
        height: 88
    }

    Primitives.SidebarSurface {
        id: sidebarSurface
        width: 160
        height: 88
    }

    Primitives.FloatingPanelSurface {
        id: floatingSurface
        width: 160
        height: 88
    }

    Layouts.Row {
        id: rowLayout
        x: 12
        y: 124
        width: 180
        height: 40

        Item {
            Layout.preferredWidth: 40
            Layout.preferredHeight: 24
        }

        Item {
            Layout.preferredWidth: 60
            Layout.preferredHeight: 24
        }
    }

    Layouts.Column {
        id: columnLayout
        x: 12
        y: 172
        width: 180
        height: 80

        Item {
            Layout.preferredWidth: 40
            Layout.preferredHeight: 20
        }

        Item {
            Layout.preferredWidth: 60
            Layout.preferredHeight: 30
        }
    }

    Layouts.Grid {
        id: gridLayout
        x: 204
        y: 124
        width: 120
        height: 80
        columns: 2
        rowSpacing: 4
        columnSpacing: 6

        Item {
            Layout.preferredWidth: 30
            Layout.preferredHeight: 20
        }

        Item {
            Layout.preferredWidth: 40
            Layout.preferredHeight: 20
        }
    }

    Layouts.Flow {
        id: flowLayout
        x: 204
        y: 212
        width: 80
        height: 80
        flowDirection: Layouts.Flow.LeftToRight
        spacing: 4

        Item {
            width: 50
            height: 20
        }

        Item {
            width: 50
            height: 20
        }
    }

    Layouts.ScrollRegion {
        id: scrollRegion
        x: 12
        y: 264
        width: 100
        height: 60

        Item {
            width: 240
            height: 120
        }
    }

    Geometry.Shape {
        id: geometryFacade
        width: 72
        height: 48
    }

    Components.Menu {
        id: menuAccessibilityProbe
    }

    Components.CheckBox {
        id: disabledCheckBoxProbe
        visible: false
        enabled: false
        text: "Disabled checkbox"
        checked: true
    }

    Components.RadioButton {
        id: disabledRadioButtonProbe
        visible: false
        enabled: false
        text: "Disabled radio"
        checked: true
    }

    Components.Switch {
        id: disabledSwitchProbe
        visible: false
        enabled: false
        text: "Disabled switch"
        checked: true
    }

    Components.Slider {
        id: disabledSliderProbe
        visible: false
        enabled: false
        from: 0
        to: 10
        value: 6
    }

    Components.TextField {
        id: disabledTextFieldProbe
        visible: false
        enabled: false
        placeholderText: "Disabled field"
        text: "unchanged"
    }

    Components.TextArea {
        id: disabledTextAreaProbe
        visible: false
        enabled: false
        placeholderText: "Disabled notes"
        text: "unchanged notes"
    }

    TestCase {
        id: testCase
        name: "N0metryPublicModuleImportSmoke"
        anchors.fill: parent
        when: windowShown

        property var accessibilityProbe: null
        property var accessibilityGroup: null
        property var accessibilityFirstRadio: null
        property var textFieldProbe: null
        property var textAreaProbe: null
        SignalSpy {
            id: buttonClickedSpy
            target: testButton
            signalName: "clicked"
        }

        SignalSpy {
            id: buttonToggledSpy
            target: testButton
            signalName: "toggled"
        }

        Component {
            id: surfaceFactory

            Primitives.Surface {
                role: "n0.surface.background.panel"
            }
        }

        Component {
            id: dialogSurfaceFactory

            Primitives.DialogSurface {}
        }

        Component {
            id: sidebarSurfaceFactory

            Primitives.SidebarSurface {}
        }

        Component {
            id: floatingPanelSurfaceFactory

            Primitives.FloatingPanelSurface {}
        }

        Component {
            id: dividerFactory

            Primitives.Divider {}
        }

        Component {
            id: checkBoxFactory
            Components.CheckBox {}
        }

        Component {
            id: radioButtonFactory
            Components.RadioButton {}
        }

        Component {
            id: switchFactory
            Components.Switch {}
        }

        Component {
            id: textFieldFactory
            Components.TextField {}
        }

        Component {
            id: namedTextFieldFactory
            Components.TextField {
                placeholderText: "Account email"
                Accessible.name: "Primary account email"
            }
        }

        Component {
            id: textAreaFactory
            Components.TextArea {}
        }

        Component {
            id: sliderFactory
            Components.Slider {}
        }

        Component {
            id: progressBarFactory
            Components.ProgressBar {}
        }

        Component {
            id: radioGroupFactory
            QtControls.ButtonGroup {}
        }

        Component {
            id: dialogFactory
            Components.Dialog {
                Rectangle {
                    width: 120
                    height: 64
                }
            }
        }

        Component {
            id: dockedSidebarFactory
            Components.Sidebar {
                Rectangle {
                    width: 140
                    height: 80
                }
            }
        }

        Component {
            id: overlaySidebarFactory
            Components.Sidebar {
                Rectangle {
                    width: 140
                    height: 80
                }
            }
        }

        Component {
            id: floatingPanelFactory
            Components.FloatingPanel {
                Rectangle {
                    width: 120
                    height: 60
                }
            }
        }

        Component {
            id: menuFactory
            Components.Menu {
                Components.MenuItem {
                    text: "Pin"
                    checkable: true
                    shortcut: "Ctrl+K"
                }
            }
        }

        Component {
            id: navigableMenuFactory
            Components.Menu {
                Components.MenuItem {
                    text: "First"
                    property int activationCount: 0
                    onTriggered: activationCount += 1
                }
                Components.MenuItem {
                    text: "Second"
                    checkable: true
                    property int activationCount: 0
                    onTriggered: activationCount += 1
                }
                Components.MenuItem {
                    text: "Third"
                }
            }
        }

        function dynamicProperty(object, propertyName) {
            return object ? object[propertyName] : undefined
        }

        function setDynamicProperty(object, propertyName, value) {
            if (object)
                object[propertyName] = value
        }

        function connectDynamicSignal(object, signalName, callback) {
            const connection = dynamicProperty(object, signalName)
            if (connection && typeof connection.connect === "function")
                connection.connect(callback)
        }

        function invokeDynamicMethod(object, methodName, args) {
            const method = dynamicProperty(object, methodName)
            if (typeof method !== "function")
                return undefined
            return method.apply(object, args || [])
        }

        function init() {
            n0metryRuntime.sfxDispatcher.clear()
            buttonClickedSpy.clear()
            buttonToggledSpy.clear()
            testButton.enabled = true
            testButton.busy = false
            testButton.checkable = false
            testButton.checked = false
        }

        function test_allApprovedPublicModulesImport() {
            verify(true)
        }

        function test_disabledControlsRejectAssistiveActionsAndExposeInertState() {
            testButton.checkable = true
            testButton.checked = true
            testButton.enabled = false
            compare(testButton.Accessible.focusable, false)
            compare(testButton.Accessible.checked, true)
            compare(disabledCheckBoxProbe.Accessible.focusable, false)
            compare(disabledRadioButtonProbe.Accessible.focusable, false)
            compare(disabledSwitchProbe.Accessible.focusable, false)
            compare(disabledSliderProbe.Accessible.focusable, false)
            compare(disabledTextFieldProbe.Accessible.focusable, false)
            compare(disabledTextFieldProbe.Accessible.editable, false)
            compare(disabledTextFieldProbe.Accessible.readOnly, true)
            compare(disabledTextAreaProbe.Accessible.focusable, false)
            compare(disabledTextAreaProbe.Accessible.editable, false)
            compare(disabledTextAreaProbe.Accessible.readOnly, true)

            n0metryRuntime.sfxDispatcher.clear()
            testButton.Accessible.pressAction()
            disabledCheckBoxProbe.Accessible.toggleAction()
            disabledRadioButtonProbe.Accessible.toggleAction()
            disabledSwitchProbe.Accessible.toggleAction()

            compare(testButton.checked, true)
            compare(buttonClickedSpy.count, 0)
            compare(buttonToggledSpy.count, 0)
            compare(disabledCheckBoxProbe.checked, true)
            compare(disabledRadioButtonProbe.checked, true)
            compare(disabledSwitchProbe.checked, true)
            compare(disabledSliderProbe.value, 6)
            compare(disabledTextFieldProbe.text, "unchanged")
            compare(disabledTextAreaProbe.text, "unchanged notes")
            compare(n0metryRuntime.sfxDispatcher.events.length, 0)

            testButton.enabled = true
            testButton.checkable = false
            testButton.checked = false
        }

        function test_accessibilityPressActionKeepsButtonFocusVisible() {
            testButton.checkable = true
            testButton.forceActiveFocus(Qt.MouseFocusReason)
            tryVerify(function () {
                return testButton.activeFocus && !testButton.focusVisible
            }, 1000)
            testButton.Accessible.pressAction()
            tryCompare(buttonClickedSpy, "count", 1, 3000)
            tryCompare(buttonToggledSpy, "count", 1, 3000)
            tryCompare(testButton, "checked", true, 3000)
            compare(testButton.Accessible.checked, true)
            verify(testButton.focusVisible, "Accessible Button activation must retain a visible focus indicator.")
        }

        function test_accessibilityRolesNamesStatesAndSemanticToggleActions() {
            accessibilityProbe = checkBoxFactory.createObject(testScene, {
                text: "Receive updates"
            })
            verify(accessibilityProbe !== null)
            compare(accessibilityProbe.Accessible.role, Accessible.CheckBox)
            compare(accessibilityProbe.Accessible.name, "Receive updates")
            compare(accessibilityProbe.Accessible.checkable, true)
            compare(accessibilityProbe.Accessible.checked, false)
            accessibilityProbe.Accessible.toggleAction()
            tryCompare(accessibilityProbe, "checked", true, 3000)
            verify(accessibilityProbe.focusVisible, "Accessibility CheckBox toggle must retain visible focus.")
            verify(n0metryRuntime.sfxDispatcher.events.some(function (entry) {
                return entry.eventId === "n0.sfx.control.check" && entry.context.inputSource === "accessibility"
            }))
            accessibilityProbe.destroy()
            accessibilityProbe = null

            accessibilityProbe = switchFactory.createObject(testScene, {
                text: "Wi-Fi"
            })
            verify(accessibilityProbe !== null)
            compare(accessibilityProbe.Accessible.role, Accessible.Switch)
            compare(accessibilityProbe.Accessible.name, "Wi-Fi")
            compare(accessibilityProbe.Accessible.checkable, true)
            compare(accessibilityProbe.Accessible.checked, false)
            accessibilityProbe.Accessible.toggleAction()
            tryCompare(accessibilityProbe, "checked", true, 3000)
            verify(accessibilityProbe.focusVisible, "Accessibility Switch toggle must retain visible focus.")
            verify(n0metryRuntime.sfxDispatcher.events.some(function (entry) {
                return entry.eventId === "n0.sfx.control.toggle.activate" && entry.context.inputSource === "accessibility"
            }))
            accessibilityProbe.destroy()
            accessibilityProbe = null

            accessibilityGroup = radioGroupFactory.createObject(testScene)
            verify(accessibilityGroup !== null)
            accessibilityFirstRadio = radioButtonFactory.createObject(testScene, {
                text: "Automatic",
                group: accessibilityGroup
            })
            accessibilityProbe = radioButtonFactory.createObject(testScene, {
                text: "Manual",
                group: accessibilityGroup
            })
            verify(accessibilityFirstRadio !== null && accessibilityProbe !== null)
            accessibilityFirstRadio.Accessible.toggleAction()
            tryCompare(accessibilityFirstRadio, "checked", true, 3000)
            accessibilityProbe.Accessible.toggleAction()
            tryCompare(accessibilityProbe, "checked", true, 3000)
            compare(accessibilityFirstRadio.checked, false)
            compare(accessibilityProbe.Accessible.role, Accessible.RadioButton)
            compare(accessibilityProbe.Accessible.checkable, true)
            compare(accessibilityProbe.Accessible.checked, true)
            verify(accessibilityProbe.focusVisible, "Accessibility RadioButton selection must retain visible focus.")
            accessibilityFirstRadio.destroy()
            accessibilityProbe.destroy()
            accessibilityFirstRadio = null
            accessibilityProbe = null
            accessibilityGroup.destroy()
            accessibilityGroup = null

            accessibilityProbe = textFieldFactory.createObject(testScene, {
                width: 220,
                placeholderText: "Account email",
                text: "private@example.test"
            })
            verify(accessibilityProbe !== null)
            compare(accessibilityProbe.placeholderText, "Account email")
            compare(accessibilityProbe.Accessible.role, Accessible.EditableText)
            compare(accessibilityProbe.Accessible.name, "Account email", "Default accessible name must use the placeholder, not entered text.")
            compare(accessibilityProbe.Accessible.editable, true)
            compare(accessibilityProbe.Accessible.readOnly, false)
            accessibilityProbe.text = "changed-secret"
            compare(accessibilityProbe.Accessible.name, "Account email", "Accessible name must not expose or follow editable text.")
            accessibilityProbe.destroy()
            accessibilityProbe = textFieldFactory.createObject(testScene, {
                width: 220,
                placeholderText: "Password",
                text: "secret",
                readOnly: true,
                echoMode: TextInput.Password
            })
            verify(accessibilityProbe !== null)
            verify(accessibilityProbe.Accessible.name !== "secret", "Password TextField accessible name must not expose entered secret text.")
            compare(accessibilityProbe.Accessible.editable, false)
            compare(accessibilityProbe.Accessible.readOnly, true)
            compare(accessibilityProbe.Accessible.passwordEdit, true)
            accessibilityProbe.destroy()
            accessibilityProbe = namedTextFieldFactory.createObject(testScene, {
                width: 220,
                text: "another-secret"
            })
            verify(accessibilityProbe !== null)
            compare(accessibilityProbe.Accessible.name, "Primary account email", "An application-supplied Accessible.name must override the default label.")
            accessibilityProbe.destroy()
            accessibilityProbe = null

            accessibilityProbe = textAreaFactory.createObject(testScene, {
                width: 220,
                height: 100,
                placeholderText: "Notes"
            })
            verify(accessibilityProbe !== null)
            compare(accessibilityProbe.Accessible.role, Accessible.EditableText)
            compare(accessibilityProbe.Accessible.name, "Notes")
            compare(accessibilityProbe.Accessible.multiLine, true)
            compare(accessibilityProbe.Accessible.editable, true)
            compare(accessibilityProbe.Accessible.readOnly, false)
            accessibilityProbe.destroy()
            accessibilityProbe = null

            accessibilityProbe = progressBarFactory.createObject(testScene)
            verify(accessibilityProbe !== null)
            compare(accessibilityProbe.Accessible.role, Accessible.ProgressBar)
            verify(!accessibilityProbe.Accessible.focusable)
            accessibilityProbe.destroy()
            accessibilityProbe = null
        }

        function test_buttonKeyboardActivationAndToggleDispatchCanonicalEvents() {
            compare(testButton.text, "Execute")
            verify(testButton.enabled)
            compare(typeof testButton.focusVisible, "boolean")
            compare(typeof dynamicProperty(testButton, "pointerContext"), "undefined")
            compare(typeof dynamicProperty(testButton, "_activeContext"), "undefined")

            testButton.checkable = true
            testButton.forceActiveFocus()
            tryVerify(function () {
                return testButton.activeFocus
            }, 1000)
            keyClick(Qt.Key_Space)

            tryCompare(buttonClickedSpy, "count", 1, 3000)
            tryCompare(buttonToggledSpy, "count", 1, 3000)
            compare(testButton.checked, true)

            const events = n0metryRuntime.sfxDispatcher.events
            const ids = []
            for (let i = 0; i < events.length; ++i)
                ids.push(events[i].eventId)
            verify(ids.indexOf("n0.sfx.control.press.begin") >= 0)
            verify(ids.indexOf("n0.sfx.control.press.end") >= 0)
            verify(ids.indexOf("n0.sfx.control.activate") >= 0)
            verify(ids.indexOf("n0.sfx.control.toggle.activate") >= 0)
        }

        function test_buttonKeyboardAutoRepeatDoesNotRepeatSemanticActivation() {
            testButton.forceActiveFocus()
            tryVerify(function () {
                return testButton.activeFocus
            }, 1000)

            verify(n0metryTestInput.sendKeyPress(testButton, Qt.Key_Space, false))
            verify(n0metryTestInput.sendKeyPress(testButton, Qt.Key_Space, true))
            verify(n0metryTestInput.sendKeyRelease(testButton, Qt.Key_Space))

            const events = n0metryRuntime.sfxDispatcher.events
            compare(events.filter(function (entry) {
                return entry.eventId === "n0.sfx.control.press.begin"
            }).length, 1)
            compare(events.filter(function (entry) {
                return entry.eventId === "n0.sfx.control.press.end"
            }).length, 1)
            compare(events.filter(function (entry) {
                return entry.eventId === "n0.sfx.control.activate"
            }).length, 1)
        }

        function test_buttonKeyboardPressCancellationDoesNotActivate() {
            testButton.forceActiveFocus()
            tryVerify(function () {
                return testButton.activeFocus
            }, 1000)

            verify(n0metryTestInput.sendKeyPress(testButton, Qt.Key_Space, false))
            compare(n0metryRuntime.sfxDispatcher.events.filter(function (entry) {
                return entry.eventId === "n0.sfx.control.press.begin"
            }).length, 1)

            testButton.enabled = false
            tryVerify(function () {
                return n0metryRuntime.sfxDispatcher.events.filter(function (entry) {
                    return entry.eventId === "n0.sfx.control.press.cancel"
                }).length === 1
            }, 2000, "Disabling a pressed Button must dispatch exactly one cancellation event.")
            verify(n0metryTestInput.sendKeyRelease(testButton, Qt.Key_Space))
            testButton.enabled = true

            compare(n0metryRuntime.sfxDispatcher.events.filter(function (entry) {
                return entry.eventId === "n0.sfx.control.press.end"
            }).length, 0)
            compare(n0metryRuntime.sfxDispatcher.events.filter(function (entry) {
                return entry.eventId === "n0.sfx.control.activate"
            }).length, 0)
        }

        function test_buttonProgrammaticCheckedChangeIsSilentAndBusyBlocksActivation() {
            testButton.checkable = true
            testButton.checked = true
            compare(n0metryRuntime.sfxDispatcher.events.length, 0)

            testButton.busy = true
            compare(testButton.Accessible.description, "Busy")
            testButton.forceActiveFocus()
            keyClick(Qt.Key_Space)
            compare(buttonClickedSpy.count, 0)
            compare(n0metryRuntime.sfxDispatcher.events.length, 0)
            testButton.busy = false
            compare(testButton.Accessible.description, "")
        }

        function test_buttonPointerSingleClickIsClassifiedOnce() {
            const pointerArea = findChild(testButton, "n0metry-button-pointer-area")
            verify(pointerArea !== null, "Button pointer surface was not created.")
            // The public facade owns the hit surface, not the native Controls subtree.
            compare(pointerArea.parent.parent, testButton)
            verify(pointerArea.visible && pointerArea.enabled && pointerArea.width > 0 && pointerArea.height > 0, "Button pointer surface geometry invalid: visible=" + pointerArea.visible + ", componentVisible=" + testButton.visible + ", componentParentVisible=" + (testButton.parent ? testButton.parent.visible : "none") + ", testCaseVisible=" + testCase.visible + ", enabled=" + pointerArea.enabled + ", width=" + pointerArea.width + ", height=" + pointerArea.height)
            mouseClick(pointerArea, Qt.LeftButton)
            tryVerify(function () {
                return buttonClickedSpy.count === 1
            }, 3000, "The pointer press did not reach the public Button activation path. SFX events: " + n0metryRuntime.sfxDispatcher.events.map(function (entry) {
                return entry.eventId
            }).join(", "))

            tryVerify(function () {
                return n0metryRuntime.sfxDispatcher.events.filter(function (entry) {
                    return entry.eventId === "n0.sfx.control.click.single"
                }).length === 1
            }, 3000, "The single-click classifier did not emit exactly one terminal event after its double-click window.")

            const events = n0metryRuntime.sfxDispatcher.events
            let singleCount = 0
            const observedIds = []
            for (let i = 0; i < events.length; ++i) {
                observedIds.push(events[i].eventId)
                if (events[i].eventId === "n0.sfx.control.click.single")
                    singleCount += 1
            }
            verify(singleCount === 1, "Expected one terminal single-click event; observed: " + observedIds.join(", "))
            compare(events.filter(function (entry) {
                return entry.eventId === "n0.sfx.control.press.begin"
            }).length, 1)
            compare(events.filter(function (entry) {
                return entry.eventId === "n0.sfx.control.press.end"
            }).length, 1)
            compare(events.filter(function (entry) {
                return entry.eventId === "n0.sfx.control.activate"
            }).length, 1)
        }

        function test_buttonPointerPressCancellationDoesNotActivate() {
            const pointerArea = findChild(testButton, "n0metry-button-pointer-area")
            verify(pointerArea !== null, "Button pointer surface was not created.")
            mousePress(pointerArea, Qt.LeftButton)
            compare(n0metryRuntime.sfxDispatcher.events.filter(function (entry) {
                return entry.eventId === "n0.sfx.control.press.begin"
            }).length, 1)

            testButton.enabled = false
            tryVerify(function () {
                return n0metryRuntime.sfxDispatcher.events.filter(function (entry) {
                    return entry.eventId === "n0.sfx.control.press.cancel"
                }).length === 1
            }, 2000, "Disabling a pointer-pressed Button must dispatch exactly one cancellation event.")
            mouseRelease(pointerArea, Qt.LeftButton)
            testButton.enabled = true

            compare(n0metryRuntime.sfxDispatcher.events.filter(function (entry) {
                return entry.eventId === "n0.sfx.control.press.end"
            }).length, 0)
            compare(n0metryRuntime.sfxDispatcher.events.filter(function (entry) {
                return entry.eventId === "n0.sfx.control.activate"
            }).length, 0)
        }

        function test_publicButtonAndSurfaceRenderProviderVisuals() {
            const buttonSurface = findChild(testButton, "n0metry-button-action-surface")
            verify(buttonSurface !== null)
            tryVerify(function () {
                return dynamicProperty(buttonSurface, "resolved")
            }, 5000, "Public Button did not resolve its provider-backed Surface.")
            verify(waitForRendering(testButton, 5000))

            const buttonImage = grabImage(testButton)
            compare(buttonImage.width, 180)
            compare(buttonImage.height, 44)
            const white = Qt.rgba(1, 1, 1, 1)
            verify(!Qt.colorEqual(buttonImage.pixel(18, 22), white), "The public Button's provider-backed action surface was not painted.")
            verify(!Qt.colorEqual(buttonImage.pixel(162, 22), white), "The public Button's provider-backed action surface did not cover its full width.")

            const renderedSurface = surfaceFactory.createObject(testScene, {
                x: 220,
                y: 190,
                width: 180,
                height: 96,
                z: 2,
                visible: true
            })
            verify(renderedSurface !== null)
            try {
                tryVerify(function () {
                    return renderedSurface.providerReady
                }, 5000, renderedSurface.diagnostic)
                verify(waitForRendering(renderedSurface, 5000))
                const surfaceImage = grabImage(renderedSurface)
                compare(surfaceImage.width, 180)
                compare(surfaceImage.height, 96)
                verify(!Qt.colorEqual(surfaceImage.pixel(90, 72), white), "The public Surface's provider-backed panel region was not painted.")
            } finally {
                renderedSurface.destroy()
            }
        }

        function test_checkboxAndSwitchUseCanonicalToggleSemantics() {
            const checkBox = checkBoxFactory.createObject(testScene, {
                x: 12,
                y: 12,
                width: 160,
                height: 40,
                text: "Accept"
            })
            verify(checkBox !== null)
            compare(checkBox.checked, false)
            compare(typeof checkBox.labelStyle, "undefined")
            const checkBoxPointerArea = findChild(checkBox, "n0metry-checkbox-pointer-area")
            verify(checkBoxPointerArea !== null, "CheckBox pointer surface was not created.")
            compare(checkBoxPointerArea.parent.parent, checkBox)
            verify(checkBoxPointerArea.visible && checkBoxPointerArea.enabled && checkBoxPointerArea.width > 0 && checkBoxPointerArea.height > 0, "CheckBox pointer surface geometry invalid: visible=" + checkBoxPointerArea.visible + ", componentVisible=" + checkBox.visible + ", componentParentVisible=" + (checkBox.parent ? checkBox.parent.visible : "none") + ", testCaseVisible=" + testCase.visible + ", enabled=" + checkBoxPointerArea.enabled + ", width=" + checkBoxPointerArea.width + ", height=" + checkBoxPointerArea.height)
            mouseClick(checkBoxPointerArea, Qt.LeftButton)
            tryVerify(function () {
                return checkBox.checked === true
            }, 2000, "CheckBox pointer activation missing. SFX events: " + n0metryRuntime.sfxDispatcher.events.map(function (entry) {
                return entry.eventId
            }).join(", "))
            const checkEvents = n0metryRuntime.sfxDispatcher.events.filter(function (entry) {
                return entry.eventId === "n0.sfx.control.check"
            })
            compare(checkEvents.length, 1)

            n0metryRuntime.sfxDispatcher.clear()
            const toggle = switchFactory.createObject(testScene, {
                x: 12,
                y: 60,
                width: 180,
                height: 44,
                text: "Enable"
            })
            verify(toggle !== null)
            const switchPointerArea = findChild(toggle, "n0metry-switch-pointer-area")
            verify(switchPointerArea !== null, "Switch pointer surface was not created.")
            compare(switchPointerArea.parent.parent, toggle)
            verify(switchPointerArea.visible && switchPointerArea.enabled && switchPointerArea.width > 0 && switchPointerArea.height > 0, "Switch pointer surface geometry invalid: visible=" + switchPointerArea.visible + ", componentVisible=" + toggle.visible + ", componentParentVisible=" + (toggle.parent ? toggle.parent.visible : "none") + ", testCaseVisible=" + testCase.visible + ", enabled=" + switchPointerArea.enabled + ", width=" + switchPointerArea.width + ", height=" + switchPointerArea.height)
            mouseClick(switchPointerArea, Qt.LeftButton)
            tryVerify(function () {
                return toggle.checked === true
            }, 2000, "Switch pointer activation missing. SFX events: " + n0metryRuntime.sfxDispatcher.events.map(function (entry) {
                return entry.eventId
            }).join(", "))
            const toggleEvents = n0metryRuntime.sfxDispatcher.events.filter(function (entry) {
                return entry.eventId === "n0.sfx.control.toggle.activate"
            })
            compare(toggleEvents.length, 1)

            checkBox.destroy()
            toggle.destroy()
        }

        function test_publicControlMetricsFollowUiScaleAndDensity() {
            const previousContext = n0metryRuntime.globalContext
            const created = []
            let checkbox
            let radio
            let toggle
            let slider
            let progress
            let menu
            let field
            let area

            try {
                n0metryRuntime.globalContext = {
                    "ui.scale": 125,
                    "text.scale": 100,
                    "density.mode": "spacious"
                }

                checkbox = checkBoxFactory.createObject(testScene, {
                    visible: false
                })
                radio = radioButtonFactory.createObject(testScene, {
                    visible: false
                })
                toggle = switchFactory.createObject(testScene, {
                    visible: false
                })
                slider = sliderFactory.createObject(testScene, {
                    visible: false
                })
                progress = progressBarFactory.createObject(testScene, {
                    visible: false
                })
                menu = menuFactory.createObject(testScene, {
                    visible: false
                })
                field = textFieldFactory.createObject(testScene, {
                    visible: false,
                    invalid: true,
                    validationMessage: "Required"
                })
                area = textAreaFactory.createObject(testScene, {
                    visible: false,
                    invalid: true,
                    validationMessage: "Required"
                })
                created.push(checkbox, radio, toggle, slider, progress, menu, field, area)
                for (let i = 0; i < created.length; ++i)
                    verify(created[i] !== null)

                const checkIndicator = findChild(checkbox, "n0metry-checkbox-indicator")
                const checkIcon = findChild(checkbox, "n0metry-checkbox-check-icon")
                const radioIndicator = findChild(radio, "n0metry-radioButton-indicator")
                const selectedMarker = findChild(radio, "n0metry-radioButton-selected-marker")
                const switchIndicator = findChild(toggle, "n0metry-switch-indicator")
                const switchThumb = findChild(toggle, "n0metry-switch-thumb")
                const sliderTrack = findChild(slider, "n0metry-slider-track")
                const sliderHandle = findChild(slider, "n0metry-slider-handle")
                const progressTrack = findChild(progress, "n0metry-progress-track")
                const menuRow = findChild(menu, "n0metry-menu-item-content-row")
                const fieldWell = findChild(field, "n0metry-text-field-well")
                const fieldValidation = findChild(field, "n0metry-text-field-validation-region")
                const fieldValidationLabel = findChild(field, "n0metry-text-field-validation-label")
                const areaWell = findChild(area, "n0metry-text-area-well")
                const areaValidation = findChild(area, "n0metry-text-area-validation-region")
                const areaValidationLabel = findChild(area, "n0metry-text-area-validation-label")

                verify(checkIndicator !== null)
                verify(checkIcon !== null)
                verify(radioIndicator !== null)
                verify(selectedMarker !== null)
                verify(switchIndicator !== null)
                verify(switchThumb !== null)
                verify(sliderTrack !== null)
                verify(sliderHandle !== null)
                verify(progressTrack !== null)
                verify(menuRow !== null)
                verify(fieldWell !== null)
                verify(fieldValidation !== null)
                verify(fieldValidationLabel !== null)
                verify(areaWell !== null)
                verify(areaValidation !== null)
                verify(areaValidationLabel !== null)

                fuzzyCompare(dynamicProperty(checkIndicator, "implicitWidth"), 25.3125, 0.001)
                fuzzyCompare(dynamicProperty(checkIcon, "size"), 15, 0.001)
                fuzzyCompare(dynamicProperty(radioIndicator, "implicitWidth"), 25.3125, 0.001)
                fuzzyCompare(dynamicProperty(selectedMarker, "width"), 11.25, 0.001)
                fuzzyCompare(dynamicProperty(switchIndicator, "implicitWidth"), 50.625, 0.001)
                fuzzyCompare(dynamicProperty(switchIndicator, "implicitHeight"), 28.125, 0.001)
                fuzzyCompare(dynamicProperty(switchThumb, "width"), 19.6875, 0.001)
                fuzzyCompare(dynamicProperty(switchThumb, "x"), 4.21875, 0.001)
                fuzzyCompare(dynamicProperty(sliderTrack, "height"), 7.5, 0.001)
                fuzzyCompare(dynamicProperty(sliderHandle, "implicitWidth"), 25.3125, 0.001)
                fuzzyCompare(dynamicProperty(progressTrack, "implicitHeight"), 7.5, 0.001)
                fuzzyCompare(dynamicProperty(menuRow, "spacing"), 22.5, 0.001)
                fuzzyCompare(dynamicProperty(dynamicProperty(fieldWell, "anchors"), "margins"), 1.40625, 0.001)
                fuzzyCompare(dynamicProperty(fieldValidation, "height") - dynamicProperty(fieldValidationLabel, "implicitHeight"), 8.4375, 0.001)
                fuzzyCompare(dynamicProperty(dynamicProperty(fieldValidationLabel, "anchors"), "margins"), 5.625, 0.001)
                fuzzyCompare(dynamicProperty(dynamicProperty(areaWell, "anchors"), "margins"), 1.40625, 0.001)
                fuzzyCompare(dynamicProperty(areaValidation, "height") - dynamicProperty(areaValidationLabel, "implicitHeight"), 8.4375, 0.001)
                fuzzyCompare(dynamicProperty(dynamicProperty(areaValidationLabel, "anchors"), "margins"), 5.625, 0.001)
            } finally {
                n0metryRuntime.globalContext = previousContext
                for (let i = 0; i < created.length; ++i) {
                    if (created[i])
                        created[i].destroy()
                }
            }
        }

        function test_controlVisualSubtreesResolveAndRenderFromInstalledProviders() {
            const created = []
            let checkBox
            let radioButton
            let toggle
            let field
            let area
            let slider
            let progress

            try {
                checkBox = checkBoxFactory.createObject(testScene, {
                    x: 220,
                    y: 12,
                    width: 180,
                    height: 40,
                    text: "Include hidden files",
                    checked: true
                })
                radioButton = radioButtonFactory.createObject(testScene, {
                    x: 220,
                    y: 60,
                    width: 180,
                    height: 40,
                    text: "Archive",
                    checked: true
                })
                toggle = switchFactory.createObject(testScene, {
                    x: 220,
                    y: 108,
                    width: 180,
                    height: 40,
                    text: "Enable notifications",
                    checked: true
                })
                field = textFieldFactory.createObject(testScene, {
                    x: 220,
                    y: 156,
                    width: 180,
                    height: 40,
                    placeholderText: "Project name",
                    text: "N0metry"
                })
                area = textAreaFactory.createObject(testScene, {
                    x: 220,
                    y: 204,
                    width: 180,
                    height: 72,
                    placeholderText: "Description",
                    text: "Provider-backed text area"
                })
                slider = sliderFactory.createObject(testScene, {
                    x: 220,
                    y: 286,
                    width: 180,
                    height: 40,
                    from: 0,
                    to: 100,
                    value: 45
                })
                progress = progressBarFactory.createObject(testScene, {
                    x: 220,
                    y: 334,
                    width: 180,
                    height: 24,
                    from: 0,
                    to: 100,
                    value: 65
                })
                created.push(checkBox, radioButton, toggle, field, area, slider, progress)

                for (let i = 0; i < created.length; ++i)
                    verify(created[i] !== null)

                const regions = [["CheckBox", findChild(checkBox, "n0metry-checkbox-surface")], ["RadioButton", findChild(radioButton, "n0metry-radioButton-surface")], ["Switch track", findChild(toggle, "n0metry-switch-track")], ["Switch thumb", findChild(toggle, "n0metry-switch-thumb")], ["TextField frame", findChild(field, "n0metry-text-field-frame")], ["TextField well", findChild(field, "n0metry-text-field-well")], ["TextArea frame", findChild(area, "n0metry-text-area-frame")], ["TextArea well", findChild(area, "n0metry-text-area-well")], ["Slider track", findChild(slider, "n0metry-slider-track-surface")], ["Slider value", findChild(slider, "n0metry-slider-value-surface")], ["Slider handle", findChild(slider, "n0metry-slider-handle")], ["ProgressBar track", findChild(progress, "n0metry-progress-track")], ["ProgressBar value", findChild(progress, "n0metry-progress-indicator")]]

                for (let i = 0; i < regions.length; ++i) {
                    const name = regions[i][0]
                    const region = regions[i][1]
                    verify(region !== null, name + " has no provider-backed visual region.")
                    tryVerify(function () {
                        return dynamicProperty(region, "resolved")
                    }, 5000, name + " did not resolve through the installed provider.")
                }

                // waitForRendering() waits for the shared window's frameSwapped signal, not an individual item.
                verify(waitForRendering(testScene, 5000), "The public control scene did not render after all controls were created.")
                for (let i = 0; i < created.length; ++i) {
                    const component = created[i]
                    const image = grabImage(component)
                    verify(image.width > 0 && image.height > 0)
                    let hasPaintedPixel = false
                    for (let y = 0; y < image.height && !hasPaintedPixel; y += 2) {
                        for (let x = 0; x < image.width; x += 2) {
                            if (image.alpha(x, y) > 0) {
                                hasPaintedPixel = true
                                break
                            }
                        }
                    }
                    verify(hasPaintedPixel, "A public control produced no visible provider/text pixels.")
                }
            } finally {
                for (let i = 0; i < created.length; ++i) {
                    if (created[i])
                        created[i].destroy()
                }
            }
        }

        function test_radioButtonGroupIsExclusiveAndProgrammaticSyncIsSilent() {
            const group = radioGroupFactory.createObject(testCase)
            const first = radioButtonFactory.createObject(testScene, {
                x: 12,
                y: 12,
                width: 140,
                height: 40,
                text: "First",
                group: group
            })
            const second = radioButtonFactory.createObject(testScene, {
                x: 12,
                y: 60,
                width: 140,
                height: 40,
                text: "Second",
                group: group
            })
            verify(first !== null && second !== null)
            setDynamicProperty(first, "checked", true)
            compare(dynamicProperty(first, "checked"), true)
            compare(second.checked, false)
            const firstToggleChanges = []
            connectDynamicSignal(first, "toggled", function (checked) {
                firstToggleChanges.push(checked)
            })
            compare(n0metryRuntime.sfxDispatcher.events.length, 0)
            const radioPointerArea = findChild(second, "n0metry-radioButton-pointer-area")
            verify(radioPointerArea !== null, "RadioButton pointer surface was not created.")
            compare(radioPointerArea.parent.parent, second)
            verify(radioPointerArea.visible && radioPointerArea.enabled && radioPointerArea.width > 0 && radioPointerArea.height > 0, "RadioButton pointer surface geometry invalid: visible=" + radioPointerArea.visible + ", componentVisible=" + second.visible + ", componentParentVisible=" + (second.parent ? second.parent.visible : "none") + ", testCaseVisible=" + testCase.visible + ", enabled=" + radioPointerArea.enabled + ", width=" + radioPointerArea.width + ", height=" + radioPointerArea.height)
            mouseClick(radioPointerArea, Qt.LeftButton)
            tryVerify(function () {
                return second.checked === true
            }, 2000, "RadioButton pointer activation missing. SFX events: " + n0metryRuntime.sfxDispatcher.events.map(function (entry) {
                return entry.eventId
            }).join(", "))
            compare(dynamicProperty(first, "checked"), false)
            verify(firstToggleChanges.indexOf(false) >= 0, "The former RadioButton did not emit its toggled(false) transition.")
            const ids = n0metryRuntime.sfxDispatcher.events.map(function (entry) {
                return entry.eventId
            })
            verify(ids.indexOf("n0.sfx.control.select") >= 0)
            verify(ids.indexOf("n0.sfx.control.deselect") >= 0, "RadioButton group deselection event missing: " + ids.join(", "))
            compare(ids.filter(function (id) {
                return id === "n0.sfx.control.select"
            }).length, 1)
            compare(ids.filter(function (id) {
                return id === "n0.sfx.control.deselect"
            }).length, 1)
            first.destroy()
            second.destroy()
            group.destroy()
        }

        function test_textInputsKeepApprovedDefaultsAndProgrammaticUpdatesSilent() {
            textFieldProbe = textFieldFactory.createObject(testScene, {
                width: 220,
                text: "initial",
                placeholderText: "Name",
                maximumLength: 12
            })
            textAreaProbe = textAreaFactory.createObject(testScene, {
                width: 220,
                height: 120,
                text: "notes",
                placeholderText: "Details"
            })
            verify(textFieldProbe !== null && textAreaProbe !== null)
            compare(typeof textFieldProbe.focusVisible, "boolean")
            compare(typeof textFieldProbe.textStyle, "undefined")
            compare(typeof textFieldProbe.finishEdit, "undefined")
            compare(typeof textAreaProbe.focusVisible, "boolean")
            compare(typeof textAreaProbe.textStyle, "undefined")
            textFieldProbe.forceActiveFocus(Qt.TabFocusReason)
            tryVerify(function () {
                return textFieldProbe.focusVisible
            })
            testButton.forceActiveFocus(Qt.OtherFocusReason)
            textFieldProbe.forceActiveFocus(Qt.MouseFocusReason)
            tryVerify(function () {
                return textFieldProbe.activeFocus && !textFieldProbe.focusVisible
            })
            testButton.forceActiveFocus(Qt.OtherFocusReason)
            textFieldProbe.forceActiveFocus(Qt.OtherFocusReason)
            tryVerify(function () {
                return textFieldProbe.activeFocus && textFieldProbe.focusVisible
            }, 1000, "TextField must show focus after accessibility/programmatic navigation.")
            textAreaProbe.forceActiveFocus(Qt.OtherFocusReason)
            tryVerify(function () {
                return textAreaProbe.activeFocus && textAreaProbe.focusVisible
            }, 1000, "TextArea must show focus after accessibility/programmatic navigation.")
            n0metryRuntime.sfxDispatcher.clear()
            compare(textFieldProbe.text, "initial")
            compare(textFieldProbe.maximumLength, 12)
            compare(textFieldProbe.echoMode, TextInput.Normal)
            compare(textAreaProbe.text, "notes")
            compare(textAreaProbe.wrapMode, Text.WordWrap)
            textFieldProbe.text = "programmatic"
            textAreaProbe.text = "programmatic"
            compare(n0metryRuntime.sfxDispatcher.events.length, 0)
            textFieldProbe.destroy()
            textAreaProbe.destroy()
            textFieldProbe = null
            textAreaProbe = null
        }

        function test_sliderRangeAndProgressSemantics() {
            const slider = sliderFactory.createObject(testScene, {
                width: 220,
                height: 40,
                from: 5,
                to: 10,
                value: 7,
                stepSize: 1
            })
            const progress = progressBarFactory.createObject(testScene, {
                width: 220,
                height: 12,
                from: 0,
                to: 100,
                value: 65
            })
            verify(slider !== null && progress !== null)
            compare(dynamicProperty(slider, "from"), 5)
            compare(dynamicProperty(slider, "to"), 10)
            verify(dynamicProperty(slider, "enabled"))
            compare(dynamicProperty(slider, "value"), 7)
            compare(typeof dynamicProperty(slider, "finishAdjustment"), "undefined")
            invokeDynamicMethod(slider, "forceActiveFocus", [Qt.OtherFocusReason])
            verify(dynamicProperty(slider, "focusVisible"), "Slider must show focus for accessibility/programmatic navigation.")
            testButton.forceActiveFocus(Qt.OtherFocusReason)
            invokeDynamicMethod(slider, "forceActiveFocus", [Qt.MouseFocusReason])
            verify(!dynamicProperty(slider, "focusVisible"), "Mouse-only Slider focus must not force a visible keyboard focus ring.")
            n0metryRuntime.sfxDispatcher.clear()
            setDynamicProperty(slider, "value", 99)
            compare(dynamicProperty(slider, "value"), 10)
            compare(dynamicProperty(progress, "value"), 65)
            setDynamicProperty(progress, "indeterminate", true)
            compare(dynamicProperty(progress, "indeterminate"), true)
            compare(n0metryRuntime.sfxDispatcher.events.length, 0)
            slider.destroy()
            progress.destroy()
        }

        function test_dialogUsesModalLifecycleAndRestoresFocus() {
            testButton.forceActiveFocus()
            tryVerify(function () {
                return testButton.activeFocus
            }, 1000)

            const dialog = dialogFactory.createObject(testScene, {
                width: 220,
                height: 160,
                title: "Confirm"
            })
            verify(dialog !== null)
            compare(dialog.dismissOnEscape, true)
            compare(dialog.dismissOnBackdropClick, false)
            compare(dialog.Accessible.role, Accessible.Dialog)
            compare(dialog.Accessible.name, "Confirm")
            compare(dialog.Accessible.focusable, true)

            let openedCount = 0
            let rejectedCount = 0
            let acceptedCount = 0
            dialog.opened.connect(function () {
                ++openedCount
            })
            dialog.rejected.connect(function () {
                ++rejectedCount
            })
            dialog.accepted.connect(function () {
                ++acceptedCount
            })

            buttonClickedSpy.clear()
            dialog.open = true
            tryVerify(function () {
                return openedCount === 1
            }, 3000)
            mouseClick(testScene, Qt.LeftButton, Qt.NoModifier, Qt.point(102, 354))
            tryVerify(function () {
                return dialog.open
            }, 1000, "Backdrop click must not dismiss by default.")
            compare(rejectedCount, 0)
            compare(buttonClickedSpy.count, 0)
            dialog.reject()
            tryCompare(dialog, "open", false, 3000)
            compare(rejectedCount, 1)
            tryVerify(function () {
                return testButton.activeFocus
            }, 3000)

            dialog.open = true
            tryVerify(function () {
                return openedCount === 2 && dialog.Accessible.focused
            }, 3000)
            keyClick(Qt.Key_Escape)
            tryCompare(dialog, "open", false, 3000)
            compare(rejectedCount, 2)
            tryVerify(function () {
                return testButton.activeFocus
            }, 3000)

            dialog.open = true
            tryVerify(function () {
                return openedCount === 3
            }, 3000)
            dialog.accept()
            tryCompare(dialog, "open", false, 3000)
            compare(acceptedCount, 1)

            dialog.dismissOnBackdropClick = true
            dialog.open = true
            tryVerify(function () {
                return openedCount === 4
            }, 3000)
            mouseClick(testScene, Qt.LeftButton, Qt.NoModifier, Qt.point(102, 354))
            tryCompare(dialog, "open", false, 3000)
            compare(rejectedCount, 3)
            compare(buttonClickedSpy.count, 0)
            tryVerify(function () {
                return testButton.activeFocus
            }, 3000, "Backdrop dismissal must restore focus to the invoking control.")

            const dialogEvents = n0metryRuntime.sfxDispatcher.events.filter(function (entry) {
                return entry.eventId.indexOf("n0.sfx.dialog.") === 0
            })
            const ids = dialogEvents.map(function (entry) {
                return entry.eventId
            })
            verify(ids.indexOf("n0.sfx.dialog.open") >= 0)
            verify(ids.indexOf("n0.sfx.dialog.reject") >= 0)
            verify(ids.indexOf("n0.sfx.dialog.accept") >= 0)
            verify(ids.indexOf("n0.sfx.dialog.close") >= 0)
            dialog.destroy()
        }

        function test_sidebarDockedSizingAndOverlayLifecycleAreSeparate() {
            const docked = dockedSidebarFactory.createObject(testScene, {
                width: 140,
                height: 120,
                presentation: Components.Sidebar.Docked
            })
            verify(docked !== null)
            compare(typeof dynamicProperty(docked, "syncPresentation"), "undefined")
            verify(dynamicProperty(docked, "contentData").length > 0)
            compare(dynamicProperty(dynamicProperty(docked, "contentData")[0], "parent").parent.parent, docked)
            verify(dynamicProperty(docked, "implicitWidth") >= 140)
            setDynamicProperty(docked, "expanded", false)
            compare(dynamicProperty(docked, "implicitWidth"), 0)
            setDynamicProperty(docked, "open", true)
            compare(n0metryRuntime.sfxDispatcher.events.length, 0)
            docked.destroy()

            const overlay = overlaySidebarFactory.createObject(testScene, {
                width: 140,
                height: 120,
                presentation: Components.Sidebar.Overlay,
                modal: true
            })
            verify(overlay !== null)
            compare(overlay.Accessible.role, Accessible.Dialog)
            compare(overlay.Accessible.focusable, true)
            let openedCount = 0
            let closedCount = 0
            overlay.opened.connect(function () {
                ++openedCount
            })
            overlay.closed.connect(function () {
                ++closedCount
            })
            testButton.forceActiveFocus()
            tryVerify(function () {
                return testButton.activeFocus
            }, 1000)
            overlay.open = true
            tryVerify(function () {
                return openedCount === 1
            }, 3000, "Overlay Sidebar did not emit opened.")
            tryVerify(function () {
                return overlay.Accessible.focused
            }, 3000, "Modal Overlay Sidebar did not expose focused state.")
            verify(!testButton.activeFocus, "Modal Overlay Sidebar must take focus from its invoker.")
            keyClick(Qt.Key_Escape)
            tryVerify(function () {
                return closedCount === 1 && !overlay.open
            }, 3000, "Escape did not close Overlay Sidebar.")
            tryVerify(function () {
                return testButton.activeFocus
            }, 3000, "Overlay Sidebar did not restore invoker focus after Escape.")

            overlay.closeOnOutsidePress = true
            overlay.open = true
            tryVerify(function () {
                return openedCount === 2
            }, 3000)
            mouseClick(testScene, Qt.LeftButton, Qt.NoModifier, Qt.point(360, 360))
            tryVerify(function () {
                return closedCount === 2 && !overlay.open
            }, 3000, "Outside press on the full-window scrim did not close Overlay Sidebar.")
            tryVerify(function () {
                return testButton.activeFocus
            }, 3000, "Overlay Sidebar did not restore focus after outside close.")

            const sidebarEvents = n0metryRuntime.sfxDispatcher.events.filter(function (entry) {
                return entry.eventId === "n0.sfx.sidebar.open" || entry.eventId === "n0.sfx.sidebar.close"
            })
            compare(sidebarEvents.length, 4)
            compare(sidebarEvents[0].eventId, "n0.sfx.sidebar.open")
            compare(sidebarEvents[1].eventId, "n0.sfx.sidebar.close")
            compare(sidebarEvents[2].eventId, "n0.sfx.sidebar.open")
            compare(sidebarEvents[3].eventId, "n0.sfx.sidebar.close")
            for (let i = 0; i < sidebarEvents.length; ++i)
                compare(sidebarEvents[i].context.presentation, "Overlay")
            overlay.destroy()
        }

        function test_floatingPanelRequiresAnchorAndClosesWithCanonicalLifecycle() {
            const panel = floatingPanelFactory.createObject(testScene, {
                anchorPoint: Qt.point(190, 180),
                preferredPlacement: Components.FloatingPanel.Above
            })
            verify(panel !== null)
            compare(typeof panel.updatePopupPosition, "undefined")
            let openedCount = 0
            let closedCount = 0
            panel.opened.connect(function () {
                ++openedCount
            })
            panel.closed.connect(function () {
                ++closedCount
            })
            compare(panel.closeOnOutsidePress, true)
            compare(panel.closeOnEscape, true)
            compare(panel.Accessible.role, Accessible.Pane)
            compare(panel.Accessible.focusable, false)
            testButton.forceActiveFocus()
            tryVerify(function () {
                return testButton.activeFocus
            }, 1000)
            panel.open = true
            tryVerify(function () {
                return openedCount === 1
            }, 3000, "FloatingPanel did not emit opened.")
            tryVerify(function () {
                return panel.Accessible.focused
            }, 3000, "FloatingPanel popup did not take accessible focus.")
            verify(panel.Accessible.focusable)
            keyClick(Qt.Key_Escape)
            tryVerify(function () {
                return closedCount === 1 && !panel.open
            }, 3000, "Escape did not close FloatingPanel.")
            tryVerify(function () {
                return testButton.activeFocus
            }, 3000, "FloatingPanel did not restore its invoking focus.")

            panel.open = true
            tryVerify(function () {
                return openedCount === 2
            }, 3000)

            const popup = findChild(panel, "n0metry-floating-panel-popup")
            const hostWindow = testScene.Window.window
            verify(popup !== null)
            verify(hostWindow !== null)
            const previousWindowWidth = hostWindow.width
            try {
                hostWindow.width = Math.max(previousWindowWidth, 420)
                tryVerify(function () {
                    return popup.x === 190
                }, 3000, "FloatingPanel must begin at its requested anchor position.")

                hostWindow.width = 250
                tryVerify(function () {
                    return popup.x < 190 && popup.x + popup.width <= popup.parent.width
                }, 3000, "FloatingPanel must recompute its collision bounds after the host window is resized.")
            } finally {
                hostWindow.width = previousWindowWidth
            }

            mouseClick(testButton, Qt.LeftButton)
            tryVerify(function () {
                return closedCount === 2 && !panel.open
            }, 3000, "Outside press did not close FloatingPanel.")
            tryVerify(function () {
                return testButton.activeFocus
            }, 3000, "Outside-close did not restore focus.")
            const ids = n0metryRuntime.sfxDispatcher.events.map(function (entry) {
                return entry.eventId
            })
            verify(ids.indexOf("n0.sfx.floatingPanel.open") >= 0)
            verify(ids.indexOf("n0.sfx.floatingPanel.close") >= 0)
            panel.destroy()
        }

        function test_menuAndMenuItemUseCanonicalLifecycleAndActivation() {
            const menu = menuFactory.createObject(testScene)
            compare(typeof dynamicProperty(menu, "resolvedContentWidth"), "undefined")
            verify(menu !== null)
            compare(dynamicProperty(menu, "contentData").length, 1)
            const menuItem = dynamicProperty(menu, "contentData")[0]
            compare(menuItem.text, "Pin")
            compare(menuItem.shortcut, "Ctrl+K")
            compare(menuItem.checkable, true)
            compare(menuAccessibilityProbe.Accessible.role, Accessible.PopupMenu)
            compare(menuItem.Accessible.role, Accessible.MenuItem)
            compare(menuItem.Accessible.name, "Pin")
            compare(menuItem.Accessible.checkable, true)
            compare(menuItem.Accessible.checked, false)

            menuItem.checked = true
            compare(n0metryRuntime.sfxDispatcher.events.length, 0)
            menuItem.checked = false
            compare(n0metryRuntime.sfxDispatcher.events.length, 0)

            let openedCount = 0
            let closedCount = 0
            connectDynamicSignal(menu, "opened", function () {
                ++openedCount
            })
            connectDynamicSignal(menu, "closed", function () {
                ++closedCount
            })
            invokeDynamicMethod(menu, "open")
            tryVerify(function () {
                return openedCount === 1 && menuItem.visible && menuItem.width > 0 && menuItem.height > 0
            }, 3000, "MenuItem geometry after open: opened=" + openedCount + ", visible=" + menuItem.visible + ", width=" + menuItem.width + ", height=" + menuItem.height + ", implicitWidth=" + menuItem.implicitWidth + ", implicitHeight=" + menuItem.implicitHeight + ", menuWidth=" + dynamicProperty(menu, "resolvedContentWidth"))
            mouseClick(menuItem, Qt.LeftButton)
            tryCompare(menuItem, "checked", true, 3000)
            tryVerify(function () {
                return closedCount === 1
            }, 3000)

            const ids = n0metryRuntime.sfxDispatcher.events.map(function (entry) {
                return entry.eventId
            })
            verify(ids.indexOf("n0.sfx.menu.open") >= 0)
            verify(ids.indexOf("n0.sfx.menuItem.activate") >= 0)
            verify(ids.indexOf("n0.sfx.menuItem.check") >= 0)
            verify(ids.indexOf("n0.sfx.menu.close") >= 0)
            menu.destroy()
        }

        function test_menuKeyboardNavigationAndEscapeDismissal() {
            const menu = navigableMenuFactory.createObject(testScene)
            verify(menu !== null)
            let openedCount = 0
            let closedCount = 0
            menu.opened.connect(function () {
                ++openedCount
            })
            menu.closed.connect(function () {
                ++closedCount
            })
            try {
                compare(menu.contentData.length, 3)
                testButton.forceActiveFocus()
                menu.open()
                tryVerify(function () {
                    return openedCount === 1 && menu.contentData[0].visible
                }, 3000, "Menu did not open its first item.")
                tryVerify(function () {
                    return menu.Accessible.focused
                }, 3000, "Menu did not expose focused state.")

                keyClick(Qt.Key_End)
                tryVerify(function () {
                    return menu.contentData[2].highlighted
                }, 3000, "End must move the active MenuItem to the last item; currentIndex=" + menu.contentData[0].menu.currentIndex)

                keyClick(Qt.Key_Home)
                tryVerify(function () {
                    return menu.contentData[0].highlighted
                }, 3000, "Home must move the active MenuItem to the first item; currentIndex=" + menu.contentData[0].menu.currentIndex)

                keyClick(Qt.Key_Down)
                tryVerify(function () {
                    return menu.contentData[1].highlighted
                }, 3000, "Down must advance the active MenuItem; currentIndex=" + menu.contentData[0].menu.currentIndex)

                keyClick(Qt.Key_Up)
                tryVerify(function () {
                    return menu.contentData[0].highlighted
                }, 3000, "Up must move the active MenuItem to the preceding enabled item.")

                keyClick(Qt.Key_Return)
                tryVerify(function () {
                    return dynamicProperty(menu.contentData[0], "activationCount") === 1 && closedCount === 1
                }, 3000, "Enter must activate the current MenuItem and close the Menu.")
                tryVerify(function () {
                    return testButton.activeFocus
                }, 3000, "Enter activation must restore focus to the invoking item.")

                menu.open()
                tryVerify(function () {
                    return openedCount === 2 && menu.contentData[0].highlighted
                }, 3000, "Menu must reopen with its first item active.")
                keyClick(Qt.Key_Down)
                tryVerify(function () {
                    return menu.contentData[1].highlighted
                }, 3000)
                keyClick(Qt.Key_Space)
                tryVerify(function () {
                    return dynamicProperty(menu.contentData[1], "activationCount") === 1 && closedCount === 2
                }, 3000, "Space must activate the checkable MenuItem and close the Menu.")
                compare(menu.contentData[1].checked, true)

                menu.open()
                tryVerify(function () {
                    return openedCount === 3
                }, 3000)
                keyClick(Qt.Key_Escape)
                tryVerify(function () {
                    return closedCount === 3
                }, 3000, "Escape must dismiss the Menu.")
                tryVerify(function () {
                    return testButton.activeFocus
                }, 3000, "Escape dismissal must restore focus to the invoking item.")
            } finally {
                invokeDynamicMethod(menu, "close")
                menu.destroy()
            }
        }

        function test_geometryFacadeIsExportedFromTheStableModule() {
            tryVerify(function () {
                return geometryFacade.providerReady && geometryFacade.geometryValid
            }, 3000, geometryFacade.diagnostic)
            verify(geometryFacade.outerPathData.length > 0)
        }

        function test_layoutTypesNegotiateChildrenWithoutProviderImports() {
            verify(rowLayout.contentData.length >= 2)
            compare(rowLayout.spacing, 4)
            compare(columnLayout.spacing, 4)
            compare(typeof dynamicProperty(columnLayout, "layoutDirection"), "undefined")
            compare(gridLayout.columns, 2)
            compare(typeof dynamicProperty(gridLayout, "layoutDirection"), "undefined")
            verify(typeof rowLayout["layoutDirection"] === "number")
            compare(gridLayout.rowSpacing, 4)
            compare(gridLayout.columnSpacing, 6)
            gridLayout.columns = 0
            compare(gridLayout.columns, 1)
            gridLayout.columns = 2
            verify(columnLayout.contentData.length >= 2)
            compare(gridLayout.columns, 2)
            verify(flowLayout.implicitWidth > 0)
            verify(flowLayout.implicitHeight >= 44)

            tryVerify(function () {
                return rowLayout.contentData[0].width > 0 && columnLayout.contentData[0].height > 0 && gridLayout.contentData[0].width > 0
            }, 3000)

            verify(scrollRegion.contentWidth >= scrollRegion.width)
            verify(scrollRegion.contentHeight >= scrollRegion.height)
            verify(scrollRegion.contentWidth >= 240)
            verify(scrollRegion.contentHeight >= 120)
            compare(scrollRegion.interactive, true)

            const scrollViewport = findChild(scrollRegion, "n0metry-scroll-region-viewport")
            verify(scrollViewport !== null)
            scrollRegion.interactive = false
            scrollRegion.contentY = 18
            fuzzyCompare(scrollRegion.contentY, 18, 0.001)
            scrollViewport.forceActiveFocus()
            keyClick(Qt.Key_End)
            tryVerify(function () {
                return scrollRegion.contentY >= scrollRegion.contentHeight - scrollRegion.height - 0.001
            }, 1000, "Keyboard scrolling must remain available when pointer interaction is disabled.")
            scrollRegion.horizontalScrollingEnabled = true
            scrollRegion.contentX = 0
            scrollViewport.forceActiveFocus()
            keyClick(Qt.Key_Right)
            tryVerify(function () {
                return scrollRegion.contentX > 0
            }, 1000, "Horizontal keyboard scrolling must update the public contentX position.")
        }

        function test_surfaceContainerPaddingUsesSharedRoleAndGlobalContext() {
            const previousContext = n0metryRuntime.globalContext
            const created = []
            let surface
            let dialogSurface
            let sidebarSurface
            let floatingSurface

            try {
                n0metryRuntime.globalContext = {
                    "ui.scale": 125,
                    "text.scale": 100,
                    "density.mode": "spacious"
                }

                surface = surfaceFactory.createObject(testScene, {
                    visible: false
                })
                dialogSurface = dialogSurfaceFactory.createObject(testScene, {
                    visible: false
                })
                sidebarSurface = sidebarSurfaceFactory.createObject(testScene, {
                    visible: false
                })
                floatingSurface = floatingPanelSurfaceFactory.createObject(testScene, {
                    visible: false
                })
                created.push(surface, dialogSurface, sidebarSurface, floatingSurface)

                for (let i = 0; i < created.length; ++i)
                    verify(created[i] !== null)

                compare(dynamicProperty(surface, "padding"), 16)
                compare(dynamicProperty(dialogSurface, "padding"), 16)
                compare(dynamicProperty(sidebarSurface, "padding"), 16)
                compare(dynamicProperty(floatingSurface, "padding"), 16)

                const surfaceContent = findChild(surface, "n0metry-surface-content")
                const dialogContent = findChild(dialogSurface, "n0metry-dialog-surface-content")
                const sidebarContent = findChild(sidebarSurface, "n0metry-sidebar-surface-content")
                const floatingContent = findChild(floatingSurface, "n0metry-floating-panel-surface-content")

                verify(surfaceContent !== null)
                verify(dialogContent !== null)
                verify(sidebarContent !== null)
                verify(floatingContent !== null)

                function margins(item) {
                    const anchors = dynamicProperty(item, "anchors")
                    return {
                        left: dynamicProperty(anchors, "leftMargin"),
                        right: dynamicProperty(anchors, "rightMargin"),
                        top: dynamicProperty(anchors, "topMargin"),
                        bottom: dynamicProperty(anchors, "bottomMargin")
                    }
                }

                const contents = [surfaceContent, dialogContent, sidebarContent, floatingContent]
                for (let i = 0; i < contents.length; ++i) {
                    const inset = margins(contents[i])
                    fuzzyCompare(inset.left, 22.5, 0.001)
                    fuzzyCompare(inset.right, 22.5, 0.001)
                    fuzzyCompare(inset.top, 22.5, 0.001)
                    fuzzyCompare(inset.bottom, 22.5, 0.001)
                }

                setDynamicProperty(surface, "padding", 8)
                setDynamicProperty(surface, "leftPadding", 4)
                const overriddenInsets = margins(surfaceContent)
                fuzzyCompare(overriddenInsets.left, 5.625, 0.001)
                fuzzyCompare(overriddenInsets.right, 11.25, 0.001)
                fuzzyCompare(overriddenInsets.top, 11.25, 0.001)
                fuzzyCompare(overriddenInsets.bottom, 11.25, 0.001)
            } finally {
                n0metryRuntime.globalContext = previousContext
                for (let i = 0; i < created.length; ++i) {
                    if (created[i])
                        created[i].destroy()
                }
            }
        }

        function test_surfacePrimitiveUsesClosedCanonicalRoleAndProviderFactory() {
            compare(standaloneSurface.role, "n0.surface.background.panel")
            verify(standaloneSurface.roleValid)
            tryVerify(function () {
                return standaloneSurface.providerReady
            }, 5000, standaloneSurface.diagnostic)

            verify(standaloneSurface.implicitWidth > 0)
            verify(standaloneSurface.implicitHeight > 0)
            compare(dialogSurface.surfaceRole, "n0.surface.overlay.modal")
            compare(sidebarSurface.surfaceRole, "n0.surface.background.panel")
            compare(floatingSurface.surfaceRole, "n0.surface.overlay.popover")
        }

        function test_dividerRestrictsItsSurfaceRoleVocabulary() {
            const horizontal = dividerFactory.createObject(standaloneSurface, {
                orientation: Primitives.Divider.Horizontal,
                role: "n0.surface.frame.subtle",
                inset: 6
            })
            verify(horizontal !== null)
            const horizontalRegion = findChild(horizontal, "n0metry-divider-surface-region")
            verify(horizontalRegion !== null)
            verify(dynamicProperty(horizontalRegion, "roleValid"))
            compare(dynamicProperty(dynamicProperty(horizontalRegion, "anchors"), "leftMargin"), dynamicProperty(dynamicProperty(horizontalRegion, "anchors"), "rightMargin"))
            compare(typeof dynamicProperty(horizontal, "roleValid"), "undefined")
            compare(typeof dynamicProperty(horizontal, "providerThickness"), "undefined")
            compare(typeof dynamicProperty(horizontal, "runtime"), "undefined")
            compare(dynamicProperty(horizontal, "orientation"), Primitives.Divider.Horizontal)
            compare(dynamicProperty(horizontal, "role"), "n0.surface.frame.subtle")

            setDynamicProperty(horizontal, "role", "n0.surface.background.canvas")
            verify(!dynamicProperty(horizontalRegion, "roleValid"))
            horizontal.destroy()

            const vertical = dividerFactory.createObject(standaloneSurface, {
                orientation: Primitives.Divider.Vertical,
                role: "n0.surface.frame.strong"
            })
            verify(vertical !== null)
            const verticalRegion = findChild(vertical, "n0metry-divider-surface-region")
            verify(verticalRegion !== null)
            verify(verticalRegion.roleValid)
            compare(dynamicProperty(vertical, "orientation"), Primitives.Divider.Vertical)
            vertical.destroy()
        }
    }
}
