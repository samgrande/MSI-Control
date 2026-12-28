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

    // Device check, Unsupported and Setup screens
    readonly property string deviceCheckEyebrow: qsTr("DEVICE CHECK")
    readonly property string unsupportedHeading: qsTr("Check your device")
    readonly property string unsupportedTitleNotMsi: qsTr("MSI Control isn't available for this device")
    readonly property string unsupportedBodyNotMsi: qsTr("This app only works on MSI laptops. No changes were made to this computer.")
    readonly property string unsupportedTitleUnlisted: qsTr("This MSI firmware isn't supported yet")
    readonly property string unsupportedBodyUnlisted: qsTr("This is an MSI laptop, but its EC firmware isn't in the bundled msi-ec allowlist. Installing the driver could fail or behave unpredictably.")
    readonly property string unsupportedTitleUnreadable: qsTr("We couldn't verify your firmware version")
    readonly property string unsupportedBodyUnreadable: qsTr("MSI Control only offers installation when the MSI vendor and EC firmware are both confirmed. Find the EC firmware version in BIOS, then enter it below.")
    readonly property string unverifiedHeading: qsTr("Verify your firmware")
    readonly property string noInstallNote: qsTr("Installation stays disabled until a supported MSI firmware is confirmed.")
    readonly property string diagnosticsTitle: qsTr("Diagnostics")
    readonly property string diagnosticVendor: qsTr("Vendor")
    readonly property string diagnosticProduct: qsTr("Product")
    readonly property string diagnosticBoard: qsTr("Board")
    readonly property string diagnosticBios: qsTr("BIOS")
    readonly property string diagnosticFirmware: qsTr("EC firmware")
    readonly property string diagnosticSource: qsTr("Firmware source")
    readonly property string diagnosticConfig: qsTr("Driver config")
    readonly property string diagnosticHelper: qsTr("Helper service")
    readonly property string sourceSysfs: qsTr("Driver sysfs")
    readonly property string sourceHelper: qsTr("Helper service")
    readonly property string sourceManual: qsTr("Manual entry")
    readonly property string sourceNone: qsTr("Not detected")
    readonly property string helperAvailable: qsTr("Reachable")
    readonly property string helperUnavailable: qsTr("Not available")
    readonly property string firmwareNotListed: qsTr("Not in allowlist")
    readonly property string copyDiagnostics: qsTr("Copy diagnostics")
    readonly property string diagnosticsCopied: qsTr("Copied")
    readonly property string requestSupport: qsTr("Request support")
    readonly property string supportUrlBase: "https://github.com/samgrande/MSI-Control/issues/new"
    readonly property string manualFirmwareTitle: qsTr("Enter firmware from BIOS")
    readonly property string manualFirmwareBody: qsTr("Restart and open BIOS setup (usually Del or F2). Find the EC firmware version, for example 14C1EMS1.0, then enter it here.")
    readonly property string manualFirmwarePlaceholder: qsTr("EC firmware version")
    readonly property string manualFirmwareButton: qsTr("Check firmware")
    readonly property string manualFirmwareNote: qsTr("Enter the version shown in BIOS. We'll check it against the bundled driver list before offering installation.")
    readonly property string manualFirmwareSaved: qsTr("Firmware submitted")

    // Setup screen
    readonly property string setupEyebrow: qsTr("FIRST-TIME SETUP")
    readonly property string setupHeading: qsTr("Set up MSI Control")
    readonly property string setupBackToApp: qsTr("Back to app")
    readonly property string deviceSupportedTitle: qsTr("Supported MSI laptop")
    readonly property string deviceSupportedBody: qsTr("Your laptop and EC firmware match the bundled msi-ec driver.")
    readonly property string deviceReadyBody: qsTr("The msi-ec driver and helper service are already installed.")
    readonly property string deviceLabelLaptop: qsTr("Laptop")
    readonly property string deviceLabelBoard: qsTr("Board")
    readonly property string deviceLabelVendor: qsTr("Vendor")
    readonly property string deviceLabelBios: qsTr("BIOS")
    readonly property string deviceLabelFirmware: qsTr("EC firmware")
    readonly property string deviceLabelConfig: qsTr("Driver config")
    readonly property string deviceLabelGeneration: qsTr("Generation")
    readonly property string deviceLabelHelper: qsTr("Helper service")
    readonly property string helperInstalled: qsTr("Installed")
    readonly property string helperMissing: qsTr("Not installed")
    readonly property string featureMatrixTitle: qsTr("Features on this firmware")
    readonly property string featureSupported: qsTr("Supported")
    readonly property string featureUnsupported: qsTr("Not available")
    readonly property var featureKeys: [
        "power_modes", "super_battery", "fan_modes", "fan_curve",
        "cooler_boost", "charge_limit", "webcam", "fn_swap",
        "keyboard_light", "keyboard_light_mode", "cpu_sensors", "gpu_sensors"
    ]
    function featureLabel(key) {
        switch (key) {
        case "power_modes": return qsTr("Power modes")
        case "super_battery": return qsTr("Super battery")
        case "fan_modes": return qsTr("Fan modes")
        case "fan_curve": return qsTr("Custom fan curve")
        case "cooler_boost": return qsTr("Cooler Boost")
        case "charge_limit": return qsTr("Battery charge limit")
        case "webcam": return qsTr("Camera toggle")
        case "fn_swap": return qsTr("Fn / Super key swap")
        case "keyboard_light": return qsTr("Keyboard backlight")
        case "keyboard_light_mode": return qsTr("Keyboard light mode")
        case "cpu_sensors": return qsTr("Processor sensors")
        case "gpu_sensors": return qsTr("Graphics sensors")
        default: return key
        }
    }
    readonly property string whatInstallsTitle: qsTr("What gets installed")
    readonly property string whatInstallsDriver: qsTr("Bundled msi-ec kernel driver, built for your current kernel through DKMS.")
    readonly property string whatInstallsHelper: qsTr("Privileged helper service and D-Bus rules that let the app talk to the driver.")
    readonly property string whatInstallsAdmin: qsTr("You'll be asked for your administrator password. No BIOS settings are changed.")
    readonly property string whatInstallsReboot: qsTr("If the driver needs Secure Boot approval first, you may need to enroll a MOK key and reboot.")
    readonly property string installNow: qsTr("Install driver and helper")
    readonly property string installRetry: qsTr("Try again")
    readonly property string notNow: qsTr("Not now (read-only)")
    readonly property string installRunningTitle: qsTr("Installing...")
    readonly property string installProgressLabel: qsTr("Current step")
    readonly property string installFinishedTitle: qsTr("Installation finished")
    readonly property string installFinishedBody: qsTr("The driver and helper were installed. If setup still appears, reboot once and open MSI Control again.")
    readonly property string installFailedTitle: qsTr("Installation failed")
    readonly property string installLogTitle: qsTr("Install log")
    readonly property string maintenanceLogTitle: qsTr("Removal log")
    readonly property string copyLog: qsTr("Copy log")
    readonly property string copyLogCopied: qsTr("Copied")
    readonly property string recheck: qsTr("Check again")
    readonly property string openSetup: qsTr("Setup & driver")
    readonly property string readOnlyBanner: qsTr("Setup isn't finished. MSI Control is in read-only mode until the driver and helper are installed.")
    readonly property string readOnlyBannerAction: qsTr("Set up")
    readonly property string secureBootTitle: qsTr("Secure Boot and MOK")
    readonly property string secureBootBody: qsTr("If Secure Boot is on, the kernel may reject the newly built module. On Debian/Ubuntu, import the DKMS signing key, reboot, and enroll it in the MOK manager. Alternatively, disable Secure Boot in BIOS.")
    readonly property string secureBootCommand: qsTr("sudo mokutil --import /var/lib/dkms/mok.pub")
    readonly property string secureBootCheck: qsTr("Check the current state with: mokutil --sb-state")

    // About maintenance
    readonly property string maintenanceTitle: qsTr("Driver and helper")
    readonly property string maintenanceBody: qsTr("Remove the bundled msi-ec DKMS module, helper service and D-Bus rules. This does not delete the AppImage file itself.")
    readonly property string uninstallButton: qsTr("Remove driver and helper")
    readonly property string uninstallRunning: qsTr("Removing...")
    readonly property string uninstallDone: qsTr("Driver and helper were removed.")
    readonly property string uninstallFailed: qsTr("Removal failed.")

    function sourceLabel(source) {
        switch (source) {
        case "sysfs": return sourceSysfs
        case "helper": return sourceHelper
        case "manual": return sourceManual
        default: return sourceNone
        }
    }

    function supportRequestUrl(vendor, product, board, bios, firmware) {
        const title = qsTr("Support request: %1").arg(product.length > 0 ? product : qsTr("MSI laptop"))
        const body = qsTr("Vendor: %1").arg(vendor) + "\n"
                   + qsTr("Product: %1").arg(product) + "\n"
                   + qsTr("Board: %1").arg(board) + "\n"
                   + qsTr("BIOS: %1").arg(bios) + "\n"
                   + qsTr("EC firmware: %1").arg(firmware.length > 0 ? firmware : dash)
        return supportUrlBase + "?labels=support&title=" + encodeURIComponent(title)
               + "&body=" + encodeURIComponent(body)
    }

    function diagnosticsClipboard(appVersion, vendor, product, board, bios, firmware, source, helperReady) {
        return qsTr("Vendor: %1").arg(vendor.length > 0 ? vendor : dash) + "\n"
             + qsTr("Product: %1").arg(product.length > 0 ? product : dash) + "\n"
             + qsTr("Board: %1").arg(board.length > 0 ? board : dash) + "\n"
             + qsTr("BIOS: %1").arg(bios.length > 0 ? bios : dash) + "\n"
             + qsTr("EC firmware: %1").arg(firmware.length > 0 ? firmware : dash) + "\n"
             + qsTr("Firmware source: %1").arg(sourceLabel(source)) + "\n"
             + qsTr("Helper service: %1").arg(helperReady ? helperAvailable : helperUnavailable) + "\n"
             + qsTr("App version: %1").arg(appVersion)
    }

    function firmwareValue(value) {
        return value.length > 0 ? value : dash
    }

    function firmwareConfigValue(config, generation) {
        if (config.length === 0)
            return dash
        return generation.length > 0 ? qsTr("%1 · %2").arg(config).arg(generation) : config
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
