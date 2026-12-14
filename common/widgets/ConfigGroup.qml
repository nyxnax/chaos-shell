import QtQuick
import QtQuick.Layouts
import qs.common

ColumnLayout {
    id: root

    property string title
    property string icon
    property string description
    property string descriptionIcon
    property string footer
    property string footerIcon
    property bool shouldShow: true
    default property alias content: column.data

    Layout.fillWidth: true
    implicitHeight: column.implicitHeight
    visible: opacity > 0

    states: [
        State {
            name: "visible"
            when: root.shouldShow
            PropertyChanges { target: root; opacity: 1.0 }
            PropertyChanges { target: root; Layout.preferredHeight: root.implicitHeight }
        },
        State {
            name: "hidden"
            when: !root.shouldShow
            PropertyChanges { target: root; opacity: 0.0 }
            PropertyChanges { target: root; Layout.preferredHeight: 0 }
        }
    ]

    transitions: [
        Transition {
            from: "hidden"; to: "visible"

            NumberAnimation {
                properties: "Layout.preferredHeight"
                duration: Appearance.animation.elementResize.duration
                easing.type: Appearance.animation.elementResize.type
                easing.bezierCurve: Appearance.animation.elementResize.bezierCurve
            }

            NumberAnimation {
                properties: "opacity"
                duration: Appearance.animation.elementMoveEnter.duration
                easing.type: Appearance.animation.elementMoveEnter.type
                easing.bezierCurve: Appearance.animation.elementMoveEnter.bezierCurve
            }
        },
        Transition {
            from: "visible"; to: "hidden"

            NumberAnimation {
                properties: "Layout.preferredHeight"
                duration: Appearance.animation.elementResize.duration
                easing.type: Appearance.animation.elementResize.type
                easing.bezierCurve: Appearance.animation.elementResize.bezierCurve
            }
            NumberAnimation {
                properties: "opacity"
                duration: Appearance.animation.elementMoveExit.duration
                easing.type: Appearance.animation.elementMoveExit.type
                easing.bezierCurve: Appearance.animation.elementMoveExit.bezierCurve
            }
        }
    ]

    ConfigRow {
        MaterialSymbol {
            text: root.icon
            visible: text !== ""
            color: Appearance.colors.m3onSecondaryContainer
            fill: 1
        }

        StyledText {
            text: root.title
            visible: text !== ""
            color: Appearance.colors.m3onSecondaryContainer
        }
    }

    RowLayout {
        visible: root.descriptionIcon !== "" || root.description !== ""
        MaterialSymbol {
            text: root.descriptionIcon
            color: Appearance.colors.m3onSurfaceVariant
            visible: text !== ""
        }

        StyledText {
            text: root.description
            color: Appearance.colors.m3onSurfaceVariant
            visible: text !== ""
        }
    }

    ColumnLayout {
        id: column
        spacing: 4

        function updatePositions() {
            let items = [];
            for (let i = 0; i < column.children.length; i++) {
                let child = column.children[i];
                if (child.hasOwnProperty("position") && child.visible) {
                    items.push(child);
                }
            }

            let groupHasActiveHover = false;
            for (let i = 0; i < items.length; i++) {
                if (items[i].hovered || items[i].down) {
                    groupHasActiveHover = true;
                    break;
                }
            }

            let virtualIndex = 0;

            for (let i = 0; i < items.length; i++) {
                let child = items[i];
                let isHovered = child.hasOwnProperty("hovered") && child.hovered;
                let isPressed = child.hasOwnProperty("down") && child.down;
                let isMainToggle = child.hasOwnProperty("isMainToggle") && child.isMainToggle;

                if (isMainToggle) {
                    child.position = 3;
                    virtualIndex = 0;
                    child["Layout"]["topMargin"] = 6;
                    child["Layout"]["bottomMargin"] = 6;
                    continue;
                }

                let isFirst = virtualIndex === 0;
                let isLast = (i === items.length - 1) || items[i + 1]?.isMainToggle

                if (isPressed || isHovered || isFirst & isLast) child.position = 3;  // Single
                else if (isFirst) child.position = 1;                                // Top
                else if (isLast) child.position = 2;                                 // Bottom
                else child.position = 0;                                             // Mid
                virtualIndex++;
            }
        }

        Timer {
            id: debounceTimer
            interval: 1
            onTriggered: column.updatePositions()
        }

        onChildrenChanged: {
            for (let i = 0; i < column.children.length; i++) {
                let child = column.children[i];
                if (child.hasOwnProperty("position")) {
                    child.visibleChanged.connect(updatePositions);

                    if (child.hasOwnProperty("hoveredChanged")) {
                        child.hoveredChanged.connect(updatePositions);
                    }

                    if (child.hasOwnProperty("downChanged")) {
                        child.downChanged.connect(updatePositions);
                    }
                }
            }
            debounceTimer.restart()
        }

        Component.onCompleted: debounceTimer.restart()
    }

    RowLayout {
        Layout.topMargin: 6
        visible: root.footerIcon !== "" || root.footer !== ""
        MaterialSymbol {
            text: root.footerIcon
            color: Appearance.colors.m3outline
            visible: text !== ""
        }

        StyledText {
            text: root.footer
            color: Appearance.colors.m3outline
            visible: text !== ""
        }
    }
}
