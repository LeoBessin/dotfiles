// Bar.qml — one panel window per monitor
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "modules"
import "modules/left"
import "modules/center"
import "modules/right"
import "modules/ai"

PanelWindow {
    id: root

    // Variants injects modelData (the ShellScreen); bind it to PanelWindow.screen
    property var modelData
    screen: modelData

    anchors {
        top:   true
        left:  true
        right: true
    }

    exclusiveZone: Theme.barHeight + 6

    // Layer-shell positioning
    WlrLayershell.layer:    WlrLayer.Top
    WlrLayershell.namespace: "quickshell-bar"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    implicitHeight: Theme.barHeight + 6  // +6 for 3px top + 3px bottom margin
    color:  "transparent"
    surfaceFormat.opaque: false

    // ── Background: blurred + translucent ────────────────────────────────
    Rectangle {
        id: barBg
        anchors.fill: parent
        anchors.margins: 3
        color:        Theme.bg
        radius:       Theme.radius
        border.color: Qt.rgba(0.70, 0.62, 0.86, 0.25)
        border.width: 1
    }

    // ── Three-section layout ─────────────────────────────────────────────

    // LEFT — anchored to left edge
    RowLayout {
        anchors.left:        parent.left
        anchors.leftMargin:  4
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.widgetSpacing

        AiWidget  { barScreen: root.screen }
        TotpWidget { barScreen: root.screen }
        DockerWidget {}
        SystemStats {}
        IdleClock { barWindow: root }
        Weather   { barScreen: root.screen }
    }

    // CENTER — truly centered in the bar regardless of left/right widths
    RowLayout {
        anchors.centerIn: parent
        spacing: Theme.widgetSpacing

        Workspaces   { barScreen: root.screen }
        ActiveWindow { barScreen: root.screen }
    }

    // RIGHT — anchored to right edge
    RowLayout {
        anchors.right:        parent.right
        anchors.rightMargin:  8
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.widgetSpacing

        Updates    {}
        Brightness {}
        Network    {}
        Volume     {}
        Microphone {}
        Tray       {}
        Battery       {}
        Notifications { barScreen: root.screen }
    }
}
