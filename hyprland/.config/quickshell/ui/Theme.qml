import QtQuick
import "."

QtObject {
component Colors: QtObject {
    readonly property color notch: Qt.rgba(
        Accent.background.r,
        Accent.background.g,
        Accent.background.b,
        1 - Accent.backgroundTransparency
    )
    readonly property color notchHover: Qt.rgba(
        primaryText.r,
        primaryText.g,
        primaryText.b,
        0.15
    )
    readonly property color primaryText: "#ECECEF"
    readonly property color secondaryText: "#83838C"
    readonly property color accent: Accent.color
    readonly property color outlineVariant: "#3A3F42"
}

    component Radius: QtObject {
        readonly property int xs: 8
        readonly property int sm: 12
        readonly property int md: 16
        readonly property int lg: 20
        readonly property int xl: 28
        readonly property int xxl: 36
        readonly property int pill: 9999
    }

    component Spacing: QtObject {
        readonly property int xs: 4
        readonly property int sm: 8
        readonly property int md: 12
        readonly property int lg: 16
        readonly property int xl: 24
        readonly property int xxl: 32
    }

    component Typography: QtObject {
        readonly property int display: 32
        readonly property int heading1: 24
        readonly property int heading2: 18
        readonly property int bodyLarge: 16
        readonly property int body: 14
        readonly property int caption: 12
        readonly property int label: 11
        readonly property int status: 13
    }

    component Timing: QtObject {
        readonly property int fast: 120
        readonly property int normal: 180
        readonly property int slow: 300
        readonly property int spring: 260
        readonly property int morph: 420
        readonly property int press: 110
        readonly property int hover: 150
        readonly property int stagger: 45
    }

    component NotchSizes: QtObject {
        readonly property int idleWidth: 88
        readonly property int idleHeight: 32
        readonly property int gap: 6
        readonly property int flare: 12
    }

    readonly property Colors colors: Colors {}
    readonly property Radius radius: Radius {}
    readonly property Spacing spacing: Spacing {}
    readonly property Typography typography: Typography {}
    readonly property Timing animation: Timing {}
    readonly property NotchSizes notch: NotchSizes {}
}