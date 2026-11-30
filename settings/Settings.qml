import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import qs.common
import qs.common.widgets
import qs.services

ApplicationWindow {
    id: root

    width: Screen.width * 0.7
    height: Screen.height * 0.7
    minimumWidth: 600
    minimumHeight: 500
    visible: Global.states.settingsOpen
    title: "Chaos Settings"
    onClosing: Global.states.settingsOpen = false
    Component.onCompleted: pagesStack.forceActiveFocus()
    color: Config.options.appearance.opacity <= 0 ? "transparent" :
           Qt.alpha(Appearance.colors.m3background, Config.options.appearance.opacity / 100.0)

    enum Breakpoint { // Material Design 3 Breakpoints
        Compact, // Phone in portrait
        Medium, // Tablet in portrait / Foldable in portrait (unfolded)
        Expanded, // Phone in landscape / Tablet in landscape / Foldable in landscape (unfolded) / Desktop
        Large, // Desktop / Fullscreen-ish 16:9 display
        ExtraLarge // Ultrawide display
    }

    readonly property int currentBreakpoint: {
        let width = root.width
        if (width < 700)  return Settings.Breakpoint.Compact // Larger than 600 because I'm stupid and can't do 600 without breaking things yet :)
        if (width < 840)  return Settings.Breakpoint.Medium
        if (width < 1200) return Settings.Breakpoint.Expanded
        if (width < 1600) return Settings.Breakpoint.Large
        return Settings.Breakpoint.ExtraLarge
    }

    readonly property bool isCompact:    currentBreakpoint === Settings.Breakpoint.Compact
    readonly property bool isMedium:     currentBreakpoint === Settings.Breakpoint.Medium
    readonly property bool isExpanded:   currentBreakpoint === Settings.Breakpoint.Expanded
    readonly property bool isLarge:      currentBreakpoint === Settings.Breakpoint.Large
    readonly property bool isExtraLarge: currentBreakpoint === Settings.Breakpoint.ExtraLarge

    property int currentPage: 0
    property var pages: [
        { name: "Network",   icon: Network.materialSymbol, component: "pages/NetworkConfig.qml" },
        { name: "Wallpaper", icon: "wallpaper_slideshow",  component: "pages/WallpaperConfig.qml" },
        { name: "Display",   icon: "display_settings",     component: "pages/DisplayConfig.qml" },
        { name: "Bar",       icon: "toast",                component: "pages/BarConfig.qml" },
        { name: "System",    icon: "tune",                 component: "pages/SystemConfig.qml" },
        { name: "About",     icon: "info",                 component: "pages/About.qml" }
    ]

    property int pageActiveScrollY: 0
    property bool pageIsScrolled: pageActiveScrollY > 0

    Item {
        id: mainContent
        anchors.fill: parent

        Keys.onPressed: (event) => {
            if (event.modifiers === Qt.ControlModifier) {
                if (event.key === Qt.Key_PageDown) {
                    root.currentPage = Math.min(root.currentPage + 1, root.pages.length - 1)
                    event.accepted = true;
                }
                else if (event.key === Qt.Key_PageUp) {
                    root.currentPage = Math.max(root.currentPage - 1, 0)
                    event.accepted = true;
                }
                else if (event.key === Qt.Key_Tab) {
                    root.currentPage = (root.currentPage + 1) % root.pages.length;
                    event.accepted = true;
                }
                else if (event.key === Qt.Key_Backtab) {
                    root.currentPage = (root.currentPage - 1 + root.pages.length) % root.pages.length;
                    event.accepted = true;
                }
            }
        }

        Shortcut {
            sequence: "Alt+Up"
            onActivated: root.currentPage = (root.currentPage - 1 + root.pages.length) % root.pages.length;
        }

        Shortcut {
            sequence: "Alt+Down"
            onActivated: root.currentPage = (root.currentPage + 1) % root.pages.length
        }

        Shortcut {
            sequences: ["Alt+Left", "Escape"]
            enabled: backButton.visible && root.currentPage > 0
            onActivated: backButton.animateClick()
        }

        Shortcut {
            sequence: "Ctrl+B"
            onActivated: navRail.isExpanded = !navRail.isExpanded
            autoRepeat: false
        }

        Item {
            id: headerArea
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.topMargin: 20
            anchors.leftMargin: isCompact ? 30 : navRail.width + 40
            anchors.rightMargin: 20
            height: header.implicitHeight + 20
            z: 10

            Behavior on anchors.leftMargin { animation: Appearance.animation.elementResize.numberAnimation.createObject(this) }

            Item {
                id: headerWrapper
                width: root.pageIsScrolled ? Math.min(parent.width, 800) : Math.min(parent.width, 1800)
                height: header.height + (root.pageIsScrolled ? 12 : 0)
                anchors.horizontalCenter: parent.horizontalCenter

                Behavior on width { animation: Appearance.animation.elementResize.numberAnimation.createObject(this) }
                Behavior on height { animation: Appearance.animation.elementResize.numberAnimation.createObject(this) }

                Rectangle {
                    id: headerBackground
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.fill: parent
                    border.width: Config.options.appearance.showBorder ? 1 : 0
                    border.color: Appearance.colors.m3outlineVariant
                    color: Appearance.colors.m3surfaceContainer
                    radius: Appearance.rounding.small
                    opacity: root.pageIsScrolled ? 0.95 : 0

                    Behavior on opacity  { animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this) }
                }

                ConfigRow {
                    id: header
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: root.pageIsScrolled ? 6 : 0
                    anchors.rightMargin: root.pageIsScrolled ? 6 : 0

                    Behavior on anchors.leftMargin  { animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this) }
                    Behavior on anchors.rightMargin { animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this) }

                    StyledButton {
                        id: backButton
                        visible: true
                        size: StyledButton.Size.M
                        style: StyledButton.Style.Tonal
                        position: 1
                        radius: headerBackground.radius - (header.anchors.leftMargin / 2)
                        buttonIcon: "arrow_back"
                        onReleased: root.currentPage = Math.max(0, root.currentPage - 1)
                        opacity: root.currentPage === 0 ? 0.38 : 1
                    }

                    StyledText {
                        text: root.pages[root.currentPage].name
                        font.pixelSize: Appearance.font.pixelSize.title
                        Layout.alignment: Qt.AlignBaseline
                    }

                    StyledText {
                        text: "[CHA_OS] :: settings // " + "page_0" + (root.currentPage+1)
                        color: Appearance.colors.m3secondary
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        Layout.alignment: Qt.AlignBaseline
                    }

                    Item {Layout.fillWidth: true}

                    StyledText {
                        text: ":: " + DeviceService.ramUsedGb.toFixed(5) + " //"
                        color: Appearance.colors.m3secondary
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        Layout.alignment: Qt.AlignBaseline
                    }

                    ProfileCard {shouldShow: isCompact}
                }
            }
        }

        StackLayout { // Pages
            id: pagesStack

            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: isCompact ? 30
                                : navRail.isExpanded ? (navRail.width + 20)
                                : (navRail.width + 40)
            anchors.rightMargin: 20
            currentIndex: root.currentPage
            Behavior on anchors.leftMargin {animation: Appearance.animation.elementResize.numberAnimation.createObject(this)}

            Repeater {
                model: root.pages

                delegate: Flickable {
                    id: flick

                    readonly property bool isActive: StackLayout.isCurrentItem
                    property bool hasLoaded: false

                    onContentYChanged: root.pageActiveScrollY = flick.contentY
                    onIsActiveChanged: if (isActive) hasLoaded = true
                    Component.onCompleted: if (isActive) hasLoaded = true

                    contentWidth: width
                    contentHeight: pageColumn.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    opacity: isActive ? 1 : 0
                    topMargin: isActive ? 0 : 20

                    Behavior on opacity {animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)}
                    Behavior on topMargin {animation: Appearance.animation.elementMove.numberAnimation.createObject(this)}

                    Column {
                        id: pageColumn
                        width: Math.min(flick.width, 1800)
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 5
                        topPadding: header.height + 28
                        bottomPadding: isCompact ? navBar.height + 40 : 16

                        Behavior on bottomPadding {animation: Appearance.animation.elementMove.numberAnimation.createObject(this)}

                        Loader {
                            width: parent.width
                            active: flick.hasLoaded
                            source: modelData.component
                        }

                        ColumnLayout {
                            id: pageFooter

                            StyledText {
                                text: ":: end_of page_0" + (root.currentPage+1) + " //"
                                color: Appearance.colors.m3secondary
                                font.pixelSize: Appearance.font.pixelSize.smaller
                            }
                        }
                    }
                }
            }
        }

        RowLayout { // Bottom Navigation Bar
            id: navBar
            opacity: isCompact ? 1 : 0
            visible: opacity > 0
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 20

            Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.InOutQuad } }

            Rectangle {
                color: Appearance.colors.m3surfaceContainerLowest
                height: navButtons.height + 10
                width: navButtons.width + 10
                radius: Appearance.rounding.verylarge + 5

                StyledButtonGroup {
                    id: navButtons
                    anchors.centerIn:parent
                    model: root.pages
                    buttonSize: StyledButton.Size.XL
                    style: StyledButton.Style.Tonal
                    columns: root.pages.length
                    collapsed: true
                    currentValue: root.currentPage
                    onChoiceSelected: (index) => root.currentPage = index
                }
            }
        }

        Rectangle { // Navigation Rail
            id: navRail
            property bool isExpanded: false
            opacity: !isCompact ? 1 : 0
            visible: opacity > 0
            width: isExpanded ? 220 : 80
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.margins: isExpanded ? 0 : 20
            color: (isExpanded && Config.options.appearance.showBorder) ? Appearance.colors.m3surfaceContainerLowest
                            : (isExpanded && !Config.options.appearance.showBorder) ? Appearance.colors.m3surfaceContainerLow
                            : Appearance.colors.m3surfaceContainer
            border.width: (!isExpanded && Config.options.appearance.showBorder) ? 1 : 0
            border.color: Appearance.colors.m3outlineVariant
            radius: isExpanded ? 0 : Appearance.rounding.small

            Behavior on width {animation: Appearance.animation.elementResize.numberAnimation.createObject(root)}
            Behavior on color {animation: Appearance.animation.elementMoveFast.colorAnimation.createObject(this)}
            Behavior on opacity {animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)}
            Behavior on anchors.margins {animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)}

            Column {
                id: buttonColumn
                anchors.left: parent.left
                anchors.right: parent.right
                spacing: 4
                leftPadding: 16
                rightPadding: 16
                y: 8

                StyledButton {
                    size: StyledButton.Size.L
                    buttonIcon: navRail.isExpanded ? "menu_open" : "menu"
                    //text: navRail.isExpanded ? "Retract" : ""
                    onPressed: navRail.isExpanded = !navRail.isExpanded
                    buttonColor: "transparent"
                    fontColor: Appearance.colors.m3onSurface
                }

                Repeater {
                    model: root.pages
                    delegate: StyledButton {
                        size: StyledButton.Size.L
                        style: isSelected ? StyledButton.Style.Tonal : StyledButton.Style.Text
                        text: navRail.isExpanded ? modelData.name : ""
                        buttonIcon: modelData.icon
                        isSelected: root.currentPage === index
                        onReleased: root.currentPage = index
                        opacity: isSelected ? 1 : 0.8
                        clip: true

                        StyledToolTip {
                            text: modelData.name
                            shown: parent.hovered && !navRail.isExpanded && text !== ""
                        }
                    }
                }
            }

            ProfileCard {
                isExpanded: navRail.isExpanded
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 16
                x: 16
            }
        }

        Rectangle {
            anchors.left: navRail.right
            anchors.top: navRail.top
            anchors.bottom: navRail.bottom
            opacity: (navRail.isExpanded && Config.options.appearance.showBorder) ? 1 : 0
            Behavior on opacity { animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this) }
            color: Appearance.colors.m3outlineVariant
            width: 1
        }
    }
}
