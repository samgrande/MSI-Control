pragma Singleton
import QtQuick

QtObject {
    id: theme

    // Font loaders
    readonly property FontLoader _dotoLoader: FontLoader {
        source: "fonts/Doto-Black.ttf"
    }
    readonly property FontLoader _groteskRegularLoader: FontLoader {
        source: "fonts/SpaceGrotesk-Regular.ttf"
    }
    readonly property FontLoader _groteskMediumLoader: FontLoader {
        source: "fonts/SpaceGrotesk-Medium.ttf"
    }
    readonly property FontLoader _monoLoader: FontLoader {
        source: "fonts/SpaceMono-Regular.ttf"
    }

    readonly property bool displayFontReady: _dotoLoader.status === FontLoader.Ready
    readonly property string fontDisplay: displayFontReady ? _dotoLoader.name : "monospace"
    readonly property string fontBody: _groteskRegularLoader.status === FontLoader.Ready ? _groteskRegularLoader.name : "sans-serif"
    readonly property string fontBodyMedium: _groteskMediumLoader.status === FontLoader.Ready ? _groteskMediumLoader.name : fontBody
    readonly property string fontMono: _monoLoader.status === FontLoader.Ready ? _monoLoader.name : "monospace"

    // Core colors (1:1 from design/*.dc.html & AGENTS.md)
    readonly property color bg: "#000000"
    readonly property color card: "#0a0a0a"
    readonly property color border: "#1a1a1a"
    readonly property color windowBorder: "#222222"
    readonly property color controlBorder: "#2a2a2a"
    readonly property color segmentedBorder: "#1f1f1f"
    readonly property color track: "#1a1a1a"
    readonly property color dotTrack: "#222222"
    readonly property color toggleOffBg: "#141414"
    readonly property color toggleOffKnob: "#666666"
    readonly property color toggleHoverBorder: "#444444"
    readonly property color toggleAccentHover: "#e52b33"
    readonly property color toggleAccentPressed: "#b8141b"
    readonly property color hoverSurface: "#141414"
    readonly property color pressedSurface: "#222222"
    readonly property color primaryHover: "#e6e6e6"
    readonly property color primaryPressed: "#cccccc"
    readonly property color focusRingColor: "#ffffff"
    readonly property int focusRingWidth: 2
    readonly property int focusRingOffset: 2
    readonly property color navDotOff: "#333333"
    readonly property color chipText: "#aaaaaa"
    readonly property color text: "#ffffff"
    readonly property color muted: "#8d8d8d"
    readonly property color label: "#8a8a8a"
    readonly property color unitColor: "#8a8a8a"
    readonly property color disabledText: "#555555"
    readonly property color hairline: "#1a1a1a"
    readonly property color accent: "#d71921"
    readonly property color selectedText: "#000000"
    readonly property real dimOpacity: 0.4
    // G5/G6 tokens
    readonly property int warnTemp: 80
    readonly property color tickColor: "#333333"
    readonly property color disabledOutlineColor: "#333333"
    readonly property int contentMaxWidth: 1640
    readonly property int pageFadeDuration: 120
    readonly property int noteFontSize: 11
    readonly property int noteLineHeight: 16
    readonly property color historyGrid: "#1A1A1A"
    readonly property color historyFillDot: "#222222"
    readonly property color historyCpu: "#3b82f6"
    readonly property color historyGpu: "#22c55e"
    readonly property int historyHeight: 180
    readonly property int historyMinHeight: 180
    readonly property int historyMaxHeight: 360
    readonly property int historyDot: 2
    readonly property int historyFillDotSize: 1
    readonly property int historyGridStep: 6
    readonly property int historySamples: 60
    readonly property int historyMinSamples: 5
    readonly property int historyMinTemp: 30
    readonly property int historyMaxTemp: 50
    readonly property int historyMinSpan: 20
    readonly property int historyAxisMargin: 5
    readonly property int historyAxisWidth: 44
    readonly property int historyAxisRightPad: 4
    readonly property int historyLegendDot: 6
    readonly property int historyLegendGap: 6
    readonly property int historyLegendItemGap: 16
    readonly property int historyHeaderGap: 10
    readonly property int historyMinPlotHeight: 64
    readonly property int historyAxisFontSize: 13
    // Slider / chip tokens
    readonly property int fanSliderTrackMinHeight: 220
    readonly property int fanSliderTrackMaxHeight: 420
    readonly property int fanSliderLabelGap: 12
    readonly property int fanSliderEndPad: 10
    readonly property int fanGridLabelWidth: 36
    readonly property int fanTempChipPadH: 6
    readonly property int fanTempChipGap: 4
    readonly property int fanTempButtonSize: 16
    readonly property real fanReadOnlyOpacity: 0.5
    readonly property int kbSliderTickWidth: 2
    readonly property int kbSliderTickHeight: 8
    readonly property int kbSliderTickGap: 8
    readonly property int kbSliderLabelGap: 4
    readonly property int kbBrightnessLevels: 3
    readonly property int kbPreviewKeyCount: 14
    readonly property int kbPreviewKeySize: 24
    readonly property int kbPreviewKeyRadius: 6
    readonly property int kbPreviewKeyGap: 4
    readonly property int kbPreviewGap: 8
    readonly property color kbPreviewKeyColor: "#111111"
    readonly property color kbSliderTickColor: "#555555"
    readonly property int kbModeMessageGap: 8
    readonly property int stepperButtonSize: 40
    readonly property int stepperIconSize: 12
    readonly property real stepperIconStroke: 1.5
    readonly property int aboutCopyFade: 120
    readonly property int copyFeedbackMs: 1200
    readonly property int toastMaxWidth: 560
    readonly property int spinDuration: 120
    readonly property int refreshSpinMs: 120
    readonly property int spinnerSize: 14
    readonly property real spinnerStroke: 1.5
    readonly property int spinnerRotationMs: 480
    readonly property int barMarkerWidth: 2
    readonly property int barMarkerHeight: 14
    readonly property int barMarkerOverhang: 3
    readonly property int barMarkerLabelGap: 2
    readonly property int cardMinGap: 20
    readonly property int overviewFootnoteGap: 20

    // Radii
    readonly property int windowRadius: 28
    readonly property int cardRadius: 24
    readonly property int pillRadius: 999
    readonly property int barRadius: 4
    readonly property int sliderRadius: 3

    // Window & rail layout
    readonly property int windowWidth: 1200
    readonly property int windowHeight: 760
    readonly property int windowMinWidth: 900
    readonly property int windowMinHeight: 600
    readonly property int windowBorderWidth: 1
    readonly property int railWidth: 216

    // Responsive chrome
    readonly property int scrollBarWidth: 4
    readonly property int scrollBarMargin: 2
    readonly property int scrollBarInset: 8
    readonly property color scrollBarColor: "#333333"
    readonly property int scrollBarMinHeight: 24
    readonly property int statsBreakpoint: 1100
    readonly property int statCardMinWidth: 150
    readonly property int batteryStackBreakpoint: 1000
    readonly property int railPadV: 28
    readonly property int railPadH: 18
    readonly property int railGap: 6
    readonly property int logoMarginBottom: 6
    readonly property int logoMarginLeft: 10
    readonly property int subMarginBottom: 26
    readonly property int subMarginLeft: 10

    // Main area & card layout
    readonly property int mainPadV: 32
    readonly property int mainPadH: 36
    readonly property int mainGap: 18
    readonly property int headerGap: 10
    readonly property int headerTopMargin: 11
    readonly property int cardPad: 22
    readonly property int cardBorderWidth: 1
    readonly property int gridGap: 14
    readonly property int rowGap: 16
    readonly property int dividerHeight: 1
    readonly property int rsMarginTop: 4

    // Typography sizes & metrics
    readonly property int logoFontSize: 20
    readonly property real logoLetterSpacing: 1
    readonly property real logoLineHeight: 1.1
    readonly property int headingFontSize: 38
    readonly property real headingLetterSpacing: 1
    readonly property int statFontSize: 34
    readonly property real statLineHeight: 1.0
    // Doto's ascent+descent is 1.2em, so a CSS `line-height: 1` box centres the
    // glyphs with -0.1em of leading above them. Qt lays the first baseline at
    // the box top instead; this is the half-leading to remove when a display
    // line box has to line up with the reference render.
    readonly property real displayHalfLeading: 0.1
    readonly property int statUnitFontSize: 13
    readonly property int statUnitGap: 6
    readonly property int statMarginTop: 14
    readonly property int statMarginBottom: 12
    readonly property int labelFontSize: 11
    readonly property real labelLetterSpacing: 2
    // CSS line box for Space Mono at labelFontSize
    readonly property int labelLineHeight: 16
    readonly property real sublabelLetterSpacing: 0.5
    readonly property int bodyFontSize: 14
    // CSS line box for Space Grotesk at bodyFontSize (used for control heights)
    readonly property int bodyLineHeight: 18
    readonly property int rowTitleFontSize: 15
    readonly property int rowTitleLineHeight: 19
    readonly property int aboutTitleFontSize: 26
    readonly property int aboutSubFontSize: 13
    readonly property int ecStatusBigFontSize: 24
    // Narrower cards need the EC status block to drop a size instead of
    // spilling over the card edge.
    readonly property int ecStatusBigFontSizeCompact: 20
    readonly property int kbBrightnessBigFontSize: 26
    readonly property int kbNoteFontSize: 12

    // Component dimensions
    readonly property int navPadV: 12
    readonly property int navPadH: 16
    readonly property int navGap: 10
    readonly property int dotSize: 6
    readonly property int chipPadV: 9
    readonly property int chipPadH: 14
    readonly property int chipGap: 8

    readonly property int dotBarHeight: 8
    readonly property int dotWidth: 3
    readonly property int dotGap: 4

    readonly property int segPad: 4
    readonly property int segGap: 2
    readonly property int segItemPadV: 11
    readonly property int segItemPadH: 14
    readonly property int segCompactFontSize: 12
    readonly property int segCompactItemPadH: 12

    readonly property int toggleWidth: 54
    readonly property int toggleHeight: 30
    readonly property int toggleKnobSize: 22
    readonly property int toggleKnobMargin: 4

    readonly property int buttonPadV: 11
    readonly property int buttonPadH: 22

    // Card weights reproduce the 1200x760 reference renders (flex 1.7:1 and 1.8:1
    // shrink to these widths because of intrinsic flex-item sizing in the browser).
    readonly property int overviewLeftWeight: 552
    readonly property int overviewRightWeight: 344
    readonly property int keyboardLeftWeight: 564
    readonly property int keyboardRightWeight: 333
    readonly property int perfCardGap: 20
    readonly property int togglesCardGap: 26
    readonly property int tempMaxC: 100
    readonly property int fanMaxRpm: 5000
    readonly property int percentMax: 100

    readonly property int fanSliderTrackWidth: 6
    readonly property int fanSliderTrackHeight: 260
    readonly property int fanSliderKnobSize: 20
    readonly property int fanSliderKnobBorder: 3
    readonly property int fanSliderKnobShift: 3
    readonly property int fanSliderColGap: 10
    readonly property int fanSliderRowPad: 10
    readonly property int fanAccentThreshold: 135
    readonly property int fanSpeedMin: 0
    readonly property int fanSpeedMax: 150
    readonly property int fanSpeedStep: 5
    readonly property int fanTempMin: 30
    readonly property int fanTempMax: 100
    readonly property int fanTempDragPixels: 4
    readonly property int fanSegWidth: 240
    readonly property int fanCardGap: 22

    readonly property int kbSliderTrackHeight: 6
    readonly property int kbSliderKnobSize: 22
    readonly property int kbSliderKnobOverflow: 2
    readonly property int keyboardCardGap: 26
    readonly property int keyboardEcGap: 14
    readonly property real ecNoteLineHeight: 1.5
    readonly property int ecBigMarginTop: 14
    readonly property int ecBigMarginBottom: 12

    readonly property int batteryCardGap: 18
    readonly property int autoProfilesGap: 20
    readonly property int autoColumnsGap: 40
    readonly property real autoDisabledOpacity: 0.5
    readonly property int autoChoiceDotSize: 6
    readonly property int autoChoiceGap: 10

    readonly property int aboutGap: 22
    readonly property int aboutRowGap: 40
    readonly property int aboutLabelWidth: 140
    readonly property int aboutHeadlineGap: 8
    readonly property int aboutFooterGap: 32
    readonly property int aboutFooterDividerTop: 16
    readonly property int aboutFooterDividerBottom: 15
    readonly property int aboutValueFontSize: 14
    readonly property int aboutValueLineHeight: 21

    readonly property int stepperGap: 10
    readonly property int stepperValueMinWidth: 56

    readonly property int animDuration: 150

    // Device check, setup and maintenance screens
    readonly property int setupMaxWidth: 980
    readonly property int setupSectionGap: 14
    readonly property int setupLabelWidth: 150
    readonly property int setupRowGap: 12
    readonly property int setupBodyLineHeight: 20
    readonly property int featureColumns: 2
    readonly property int featureRowGap: 10
    readonly property int featureColumnGap: 32
    readonly property int featureDotSize: 8
    readonly property int featureDotTopMargin: 6
    readonly property color featureDotOn: "#ffffff"
    readonly property color featureDotOff: "#333333"
    readonly property int featureLabelGap: 10
    readonly property int featureFontSize: 14
    readonly property int featureLineHeight: 19
    readonly property int bannerPadV: 12
    readonly property int bannerPadH: 16
    readonly property int bannerGap: 12
    readonly property int bannerRadius: 16
    readonly property color bannerBackground: "#0a0a0a"
    readonly property color bannerBorder: "#2a2a2a"
    readonly property int inputHeight: 42
    readonly property int inputPadH: 14
    readonly property int inputRadius: 12
    readonly property int inputBorderWidth: 1
    readonly property color inputBackground: "#000000"
    readonly property color inputBorder: "#2a2a2a"
    readonly property color inputFocusBorder: "#ffffff"
    readonly property color inputPlaceholder: "#8a8a8a"
    readonly property int inputTextSize: 14
    readonly property int inputLineHeight: 19
    readonly property int logMaxHeight: 200
    readonly property int logPad: 12
    readonly property int logRadius: 12
    readonly property int logFontSize: 11
    readonly property int logLineHeight: 17
    readonly property color logBackground: "#000000"
    readonly property color logText: "#8d8d8d"
    readonly property int progressLabelGap: 8
    readonly property int setupActionGap: 12
    readonly property int setupNoteWidth: 420
    readonly property int codeBlockPadV: 10
    readonly property int codeBlockPadH: 12
    readonly property int codeBlockRadius: 10
    readonly property int setupCodeFontSize: 12
    readonly property int setupHeadingGap: 8
    readonly property int maintenanceGap: 12
}
