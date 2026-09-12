import QtQuick
import QtQuick.Window
import Qt5Compat.GraphicalEffects
import SddmComponents 2.0

// Tokyo Night (Night) — misma paleta y tipografia que waybar, swaync y Hyprland.
Rectangle {
    id: root
    width: Screen.width
    height: Screen.height
    color: root.cBase

    // Fix del cursor en Wayland: sin esto queda el cursor de la app anterior.
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.ArrowCursor
        z: -1
    }

    // El tema actual escala con /768; a estos tamaños de fuente se va de madre.
    readonly property real s: Screen.height / 1080

    // Valores exactos de dotfiles/waybar/.config/waybar/style.css.
    readonly property color cBase:    "#1a1b26"
    readonly property color cSurface: "#24283b"
    readonly property color cOverlay: "#414868"
    readonly property color cMuted:   "#565f89"
    readonly property color cFg:      "#c0caf5"
    readonly property color cSubtext: "#a9b1d6"
    readonly property color cBlue:    "#7aa2f7"
    readonly property color cMauve:   "#bb9af7"
    readonly property color cGreen:   "#9ece6a"
    readonly property color cRed:     "#f7768e"

    readonly property string ff: "JetBrainsMono Nerd Font"

    property bool isQuickshell: typeof sddm === "undefined" || sddm.hostName === undefined
    property int sessionIndex: (typeof sessionModel !== "undefined" && sessionModel.lastIndex >= 0) ? sessionModel.lastIndex : 0
    property int userIndex: (typeof userModel !== "undefined" && userModel.lastIndex >= 0) ? userModel.lastIndex : 0
    property real ui: 0
    property bool unlocked: false

    // Acceso a userModel/sessionModel: son QAbstractItemModel, hay que leerlos
    // a traves de una vista. Invisibles a proposito.
    ListView {
        id: sessionHelper
        model: typeof sessionModel !== "undefined" ? sessionModel : null
        currentIndex: root.sessionIndex
        opacity: 0; width: 100; height: 100; z: -100
        delegate: Item { property string sName: model.name || "" }
    }
    ListView {
        id: userHelper
        model: typeof userModel !== "undefined" ? userModel : null
        currentIndex: root.userIndex
        opacity: 0; width: 100; height: 100; z: -100
        delegate: Item {
            property string uName: model.realName || model.name || ""
            property string uLogin: model.name || ""
        }
    }

    // El Loader de lock_shell.qml no propaga `focus: true`, asi que el campo de
    // contraseña no recibe el foco solo. Hay que forzarlo.
    Timer { interval: 300; running: true; onTriggered: pwd.forceActiveFocus() }

    Component.onCompleted: {
        fadeAnim.start()
        // `keyboard` solo existe bajo SDDM; bajo quickshell no esta definido.
        if (typeof keyboard !== "undefined") keyboard.numLock = true
    }
    NumberAnimation {
        id: fadeAnim
        target: root; property: "ui"
        from: 0; to: 1; duration: 600
        easing.type: Easing.OutSine
    }

    // --- Fondo -------------------------------------------------------------
    // bg-blur.jpg lo genera refresh-bg.sh desde el wallpaper actual. Se
    // pre-difumina fuera de QML para no meter shaders en la sesion de bloqueo.
    Image {
        anchors.fill: parent
        source: "bg-blur.jpg"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
    }

    Rectangle {
        anchors.fill: parent
        color: "#bf1a1b26"   // #1a1b26 al 75%
    }

    // Viñeta: oscurece arriba y abajo para que el HUD siempre tenga contraste.
    Rectangle {
        anchors.top: parent.top
        width: parent.width; height: 260 * root.s
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#b316161e" }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width; height: 320 * root.s
        gradient: Gradient {
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 1.0; color: "#cc16161e" }
        }
    }

    // --- Bloque central ----------------------------------------------------
    Column {
        anchors.centerIn: parent
        spacing: 10 * root.s
        opacity: root.ui

        // Reloj
        Text {
            id: clk
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(new Date(), "HH:mm")
            color: root.cFg
            font.family: root.ff
            font.pixelSize: 96 * root.s
            font.weight: Font.Light
            font.letterSpacing: -2 * root.s

            Timer {
                interval: 1000; running: true; repeat: true
                onTriggered: {
                    var now = new Date()
                    clk.text = Qt.formatTime(now, "HH:mm")
                    dateLabel.text = now.toLocaleDateString(Qt.locale(), "dddd, d 'de' MMMM").toUpperCase()
                }
            }

            layer.enabled: true
            layer.effect: DropShadow {
                color: "#99000000"; radius: 12; samples: 17
                horizontalOffset: 0; verticalOffset: 2 * root.s
            }
        }

        // Fecha — el locale del sistema es es_MX, sale en español.
        Text {
            id: dateLabel
            anchors.horizontalCenter: parent.horizontalCenter
            text: new Date().toLocaleDateString(Qt.locale(), "dddd, d 'de' MMMM").toUpperCase()
            color: root.cBlue
            font.family: root.ff
            font.pixelSize: 13 * root.s
            font.letterSpacing: 5 * root.s
        }

        Item { width: 1; height: 34 * root.s }

        // Usuario
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: (userHelper.currentItem && userHelper.currentItem.uName)
                  ? userHelper.currentItem.uName
                  : ((typeof userModel !== "undefined" && userModel.lastUser) ? userModel.lastUser : "usuario")
            color: root.cSubtext
            font.family: root.ff
            font.pixelSize: 15 * root.s
            font.letterSpacing: 1 * root.s
        }

        Item { width: 1; height: 6 * root.s }

        // Campo de contraseña
        Rectangle {
            id: pwdBox
            anchors.horizontalCenter: parent.horizontalCenter
            width: 340 * root.s
            height: 46 * root.s
            radius: 10 * root.s          // mismo radio que los modulos de waybar
            color: "#d924283b"           // #24283b al 85%
            border.width: 2 * root.s
            border.color: root.unlocked ? root.cGreen
                                        : (pwd.activeFocus ? root.cBlue : root.cOverlay)
            Behavior on border.color { ColorAnimation { duration: 180 } }

            TextInput {
                id: pwd
                anchors.fill: parent
                anchors.leftMargin: 16 * root.s
                anchors.rightMargin: 16 * root.s
                color: root.cFg
                font.family: root.ff
                font.pixelSize: 16 * root.s
                font.letterSpacing: 4 * root.s
                echoMode: TextInput.Password
                passwordCharacter: "●"
                passwordMaskDelay: 0
                horizontalAlignment: TextInput.AlignHCenter
                verticalAlignment: TextInput.AlignVCenter
                selectionColor: "#33467c"
                selectedTextColor: root.cFg
                clip: true
                focus: true
                enabled: !root.unlocked

                cursorVisible: false
                cursorDelegate: Item { width: 0; height: 0 }

                property bool wasClicked: false
                onActiveFocusChanged: if (!activeFocus && text.length === 0) wasClicked = false
                onTextEdited: err.text = ""
                Keys.onReturnPressed: root.doLogin()
                Keys.onEnterPressed: root.doLogin()
            }

            Text {
                anchors.centerIn: parent
                text: "Contraseña"
                color: root.cMuted
                font.family: root.ff
                font.pixelSize: 14 * root.s
                font.letterSpacing: 1 * root.s
                opacity: pwd.text.length === 0 ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 200 } }
            }

            Rectangle {
                id: customCursor
                width: 2 * root.s
                height: 20 * root.s
                color: root.cBlue
                radius: 1 * root.s
                anchors.verticalCenter: parent.verticalCenter
                x: pwd.x + pwd.cursorRectangle.x
                visible: pwd.activeFocus && (pwd.text.length > 0 || pwd.wasClicked)
                SequentialAnimation {
                    loops: Animation.Infinite
                    running: customCursor.visible
                    NumberAnimation { target: customCursor; property: "opacity"; from: 1; to: 0.05; duration: 450 }
                    NumberAnimation { target: customCursor; property: "opacity"; from: 0.05; to: 1; duration: 450 }
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    pwd.forceActiveFocus()
                    pwd.wasClicked = true
                }
            }
        }

        // Altura fija: si no, la columna salta cuando aparece el error.
        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            width: pwdBox.width
            height: 22 * root.s
            Text {
                id: err
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: 6 * root.s
                text: ""
                color: root.cRed
                font.family: root.ff
                font.pixelSize: 12 * root.s
                font.letterSpacing: 1 * root.s
                opacity: text === "" ? 0 : 1
                Behavior on opacity { NumberAnimation { duration: 200 } }
            }
        }
    }

    // --- Energia -----------------------------------------------------------
    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 40 * root.s
        spacing: 12 * root.s
        opacity: root.ui

        Repeater {
            model: [
                { glyph: "", action: "reboot",   accent: root.cBlue },
                { glyph: "", action: "poweroff", accent: root.cRed  }
            ]
            delegate: Rectangle {
                width: 44 * root.s
                height: 44 * root.s
                radius: width / 2
                color: pmArea.containsMouse ? "#d924283b" : "transparent"
                border.width: 1 * root.s
                border.color: pmArea.containsMouse ? modelData.accent : "#66414868"
                Behavior on color { ColorAnimation { duration: 150 } }
                Behavior on border.color { ColorAnimation { duration: 150 } }

                Text {
                    anchors.centerIn: parent
                    text: modelData.glyph
                    color: pmArea.containsMouse ? modelData.accent : root.cMuted
                    font.family: root.ff
                    font.pixelSize: 16 * root.s
                    Behavior on color { ColorAnimation { duration: 150 } }
                }

                MouseArea {
                    id: pmArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (typeof sddm === "undefined") return
                        if (modelData.action === "reboot") sddm.reboot()
                        else sddm.powerOff()
                    }
                }
            }
        }
    }

    // --- Autenticacion -----------------------------------------------------
    Connections {
        target: typeof sddm !== "undefined" ? sddm : null

        function onLoginFailed() {
            err.text = "Contraseña incorrecta"
            pwd.text = ""
            pwd.forceActiveFocus()
            shakeAnim.start()
        }

        function onLoginSucceeded() {
            root.unlocked = true
            err.text = ""
        }
    }

    SequentialAnimation {
        id: shakeAnim
        NumberAnimation { target: pwdBox; property: "anchors.horizontalCenterOffset"; to:  9 * root.s; duration: 55 }
        NumberAnimation { target: pwdBox; property: "anchors.horizontalCenterOffset"; to: -9 * root.s; duration: 55 }
        NumberAnimation { target: pwdBox; property: "anchors.horizontalCenterOffset"; to:  5 * root.s; duration: 55 }
        NumberAnimation { target: pwdBox; property: "anchors.horizontalCenterOffset"; to:  0;          duration: 55 }
    }

    function doLogin() {
        if (typeof sddm === "undefined" || root.unlocked) return
        var u = (userHelper.currentItem && userHelper.currentItem.uLogin)
                ? userHelper.currentItem.uLogin
                : ((typeof userModel !== "undefined") ? userModel.lastUser : "")
        sddm.login(u, pwd.text, root.sessionIndex)
    }
}
