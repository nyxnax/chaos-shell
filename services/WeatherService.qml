pragma Singleton
pragma ComponentBehavior: Bound

// Credit: modified from end-4

import Quickshell
import Quickshell.Io
import QtQuick

import qs.common

Singleton {
    id: root
    // 10 minute
    readonly property int fetchInterval: Config.options.weather.fetchInterval * 60 * 1000
    readonly property string city: Config.options.weather.city
    readonly property bool useUSCS: Config.options.weather.useUSCS
    property bool gpsActive: Config.options.weather.enableGPS

    onUseUSCSChanged: {
        root.getData();
    }
    onCityChanged: {
        root.getData();
    }
    onGpsActiveChanged: {
        root.getData();
    }

    property var data: ({
        uv: 0,
        humidity: 0,
        sunrise: 0,
        sunset: 0,
        windDir: 0,
        wCode: 0,
        wDesc: "",
        city: 0,
        wind: 0,
        precip: 0,
        visib: 0,
        press: 0,
        temp: 0,
        tempFeelsLike: 0,
        lastRefresh: 0,
        unit: ""
    })

    readonly property string materialSymbol: {
        const c = parseInt(root.data.wCode);
        if (c === 113) return "clear_day";
        if (c === 116) return "partly_cloudy_day";
        if (c === 122) return "cloud";
        if (c <= 143) return "foggy";
        if (c < 326) return "rainy";
        if (c < 386) return "weather_snowy";
        return "thunderstorm";
    }

    function refineData(data) {
        let temp = {};
        temp.uv = data?.current?.uvIndex || 0;
        temp.humidity = (data?.current?.humidity || 0) + "%";
        temp.sunrise = data?.astronomy?.sunrise || "0.0";
        temp.sunset = data?.astronomy?.sunset || "0.0";
        temp.windDir = data?.current?.winddir16Point || "N";
        temp.wCode = data?.current?.weatherCode || "113";
        temp.wDesc = root.getWeatherDescription(temp.wCode);
        temp.city = data?.location?.areaName[0]?.value || "City";
        temp.temp = "";
        temp.tempFeelsLike = "";
        if (root.useUSCS) {
            temp.wind = (data?.current?.windspeedMiles || 0) + " mph";
            temp.precip = (data?.current?.precipInches || 0) + " in";
            temp.visib = (data?.current?.visibilityMiles || 0) + " mi";
            temp.press = (data?.current?.pressureInches || 0) + " inHg";
            temp.temp += (data?.current?.temp_F || 0);
            temp.tempFeelsLike += (data?.current?.FeelsLikeF || 0);
            temp.temp;
            temp.tempFeelsLike;
            temp.unit = "°F";
        } else {
            temp.wind = (data?.current?.windspeedKmph || 0) + " km/h";
            temp.precip = (data?.current?.precipMM || 0) + " mm";
            temp.visib = (data?.current?.visibility || 0) + " km";
            temp.press = (data?.current?.pressure || 0) + " hPa";
            temp.temp += (data?.current?.temp_C || 0);
            temp.tempFeelsLike += (data?.current?.FeelsLikeC || 0);
            temp.temp;
            temp.tempFeelsLike;
            temp.unit = "°C";
        }
        temp.lastRefresh = Time.hour + ":" + Time.minute + " • " + Time.date;
        root.data = temp;
    }

    function getData() {
        let command = "curl -s wttr.in";

        if (!root.gpsActive && root.city.trim() !== "") {
            command += `/${formatCityName(root.city)}`;
        }

        // format as json
        command += "?format=j1";
        command += " | ";
        // only take the current weather, location, asytronmy data
        command += "jq '{current: .current_condition[0], location: .nearest_area[0], astronomy: .weather[0].astronomy[0]}'";
        fetcher.command[2] = command;
        fetcher.running = true;
    }

    function getWeatherDescription(code) {
        const codeInt = parseInt(code);
        const descriptions = {
            "113": "Clear",
            "116": "Partly Cloudy",
            "119": "Cloudy",
            "122": "Overcast",
            "143": "Mist",
            "176": "Patchy Rain",
            "200": "Thundery Outbreaks",
            "248": "Fog",
            "266": "Light Drizzle",
            "296": "Light Rain",
            "302": "Moderate Rain",
            "308": "Heavy Rain",
            "326": "Light Snow",
            "332": "Moderate Snow",
            "338": "Heavy Snow",
            "353": "Light Rain Shower",
            "389": "Heavy Rain with Thunder"
        };

        if (descriptions[code]) {
            return descriptions[code];
        }

        let keys = Object.keys(descriptions).map(Number).sort((a, b) => a - b);
        let bestMatch = keys[0];

        for (let i = 0; i < keys.length; i++) {
            if (codeInt >= keys[i]) {
                bestMatch = keys[i];
            } else {
                break;
            }
        }

        return descriptions[bestMatch.toString()] || "Unknown";
    }

    function formatCityName(cityName) {
        return cityName.trim().split(/\s+/).join('+');
    }

    Process {
        id: fetcher
        command: ["bash", "-c", ""]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.length === 0)
                    return;
                try {
                    const parsedData = JSON.parse(text);
                    root.refineData(parsedData);
                    // console.info(`[ data: ${JSON.stringify(parsedData)}`);
                } catch (e) {
                    console.error(`[Weather Service] ${e.message}`);
                }
            }
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                console.warn(`[Weather Service] fetcher exited with code ${exitCode}`);
            }
        }
    }

    Timer {
        running: true
        repeat: true
        interval: root.fetchInterval
        triggeredOnStart: !root.gpsActive
        onTriggered: root.getData()
    }
}
