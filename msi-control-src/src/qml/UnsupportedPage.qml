import QtQuick
import QtQuick.Layouts

PageScroll {
    id: root
    spacing: Theme.mainGap

    property bool copiedDiagnostics: false

    readonly property string titleText: !mcc.isMsiHardware
                                        ? Strings.unsupportedTitleNotMsi
                                        : (!mcc.firmwareVerified
                                           ? Strings.unsupportedTitleUnreadable
                                           : Strings.unsupportedTitleUnlisted)
    readonly property string bodyText: !mcc.isMsiHardware
                                       ? Strings.unsupportedBodyNotMsi
                                       : (!mcc.firmwareVerified
                                          ? Strings.unsupportedBodyUnreadable
                                          : Strings.unsupportedBodyUnlisted)

    function copyDiagnostics() {
        clipboard.text = Strings.diagnosticsClipboard(
                    mcc.appVersion, mcc.deviceVendor, mcc.deviceProduct,
                    mcc.deviceBoard, mcc.deviceBios, mcc.deviceFirmware,
                    mcc.firmwareSource, mcc.helperReachable)
        clipboard.selectAll()
        clipboard.copy()
        root.copiedDiagnostics = true
        copyTimer.restart()
    }

    function submitManualFirmware() {
        const value = fwField.text.trim()
        if (value.length === 0)
            return
        mcc.applyManualFirmware(value)
    }

    Card {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.setupSectionGap

            Text {
                Layout.fillWidth: true
                text: root.titleText
                color: Theme.text
                font.family: Theme.fontBodyMedium
                font.weight: Font.Medium
                font.pixelSize: Theme.aboutTitleFontSize
                wrapMode: Text.WordWrap
            }

            Text {
                Layout.fillWidth: true
                text: root.bodyText
                color: Theme.muted
                font.family: Theme.fontBody
                font.pixelSize: Theme.bodyFontSize
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.setupBodyLineHeight
                wrapMode: Text.WordWrap
            }

            Text {
                Layout.fillWidth: true
                text: Strings.noInstallNote
                color: Theme.label
                font.family: Theme.fontMono
                font.pixelSize: Theme.labelFontSize
                font.letterSpacing: Theme.sublabelLetterSpacing
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.labelLineHeight
                wrapMode: Text.WordWrap
            }
        }
    }

    Card {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.setupSectionGap

            SectionLabel {
                Layout.fillWidth: true
                text: Strings.diagnosticsTitle
            }

            GridLayout {
                Layout.fillWidth: true
                columns: Theme.featureColumns
                columnSpacing: Theme.featureColumnGap
                rowSpacing: Theme.setupRowGap

                InfoField {
                    Layout.fillWidth: true
                    label: Strings.diagnosticVendor
                    value: mcc.deviceVendor
                }
                InfoField {
                    Layout.fillWidth: true
                    label: Strings.diagnosticProduct
                    value: mcc.deviceProduct
                }
                InfoField {
                    Layout.fillWidth: true
                    label: Strings.diagnosticBoard
                    value: mcc.deviceBoard
                }
                InfoField {
                    Layout.fillWidth: true
                    label: Strings.diagnosticBios
                    value: mcc.deviceBios
                }
                InfoField {
                    Layout.fillWidth: true
                    label: Strings.diagnosticFirmware
                    value: mcc.deviceFirmware
                }
                InfoField {
                    Layout.fillWidth: true
                    label: Strings.diagnosticSource
                    value: Strings.sourceLabel(mcc.firmwareSource)
                }
                InfoField {
                    Layout.fillWidth: true
                    label: Strings.diagnosticConfig
                    value: Strings.firmwareConfigValue(mcc.deviceConfig, mcc.deviceGeneration)
                }
                InfoField {
                    Layout.fillWidth: true
                    label: Strings.diagnosticHelper
                    value: mcc.helperReachable ? Strings.helperAvailable : Strings.helperUnavailable
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.setupActionGap

                StepperButton {
                    text: root.copiedDiagnostics ? Strings.diagnosticsCopied : Strings.copyDiagnostics
                    onClicked: root.copyDiagnostics()
                }
                StepperButton {
                    text: Strings.requestSupport
                    primary: true
                    onClicked: Qt.openUrlExternally(Strings.supportRequestUrl(
                                                        mcc.deviceVendor, mcc.deviceProduct,
                                                        mcc.deviceBoard, mcc.deviceBios,
                                                        mcc.deviceFirmware))
                }
                Item { Layout.fillWidth: true }
            }
        }
    }

    Card {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop
        visible: mcc.isMsiHardware

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.setupSectionGap

            Text {
                Layout.fillWidth: true
                text: Strings.manualFirmwareTitle
                color: Theme.text
                font.family: Theme.fontBodyMedium
                font.weight: Font.Medium
                font.pixelSize: Theme.rowTitleFontSize
                wrapMode: Text.WordWrap
            }

            Text {
                Layout.fillWidth: true
                text: Strings.manualFirmwareBody
                color: Theme.muted
                font.family: Theme.fontBody
                font.pixelSize: Theme.bodyFontSize
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.setupBodyLineHeight
                wrapMode: Text.WordWrap
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.setupActionGap

                FirmwareField {
                    id: fwField
                    Layout.fillWidth: true
                    placeholderText: Strings.manualFirmwarePlaceholder
                    onAccepted: root.submitManualFirmware()
                }
                StepperButton {
                    text: Strings.manualFirmwareButton
                    primary: true
                    enabled: fwField.text.trim().length > 0
                    onClicked: root.submitManualFirmware()
                }
            }

            Text {
                Layout.fillWidth: true
                text: Strings.manualFirmwareNote
                color: Theme.label
                font.family: Theme.fontMono
                font.pixelSize: Theme.labelFontSize
                font.letterSpacing: Theme.sublabelLetterSpacing
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.labelLineHeight
                wrapMode: Text.WordWrap
            }
        }
    }

    TextEdit {
        id: clipboard
        visible: false
        width: 0
        height: 0
    }

    Timer {
        id: copyTimer
        interval: Theme.copyFeedbackMs
        onTriggered: root.copiedDiagnostics = false
    }
}
