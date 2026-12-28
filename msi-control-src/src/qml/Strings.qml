pragma Singleton
import QtQuick

QtObject {
    // Shared punctuation and units
    readonly property string dash: qsTr("-")
    readonly property string offState: qsTr("Off")
    readonly property string percentSymbol: qsTr("%")
    readonly property string celsiusUnit: qsTr("°C")
    readonly property string rpmUnit: qsTr("rpm")
    readonly property string minusSign: qsTr("−")
    readonly property string plusSign: qsTr("+")

    // App frame and navigation
    readonly property string appName: qsTr("MSI Control")
    readonly property string brandMark: qsTr("MSI\nCONTROL")
    readonly property string tagline: qsTr("SPEED / TEMPS")
    readonly property string navOverview: qsTr("Overview")
    readonly property string navBattery: qsTr("Battery")
    readonly property string navFan: qsTr("Fan control")
    readonly property string navKeyboard: qsTr("Keyboard")
    readonly property string navAbout: qsTr("About")
    readonly property var navLabels: [navOverview, navBattery, navFan, navKeyboard, navAbout]
    readonly property string eyebrowOverview: qsTr("LIVE READINGS")
    readonly property string eyebrowBattery: qsTr("BATTERY / POWER")
    readonly property string eyebrowFan: qsTr("FAN SPEED / CURVE")
    readonly property string eyebrowKeyboard: qsTr("KEYBOARD LIGHT")
    readonly property string eyebrowAbout: qsTr("ABOUT THIS APP")
    readonly property var pageEyebrows: [eyebrowOverview, eyebrowBattery, eyebrowFan,
                                         eyebrowKeyboard, eyebrowAbout]

    // Connection state
    readonly property string connected: qsTr("Connected")
    readonly property string notConnected: qsTr("Not connected")
    readonly property string connectedTooltip: qsTr("The app is connected to the laptop's controls.")
    readonly property string notConnectedTooltip: qsTr("The app cannot find supported laptop controls.")
    readonly property string unsupported: qsTr("Not supported on this device.")

    // Number and date formatting
    function percent(value) { return qsTr("%1%").arg(value) }
    function temperature(value) { return qsTr("%1°C").arg(value) }
    function temperatureBelow(value) { return qsTr("<%1°C").arg(value) }
    function rpm(value) { return qsTr("%1 rpm").arg(value) }
    function batteryLimitMarker(value) { return qsTr("Limit %1%").arg(value) }

    readonly property var shortMonths: [qsTr("Jan"), qsTr("Feb"), qsTr("Mar"), qsTr("Apr"),
                                        qsTr("May"), qsTr("Jun"), qsTr("Jul"), qsTr("Aug"),
                                        qsTr("Sep"), qsTr("Oct"), qsTr("Nov"), qsTr("Dec")]

    function formatDate(value) {
        if (!value || value.length === 0)
            return dash
        const match = /^(\d{4})-(\d{2})-(\d{2})/.exec(value)
        if (!match)
            return value
        const month = parseInt(match[2], 10) - 1
        if (month < 0 || month > 11)
            return value
        return qsTr("%1 %2 %3").arg(parseInt(match[3], 10))
                              .arg(shortMonths[month])
                              .arg(match[1])
    }

    // Overview
    readonly property string statCpuTemp: qsTr("Processor temp")
    readonly property string statGpuTemp: qsTr("Graphics temp")
    readonly property string statCpuFan: qsTr("Processor fan")
    readonly property string statGpuFan: qsTr("Graphics fan")
    readonly property string statBattery: qsTr("Battery")
    readonly property string powerModeSection: qsTr("Power mode")
    readonly property string powerModePerformance: qsTr("Performance")
    readonly property string powerModeBalanced: qsTr("Balanced")
    readonly property string powerModeSilent: qsTr("Silent")
    readonly property string powerModeSuperBattery: qsTr("Super battery")
    readonly property var powerModes: [powerModePerformance, powerModeBalanced,
                                       powerModeSilent, powerModeSuperBattery]

    function powerModeHint(index) {
        switch (index) {
        case 0:
            return qsTr("Full speed; it may get hot and loud.")
        case 1:
            return qsTr("Balances speed, noise and battery life.")
        case 2:
            return qsTr("Lowers fan noise for quiet work.")
        case 3:
            return qsTr("Limits speed to save battery.")
        default:
            return qsTr("Not available on this device.")
        }
    }

    readonly property string fanModeLabel: qsTr("Fan mode")
    readonly property string fanModeCustom: qsTr("Custom curve")
    readonly property string fanModeAutomatic: qsTr("Automatic")
    readonly property string coolerBoostLabel: qsTr("Cooler Boost")
    readonly property string coolerBoostDetail: qsTr("Runs the fans at full speed and can be very loud.")
    readonly property string overviewFootnote: qsTr("Power mode and fan changes apply right away.")
    readonly property string quickTogglesSection: qsTr("Quick toggles")
    readonly property string cameraLabel: qsTr("Camera")
    readonly property string cameraDetail: qsTr("Turns the built-in camera on or off.")
    readonly property string usbShareLabel: qsTr("USB power share")
    readonly property string usbShareDetail: qsTr("Keeps USB ports powered so you can charge other devices.")
    readonly property string fnSwapLabel: qsTr("Fn / Super key swap")
    readonly property string fnSwapDetail: qsTr("Swaps the Fn and Super keys.")

    // Battery
    readonly property string statBatteryCharge: qsTr("Battery charge")
    readonly property string statChargeLimit: qsTr("Charge limit")
    readonly property string chargeLimitSection: qsTr("Charge limit")
    readonly property string chargeLimitDetail: qsTr("Stops charging when the battery reaches this level.")
    readonly property string batteryPreset100: qsTr("100%")
    readonly property string batteryPreset80: qsTr("80%")
    readonly property string batteryPreset60: qsTr("60%")
    readonly property string batteryPresetCustom: qsTr("Custom")
    readonly property var batteryPresets: [batteryPreset100, batteryPreset80,
                                           batteryPreset60, batteryPresetCustom]
    readonly property string automaticModesTitle: qsTr("Automatic power modes")
    readonly property string autoModeLabel: qsTr("Switch mode automatically")
    readonly property string autoModeDetail: qsTr("Changes the power mode when you plug in or unplug.")
    readonly property string systemModeLabel: qsTr("Match system power mode")
    readonly property string systemModeDetail: qsTr("Uses the power mode chosen in your system settings.")
    readonly property string onBatterySection: qsTr("On battery")
    readonly property string pluggedInSection: qsTr("When plugged in")
    readonly property string enableAutoCaption: qsTr("Turn on an automatic mode to choose a power mode.")
    readonly property string autoPlugCaption: qsTr("The power mode changes when you plug in or unplug.")
    readonly property string autoSystemCaption: qsTr("The power mode follows your system setting.")
    readonly property string autoBlockedBySystem: qsTr("Turn off 'Match system power mode' to use this.")
    readonly property string systemBlockedByAuto: qsTr("Turn off 'Switch mode automatically' to use this.")

    // Fan control
    readonly property string fanCurveLabel: qsTr("Use custom fan curve")
    readonly property string fanCurveDetail: qsTr("Set your own fan speeds; it can get hotter or louder.")
    readonly property string fanCurveReset: qsTr("Reset")
    readonly property string fanCurveApply: qsTr("Apply changes")
    readonly property string fanCpuTab: qsTr("Processor fan")
    readonly property string fanGpuTab: qsTr("Graphics fan")
    readonly property string fanUnavailable: qsTr("Graphics fan is unavailable.")
    readonly property string fanEditTip: qsTr("Turn on the custom fan curve to edit speeds.")

    function fanModeSummary(advanced) {
        return qsTr("Fan mode · %1").arg(advanced ? fanModeCustom : fanModeAutomatic)
    }

    // Keyboard
    readonly property string kbBrightnessSection: qsTr("Brightness")
    readonly property string kbModeSection: qsTr("Mode")
    readonly property string kbModeAlwaysOn: qsTr("Always on")
    readonly property string kbModeAutoOff: qsTr("Off after 10s")
    readonly property var kbModes: [kbModeAlwaysOn, kbModeAutoOff]
    readonly property string kbPreviewSection: qsTr("Keyboard light preview")
    readonly property string kbTurnOnNote: qsTr("Turn on the backlight to change this setting.")
    readonly property string kbUnsupported: qsTr("Keyboard lighting is not available on this device.")
    readonly property string kbStatusSection: qsTr("Connection status")
    readonly property string kbStatusFull: qsTr("Full\ncontrol")
    readonly property string kbStatusBasic: qsTr("Basic\ncontrol")
    readonly property string kbStatusDescription: qsTr("This app changes fan, battery and temperature settings through your laptop's firmware.")

    function keyboardLevelLabel(level, count) {
        if (count === 4) {
            switch (level) {
            case 0: return qsTr("Off")
            case 1: return qsTr("Low")
            case 2: return qsTr("Medium")
            case 3: return qsTr("High")
            }
        }
        return level <= 0 ? qsTr("Off") : qsTr("Level %1").arg(level)
    }

    function firmwareVersionLine(value) {
        return value.length > 0 ? qsTr("Firmware %1").arg(value) : qsTr("Firmware -")
    }

    function firmwareDateLine(value) {
        return qsTr("Firmware date: %1").arg(formatDate(value))
    }

    // Temperature history
    readonly property string thermalHistoryTitle: qsTr("Temperature history")
    readonly property string collectingData: qsTr("Collecting data...")
    readonly property string sixtySecondsAgo: qsTr("60 seconds ago")
    readonly property string now: qsTr("Now")

    function cpuTempLegend(value) {
        return value >= 0 ? qsTr("Processor %1°C").arg(value) : qsTr("Processor —")
    }

    function gpuTempLegend(available, value) {
        if (!available)
            return qsTr("Graphics —")
        if (value <= 0)
            return qsTr("Graphics off")
        return qsTr("Graphics %1°C").arg(value)
    }

    // About
    readonly property string aboutHeadline: qsTr("Control cooling, battery charging and keyboard lighting on your MSI laptop.")
    readonly property string aboutSubtitle: qsTr("Changes supported settings through your laptop's firmware.")
    readonly property string versionApp: qsTr("App version")
    readonly property string versionFirmware: qsTr("Firmware version")
    readonly property string versionBuild: qsTr("Firmware date")
    readonly property string versionConnection: qsTr("Connection")
    readonly property string copyLabel: qsTr("Copy")
    readonly property string copiedLabel: qsTr("Copied")
    readonly property string refreshLabel: qsTr("Refresh data")
    readonly property string quitLabel: qsTr("Quit app")
    readonly property string aboutFootnote: qsTr("Does not change system startup settings.")

    function toastMessage(title, fallback) {
        if (title === "Auto profiles")
            return qsTr("Couldn't turn on automatic power modes. Make sure the system power service is installed and running, then try again.")
        if (title === "Power Profiles")
            return qsTr("Couldn't turn on the system power mode. Make sure the system power service is installed and running, then try again.")
        return fallback
    }

    function versionClipboard(appVersion, firmwareVersion, firmwareBuild, isConnected) {
        const firmware = firmwareVersion.length > 0 ? firmwareVersion : dash
        const connection = isConnected ? connected : notConnected
        return qsTr("App version: %1").arg(appVersion) + "\n"
             + qsTr("Firmware version: %1").arg(firmware) + "\n"
             + qsTr("Firmware date: %1").arg(formatDate(firmwareBuild)) + "\n"
             + qsTr("Connection: %1").arg(connection)
    }

    // Component gallery (developer showcase)
    readonly property string galleryBrand: qsTr("COMPONENT\nGALLERY")
    readonly property string galleryNavSubtitle: qsTr("NAV / STATUS")
    readonly property string gallerySelected: qsTr("Selected")
    readonly property string galleryUnselected: qsTr("Unselected")
    readonly property string galleryDisabled: qsTr("Disabled")
    readonly property string galleryDisabledActive: qsTr("Disabled active")
    readonly property string galleryStatusChipSection: qsTr("STATUS CHIP")
    readonly property string galleryThemeLine: qsTr("Theme / Doto + Space Grotesk + Space Mono")
    readonly property string galleryDesignSystem: qsTr("Design system")
    readonly property string galleryStatHot: qsTr("Processor temp (hot)")
    readonly property string galleryStatGpuFanOff: qsTr("Graphics fan (off)")
    readonly property string galleryStatUnavailable: qsTr("Unavailable")
    readonly property string gallerySegmentedCaption: qsTr("Segmented control (enabled / disabled)")
    readonly property string galleryToggleCaption: qsTr("Toggle switch (54x30)")
    readonly property string galleryOffOn: qsTr("Off / On")
    readonly property string galleryStepperCaption: qsTr("Stepper and pill buttons")
    readonly property string galleryApply: qsTr("Apply")
    readonly property string galleryDotbarCaption: qsTr("Dot bar (0 / 60 / 85%)")
    readonly property string galleryFanSliderCaption: qsTr("Fan slider (low / high / off)")
}
