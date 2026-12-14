// SPDX-License-Identifier: GPL-3.0-or-later
// Design tokens. Light and dark palettes follow the desktop color scheme.
pragma Singleton
import QtQuick

QtObject {
    id: theme

    // Follows the desktop; can be overridden (e.g. by a future in-app toggle or tests).
    property bool dark: Application.styleHints.colorScheme === Qt.ColorScheme.Dark

    // Surfaces
    readonly property color bg:          dark ? "#0f1115" : "#f5f6f8"
    readonly property color surface:     dark ? "#171a21" : "#ffffff"
    readonly property color surfaceAlt:  dark ? "#1e222b" : "#f0f2f5"
    readonly property color surfaceHover: dark ? "#232833" : "#eef1f6"
    readonly property color border:      dark ? "#2a2f3a" : "#e1e4ea"
    readonly property color borderStrong: dark ? "#3a4150" : "#c9ced8"

    // Text
    readonly property color text:        dark ? "#e8eaef" : "#151820"
    readonly property color textBody:    dark ? "#c3c8d2" : "#3d4452"   // descriptions
    readonly property color textMuted:   dark ? "#9aa1af" : "#5b6271"
    readonly property color textFaint:   dark ? "#7d8492" : "#6e7584"   // still ≥ 4.5:1 on surfaces
    readonly property color textOnAccent: "#ffffff"

    // Accent and semantic colors
    readonly property color accent:      dark ? "#5b8def" : "#2f62d8"
    readonly property color accentHover: dark ? "#7aa3f3" : "#2552bb"
    readonly property color accentFill:  dark ? "#3a6be0" : "#2f62d8"   // button backgrounds (white text ≥ 4.5:1)
    readonly property color accentFillHover: dark ? "#4a78e6" : "#2552bb"
    readonly property color accentSoft:  dark ? "#1c2a47" : "#e8efff"
    readonly property color accentHalo:  dark ? "#151f33" : "#f3f6ff"
    readonly property color success:     dark ? "#3fb27f" : "#1a8a5a"
    readonly property color successSoft: dark ? "#14291f" : "#e4f5ec"
    readonly property color successText: dark ? "#5cc595" : "#1a6e48"   // on successSoft
    // Red is only for the app itself failing and for buttons that erase a
    // drive, never for a test result.
    readonly property color danger:      dark ? "#ef6461" : "#c9302c"
    readonly property color dangerFill:  dark ? "#c43c39" : "#c9302c"   // button backgrounds (white text ≥ 4.5:1)
    readonly property color dangerFillHover: dark ? "#b33431" : "#ad2824"
    readonly property color dangerSoft:  dark ? "#331a1a" : "#fdecec"
    // Orange: the test worked and found a bad drive.
    readonly property color caution:     dark ? "#e8894a" : "#b4530a"
    readonly property color cautionSoft: dark ? "#33210f" : "#fdf0e3"
    readonly property color cautionTrack: dark ? "#4a2c14" : "#fbe6d3"
    readonly property color cautionText: dark ? "#f0a874" : "#8f3f06"
    // Grey: nothing was done to the drive.
    readonly property color neutral:     dark ? "#8a909c" : "#5b6271"
    readonly property color neutralSoft: dark ? "#222630" : "#eceef2"

    // Scale. The layout was designed around a 13 px body font. Body text now
    // uses the desktop's font size (e.g. 12 pt = 16 px in KDE) and every other
    // dimension grows with it, so the proportions hold. It never goes below
    // the original design.
    readonly property real systemFontPx: Application.font.pixelSize > 0
                                         ? Application.font.pixelSize
                                         : Application.font.pointSize * 4 / 3
    readonly property real factor: Math.max(1, systemFontPx / 13)

    // Scales a design-unit size (as drawn at 13 px body text) to the current factor.
    function px(n: real): int { return Math.round(n * factor) }

    // Typography (pixel sizes)
    readonly property int fontDisplay: px(42)      // the progress figure
    readonly property int fontHero: px(24)         // the verdict on the results page
    readonly property int fontPageTitle: px(23)
    readonly property int fontTitle: px(20)
    readonly property int fontHeading: px(15)
    readonly property int fontBody: px(13)
    readonly property int fontSmall: fontBody - 1
    readonly property int fontCaption: fontBody - 2
    readonly property string monoFamily: "monospace"

    // Spacing and shape
    readonly property int spaceXs: px(4)
    readonly property int spaceS: px(8)
    readonly property int spaceM: px(12)
    readonly property int spaceL: px(16)
    readonly property int spaceXl: px(24)
    readonly property int spaceXxl: px(32)
    readonly property int radiusLarge: px(13)
    readonly property int radius: px(11)
    readonly property int radiusSmall: px(8)
    readonly property int controlHeight: px(39)

    // Page frame: content inset and the gap above the footer buttons.
    readonly property int pageMarginX: px(39)
    readonly property int pageMarginTop: px(28)
    readonly property int pageMarginBottom: px(26)

    readonly property int animFast: 120
    readonly property int animNormal: 220

    // Formats seconds as m:ss or h:mm:ss.
    function formatDuration(totalSeconds: int): string {
        const s = Math.max(0, Math.floor(totalSeconds));
        const h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60), sec = s % 60;
        const mm = (h > 0 && m < 10 ? "0" : "") + m;
        return (h > 0 ? h + ":" : "") + mm + ":" + (sec < 10 ? "0" : "") + sec;
    }
}
