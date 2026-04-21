#NoEnv
#SingleInstance, Force
#Persistent
SetBatchLines, -1
SetTitleMatchMode, 2

global HeroMap := {}
global AliasMap := {}
global HeroNames := []
global FilteredHeroes := []
global CurrentHeroPid := 0
global CurrentHeroName := ""
global IndexFile := A_ScriptDir . "\heroes_index.ini"

Init()
return

Init() {
    global
    LoadIndex()

    Gui, New, +AlwaysOnTop +ToolWindow +HwndManagerHwnd, Dota 2 Hero Script Loader
    Gui, Margin, 12, 10
    Gui, Font, s10, Segoe UI
    Gui, Add, Text,, Hero suchen (z.B. INV):
    Gui, Add, Edit, vSearchInput w420 gOnSearchChange
    Gui, Add, ListBox, vHeroList w420 r12 gOnHeroListEvent
    Gui, Add, Button, w130 gActivateSelected Default, Aktivieren (Enter)
    Gui, Add, Button, x+8 w130 gReloadIndex, Index neu laden
    Gui, Add, Text, xm y+10 vStatusLine w420, Bereit. Ctrl+Space in Dota 2 öffnet/schließt den Loader.

    UpdateFilteredHeroes("")
    Gui, Hide
}

#IfWinActive ahk_exe dota2.exe
^Space::ToggleManager()
#IfWinActive

ToggleManager() {
    WinGet, style, MinMax, Dota 2 Hero Script Loader
    if WinExist("Dota 2 Hero Script Loader") {
        WinGet, activeWindowId, ID, A
        WinGet, managerId, ID, Dota 2 Hero Script Loader
        if (activeWindowId = managerId) {
            Gui, Hide
            return
        }
    }

    Gui, Show
    GuiControl, Focus, SearchInput
    GuiControl,, SearchInput,
    UpdateFilteredHeroes("")
}

LoadIndex() {
    global HeroMap, AliasMap, HeroNames, IndexFile

    HeroMap := {}
    AliasMap := {}
    HeroNames := []

    if !FileExist(IndexFile) {
        MsgBox, 16, Fehler, heroes_index.ini nicht gefunden:`n%IndexFile%
        return
    }

    inHeroes := false
    inAliases := false

    Loop, Read, %IndexFile%
    {
        line := Trim(A_LoopReadLine)
        if (line = "" || SubStr(line, 1, 1) = ";")
            continue

        if (line = "[Heroes]") {
            inHeroes := true
            inAliases := false
            continue
        }

        if (line = "[Aliases]") {
            inHeroes := false
            inAliases := true
            continue
        }

        if (SubStr(line, 1, 1) = "[") {
            inHeroes := false
            inAliases := false
            continue
        }

        eqPos := InStr(line, "=")
        if (eqPos <= 0)
            continue

        key := Trim(SubStr(line, 1, eqPos - 1))
        val := Trim(SubStr(line, eqPos + 1))

        if (inHeroes) {
            HeroMap[key] := val
            HeroNames.Push(key)
        } else if (inAliases) {
            AliasMap[ToUpper(key)] := val
        }
    }

    SortHeroNames()
}

SortHeroNames() {
    global HeroNames
    list := ""
    for _, hero in HeroNames
        list .= hero . "`n"
    Sort, list
    HeroNames := []
    Loop, Parse, list, `n, `r
    {
        if (A_LoopField != "")
            HeroNames.Push(A_LoopField)
    }
}

OnSearchChange:
GuiControlGet, typed,, SearchInput
UpdateFilteredHeroes(typed)
return

UpdateFilteredHeroes(query) {
    global HeroNames, AliasMap, FilteredHeroes

    q := ToUpper(Trim(query))
    prefixHits := []
    containsHits := []

    for _, hero in HeroNames {
        heroUpper := ToUpper(hero)
        if (q = "") {
            prefixHits.Push(hero)
            continue
        }

        if (SubStr(heroUpper, 1, StrLen(q)) = q) {
            prefixHits.Push(hero)
            continue
        }

        if (InStr(heroUpper, q)) {
            containsHits.Push(hero)
            continue
        }

        for aliasUpper, aliasHero in AliasMap {
            if (aliasHero != hero)
                continue
            if (SubStr(aliasUpper, 1, StrLen(q)) = q || InStr(aliasUpper, q)) {
                containsHits.Push(hero)
                break
            }
        }
    }

    FilteredHeroes := []
    listText := ""

    for _, hero in prefixHits {
        FilteredHeroes.Push(hero)
        listText .= hero . "|"
    }

    for _, hero in containsHits {
        if IndexOf(FilteredHeroes, hero)
            continue
        FilteredHeroes.Push(hero)
        listText .= hero . "|"
    }

    if (listText = "")
        listText := "(keine Treffer)"

    GuiControl,, HeroList, |%listText%
    GuiControl, Choose, HeroList, 1
}

IndexOf(arr, value) {
    for i, v in arr
        if (v = value)
            return i
    return 0
}

ToUpper(text) {
    StringUpper, out, text
    return out
}

OnHeroListEvent:
if (A_GuiEvent = "DoubleClick")
    Gosub, ActivateSelected
return

ActivateSelected:
if !WinActive("ahk_exe dota2.exe") {
    GuiControl,, StatusLine, Dota 2 ist nicht fokussiert. Aktivierung blockiert.
    return
}

GuiControlGet, selectedHero,, HeroList
if (selectedHero = "" || selectedHero = "(keine Treffer)") {
    GuiControl,, StatusLine, Kein Hero ausgewählt.
    return
}

ActivateHeroScript(selectedHero)
return

ActivateHeroScript(heroName) {
    global HeroMap, CurrentHeroPid, CurrentHeroName

    scriptRel := HeroMap[heroName]
    if (scriptRel = "") {
        GuiControl,, StatusLine, Kein Script-Mapping für %heroName% gefunden.
        return
    }

    scriptPath := A_ScriptDir . "\" . scriptRel
    if !FileExist(scriptPath) {
        GuiControl,, StatusLine, Script-Datei fehlt: %scriptPath%
        return
    }

    if (CurrentHeroPid > 0) {
        Process, Close, %CurrentHeroPid%
        CurrentHeroPid := 0
    }

    Run, %scriptPath%,, UseErrorLevel, newPid
    if (ErrorLevel) {
        GuiControl,, StatusLine, Start fehlgeschlagen: %heroName%
        return
    }

    CurrentHeroPid := newPid
    CurrentHeroName := heroName
    GuiControl,, StatusLine, Aktiv: %heroName% (%scriptRel%)
    Gui, Hide
}

ReloadIndex:
LoadIndex()
GuiControlGet, typed,, SearchInput
UpdateFilteredHeroes(typed)
GuiControl,, StatusLine, Index neu geladen.
return

GuiClose:
Gui, Hide
return
