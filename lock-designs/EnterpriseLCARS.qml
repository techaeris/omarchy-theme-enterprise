// ENTERPRISE: LCARS Edition — Asymmetric Left-Aligned LCARS Bridge HUD Lockscreen
// Built for Omarchy Lockscreen Explorer (io.github.sirjul1337.lock-explorer).
// Anchored bottom-left as an authentic TNG LCARS bridge console HUD with sweeping
// rounded elbow framing in Amber-Gold (#ff9933), Peach-Tan (#ff9966), Periwinkle
// (#9999ff), Lavender (#cc99cc), and Ice Cyan (#88ccff) on Deep Space (#06070a).
// Edit here or with:
//   omarchy-shell lock editDesign my-enterpriselcars
import QtQuick
import QtQuick.Effects
import Quickshell
import qs.Commons
import "../plugins/io.github.sirjul1337.lock-explorer/designs"

DesignBase {
  id: lock
  inputItem: field.input
  chromeRadius: 14

  readonly property int marginX: Math.round(Math.max(48, width * 0.052))
  readonly property int marginY: Math.round(Math.max(44, height * 0.062))
  readonly property int panelWidth: Math.min(520, Math.round(width * 0.37))

  // ENTERPRISE: LCARS Edition Palette
  readonly property color deepSpace: "#06070a"
  readonly property color consolePanel: "#0c0e14"
  readonly property color starshipSlate: "#1a1d28"
  readonly property color lcarsPlum: "#332b40"
  readonly property color hudPanel: Qt.rgba(6 / 255, 7 / 255, 10 / 255, 0.92)
  readonly property color consoleStrip: Qt.rgba(12 / 255, 14 / 255, 20 / 255, 0.96)
  readonly property color softShadow: Qt.rgba(2 / 255, 3 / 255, 6 / 255, 0.80)
  readonly property color bridgeWhite: "#d8dce6"
  readonly property color starlightWhite: "#f2f4fa"
  readonly property color sensorGray: "#7a8296"
  readonly property color amberGold: "#ff9933"
  readonly property color brightAmber: "#ffbb66"
  readonly property color peachTan: "#ff9966"
  readonly property color brightPeach: "#ffaa88"
  readonly property color periwinkle: "#9999ff"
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

  // 1. Crisp ENTERPRISE: LCARS Edition wallpaper backdrop
  Wallpaper {
    anchors.fill: parent
    lock: lock
    blur: 0.03
    dim: 0.14
    contrast: 0.04
    vignette: true
    vignetteTop: 0.18
    vignetteMiddle: 0.0
    vignetteBottom: 0.30
  }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    onClicked: { lock.wakeRequested(); lock.forcePasswordFocus() }
    onPositionChanged: lock.wakeRequested()
  }

  // 2. Top-Left Starfleet Bridge Status Placard
  Rectangle {
    anchors.left: parent.left
    anchors.top: parent.top
    anchors.leftMargin: lock.marginX
    anchors.topMargin: Math.round(lock.marginY * 0.78)
    opacity: lock.snapshotMode ? 0 : 1
    width: topBadgeRow.implicitWidth + 46
    height: 36
    radius: 18
    color: lock.hudPanel
    border.width: 1
    border.color: lock.withAlpha(lock.amberGold, 0.65)
    clip: true

    // Left Amber-Gold pill cap
    Rectangle {
      anchors.left: parent.left
      anchors.top: parent.top
      anchors.bottom: parent.bottom
      width: 14
      color: lock.amberGold
    }

    // Right Periwinkle pill cap
    Rectangle {
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.bottom: parent.bottom
      width: 10
      color: lock.periwinkle
    }

    Row {
      id: topBadgeRow
      anchors.centerIn: parent
      anchors.horizontalCenterOffset: 2
      spacing: 10

      Rectangle {
        width: 7; height: 7; radius: 3.5
        anchors.verticalCenter: parent.verticalCenter
        color: lock.systemsGreen
      }

      Text {
        text: lock.fingerprintConfigured
          ? lock.fingerprintHint(lock.tr("BIOMETRIC SCAN")).toUpperCase()
          : "LCARS 47-1701  //  MAIN BRIDGE HUD"
        textFormat: Text.PlainText
        color: lock.starlightWhite
        font.family: lock.monoFont
        font.pixelSize: Math.round(Style.font.baseSize * 0.80)
        font.weight: Font.Bold
        font.letterSpacing: 2.2
        anchors.verticalCenter: parent.verticalCenter
      }
    }
  }

  // 3. Asymmetric Bottom-Left LCARS Bridge Console HUD
  Rectangle {
    id: hudBlock
    anchors.left: parent.left
    anchors.bottom: parent.bottom
    anchors.leftMargin: lock.marginX
    anchors.bottomMargin: lock.marginY
    width: lock.panelWidth
    height: blockCol.implicitHeight + 76
    radius: 26
    color: lock.hudPanel
    border.width: 1
    border.color: lock.starshipSlate
    clip: true

    layer.enabled: true
    layer.effect: MultiEffect {
      shadowEnabled: true
      shadowColor: lock.softShadow
      shadowBlur: 0.80
      shadowVerticalOffset: 12
    }

    // Authentic TNG LCARS Sweeping Left Column + Top/Bottom Elbows
    Canvas {
      id: lcarsElbowFrame
      anchors.fill: parent
      onPaint: {
        var ctx = getContext("2d")
        ctx.clearRect(0, 0, width, height)

        var x0 = 10
        var y0 = 10
        var x1 = width - 10
        var y1 = height - 10
        var stemW = 46
        var railH = 14
        var outR = 20
        var inR = 12

        // Top-left LCARS elbow (Amber-Gold #ff9933)
        ctx.fillStyle = "#ff9933"
        ctx.beginPath()
        ctx.moveTo(x0, y0 + 76)
        ctx.lineTo(x0, y0 + outR)
        ctx.quadraticCurveTo(x0, y0, x0 + outR, y0)
        ctx.lineTo(x0 + 180, y0)
        ctx.lineTo(x0 + 180, y0 + railH)
        ctx.lineTo(x0 + stemW + inR, y0 + railH)
        ctx.quadraticCurveTo(x0 + stemW, y0 + railH, x0 + stemW, y0 + railH + inR)
        ctx.lineTo(x0 + stemW, y0 + 76)
        ctx.closePath()
        ctx.fill()

        // Top rail accent segments
        ctx.fillStyle = "#ff9966"
        ctx.fillRect(x0 + 186, y0, 74, railH)
        ctx.fillStyle = "#9999ff"
        ctx.fillRect(x0 + 266, y0, 96, railH)
        ctx.fillStyle = "#cc99cc"
        ctx.beginPath()
        ctx.moveTo(x0 + 368, y0)
        ctx.lineTo(x1 - railH / 2, y0)
        ctx.arc(x1 - railH / 2, y0 + railH / 2, railH / 2, -Math.PI / 2, Math.PI / 2)
        ctx.lineTo(x0 + 368, y0 + railH)
        ctx.closePath()
        ctx.fill()

        // Middle left-column vertical LCARS blocks
        var midTop = y0 + 82
        var midBot = y1 - 82
        var availH = Math.max(40, midBot - midTop)
        var gap = 6
        var h1 = Math.floor((availH - 2 * gap) * 0.36)
        var h2 = Math.floor((availH - 2 * gap) * 0.32)
        var h3 = availH - 2 * gap - h1 - h2

        ctx.fillStyle = "#9999ff"
        ctx.fillRect(x0, midTop, stemW, h1)
        ctx.fillStyle = "#cc99cc"
        ctx.fillRect(x0, midTop + h1 + gap, stemW, h2)
        ctx.fillStyle = "#88ccff"
        ctx.fillRect(x0, midTop + h1 + h2 + 2 * gap, stemW, h3)

        // Bottom-left LCARS elbow (Peach-Tan #ff9966)
        ctx.fillStyle = "#ff9966"
        ctx.beginPath()
        ctx.moveTo(x0, y1 - 76)
        ctx.lineTo(x0 + stemW, y1 - 76)
        ctx.lineTo(x0 + stemW, y1 - railH - inR)
        ctx.quadraticCurveTo(x0 + stemW, y1 - railH, x0 + stemW + inR, y1 - railH)
        ctx.lineTo(x0 + 170, y1 - railH)
        ctx.lineTo(x0 + 170, y1)
        ctx.lineTo(x0 + outR, y1)
        ctx.quadraticCurveTo(x0, y1, x0, y1 - outR)
        ctx.closePath()
        ctx.fill()

        // Bottom rail accent segments
        ctx.fillStyle = "#9999ff"
        ctx.fillRect(x0 + 176, y1 - railH, 92, railH)
        ctx.fillStyle = "#cc99cc"
        ctx.fillRect(x0 + 274, y1 - railH, 68, railH)
        ctx.fillStyle = "#ff9933"
        ctx.beginPath()
        ctx.moveTo(x0 + 348, y1 - railH)
        ctx.lineTo(x1 - railH / 2, y1 - railH)
        ctx.arc(x1 - railH / 2, y1 - railH / 2, railH / 2, -Math.PI / 2, Math.PI / 2)
        ctx.lineTo(x0 + 348, y1)
        ctx.closePath()
        ctx.fill()
      }
      onWidthChanged: requestPaint()
      onHeightChanged: requestPaint()
    }

    // Left rail subtle dark LCARS numeric indicators
    Column {
      anchors.left: parent.left
      anchors.leftMargin: 15
      anchors.top: parent.top
      anchors.topMargin: 56
      spacing: 42
      Text { text: "1701"; color: lock.deepSpace; font.family: lock.monoFont; font.pixelSize: 10; font.weight: Font.Bold }
      Text { text: "47-D"; color: lock.deepSpace; font.family: lock.monoFont; font.pixelSize: 10; font.weight: Font.Bold }
      Text { text: "WARP"; color: lock.deepSpace; font.family: lock.monoFont; font.pixelSize: 10; font.weight: Font.Bold }
    }

    Column {
      id: blockCol
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      anchors.leftMargin: 74
      anchors.rightMargin: 22
      spacing: 11

      // Eyebrow row
      Row {
        visible: !lock.hideTime
        width: parent.width
        spacing: 8

        Rectangle {
          width: 18; height: 6; radius: 3
          anchors.verticalCenter: parent.verticalCenter
          color: lock.amberGold
        }

        Text {
          text: "NCC-1701-D"
          textFormat: Text.PlainText
          color: lock.amberGold
          font.family: lock.monoFont
          font.pixelSize: Math.round(Style.font.baseSize * 0.78)
          font.weight: Font.Bold
          font.letterSpacing: 2.2
        }

        Text {
          text: "//  ENTERPRISE LCARS"
          textFormat: Text.PlainText
          color: lock.periwinkle
          font.family: lock.monoFont
          font.pixelSize: Math.round(Style.font.baseSize * 0.78)
          font.weight: Font.Bold
          font.letterSpacing: 1.6
        }
      }

      // Bold Starlight White Clock
      Text {
        visible: !lock.hideTime
        width: parent.width
        text: lock.clock("HH:mm")
        textFormat: Text.PlainText
        color: lock.starlightWhite
        font.family: lock.displayFont
        font.pixelSize: Math.round(Style.font.baseSize * 5.8)
        font.weight: Font.Bold
        font.letterSpacing: 4
        minimumPixelSize: 30
        fontSizeMode: Text.HorizontalFit
        lineHeight: 0.92
      }

      // LCARS Bridge Telemetry Strip
      Rectangle {
        visible: !lock.hideTime
        width: parent.width
        height: 28
        radius: 14
        color: lock.consoleStrip
        border.width: 1
        border.color: lock.starshipSlate

        Row {
          anchors.left: parent.left
          anchors.leftMargin: 12
          anchors.verticalCenter: parent.verticalCenter
          spacing: 6

          Rectangle { width: 10; height: 6; radius: 3; anchors.verticalCenter: parent.verticalCenter; color: lock.amberGold }
          Rectangle { width: 10; height: 6; radius: 3; anchors.verticalCenter: parent.verticalCenter; color: lock.peachTan }
          Rectangle { width: 10; height: 6; radius: 3; anchors.verticalCenter: parent.verticalCenter; color: lock.periwinkle }

          Text {
            text: "LCARS // #06070A"
            textFormat: Text.PlainText
            color: lock.bridgeWhite
            font.family: lock.monoFont
            font.pixelSize: Math.round(Style.font.baseSize * 0.70)
            font.weight: Font.Medium
            font.letterSpacing: 1.5
            anchors.verticalCenter: parent.verticalCenter
          }
        }

        Row {
          anchors.right: parent.right
          anchors.rightMargin: 12
          anchors.verticalCenter: parent.verticalCenter
          spacing: 6

          Text {
            text: "WARP OK"
            textFormat: Text.PlainText
            color: lock.systemsGreen
            font.family: lock.monoFont
            font.pixelSize: Math.round(Style.font.baseSize * 0.70)
            font.weight: Font.Bold
            anchors.verticalCenter: parent.verticalCenter
          }

          Rectangle { width: 6; height: 6; radius: 3; anchors.verticalCenter: parent.verticalCenter; color: lock.iceCyan }
        }
      }

      // Date + live weather column
      Column {
        visible: !lock.hideTime
        spacing: 3

        Text {
          text: (lock.date("dddd") + "  //  " + lock.date("d MMM yyyy")).toUpperCase()
          textFormat: Text.PlainText
          color: lock.bridgeWhite
          font.family: lock.monoFont
          font.pixelSize: Math.round(Style.font.baseSize * 0.90)
          font.weight: Font.Medium
          font.letterSpacing: 2.0
        }

        Text {
          visible: lock.weatherDisplay.length > 0
          text: lock.weatherDisplay
          textFormat: Text.PlainText
          color: lock.iceCyan
          font.family: lock.monoFont
          font.pixelSize: Style.font.bodySmall
          font.weight: Font.Medium
          font.letterSpacing: 1.6
        }
      }

      // Bridge Console Passcode Field
      PasswordField {
        id: field
        lock: lock
        width: parent.width
        height: 46
        radius: 23
        outlineThickness: 2
        showLockGlyph: true
        shakeOnFail: true
        textAlignment: TextInput.AlignLeft
        placeholder: lock.tr("COMMAND CODE")
        color: lock.consoleStrip
        textColor: lock.starlightWhite
        mutedColor: lock.sensorGray
        accentColor: lock.amberGold
        errorColor: lock.brightPeach
        outlineColor: lock.activeInput ? lock.amberGold : lock.withAlpha(lock.periwinkle, 0.65)
        outlineErrorColor: lock.peachTan
      }

      Binding {
        target: field.input
        property: "color"
        value: field.revealed ? lock.starlightWhite : lock.bridgeWhite
      }

      // Footer status row
      Row {
        width: parent.width
        spacing: 8
        opacity: lock.snapshotMode ? 0 : 1

        Rectangle {
          width: 16; height: 4; radius: 2
          anchors.verticalCenter: parent.verticalCenter
          color: lock.failedAttempts > 0 ? lock.peachTan : lock.systemsGreen
        }

        Text {
          text: lock.failedAttempts > 0
            ? lock.tr(lock.failedAttempts === 1 ? "1 AUTHORIZATION DENIED" : "%1 AUTHORIZATIONS DENIED").arg(lock.failedAttempts)
            : (lock.userName.toUpperCase() + "  •  BRIDGE LOCKED")
          textFormat: Text.PlainText
          color: lock.failedAttempts > 0 ? lock.brightPeach : lock.bridgeWhite
          font.family: lock.monoFont
          font.pixelSize: Style.font.bodySmall
          font.weight: Font.Medium
          font.letterSpacing: 1.6
        }
      }
    }
  }
}
