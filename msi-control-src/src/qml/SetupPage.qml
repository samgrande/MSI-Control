import QtQuick
import QtQuick.Layouts

PageScroll {
    id: root
    spacing: Theme.mainGap

    readonly property bool isReady: mcc.deviceState === "normal"
    readonly property bool showSecondaryBack: mcc.setupDismissed || root.isReady

    Card {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.setupSectionGap

            Text {
                Layout.fillWidth: true
                text: Strings.deviceSupportedTitle
                color: Theme.text
                font.family: Theme.fontBodyMedium
                font.weight: Font.Medium
                font.pixelSize: Theme.aboutTitleFontSize
                wrapMode: Text.WordWrap
            }

            Text {
                Layout.fillWidth: true
                text: root.isReady ? Strings.deviceReadyBody : Strings.deviceSupportedBody
                color: Theme.muted
                font.family: Theme.fontBody
                font.pixelSize: Theme.bodyFontSize
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.setupBodyLineHeight
                wrapMode: Text.WordWrap
            }

            Divider { Layout.fillWidth: true }

            GridLayout {
                Layout.fillWidth: true
                columns: Theme.featureColumns
                columnSpacing: Theme.featureColumnGap
                rowSpacing: Theme.setupSectionGap

                InfoField {
                    Layout.fillWidth: true
                    label: Strings.deviceLabelLaptop
                    value: mcc.deviceProduct
                }
                InfoField {
                    Layout.fillWidth: true
                    label: Strings.deviceLabelBoard
                    value: mcc.deviceBoard
                }
                InfoField {
                    Layout.fillWidth: true
                    label: Strings.deviceLabelFirmware
                    value: mcc.deviceFirmware
                }
                InfoField {
                    Layout.fillWidth: true
                    label: Strings.deviceLabelConfig
                    value: Strings.firmwareConfigValue(mcc.deviceConfig, mcc.deviceGeneration)
                }
                InfoField {
                    Layout.fillWidth: true
                    label: Strings.deviceLabelVendor
                    value: mcc.deviceVendor
                }
                InfoField {
                    Layout.fillWidth: true
                    label: Strings.deviceLabelHelper
                    value: mcc.helperReachable ? Strings.helperInstalled : Strings.helperMissing
                }
            }

            Divider { Layout.fillWidth: true }

            SectionLabel {
                Layout.fillWidth: true
                text: Strings.featureMatrixTitle
            }

            GridLayout {
                Layout.fillWidth: true
                columns: Theme.featureColumns
                columnSpacing: Theme.featureColumnGap
                rowSpacing: Theme.featureRowGap

                Repeater {
                    model: Strings.featureKeys
                    delegate: FeatureRow {
                        required property string modelData
                        Layout.fillWidth: true
                        label: Strings.featureLabel(modelData)
                        supported: mcc.deviceFeatures[modelData] === true
                    }
                }
            }
        }
    }

    Card {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop
        visible: !root.isReady

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.setupSectionGap

            SectionLabel {
                Layout.fillWidth: true
                text: Strings.whatInstallsTitle
            }

            BulletRow {
                Layout.fillWidth: true
                text: Strings.whatInstallsDriver
            }
            BulletRow {
                Layout.fillWidth: true
                text: Strings.whatInstallsHelper
            }
            BulletRow {
                Layout.fillWidth: true
                text: Strings.whatInstallsAdmin
            }

            Divider { Layout.fillWidth: true }

            ColumnLayout {
                Layout.fillWidth: true
                visible: mcc.installRunning
                spacing: Theme.progressLabelGap

                Text {
                    Layout.fillWidth: true
                    text: Strings.installRunningTitle
                    color: Theme.text
                    font.family: Theme.fontBodyMedium
                    font.weight: Font.Medium
                    font.pixelSize: Theme.rowTitleFontSize
                    wrapMode: Text.WordWrap
                }

                DotBar {
                    Layout.fillWidth: true
                    progress: mcc.installProgress
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.featureLabelGap

                    SectionLabel {
                        text: Strings.installProgressLabel
                    }
                    Text {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        text: mcc.installCurrentStep
                        color: Theme.muted
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.labelFontSize
                        font.letterSpacing: Theme.sublabelLetterSpacing
                        lineHeightMode: Text.FixedHeight
                        lineHeight: Theme.labelLineHeight
                        wrapMode: Text.WordWrap
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                visible: !mcc.installRunning && mcc.installFailed
                spacing: Theme.setupSectionGap

                Text {
                    Layout.fillWidth: true
                    text: Strings.installFailedTitle
                    color: Theme.text
                    font.family: Theme.fontBodyMedium
                    font.weight: Font.Medium
                    font.pixelSize: Theme.rowTitleFontSize
                    wrapMode: Text.WordWrap
                }

                Text {
                    Layout.fillWidth: true
                    visible: mcc.installError.length > 0
                    text: mcc.installError
                    color: Theme.muted
                    font.family: Theme.fontBody
                    font.pixelSize: Theme.bodyFontSize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.setupBodyLineHeight
                    wrapMode: Text.WordWrap
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                visible: !mcc.installRunning && mcc.installFinished && !mcc.installFailed
                spacing: Theme.setupSectionGap

                Text {
                    Layout.fillWidth: true
                    text: Strings.installFinishedTitle
                    color: Theme.text
                    font.family: Theme.fontBodyMedium
                    font.weight: Font.Medium
                    font.pixelSize: Theme.rowTitleFontSize
                    wrapMode: Text.WordWrap
                }

                Text {
                    Layout.fillWidth: true
                    text: Strings.installFinishedBody
                    color: Theme.muted
                    font.family: Theme.fontBody
                    font.pixelSize: Theme.bodyFontSize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.setupBodyLineHeight
                    wrapMode: Text.WordWrap
                }
            }

            LogPanel {
                Layout.fillWidth: true
                visible: mcc.installLog.length > 0
                title: Strings.installLogTitle
                text: mcc.installLog
            }

            RowLayout {
                Layout.fillWidth: true
                visible: !mcc.installRunning
                spacing: Theme.setupActionGap

                StepperButton {
                    primary: true
                    text: mcc.installFailed ? Strings.installRetry
                        : (mcc.installFinished ? Strings.recheck : Strings.installNow)
                    onClicked: {
                        if (mcc.installFailed)
                            mcc.startInstall()
                        else if (mcc.installFinished)
                            mcc.recheckDevice()
                        else
                            mcc.startInstall()
                    }
                }

                StepperButton {
                    text: root.showSecondaryBack ? Strings.setupBackToApp : Strings.notNow
                    onClicked: {
                        if (root.showSecondaryBack)
                            mcc.closeSetup()
                        else
                            mcc.dismissSetup()
                    }
                }

                Item { Layout.fillWidth: true }
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop
        visible: root.isReady
        spacing: Theme.setupActionGap

        StepperButton {
            primary: true
            text: Strings.setupBackToApp
            onClicked: mcc.closeSetup()
        }
        Item { Layout.fillWidth: true }
    }

    Card {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.setupSectionGap

            SectionLabel {
                Layout.fillWidth: true
                text: Strings.secureBootTitle
            }

            Text {
                Layout.fillWidth: true
                text: Strings.secureBootBody
                color: Theme.muted
                font.family: Theme.fontBody
                font.pixelSize: Theme.bodyFontSize
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.setupBodyLineHeight
                wrapMode: Text.WordWrap
            }

            CodeBlock {
                Layout.fillWidth: true
                text: Strings.secureBootCommand
            }

            Text {
                Layout.fillWidth: true
                text: Strings.secureBootCheck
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
}
