// BatteryWidget.qml — every battery in one row, drawn the way Apple's Batteries
// widget draws them: one ring per device, the device's glyph inside it, the
// charge under it and the name under that.
//
// The ring is the whole point. A row of arcs is readable at a glance and from
// across the room, which is what a lock screen is for; the numbers underneath
// are there for when the glance is not enough.
//
// Fed by BatteryService, which merges upowerd and BlueZ. This draws whatever it
// is handed and knows nothing about where a battery came from.
import QtQuick
import QtQuick.Shapes
import "."

Item {
    id: root

    implicitWidth:  parent ? parent.width : Theme.notifCardWidth
    implicitHeight: card.implicitHeight

    // Overridable so this stays a pure view: a harness (or a future consumer
    // with its own source) can feed it a list without going through the service.
    property var devices: BatteryService.devices
    readonly property bool hasData: devices.length > 0

    // Nothing to say with no batteries, and staying invisible lets a Column
    // above close the gap instead of leaving a hole where this would be.
    visible: hasData

    // Surface colours, overridable like WeatherWidget's — the notification
    // centre wants a card, the lock screen passes transparents to strip it back
    // to bare content on the wallpaper.
    property color cardColor:   Theme.notifCardBg
    property color borderColor: Theme.notifUnreadBorder

    // Ring geometry, overridable for a denser row. `ringSize` is the outer
    // diameter; the stroke is drawn centred on the arc, so the path radius has
    // to pull in by half of it.
    property int ringSize:    Theme.batteryRingSize
    property int ringStroke:  Theme.batteryRingStroke
    property int columnWidth: Theme.batteryColWidth
    property int cardPad:     Theme.batteryCardPad
    property int boltSize:    Theme.batteryBoltSize

    function tint(d) {
        if (d.charging || d.full) return Theme.green
        if (d.percent <= 15)      return Theme.red
        if (d.percent <= 30)      return Theme.yellow
        return Theme.fg
    }

    Rectangle {
        id: card
        anchors.left:  parent.left
        anchors.right: parent.right
        anchors.top:   parent.top
        implicitHeight: gauges.implicitHeight + root.cardPad * 2

        radius:       Theme.radius
        color:        root.cardColor
        border.color: root.borderColor
        border.width: 1

        // Wraps rather than overflowing: four accessories on a narrow card would
        // otherwise run off the edge. Flow left-aligns whatever it is given, so
        // the width is trimmed to a whole number of columns and the whole block
        // is then centred — otherwise two gauges under a 760px span would hug
        // the left edge.
        Flow {
            id: gauges
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top:              parent.top
            anchors.topMargin:        root.cardPad
            spacing: Theme.batteryGaugeGap

            readonly property int avail: card.width - root.cardPad * 2
            readonly property int perRow: Math.max(1, Math.min(
                root.devices.length,
                Math.floor((avail + spacing) / (root.columnWidth + spacing))))

            width: perRow * root.columnWidth + (perRow - 1) * spacing

            Repeater {
                model: root.devices

                Column {
                    id: gauge
                    width:   root.columnWidth
                    spacing: Theme.batteryLabelGap

                    required property var modelData
                    readonly property color tint: root.tint(modelData)

                    Item {
                        id: dial
                        anchors.horizontalCenter: parent.horizontalCenter
                        width:  root.ringSize
                        height: root.ringSize

                        // Animated, so a percentage arriving late (BlueZ polls,
                        // it does not push) sweeps in instead of snapping.
                        property real sweep: Math.max(0, Math.min(100, gauge.modelData.percent)) * 3.6
                        Behavior on sweep {
                            NumberAnimation { duration: Theme.animMed; easing.type: Easing.OutCubic }
                        }

                        Shape {
                            id: ring
                            anchors.fill: parent
                            preferredRendererType: Shape.CurveRenderer

                            readonly property real cx: width / 2
                            readonly property real cy: height / 2
                            readonly property real r:  (width - root.ringStroke) / 2

                            ShapePath {
                                strokeColor: Theme.batteryRingTrack
                                strokeWidth: root.ringStroke
                                fillColor:   "transparent"
                                capStyle:    ShapePath.FlatCap
                                PathAngleArc {
                                    centerX: ring.cx; centerY: ring.cy
                                    radiusX: ring.r;  radiusY: ring.r
                                    startAngle: -90
                                    sweepAngle: 360
                                }
                            }

                            ShapePath {
                                strokeColor: gauge.tint
                                strokeWidth: root.ringStroke
                                fillColor:   "transparent"
                                capStyle:    ShapePath.RoundCap
                                PathAngleArc {
                                    centerX: ring.cx; centerY: ring.cy
                                    radiusX: ring.r;  radiusY: ring.r
                                    startAngle: -90
                                    sweepAngle: dial.sweep
                                }
                                Behavior on strokeColor {
                                    ColorAnimation { duration: Theme.animFast }
                                }
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: gauge.modelData.icon
                            font.family:    Theme.iconFamily
                            font.pixelSize: Math.round(root.ringSize * 0.42)
                            color:          Theme.fg
                        }

                        // Charging bolt, tucked into the ring's lower-right the
                        // way Apple badges a charging accessory.
                        Rectangle {
                            visible: gauge.modelData.charging
                            anchors.right:  parent.right
                            anchors.bottom: parent.bottom
                            width:  root.boltSize
                            height: root.boltSize
                            radius: width / 2
                            color:  Theme.green

                            Text {
                                anchors.centerIn: parent
                                text: ""          // bolt
                                font.family:    Theme.iconFamily
                                font.pixelSize: Math.round(root.boltSize * 0.65)
                                color:          Theme.bgSolid
                            }
                        }
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: gauge.modelData.percent + "%"
                        font.family:    Theme.fontFamily
                        font.pixelSize: Theme.fontSize + 1
                        font.weight:    Font.Medium
                        color:          gauge.tint
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                    }

                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: gauge.modelData.name
                        font.family:    Theme.fontFamily
                        font.pixelSize: Theme.fontSize - 2
                        color:          Theme.fgDim
                        elide:          Text.ElideRight
                        maximumLineCount: 1
                    }
                }
            }
        }
    }
}
