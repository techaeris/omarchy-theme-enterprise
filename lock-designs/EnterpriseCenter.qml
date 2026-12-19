// ENTERPRISE: LCARS Edition — Centered Starfleet LCARS Plaque Lockscreen
// Built for Omarchy Lockscreen Explorer (io.github.sirjul1337.lock-explorer).
// Features a centered LCARS plaque on Deep Space Black (#06070a), Starlight White
// (#f2f4fa) clock, and Amber-Gold (#ff9933) / Periwinkle (#9999ff) / Peach-Tan
// (#ff9966) / Lavender (#cc99cc) framing.
// Edit here or with:
//   omarchy-shell lock editDesign my-enterprisecenter
import QtQuick
import QtQuick.Effects
import Quickshell
import qs.Commons
import "../plugins/io.github.sirjul1337.lock-explorer/designs"

DesignBase {
  id: lock
  inputItem: field.input
  chromeRadius: 12

  // ENTERPRISE: LCARS Edition Palette
  readonly property color deepSpace: "#06070a"
  readonly property color consolePanel: "#0c0e14"
  readonly property color starshipSlate: "#1a1d28"
  readonly property color lcarsPlum: "#332b40"
  readonly property color cardSurface: Qt.rgba(6 / 255, 7 / 255, 10 / 255, 0.90)
  readonly property color inputFill: Qt.rgba(12 / 255, 14 / 255, 20 / 255, 0.96)
  readonly property color softShadow: Qt.rgba(2 / 255, 3 / 255, 6 / 255, 0.82)
  readonly property color bridgeWhite: "#d8dce6"
  readonly property color starlightWhite: "#f2f4fa"
  readonly property color sensorGray: "#7a8296"
  readonly property color amberGold: "#ff9933"
  readonly property color brightAmber: "#ffbb66"
  readonly property color peachTan: "#ff9966"
  readonly property color brightPeach: "#ffaa88"
  readonly property color periwinkle: "#9999ff"
  readonly property color brightPeriwinkle: "#b3b3ff"
  readonly property color lavender: "#cc99cc"
  readonly property color iceCyan: "#88ccff"
  readonly property color systemsGreen: "#99cc66"

  readonly property string displayFont: {
    var fams = Qt.fontFamilies()
    var preferred = ["Bahnschrift", "Tw Cen MT Condensed", "Space Grotesk", "Adwaita Sans", "DejaVu Sans"]
    for (var i = 0; i < preferred.length; i++) {
      if (fams.indexOf(preferred[i]) !== -1) return preferred[i]
    }
    return "sans-serif"
  }

  readonly property string monoFont: {
    var fams = Qt.fontFamilies()
    var preferred = ["JetBrainsMono Nerd Font", "Adwaita Mono", "Liberation Mono", "DejaVu Sans Mono"]
    for (var i = 0; i < preferred.length; i++) {
      if (fams.indexOf(preferred[i]) !== -1) return preferred[i]
    }
    return "monospace"
  }

  property bool useImperial: true

  function parseWeatherUnit(jsonText) {
    try {
      var cfg = JSON.parse(jsonText)
      if (cfg && Array.isArray(cfg.plugins)) {
        for (var i = 0; i < cfg.plugins.length; i++) {
          var p = cfg.plugins[i]
          if (p && p.id === "io.github.sirjul1337.lock-explorer" && typeof p.weatherUnit === "string") {
            var pu = p.weatherUnit.toLowerCase()
            if (pu === "metric" || pu === "c") return false
            if (pu === "imperial" || pu === "f") return true
          }
        }
      }
      var layout = cfg && cfg.bar && cfg.bar.layout
      if (layout && typeof layout === "object") {
        var zones = Object.keys(layout)
        for (var z = 0; z < zones.length; z++) {
          var list = layout[zones[z]]
          if (!Array.isArray(list)) continue
          for (var j = 0; j < list.length; j++) {
            var entry = list[j]
            if (entry && entry.id === "omarchy.weather" && typeof entry.unit === "string") {
              var u = entry.unit.toLowerCase()
              if (u === "metric") return false
              if (u === "imperial") return true
            }
          }
        }
      }
    } catch (e) {}
    return true
  }

  CappedFile {
    path: Quickshell.env("HOME") + "/.config/omarchy/shell.json"
    maxBytes: 65536
    onLoaded: lock.useImperial = lock.parseWeatherUnit(text())
  }

  LiveWeather {
    id: weather
    lock: lock
  }

  readonly property string weatherTemp: weather.current
    ? (lock.useImperial ? weather.current.temp_F + "°F" : weather.current.temp_C + "°C")
    : ""
  readonly property string weatherDisplay: weatherTemp.length > 0
    ? (weather.condition.length > 0 ? weatherTemp + "  •  " + weather.condition.toUpperCase() : weatherTemp)
    : ""

  readonly property bool activeInput: lock.authenticatingPassword || lock.passwordText.length > 0

  // 1. Active ENTERPRISE: LCARS Edition wallpaper with deep-space vignette
  Wallpaper {
    anchors.fill: parent
    lock: lock
    blur: 0.04
    dim: 0.20
    contrast: 0.04
    vignette: true
    vignetteTop: 0.28
    vignetteMiddle: 0.06
    vignetteBottom: 0.36
  }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    onClicked: { lock.wakeRequested(); lock.forcePasswordFocus() }
    onPositionChanged: lock.wakeRequested()
  }

  // 2. Centered Starfleet LCARS Plaque
  Rectangle {
    id: centerPlaque
    visible: !lock.hideTime
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: authStack.top
    anchors.bottomMargin: Math.round(Math.max(36, Math.min(72, lock.height * 0.056)))
    width: Math.max(clockCol.implicitWidth + 196, 650)
    height: clockCol.implicitHeight + 114
    radius: 22
    color: lock.cardSurface
    border.width: 1
    border.color: lock.starshipSlate
    clip: true

    layer.enabled: true
    layer.effect: MultiEffect {
      shadowEnabled: true
      shadowColor: lock.softShadow
      shadowBlur: 0.86
      shadowVerticalOffset: 14
    }

    // LCARS Rounded Corner Frame & Subtle Deflector Telemetry Arcs
    Canvas {
      id: lcarsFrame
      anchors.fill: parent
      onPaint: {
        var ctx = getContext("2d")
        ctx.clearRect(0, 0, width, height)
        var cx = width / 2
        var cy = height / 2

        // Subtle navigational deflector concentric rings behind clock
        ctx.save()
        ctx.strokeStyle = "rgba(255,153,51,0.12)"
        ctx.lineWidth = 1.4
        ctx.beginPath()
        ctx.arc(cx, cy, Math.min(width, height) * 0.43, 0, Math.PI * 2)
        ctx.stroke()

        ctx.strokeStyle = "rgba(153,153,255,0.14)"
        ctx.setLineDash([6, 8])
        ctx.beginPath()
        ctx.arc(cx, cy, Math.min(width, height) * 0.36, 0, Math.PI * 2)
        ctx.stroke()
        ctx.setLineDash([])

        // Left Amber-Gold & Right Periwinkle outer orbital arcs
        ctx.strokeStyle = "rgba(255,153,51,0.34)"
        ctx.lineWidth = 2.0
        ctx.beginPath()
        ctx.arc(cx, cy, Math.min(width, height) * 0.46, Math.PI * 0.72, Math.PI * 1.28)
        ctx.stroke()

        ctx.strokeStyle = "rgba(153,153,255,0.34)"
        ctx.beginPath()
        ctx.arc(cx, cy, Math.min(width, height) * 0.46, -Math.PI * 0.28, Math.PI * 0.28)
        ctx.stroke()
        ctx.restore()

        // Helper for rounded pills
        function fillPill(x, y, w, h, r, col) {
          ctx.fillStyle = col
          ctx.beginPath()
          ctx.moveTo(x + r, y)
          ctx.lineTo(x + w - r, y)
          ctx.quadraticCurveTo(x + w, y, x + w, y + r)
          ctx.lineTo(x + w, y + h - r)
          ctx.quadraticCurveTo(x + w, y + h, x + w - r, y + h)
          ctx.lineTo(x + r, y + h)
          ctx.quadraticCurveTo(x, y + h, x, y + h - r)
          ctx.lineTo(x, y + r)
          ctx.quadraticCurveTo(x, y, x + r, y)
          ctx.closePath()
          ctx.fill()
        }

        // Top LCARS segmented header rail
        var pad = 16
        var barH = 10
        fillPill(pad, pad, 128, barH, 5, "#ff9933")
        fillPill(pad + 136, pad, 62, barH, 5, "#ff9966")
        fillPill(width - pad - 198, pad, 62, barH, 5, "#cc99cc")
        fillPill(width - pad - 128, pad, 128, barH, 5, "#9999ff")

        // Bottom LCARS segmented footer rail
        var by = height - pad - barH
        fillPill(pad, by, 140, barH, 5, "#9999ff")
        fillPill(pad + 148, by, 48, barH, 5, "#88ccff")
        fillPill(width - pad - 196, by, 48, barH, 5, "#ff9966")
        fillPill(width - pad - 140, by, 140, barH, 5, "#ff9933")

        // Side LCARS vertical capsule accents
        fillPill(pad, pad + 26, 8, height * 0.30, 4, "#ff9933")
        fillPill(pad, height - pad - 26 - height * 0.30, 8, height * 0.30, 4, "#cc99cc")
        fillPill(width - pad - 8, pad + 26, 8, height * 0.30, 4, "#9999ff")
        fillPill(width - pad - 8, height - pad - 26 - height * 0.30, 8, height * 0.30, 4, "#88ccff")
      }
      onWidthChanged: requestPaint()
      onHeightChanged: requestPaint()
    }

    Column {
      id: clockCol
      anchors.centerIn: parent
      spacing: 10

      // Starfleet LCARS Eyebrow
      Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 12

        Rectangle {
          width: 28; height: 4; radius: 2
          anchors.verticalCenter: parent.verticalCenter
          color: lock.amberGold
        }

        Text {
          text: "U.S.S. ENTERPRISE  //  NCC-1701-D"
          textFormat: Text.PlainText
          color: lock.amberGold
          font.family: lock.monoFont
          font.pixelSize: Math.round(Style.font.baseSize * 0.80)
          font.weight: Font.Bold
          font.letterSpacing: 3.0
        }

        Rectangle {
          width: 28; height: 4; radius: 2
          anchors.verticalCenter: parent.verticalCenter
          color: lock.periwinkle
        }
      }

      // Centered Starlight White (#f2f4fa) Clock with subtle Amber/Periwinkle glow
      Item {
        anchors.horizontalCenter: parent.horizontalCenter
        width: mainClockRow.implicitWidth + 12
        height: mainClockRow.implicitHeight

        Row {
          anchors.centerIn: parent
          anchors.horizontalCenterOffset: -2.0
          spacing: 8
          opacity: 0.24

          Text {
            text: lock.clock("HH")
            textFormat: Text.PlainText
            color: lock.amberGold
            font.family: lock.displayFont
            font.pixelSize: Math.round(Style.font.baseSize * 8.0)
            font.weight: Font.Bold
            font.letterSpacing: 6
          }
          Text {
            text: ":"
            textFormat: Text.PlainText
            color: lock.amberGold
            font.family: lock.displayFont
            font.pixelSize: Math.round(Style.font.baseSize * 7.0)
            font.weight: Font.Bold
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -6
          }
          Text {
            text: lock.clock("mm")
            textFormat: Text.PlainText
            color: lock.amberGold
            font.family: lock.displayFont
            font.pixelSize: Math.round(Style.font.baseSize * 8.0)
            font.weight: Font.Bold
            font.letterSpacing: 6
          }
        }

        Row {
          anchors.centerIn: parent
          anchors.horizontalCenterOffset: 2.0
          spacing: 8
          opacity: 0.24

          Text {
            text: lock.clock("HH")
            textFormat: Text.PlainText
            color: lock.periwinkle
            font.family: lock.displayFont
            font.pixelSize: Math.round(Style.font.baseSize * 8.0)
            font.weight: Font.Bold
            font.letterSpacing: 6
          }
          Text {
            text: ":"
            textFormat: Text.PlainText
            color: lock.periwinkle
            font.family: lock.displayFont
            font.pixelSize: Math.round(Style.font.baseSize * 7.0)
            font.weight: Font.Bold
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -6
          }
          Text {
            text: lock.clock("mm")
            textFormat: Text.PlainText
            color: lock.periwinkle
            font.family: lock.displayFont
            font.pixelSize: Math.round(Style.font.baseSize * 8.0)
            font.weight: Font.Bold
            font.letterSpacing: 6
          }
        }

        Row {
          id: mainClockRow
          anchors.centerIn: parent
          spacing: 8

          Text {
            text: lock.clock("HH")
            textFormat: Text.PlainText
            color: lock.starlightWhite
            font.family: lock.displayFont
            font.pixelSize: Math.round(Style.font.baseSize * 8.0)
            font.weight: Font.Bold
            font.letterSpacing: 6
          }

          Text {
            text: ":"
            textFormat: Text.PlainText
            color: lock.amberGold
            font.family: lock.displayFont
            font.pixelSize: Math.round(Style.font.baseSize * 7.0)
            font.weight: Font.Bold
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -6
          }

          Text {
            text: lock.clock("mm")
            textFormat: Text.PlainText
            color: lock.starlightWhite
            font.family: lock.displayFont
            font.pixelSize: Math.round(Style.font.baseSize * 8.0)
            font.weight: Font.Bold
            font.letterSpacing: 6
          }
        }
      }

      // LCARS Segmented Telemetry Divider
      Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 8

        Rectangle { width: 84; height: 6; radius: 3; color: lock.amberGold }
        Rectangle { width: 46; height: 6; radius: 3; color: lock.peachTan }
        Rectangle { width: 22; height: 6; radius: 3; color: lock.iceCyan }
        Rectangle { width: 46; height: 6; radius: 3; color: lock.lavender }
        Rectangle { width: 84; height: 6; radius: 3; color: lock.periwinkle }
      }

      // Date readout
      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        topPadding: 4
        text: (lock.date("dddd") + "  •  " + lock.date("MMMM d, yyyy")).toUpperCase()
        textFormat: Text.PlainText
        color: lock.bridgeWhite
        font.family: lock.monoFont
        font.pixelSize: Math.round(Style.font.baseSize * 0.94)
        font.weight: Font.Medium
        font.letterSpacing: 2.6
      }

      // Live weather readout
      Text {
        visible: lock.weatherDisplay.length > 0
        anchors.horizontalCenter: parent.horizontalCenter
        topPadding: 2
        text: lock.weatherDisplay
        textFormat: Text.PlainText
        color: lock.iceCyan
        font.family: lock.monoFont
        font.pixelSize: Math.round(Style.font.baseSize * 0.86)
        font.weight: Font.Medium
        font.letterSpacing: 2.2
      }
    }
  }

  // 3. Centered LCARS Passcode Console & Status Pill
  Column {
    id: authStack
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.verticalCenter: parent.verticalCenter
    anchors.verticalCenterOffset: Math.round(lock.height * 0.17)
    spacing: 14

    PasswordField {
      id: field
      lock: lock
      anchors.horizontalCenter: parent.horizontalCenter
      width: 390
      height: 50
      radius: 25
      outlineThickness: 2
      showLockGlyph: false
      shakeOnFail: true
      textAlignment: TextInput.AlignHCenter
      placeholder: lock.tr("ENTER COMMAND CODE")
      color: lock.inputFill
      textColor: lock.starlightWhite
      mutedColor: lock.sensorGray
      accentColor: lock.amberGold
      errorColor: lock.brightPeach
      outlineColor: lock.activeInput ? lock.amberGold : lock.withAlpha(lock.periwinkle, 0.72)
      outlineErrorColor: lock.peachTan
    }

    Binding {
      target: field.input
      property: "color"
      value: field.revealed ? lock.starlightWhite : lock.bridgeWhite
    }

    Rectangle {
      anchors.horizontalCenter: parent.horizontalCenter
      opacity: lock.snapshotMode ? 0 : 1
      width: statusText.implicitWidth + 40
      height: 30
      radius: 15
      color: lock.cardSurface
      border.width: 1
      border.color: lock.failedAttempts > 0 ? lock.peachTan : lock.withAlpha(lock.amberGold, 0.65)

      Text {
        id: statusText
        anchors.centerIn: parent
        text: lock.failedAttempts > 0
          ? lock.tr(lock.failedAttempts === 1 ? "1 AUTHORIZATION DENIED" : "%1 AUTHORIZATIONS DENIED").arg(lock.failedAttempts)
          : (lock.userName.toUpperCase() + "  //  LCARS 47-1701  •  PRESS ENTER")
        textFormat: Text.PlainText
        color: lock.failedAttempts > 0 ? lock.brightPeach : lock.bridgeWhite
        font.family: lock.monoFont
        font.pixelSize: Math.round(Style.font.baseSize * 0.80)
        font.weight: Font.Medium
        font.letterSpacing: 2.0
      }
    }
  }
}
