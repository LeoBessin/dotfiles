// left/Weather.qml — compact current-conditions pill next to the clock:
// a full-height condition glyph beside a temperature / summary column.
import QtQuick
import QtQuick.Layouts
import ".."

BarWidget {
    id: root

    property var barScreen

    // Left click opens the notification center, which has the full forecast card.
    onClicked:      NotifService.toggleCenter(barScreen)
    // Right click forces a refresh.
    onRightClicked: WeatherService.refresh()

    content: RowLayout {
        spacing: 5

        Text {
            text: WeatherService.ready
                  ? WeatherService.codeIcon(WeatherService.code, WeatherService.isDay)
                  : WeatherService.offlineIcon
            font.family:    Theme.iconFamily
            // Slightly shorter than the two text rows beside it.
            font.pixelSize: Theme.barHeight - 14
            color: root.hovered ? Theme.accent : Theme.fgDim
            Behavior on color { ColorAnimation { duration: Theme.animFast } }
        }

        ColumnLayout {
            spacing: -2

            Text {
                text: WeatherService.ready ? Math.round(WeatherService.temp) + WeatherService.unit
                      : "--°"
                font.family:    Theme.fontFamily
                font.pixelSize: Theme.fontSize - 1
                font.weight:    Font.Medium
                // Dim when the data is old, like the card's stale indicator.
                color: WeatherService.stale ? Theme.fgDim : Theme.fg
            }

            Text {
                text: WeatherService.ready
                      ? WeatherService.codeLabel(WeatherService.code)
                      : WeatherService.loading ? "Loading…" : "Unavailable"
                font.family:    Theme.fontFamily
                font.pixelSize: Theme.fontSize - 3
                color: Theme.fgDim
            }
        }
    }
}
