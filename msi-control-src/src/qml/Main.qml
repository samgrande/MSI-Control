import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window

ApplicationWindow {
    id: window
    width: Theme.windowWidth
    height: Theme.windowHeight
    minimumWidth: Theme.windowMinWidth
    minimumHeight: Theme.windowMinHeight
    visible: true
    color: Theme.bg
    title: Strings.appName

    property int currentTab: 0

    readonly property var navLabels: Strings.navLabels
    readonly property var pageEyebrows: Strings.pageEyebrows
    readonly property bool showUnsupportedPage: mcc.deviceState === "unsupported"
                                               || mcc.deviceState === "unverified"
    readonly property bool showSetupPage: mcc.setupPageActive
    readonly property bool showSpecialPage: showUnsupportedPage || showSetupPage
    readonly property string specialEyebrow: showSetupPage ? Strings.setupEyebrow
                                                           : Strings.deviceCheckEyebrow
    readonly property string specialHeading: showSetupPage ? Strings.setupHeading
                                                           : (mcc.deviceState === "unverified"
                                                              ? Strings.unverifiedHeading
                                                              : Strings.unsupportedHeading)

    onClosing: mcc.quitApp()
    onCurrentTabChanged: pageFadeAnim.restart()

    Connections {
        target: mcc
        function onShowMessage(title, text) {
            toast.toastText = Strings.toastMessage(title, text)
            toast.visible = true
            toastTimer.restart()
        }
    }

    Component {
        id: setupComponent
        SetupPage {}
    }

    Component {
        id: unsupportedComponent
        UnsupportedPage {}
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.bg
        radius: Theme.windowRadius
        border.width: Theme.windowBorderWidth
        border.color: Theme.windowBorder
        clip: true

        Item {
            anchors.fill: parent

            RowLayout {
                anchors.fill: parent
                anchors.margins: Theme.windowBorderWidth
                spacing: 0
                visible: !window.showSpecialPage

                Item {
                    Layout.preferredWidth: Theme.railWidth
                    Layout.fillHeight: true

                    Rectangle {
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.right: parent.right
                        width: Theme.dividerHeight
                        color: Theme.border
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.topMargin: Theme.railPadV
                        anchors.bottomMargin: Theme.railPadV
                        anchors.leftMargin: Theme.railPadH
                        // .r is 216px wide with box-sizing:border-box and a 1px right
                        // border, so its content column is 18px + 1px narrower than the
                        // rail on that side.
                        anchors.rightMargin: Theme.railPadH + Theme.dividerHeight
                        spacing: Theme.railGap

                        Text {
                            Layout.leftMargin: Theme.logoMarginLeft
                            Layout.bottomMargin: Theme.logoMarginBottom
                            text: Strings.brandMark
                            color: Theme.text
                            font.family: Theme.fontDisplay
                            font.weight: Font.Black
                            // T1: Doto-Black.ttf is a static single-face file; name
                            // the face explicitly so Qt cannot synthesize a lighter
                            // or fallback weight.
                            font.styleName: "Black"
                            font.pixelSize: Theme.logoFontSize
                            font.letterSpacing: Theme.logoLetterSpacing
                            lineHeightMode: Text.FixedHeight
                            lineHeight: Theme.logoFontSize * Theme.logoLineHeight
                            // The browser's line box is exactly 3 * line-height; Qt adds
                            // a couple of pixels of leading that would push the nav grid
                            // down. Pin the block to the CSS height.
                            Layout.preferredHeight: Math.round(Math.max(1, lineCount) * lineHeight)
                        }

                        Text {
                            Layout.leftMargin: Theme.subMarginLeft
                            Layout.bottomMargin: Theme.subMarginBottom
                            text: Strings.tagline
                            color: Theme.label
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.labelFontSize
                            font.letterSpacing: Theme.labelLetterSpacing
                            lineHeightMode: Text.FixedHeight
                            lineHeight: Theme.labelLineHeight
                            Layout.preferredHeight: Math.max(1, lineCount) * lineHeight
                        }

                        Repeater {
                            model: window.navLabels
                            delegate: NavItem {
                                required property int index
                                required property string modelData
                                Layout.fillWidth: true
                                text: modelData
                                active: window.currentTab === index
                                onClicked: window.currentTab = index
                            }
                        }

                        Item { Layout.fillHeight: true }

                        StatusChip {
                            Layout.fillWidth: true
                            // G4: offline chip reads Not connected with a hollow red dot.
                            text: mcc.ecOffline ? Strings.notConnected : Strings.connected
                            offline: mcc.ecOffline
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.maximumWidth: Number.POSITIVE_INFINITY
                    Layout.topMargin: Theme.mainPadV
                    Layout.bottomMargin: Theme.mainPadV
                    Layout.leftMargin: Theme.mainPadH
                    Layout.rightMargin: Theme.mainPadH
                    spacing: 0

                    // L1: content fills the main area up to 1640px and centers
                    // horizontally when the window is wider than that.
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.maximumWidth: Theme.contentMaxWidth
                        Layout.alignment: Qt.AlignHCenter | Qt.AlignTop
                        spacing: Theme.mainGap

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: Theme.headerGap

                            Text {
                                Layout.topMargin: Theme.headerTopMargin
                                text: window.pageEyebrows[window.currentTab]
                                color: Theme.label
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.labelFontSize
                                font.letterSpacing: Theme.labelLetterSpacing
                            }

                            Text {
                                text: window.navLabels[window.currentTab]
                                color: Theme.text
                                font.family: Theme.fontDisplay
                                font.weight: Font.Black
                                font.pixelSize: Theme.headingFontSize
                                font.letterSpacing: Theme.headingLetterSpacing
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            visible: mcc.setupRequired && mcc.setupDismissed
                            implicitHeight: bannerRow.implicitHeight + Theme.bannerPadV * 2
                            radius: Theme.bannerRadius
                            color: Theme.bannerBackground
                            border.width: Theme.cardBorderWidth
                            border.color: Theme.bannerBorder

                            RowLayout {
                                id: bannerRow
                                anchors.fill: parent
                                anchors.leftMargin: Theme.bannerPadH
                                anchors.rightMargin: Theme.bannerPadH
                                anchors.topMargin: Theme.bannerPadV
                                anchors.bottomMargin: Theme.bannerPadV
                                spacing: Theme.bannerGap

                                Text {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    text: Strings.readOnlyBanner
                                    color: Theme.muted
                                    font.family: Theme.fontBody
                                    font.pixelSize: Theme.bodyFontSize
                                    lineHeightMode: Text.FixedHeight
                                    lineHeight: Theme.setupBodyLineHeight
                                    wrapMode: Text.WordWrap
                                }

                                StepperButton {
                                    text: Strings.readOnlyBannerAction
                                    primary: true
                                    onClicked: mcc.openSetup()
                                }
                            }
                        }

                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            opacity: mcc.ecOffline ? Theme.dimOpacity : 1

                            StackLayout {
                                id: pageStack
                                anchors.fill: parent
                                currentIndex: window.currentTab
                                enabled: !mcc.ecOffline

                                OverviewPage {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                }

                                BatteryPage {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                }

                                FanPage {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                }

                                KeyboardPage {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                }

                                AboutPage {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                }
                            }
                        }
                    }
                }
            }

            Item {
                anchors.fill: parent
                anchors.margins: Theme.windowBorderWidth
                visible: window.showSpecialPage

                ColumnLayout {
                    anchors.fill: parent
                    anchors.topMargin: Theme.mainPadV
                    anchors.bottomMargin: Theme.mainPadV
                    anchors.leftMargin: Theme.mainPadH
                    anchors.rightMargin: Theme.mainPadH
                    spacing: 0

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.maximumWidth: Theme.setupMaxWidth
                        Layout.alignment: Qt.AlignHCenter | Qt.AlignTop
                        spacing: Theme.mainGap

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: Theme.headerGap

                            Text {
                                Layout.topMargin: Theme.headerTopMargin
                                text: window.specialEyebrow
                                color: Theme.label
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.labelFontSize
                                font.letterSpacing: Theme.labelLetterSpacing
                            }

                            Text {
                                text: window.specialHeading
                                color: Theme.text
                                font.family: Theme.fontDisplay
                                font.weight: Font.Black
                                font.pixelSize: Theme.headingFontSize
                                font.letterSpacing: Theme.headingLetterSpacing
                            }
                        }

                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            Loader {
                                anchors.fill: parent
                                sourceComponent: window.showSetupPage
                                                 ? setupComponent : unsupportedComponent
                            }
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        id: toast
        visible: false
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.cardPad
        width: Math.min(parent.width - Theme.cardPad * 2,
                        Math.min(toastLabel.implicitWidth, Theme.toastMaxWidth) + Theme.cardPad * 2)
        height: toastLabel.implicitHeight + Theme.chipPadV * 2
        radius: Theme.pillRadius
        color: Theme.card
        border.width: Theme.cardBorderWidth
        border.color: Theme.border

        property string toastText: ""
        Text {
            id: toastLabel
            anchors.centerIn: parent
            width: Math.max(0, toast.width - Theme.cardPad * 2)
            text: toast.toastText
            color: Theme.text
            font.family: Theme.fontBody
            font.pixelSize: Theme.bodyFontSize
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
        }
    }

    NumberAnimation {
        id: pageFadeAnim
        target: pageStack
        property: "opacity"
        from: 0
        to: 1
        duration: Theme.pageFadeDuration
        easing.type: Easing.OutCubic
    }

    Timer {
        id: toastTimer
        interval: 5000
        onTriggered: toast.visible = false
    }
}
