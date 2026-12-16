import QtQuick
import QtQuick.Layouts
import qs.common
import qs.common.widgets
import qs.services

BarItem {
    id: root
    usePadding: true

    GridLayout {
        id: weather
        flow: isVertical ? Grid.TopToBottom : Grid.LeftToRight
        Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
        columnSpacing: 2
        rowSpacing: 0

        MaterialSymbol {
            id: weatherIcon
            text: WeatherService.materialSymbol
            iconSize: Appearance.font.pixelSize.larger
            fill: 1
            animateChange: true
            Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
        }

        GridLayout {
            id: textContainer
            flow: isVertical ? Grid.TopToBottom : Grid.LeftToRight
            Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
            columnSpacing: 0
            rowSpacing: -2

            readonly property bool shouldShow: Config.options.bar.weatherTextMode === "hover" ? root.hovered : true
            opacity: shouldShow ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this) }

            StyledText {
                id: temperature
                text: WeatherService.data.temp
                Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
            }

            StyledText {
                id: unit
                text: WeatherService.data.unit
                font.pixelSize: Appearance.font.pixelSize.smaller
                Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
            }
        }
    }
}
