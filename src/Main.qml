import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts

ApplicationWindow {
    id: win
    width: 760
    height: 640
    minimumWidth: 480
    minimumHeight: 520
    visible: true
    title: qsTr("Payday")
    color: theme.background

    Material.theme: theme.light ? Material.Light : Material.Dark
    Material.accent: theme.accent
    Material.background: theme.background
    Material.foreground: theme.foreground

    readonly property bool rightToLeft: Qt.application.layoutDirection === Qt.RightToLeft
    // Chinese reads better in a regular weight on the main page; Latin scripts keep their bold display.
    readonly property bool chinese: translator.language.indexOf("zh") === 0
    readonly property int displayWeight: chinese ? Font.Normal : Font.Bold
    readonly property var encouragementPhrases: [
        qsTr("Your hard work is adding up. Payday is on its way."),
        qsTr("One day closer. Keep going — you're doing great!"),
        qsTr("You've earned this payday. Hang in there!"),
        qsTr("Good things are coming your way. Stay positive!"),
        qsTr("Take it one day at a time. You've got this!"),
        qsTr("Your effort today is your reward tomorrow."),
        qsTr("Almost there — be proud of how far you've come."),
        qsTr("Every day you show up counts. Keep shining!"),
        qsTr("Breathe, smile, and keep going. Payday is getting closer."),
        qsTr("You're doing better than you think. Keep it up!"),
        qsTr("Small steps every day add up to big wins. Keep going!"),
        qsTr("A little patience, a little joy — payday will be here soon.")
    ]
    // Single-key shortcuts are off while the payday dialog has the keyboard.
    readonly property bool typing: dayDialog.opened

    function paydayText(value) {
        if (!value || !translator.language)
            return ""
        const locale = Qt.locale()
        return value.toLocaleDateString(locale, locale.dateFormat(Locale.LongFormat))
    }

    onActiveChanged: if (active) backend.refresh()

    Shortcut {
        sequence: "?"
        enabled: !win.typing
        onActivated: help.opened ? help.close() : help.open()
    }
    Shortcut {
        sequence: "Q"
        enabled: !win.typing
        onActivated: Qt.quit()
    }
    Shortcut {
        sequence: "P"
        enabled: !win.typing && !help.opened
        onActivated: dayDialog.open()
    }
    Shortcut {
        sequence: "R"
        enabled: !win.typing && !help.opened
        onActivated: backend.nextEncouragement()
    }
    Shortcut {
        sequence: "Space"
        enabled: !win.typing && !help.opened
        onActivated: dayDialog.open()
    }

    // Right-to-left languages mirror the window; the Translator sets the
    // application's layout direction.
    Item {
        anchors.fill: parent
        LayoutMirroring.enabled: win.rightToLeft
        LayoutMirroring.childrenInherit: true

        Rectangle {
            id: card
            anchors.centerIn: parent
            width: Math.min(parent.width - 48, 640)
            height: Math.min(parent.height - 48, 500)
            color: theme.colors.lighter_background || theme.background
            border.width: 1
            border.color: theme.colors.selection || theme.foreground
            radius: theme.radius

            readonly property int inset: Math.min(44, Math.round(width * 0.075))

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: card.inset
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Label {
                        objectName: "heading"
                        Layout.fillWidth: true
                        text: qsTr("Payday countdown")
                        color: theme.accent
                        font.pixelSize: 16
                        font.weight: win.displayWeight
                        elide: Text.ElideRight
                    }

                    Rectangle {
                        Layout.preferredWidth: scheduleLabel.implicitWidth + 20
                        Layout.preferredHeight: 28
                        color: "transparent"
                        border.width: 1
                        border.color: theme.accent
                        radius: Math.min(4, theme.radius)

                        Label {
                            id: scheduleLabel
                            objectName: "scheduleLabel"
                            anchors.centerIn: parent
                            text: qsTr("Day %1 every month").arg(backend.payday)
                            color: theme.foreground
                            font.pixelSize: 13
                        }
                    }
                }

                Item { Layout.fillHeight: true }

                Label {
                    objectName: "countdown"
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: backend.isPayday ? qsTr("Today is payday!")
                                            : qsTr("%Ln days to go", "", backend.daysLeft)
                    color: theme.accent
                    font.pixelSize: 100
                    font.weight: win.displayWeight
                    fontSizeMode: Text.HorizontalFit
                    minimumPixelSize: 38
                    wrapMode: Text.NoWrap
                    elide: Text.ElideNone
                }

                Label {
                    objectName: "upcoming"
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    text: qsTr("Next payday: %1").arg(win.paydayText(backend.upcomingPayday))
                    color: theme.foreground
                    font.pixelSize: 20
                }

                Label {
                    objectName: "clampedNote"
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    visible: backend.upcomingClamped
                    text: qsTr("That month has no day %1, so payday falls on its last day.").arg(backend.payday)
                    color: theme.foreground
                    opacity: 0.65
                    font.pixelSize: 14
                }

                Label {
                    id: encouragement
                    objectName: "encouragement"
                    Layout.fillWidth: true
                    Layout.topMargin: 2
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    text: win.encouragementPhrases[backend.encouragementIndex % win.encouragementPhrases.length]
                    color: theme.foreground
                    opacity: encouragementHover.hovered ? 1.0 : 0.82
                    font.pixelSize: 15

                    HoverHandler {
                        id: encouragementHover
                        cursorShape: Qt.PointingHandCursor
                    }
                    TapHandler {
                        onTapped: backend.nextEncouragement()
                    }
                }

                Item { Layout.fillHeight: true }

                Button {
                    id: paydayButton
                    objectName: "paydayButton"
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 220
                    Layout.preferredHeight: 46
                    text: qsTr("Set payday")
                    highlighted: true
                    font.pixelSize: 15
                    font.weight: win.displayWeight
                    Material.roundedScale: theme.radius
                    focusPolicy: Qt.NoFocus
                    onClicked: dayDialog.open()

                    // A highlighted button colors its caption by Material's own
                    // rule, so put the readable color on the content item.
                    contentItem: Label {
                        text: paydayButton.text
                        font: paydayButton.font
                        color: theme.accentForeground
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                    }
                }

                Label {
                    Layout.alignment: Qt.AlignHCenter
                    text: qsTr("Press ? for shortcuts")
                    color: theme.foreground
                    opacity: 0.55
                    font.pixelSize: 12
                }
            }
        }
    }

    Popup {
        id: help
        objectName: "help"
        anchors.centerIn: Overlay.overlay
        modal: true
        focus: true
        padding: 24
        background: Rectangle {
            color: theme.colors.lighter_background || theme.background
            border.width: 1
            border.color: theme.colors.selection || theme.foreground
            radius: theme.radius
        }

        ColumnLayout {
            spacing: 12
            // A popup is not an Item and doesn't inherit the window's
            // mirroring, so its content opts in.
            LayoutMirroring.enabled: win.rightToLeft
            LayoutMirroring.childrenInherit: true

            Label {
                text: qsTr("Shortcuts")
                color: theme.accent
                font.pixelSize: 16
                font.bold: true
            }

            Repeater {
                model: [
                    { keys: "Space / P", action: qsTr("Set payday") },
                    { keys: "R", action: qsTr("Another encouraging line") },
                    { keys: "?", action: qsTr("Show or hide the shortcuts") },
                    { keys: "Q", action: qsTr("Quit") }
                ]
                delegate: RowLayout {
                    required property var modelData
                    spacing: 20

                    Label {
                        Layout.preferredWidth: 92
                        text: modelData.keys
                        color: theme.accent
                        font.bold: true
                    }
                    Label {
                        text: modelData.action
                        color: theme.foreground
                    }
                }
            }
        }
    }

    Dialog {
        id: dayDialog
        objectName: "dayDialog"
        anchors.centerIn: Overlay.overlay
        modal: true
        focus: true
        closePolicy: Popup.CloseOnEscape
        padding: 28
        Material.roundedScale: theme.radius

        property string errorText: ""

        function adjust(delta) {
            const parsed = parseInt(dayField.text, 10)
            const current = isNaN(parsed) ? backend.payday : parsed
            const next = Math.min(31, Math.max(1, current + delta))
            dayField.text = String(next)
            errorText = ""
            dayField.forceActiveFocus()
            dayField.selectAll()
        }

        function commit() {
            const text = dayField.text.trim()
            const value = Number(text)
            if (!/^[0-9]+$/.test(text) || !Number.isInteger(value) || value < 1 || value > 31) {
                errorText = qsTr("Enter a day from 1 to 31.")
                dayField.forceActiveFocus()
                dayField.selectAll()
                return
            }
            if (backend.setPayday(value)) {
                close()
            } else {
                errorText = backend.saveError
            }
        }

        onOpened: {
            errorText = ""
            dayField.text = String(backend.payday)
            dayField.forceActiveFocus()
            dayField.selectAll()
        }
        onClosed: errorText = ""

        background: Rectangle {
            color: theme.colors.lighter_background || theme.background
            border.width: 1
            border.color: theme.colors.selection || theme.foreground
            radius: theme.radius
        }

        contentItem: ColumnLayout {
            spacing: 14
            implicitWidth: 380
            LayoutMirroring.enabled: win.rightToLeft
            LayoutMirroring.childrenInherit: true

            Label {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: qsTr("Set payday")
                color: theme.foreground
                font.pixelSize: 24
                font.bold: true
            }

            Label {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: qsTr("Which day of the month do you get paid?")
                color: theme.foreground
                opacity: 0.75
                font.pixelSize: 15
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 10

                Button {
                    id: minusButton
                    objectName: "dayMinus"
                    Layout.preferredWidth: 48
                    Layout.preferredHeight: 52
                    text: "−"
                    flat: true
                    font.pixelSize: 24
                    Material.roundedScale: theme.radius
                    focusPolicy: Qt.NoFocus
                    onClicked: dayDialog.adjust(-1)
                }

                TextField {
                    id: dayField
                    objectName: "dayField"
                    Layout.preferredWidth: 120
                    Layout.preferredHeight: 52
                    font.pixelSize: 32
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    inputMethodHints: Qt.ImhDigitsOnly
                    validator: IntValidator { bottom: 1; top: 31 }
                    Material.roundedScale: theme.radius
                    Keys.priority: Keys.BeforeItem
                    Keys.onReturnPressed: function(event) {
                        dayDialog.commit()
                        event.accepted = true
                    }
                    Keys.onEnterPressed: function(event) {
                        dayDialog.commit()
                        event.accepted = true
                    }
                    onTextEdited: dayDialog.errorText = ""
                }

                Button {
                    id: plusButton
                    objectName: "dayPlus"
                    Layout.preferredWidth: 48
                    Layout.preferredHeight: 52
                    text: "+"
                    flat: true
                    font.pixelSize: 24
                    Material.roundedScale: theme.radius
                    focusPolicy: Qt.NoFocus
                    onClicked: dayDialog.adjust(1)
                }
            }

            Label {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: qsTr("If a month is shorter than this day, payday falls on its last day.")
                color: theme.foreground
                opacity: 0.65
                font.pixelSize: 13
            }

            Label {
                objectName: "dayError"
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                visible: text !== ""
                text: dayDialog.errorText
                color: theme.colors.red || theme.foreground
                font.pixelSize: 14
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Item { Layout.fillWidth: true }

                Button {
                    id: cancelButton
                    objectName: "dayCancel"
                    text: qsTr("Cancel")
                    flat: true
                    Material.roundedScale: theme.radius
                    focusPolicy: Qt.NoFocus
                    onClicked: dayDialog.close()
                }

                Button {
                    id: saveButton
                    objectName: "daySave"
                    text: qsTr("Save")
                    highlighted: true
                    Material.roundedScale: theme.radius
                    focusPolicy: Qt.NoFocus
                    onClicked: dayDialog.commit()

                    contentItem: Label {
                        text: saveButton.text
                        font: saveButton.font
                        color: theme.accentForeground
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }
    }
}
