import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.DCommon.Common
import qs.DCommon.Widgets
import qs.Modules.Plugins
import qs.Modules.DDash

DashCardComponent {
    id: root

    readonly property int hourWeight: options.hourWeight ?? 500
    readonly property int minuteWeight: options.minuteWeight ?? 250
    readonly property real gapRatio: (options.gap ?? 4) / 100

    readonly property string hourText: {
        const h = clock.date.getHours();
        if (SettingsData.use24HourClock)
            return String(h).padStart(2, "0");
        return String(h % 12 === 0 ? 12 : h % 12).padStart(2, "0");
    }
    readonly property string minuteText: String(clock.date.getMinutes()).padStart(2, "0")

    // Same font handling as the built-in clock face: the default UI font is
    // variable, and only Font.Normal resolves to the variable face, so the
    // weight goes through the wght axis. Static fonts use font.weight.
    readonly property string family: Style.fontFor("ui")
    readonly property bool variableFont: family === Style.defaultFontFamily
    readonly property real ref: 100

    function axes(w) {
        return variableFont ? { "wght": w, "opsz": height } : {};
    }

    // Measure at a reference size, then scale to fit the card.
    TextMetrics { id: hm; text: "00"; font.family: root.family; font.pixelSize: root.ref
        font.weight: root.variableFont ? Font.Normal : Math.min(Font.Black, root.hourWeight)
        font.variableAxes: root.axes(root.hourWeight) }
    TextMetrics { id: mm; text: "00"; font.family: root.family; font.pixelSize: root.ref
        font.weight: root.variableFont ? Font.Normal : Math.min(Font.Black, root.minuteWeight)
        font.variableAxes: root.axes(root.minuteWeight) }

    readonly property real rowAdvance: (hm.advanceWidth + mm.advanceWidth) / ref + gapRatio
    readonly property real inkRatio: Math.max(0.01, hm.tightBoundingRect.height / ref)
    readonly property real size: Math.max(1, Math.min((width - pad * 2) / rowAdvance, (height - pad * 2) / inkRatio))

    tone: options.tone ?? "primary"
    pad: options.padding ?? 28

    Row {
        anchors.centerIn: parent
        spacing: root.size * root.gapRatio
        LayoutMirroring.enabled: false

        StyledText {
            text: root.hourText
            color: root.accentColor
            font.family: root.family
            font.pixelSize: root.size
            font.weight: root.variableFont ? Font.Normal : Math.min(Font.Black, root.hourWeight)
            font.variableAxes: root.axes(root.hourWeight)
            font.features: { "tnum": 1 }
            // Vector outlines: crisp at display sizes (default distance-field glyphs go soft).
            renderType: Text.CurveRendering
            wrapMode: Text.NoWrap
            elide: Text.ElideNone
        }
        StyledText {
            text: root.minuteText
            color: root.accentColor
            font.family: root.family
            font.pixelSize: root.size
            font.weight: root.variableFont ? Font.Normal : Math.min(Font.Black, root.minuteWeight)
            font.variableAxes: root.axes(root.minuteWeight)
            font.features: { "tnum": 1 }
            // Vector outlines: crisp at display sizes (default distance-field glyphs go soft).
            renderType: Text.CurveRendering
            wrapMode: Text.NoWrap
            elide: Text.ElideNone
        }
    }

    SystemClock {
        id: clock
        enabled: root.live
        precision: SystemClock.Minutes
    }

    Connections {
        target: SessionService
        function onSessionResumed() {
            if (!root.live)
                return;
            clock.enabled = false;
            clock.enabled = true;
        }
    }
}
