import QtQuick
import QtQuick.Layouts

Rectangle {
    id: galleryRoot
    width: Theme.windowWidth
    height: Theme.windowHeight
    color: Theme.bg
    radius: Theme.windowRadius
    border.width: Theme.windowBorderWidth
    border.color: Theme.windowBorder

    property int activeNav: 0
    property int activeSeg: 3
    property bool toggleOffState: false
    property bool toggleOnState: true
    property int fanLow: 30
    property int fanMid: 85
    property int fanHot: 135
    property int fanMax: 150

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // Left rail showcase: NavItem & StatusChip states
        Rectangle {
            Layout.preferredWidth: Theme.railWidth
            Layout.fillHeight: true
            color: "transparent"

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
                anchors.rightMargin: Theme.railPadH
                spacing: Theme.railGap

                Text {
                    Layout.leftMargin: Theme.logoMarginLeft
                    Layout.bottomMargin: Theme.logoMarginBottom
                    text: Strings.galleryBrand
                    color: Theme.text
                    font.family: Theme.fontDisplay
                    font.weight: Font.Black
                    font.pixelSize: Theme.logoFontSize
                    font.letterSpacing: Theme.logoLetterSpacing
                    lineHeight: Theme.logoLineHeight
                }

                Text {
                    Layout.leftMargin: Theme.logoMarginLeft
                    Layout.bottomMargin: Theme.subMarginBottom
                    text: Strings.galleryNavSubtitle
                    color: Theme.label
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.labelFontSize
                    font.letterSpacing: Theme.labelLetterSpacing
                }

                NavItem {
                    Layout.fillWidth: true
                    text: Strings.gallerySelected
                    active: galleryRoot.activeNav === 0
                    onClicked: galleryRoot.activeNav = 0
                }
                NavItem {
                    Layout.fillWidth: true
                    text: Strings.galleryUnselected
                    active: galleryRoot.activeNav === 1
                    onClicked: galleryRoot.activeNav = 1
                }
                NavItem {
                    Layout.fillWidth: true
                    text: Strings.galleryDisabled
                    active: false
                    enabled: false
                }
                NavItem {
                    Layout.fillWidth: true
                    text: Strings.galleryDisabledActive
                    active: true
                    enabled: false
                }

                Item { Layout.fillHeight: true }

                Text {
                    Layout.leftMargin: Theme.logoMarginLeft
                    text: Strings.galleryStatusChipSection
                    color: Theme.label
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.labelFontSize
                    font.letterSpacing: Theme.labelLetterSpacing
                }

                StatusChip {
                    Layout.fillWidth: true
                    text: Strings.connected
                    offline: false
                }
                StatusChip {
                    Layout.fillWidth: true
                    text: Strings.notConnected
                    offline: true
                }
            }
        }

        // Main area showcase
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.topMargin: Theme.mainPadV
            Layout.bottomMargin: Theme.mainPadV
            Layout.leftMargin: Theme.mainPadH
            Layout.rightMargin: Theme.mainPadH
            spacing: Theme.mainGap

            ColumnLayout {
                spacing: Theme.rsMarginTop
                Text {
                    text: Strings.galleryThemeLine
                    color: Theme.label
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.labelFontSize
                    font.letterSpacing: Theme.labelLetterSpacing
                }
                Text {
                    text: Strings.galleryDesignSystem
                    color: Theme.text
                    font.family: Theme.fontDisplay
                    font.weight: Font.Black
                    font.pixelSize: Theme.headingFontSize
                    font.letterSpacing: Theme.headingLetterSpacing
                }
            }

            // StatCard & DotBar states
            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.gridGap

                StatCard {
                    Layout.fillWidth: true
                    label: Strings.galleryStatHot
                    value: String(77)
                    unit: Strings.celsiusUnit
                    progress: 0.77
                    accent: true
                }
                StatCard {
                    Layout.fillWidth: true
                    label: Strings.statGpuTemp
                    value: String(67)
                    unit: Strings.celsiusUnit
                    progress: 0.67
                }
                StatCard {
                    Layout.fillWidth: true
                    label: Strings.galleryStatGpuFanOff
                    value: Strings.offState
                    unit: ""
                    progress: 0
                }
                StatCard {
                    Layout.fillWidth: true
                    label: Strings.galleryStatUnavailable
                    value: Strings.dash
                    unit: ""
                    progress: 0
                    available: false
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Theme.gridGap

                // Left column: SegmentedControl, ToggleSwitch, StepperButton, DotBar
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 2
                    spacing: Theme.gridGap

                    Card {
                        Layout.fillWidth: true
                        ColumnLayout {
                            anchors.fill: parent
                            spacing: Theme.gridGap

                            Text {
                                Layout.fillWidth: true
                                text: Strings.gallerySegmentedCaption
                                color: Theme.label
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.labelFontSize
                                font.letterSpacing: Theme.labelLetterSpacing
                                wrapMode: Text.WordWrap
                            }

                            SegmentedControl {
                                Layout.fillWidth: true
                                items: Strings.powerModes
                                currentIndex: galleryRoot.activeSeg
                                onActivated: (i) => galleryRoot.activeSeg = i
                            }

                            SegmentedControl {
                                Layout.fillWidth: true
                                items: Strings.powerModes
                                currentIndex: 0
                                enabled: false
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: Theme.gridGap

                        Card {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.preferredWidth: 1
                            ColumnLayout {
                                anchors.fill: parent
                                spacing: Theme.gridGap

                                Text {
                                    Layout.fillWidth: true
                                    text: Strings.galleryToggleCaption
                                    color: Theme.label
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.labelFontSize
                                    font.letterSpacing: Theme.labelLetterSpacing
                                    wrapMode: Text.WordWrap
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: Theme.rowGap
                                    Text {
                                        Layout.fillWidth: true
                                        text: Strings.galleryOffOn
                                        color: Theme.text
                                        font.family: Theme.fontBody
                                        font.pixelSize: Theme.rowTitleFontSize
                                        wrapMode: Text.WordWrap
                                    }
                                    ToggleSwitch {
                                        checked: galleryRoot.toggleOffState
                                        onToggled: (v) => galleryRoot.toggleOffState = v
                                    }
                                    ToggleSwitch {
                                        checked: galleryRoot.toggleOnState
                                        onToggled: (v) => galleryRoot.toggleOnState = v
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: Theme.rowGap
                                    Text {
                                        Layout.fillWidth: true
                                        text: Strings.galleryDisabled
                                        color: Theme.muted
                                        font.family: Theme.fontBody
                                        font.pixelSize: Theme.rowTitleFontSize
                                        wrapMode: Text.WordWrap
                                    }
                                    ToggleSwitch {
                                        checked: false
                                        enabled: false
                                    }
                                    ToggleSwitch {
                                        checked: true
                                        enabled: false
                                    }
                                }

                                Item { Layout.fillHeight: true }
                            }
                        }

                        Card {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.preferredWidth: 1
                            ColumnLayout {
                                anchors.fill: parent
                                spacing: Theme.gridGap

                                Text {
                                    Layout.fillWidth: true
                                    text: Strings.galleryStepperCaption
                                    color: Theme.label
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.labelFontSize
                                    font.letterSpacing: Theme.labelLetterSpacing
                                    wrapMode: Text.WordWrap
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: Theme.navGap
                                    StepperButton { text: Strings.minusSign }
                                    StepperButton { text: Strings.plusSign }
                                    StepperButton { text: Strings.fanCurveReset }
                                    Item { Layout.fillWidth: true }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: Theme.navGap
                                    StepperButton { text: Strings.galleryApply; primary: true }
                                    StepperButton { text: Strings.offState; enabled: false }
                                    StepperButton { text: Strings.offState; primary: true; enabled: false }
                                    Item { Layout.fillWidth: true }
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: Strings.galleryDotbarCaption
                                    color: Theme.label
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.labelFontSize
                                    font.letterSpacing: Theme.labelLetterSpacing
                                    wrapMode: Text.WordWrap
                                }
                                DotBar { Layout.fillWidth: true; progress: 0.0 }
                                DotBar { Layout.fillWidth: true; progress: 0.60 }
                                DotBar { Layout.fillWidth: true; progress: 0.85; accent: true }
                                Item { Layout.fillHeight: true }
                            }
                        }
                    }
                }

                // Right column: FanSlider states
                Card {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 1
                    ColumnLayout {
                        anchors.fill: parent
                        spacing: Theme.gridGap

                        Text {
                            Layout.fillWidth: true
                            text: Strings.galleryFanSliderCaption
                            color: Theme.label
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.labelFontSize
                            font.letterSpacing: Theme.labelLetterSpacing
                            wrapMode: Text.WordWrap
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: Theme.segPad

                            FanSlider {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                tempLabel: Strings.temperatureBelow(45)
                                value: galleryRoot.fanLow
                                onMoved: (v) => galleryRoot.fanLow = v
                            }
                            FanSlider {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                tempLabel: Strings.temperature(60)
                                value: galleryRoot.fanMid
                                onMoved: (v) => galleryRoot.fanMid = v
                            }
                            FanSlider {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                tempLabel: Strings.temperature(75)
                                value: galleryRoot.fanHot
                                onMoved: (v) => galleryRoot.fanHot = v
                            }
                            FanSlider {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                tempLabel: Strings.temperature(82)
                                value: galleryRoot.fanMax
                                onMoved: (v) => galleryRoot.fanMax = v
                            }
                            FanSlider {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                tempLabel: Strings.offState
                                value: 60
                                enabled: false
                            }
                        }
                    }
                }
            }
        }
    }
}
