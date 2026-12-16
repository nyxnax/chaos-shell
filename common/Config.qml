pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.common
import qs.common.functions

Singleton {
    id: root

    property string filePath: Directories.shellConfigPath
    property alias options: configOptionsJsonAdapter
    property bool ready: false
    property int readWriteDelay: 50 // milliseconds
    property bool blockWrites: false

    function setNestedValue(nestedKey, value) {
        let keys = nestedKey.split(".");
        let obj = root.options;
        let parents = [obj];

        // Traverse and collect parent objects
        for (let i = 0; i < keys.length - 1; ++i) {
            if (!obj[keys[i]] || typeof obj[keys[i]] !== "object") {
                obj[keys[i]] = {};
            }
            obj = obj[keys[i]];
            if (!obj) {
                console.warn("Config.updateKey: failed to resolve", keys[i])
                return
            }
            parents.push(obj);
        }

        // Convert value to correct type using JSON.parse when safe
        let convertedValue = value;
        if (typeof value === "string") {
            let trimmed = value.trim();
            if (trimmed === "true" || trimmed === "false" || !isNaN(Number(trimmed))) {
                try {
                    convertedValue = JSON.parse(trimmed);
                } catch (e) {
                    convertedValue = value;
                }
            }
        }

        obj[keys[keys.length - 1]] = convertedValue;
    }

    Timer { id: fileReloadTimer; interval: root.readWriteDelay; repeat: false; onTriggered: configFileView.reload() }
    Timer {id: fileWriteTimer; interval: root.readWriteDelay; repeat: false; onTriggered: configFileView.writeAdapter() }

    FileView {
        id: configFileView
        path: root.filePath
        watchChanges: true
        blockWrites: root.blockWrites
        onFileChanged: fileReloadTimer.restart()
        onAdapterUpdated: fileWriteTimer.restart()
        onLoaded: root.ready = true
        onLoadFailed: error => {
            if (error == FileViewError.FileNotFound) {
                writeAdapter();
            }
        }

        JsonAdapter {
            id: configOptionsJsonAdapter

            property JsonObject appearance: JsonObject {
                property bool light: false
                property bool showBorder: true
                property string wallpaper: ""
                property string scheme: "scheme-tonal-spot"
                property int transitionDuration: 1 // Seconds
                property int transitionFPS: 120
                property string transitionType: "grow" // Options: grow, outer, any, wipe, wave, etc.
                property int fontScale : 100
                property int displayScale : 100
                property int opacity: 100
                property int rounding: 100
                property bool showScreenRounding: false

                property JsonObject fonts: JsonObject {
                    property string main: "Google Sans Flex"
                    property string numbers: "Google Sans Flex"
                    property string title: "Google Sans Flex"
                    property string iconNerd: "JetBrains Mono NF"
                    property string monospace: "JetBrains Mono NF"
                    property string reading: "Readex Pro"
                    property string expressive: "Space Grotesk"
                }
            }

            property JsonObject osd: JsonObject {
                property bool enable: true
                property bool showPercent: false
                property bool showDots: false
                property bool draggable: false
            }

            property JsonObject bar: JsonObject {
                //property bool bottom: true
                property string position: "top"
                property bool enablePerDisplayPosition: true
                property bool enablePerDisplayWidgets: true

                property bool showBackground: true
                property bool autoHide: false
                property bool transparentOnEmptyWorkspace: false

                property string chaosCommand: ""
                property string chaosIcon: "apps"
                property bool chaosAccent: true

                property string clockMode: "both" // both | time | date
                property string clockDateMode: "always" // always | hover

                property string weatherTextMode: "always" // always | hover

                property bool showWindowIcon: true
                property string windowTitleIconMode: "app" //  always | app | none
                property string windowTitleTextMode: "both" // both | title | class | none

                property bool workspaceIcons: true
                property int workspaceMinPerMonitor: 3
                property int workspaceMaxPerMonitor: 10

                property bool showCoverArt: false
                property bool showMediaControl: true
                property string mediaTextMode: "both" // none | both | title

                property bool showBluetoothSymbol: true
                property bool hideBluetoothSymbolWhenDisabled: true

                property string hardwareStatIndicators: "both" // both | cpu | ram | none
                property bool showRamUsage: true
                property bool showRamUsageOnHover: true
                property bool showSystemStatsPercentOnHover: true

                property string networkSpeedIndicators: "both" // both | download | upload | none
                property string networkSpeedValues: "hover" // hover | always | none
                property bool hideNetworkSpeedWhenZero: false
                property bool showNetworkSpeedOnHover: true

                property bool showSinkSymbol: true
                property bool showSinkOnVolumeChanged: true
                property bool showSinkPercent: true
                property bool showSinkPercentOnHover: true

                property bool showBatteryPercentage: true
                property bool hideBatteryWhenPlugged: false
                property bool hideBatteryWhenFull: false
            }

            property JsonObject battery: JsonObject {
                property bool automaticSuspend: true
                property bool sounds: true
                property int low: 20
                property int critical: 10
                property int full: 100
                property int suspend: 3
            }
            property JsonObject sounds: JsonObject {
                property string theme: "freedesktop"
            }
            property JsonObject audio: JsonObject {
                property JsonObject protection: JsonObject {
                    property bool enable: false
                    property real maxAllowedIncrease: 10
                    property real maxAllowed: 99
                }
            }
            property JsonObject system: JsonObject {
                property JsonObject profile: JsonObject {
                    property bool usePicture: false
                    property string picture: `${Directories.home}/.face`
                    property string icon: "moon_stars"
                }
            }
            property JsonObject weather: JsonObject {
                property int fetchInterval: 10 // minutes
                property string city: "" // when enableGPS is false
                property bool enableGPS: true // gps based location
                property bool useUSCS: false // Instead of metric (SI) units
            }
        }
    }
}
