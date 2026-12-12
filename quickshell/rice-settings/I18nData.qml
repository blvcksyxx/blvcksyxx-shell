pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: data
    readonly property string activeLanguage: Prefs.lang === "en" || !Prefs.lang ? "en" : Prefs.lang
    property var active: ({})
    property string loadedLanguage: "en"
    readonly property var d: {
        const tables = ({})
        if (activeLanguage !== "en" && loadedLanguage === activeLanguage) tables[activeLanguage] = active
        return tables
    }

    FileView {
        path: data.activeLanguage === "en" ? "" : Quickshell.shellPath("i18n/" + data.activeLanguage + ".json")
        watchChanges: false
        printErrors: false
        onLoaded: {
            try {
                const table = JSON.parse(text())
                data.active = table && typeof table === "object" && !Array.isArray(table) ? table : ({})
            } catch (e) {
                data.active = ({})
            }
            data.loadedLanguage = data.activeLanguage
        }
        onLoadFailed: { data.active = ({}); data.loadedLanguage = data.activeLanguage }
    }
}
