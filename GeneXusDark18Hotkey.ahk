; =====================================================================
;  GeneXusDark.ahk  -  Dark mode "falso" solo para la ventana de GeneXus
;  Requiere AutoHotkey v2 (64-bit recomendado).
;
;  Pone una capa encima de la ventana principal de GeneXus que muestra
;  su contenido con los colores invertidos (Magnification API de Windows).
;  La capa deja pasar los clics: se trabaja normalmente debajo.
;
;  Atajos:
;    Ctrl + Alt + I   activar / desactivar
;    Ctrl + Alt + M   cambiar modo (VS Code Dark / suave / alto contraste / simple)
;  Tambien desde el icono de la bandeja del sistema.
; =====================================================================
#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent

; Coordenadas reales de pantalla aunque haya escalado (125%, 150%...)
DllCall("SetThreadDpiAwarenessContext", "ptr", -4, "ptr")

; ---------------- Configuracion ----------------
TARGET_EXE := "GeneXus.exe"
INTERVAL   := 16          ; ms entre refrescos (~60 fps)
enabled    := true
modeIndex  := 1

; Inversion "inteligente": invierte el brillo y conserva el tono de los colores.
;   bg  = brillo final del fondo (lo que era blanco), 0..1
;   fg  = brillo final del texto (lo que era negro),  0..1
;   sat = intensidad de los colores (1 = igual que el original)
; VS Code Dark: fondo #1E1E1E (0.118), texto #D4D4D4 (0.83)
SmartMatrix(bg, fg, sat := 1.0) {
    k := fg - bg
    d := (2 * sat - k) / 3      ; diagonal
    o := -(sat + k) / 3         ; fuera de la diagonal
    return [ d, o, o, 0, 0,
             o, d, o, 0, 0,
             o, o, d, 0, 0,
             0, 0, 0, 1, 0,
            fg, fg, fg, 0, 1 ]
}

; Matrices de color 5x5 (fila = vector RGBA1, ultima fila = desplazamiento)
MODES := [
  { name: "VS Code Dark",                 m: SmartMatrix(0.118, 0.83, 0.85) },
  { name: "VS Code Dark suave",           m: SmartMatrix(0.15,  0.74, 0.80) },
  { name: "Alto contraste (negro puro)",  m: SmartMatrix(0.0,   1.0,  1.0)  },
  { name: "Inversion simple", m: [
     -1,  0,  0, 0, 0,
      0, -1,  0, 0, 0,
      0,  0, -1, 0, 0,
      0,  0,  0, 1, 0,
      1,  1,  1, 0, 1 ] }
]

; Recordar el ultimo tema elegido (en AppData: Documentos esta protegido contra escritura)
INI_FILE := A_AppData "\GeneXusDark.ini"
try modeIndex := Integer(IniRead(INI_FILE, "General", "Tema", 1))
if (modeIndex < 1 || modeIndex > MODES.Length)
    modeIndex := 1

; ---------------- Inicializacion Magnification API ----------------
hMagLib := DllCall("LoadLibrary", "str", "Magnification.dll", "ptr")
if !hMagLib || !DllCall("Magnification\MagInitialize") {
    MsgBox "No se pudo inicializar la Magnification API de Windows.", "GeneXusDark", "Iconx"
    ExitApp
}

; Ventana anfitriona: sin borde, siempre encima, transparente a clics, sin boton en la barra
host := Gui("-Caption +ToolWindow -DPIScale +E0x80020")  ; WS_EX_LAYERED | WS_EX_TRANSPARENT
host.Show("x0 y0 w10 h10 Hide NoActivate")
DllCall("SetLayeredWindowAttributes", "ptr", host.Hwnd, "uint", 0, "uchar", 255, "uint", 2)
; Que el "Vistazo" (hover en la miniatura de la barra de tareas) no esconda la capa
; DWMWA_EXCLUDED_FROM_PEEK = 12
peekOff := Buffer(4, 0), NumPut("int", 1, peekOff)
DllCall("dwmapi\DwmSetWindowAttribute", "ptr", host.Hwnd, "uint", 12, "ptr", peekOff, "uint", 4)

; Control "Magnifier" hijo (WS_CHILD | WS_VISIBLE)
hMag := DllCall("CreateWindowEx", "uint", 0, "str", "Magnifier", "str", "GXDarkMag"
    , "uint", 0x50000000, "int", 0, "int", 0, "int", 10, "int", 10
    , "ptr", host.Hwnd, "ptr", 0, "ptr", DllCall("GetModuleHandle", "ptr", 0, "ptr"), "ptr", 0, "ptr")
if !hMag {
    MsgBox "No se pudo crear el control Magnifier.", "GeneXusDark", "Iconx"
    ExitApp
}

; Escala 1:1
xf := Buffer(36, 0)
NumPut("float", 1.0, xf, 0), NumPut("float", 1.0, xf, 16), NumPut("float", 1.0, xf, 32)
DllCall("Magnification\MagSetWindowTransform", "ptr", hMag, "ptr", xf)

; Excluir nuestra propia capa de la captura (si no, se veria a si misma)
excl := Buffer(A_PtrSize, 0)
NumPut("ptr", host.Hwnd, excl)
DllCall("Magnification\MagSetWindowFilterList", "ptr", hMag, "uint", 0, "int", 1, "ptr", excl)

ApplyMode()

; ---------------- Bandeja ----------------
themeMenu := Menu()
for i, md in MODES
    themeMenu.Add(md.name, SetModeFromMenu.Bind(i))
A_TrayMenu.Delete()
A_TrayMenu.Add("Activado`tCtrl+Alt+I", (*) => ToggleEnabled())
A_TrayMenu.Add("Tema", themeMenu)
A_TrayMenu.Add("Siguiente tema`tCtrl+Alt+M", (*) => NextMode())
A_TrayMenu.Add()
A_TrayMenu.Add("Salir", (*) => ExitApp())
A_TrayMenu.Check("Activado`tCtrl+Alt+I")
RefreshModeUI()

OnExit(Cleanup)
DEBUG     := false       ; true = registro de diagnostico en %TEMP%\GeneXusDark.log
LOG_FILE  := A_Temp "\GeneXusDark.log"
lastFg    := 0
if DEBUG
    try FileDelete(LOG_FILE)
Log("Inicio")
mainHwnd  := 0
lastRect  := ""
slowCount := 0
SetTimer(Tick, INTERVAL)

^!i:: ToggleEnabled()
^!m:: NextMode()

; ---------------- Funciones ----------------
Tick() {
    global mainHwnd, lastRect, slowCount
    if !enabled {
        HideOverlay()
        return
    }

    ; Es GeneXus la ventana activa?
    gxActive := false
    active := WinExist("A")
    global lastFg
    if (DEBUG && active != lastFg) {
        lastFg := active
        info := ""
        try info := WinGetProcessName(active) " / " WinGetClass(active)
        Log("Foco -> " Format("0x{:X}", active) " " info " | capa visible=" DllCall("IsWindowVisible", "ptr", host.Hwnd))
    }
    if active {
        try {
            if (WinGetProcessName(active) = TARGET_EXE) {
                gxActive := true
                ; Ventana principal = ventana de GeneXus sin "owner" (los dialogos si lo tienen)
                if !DllCall("GetWindow", "ptr", active, "uint", 4, "ptr")   ; GW_OWNER
                    mainHwnd := active
            }
        }
    }
    if !mainHwnd || !DllCall("IsWindow", "ptr", mainHwnd) || !DllCall("IsWindowVisible", "ptr", mainHwnd)
        mainHwnd := FindMainWindow()
    if !mainHwnd || DllCall("IsIconic", "ptr", mainHwnd) {   ; no existe o minimizada
        HideOverlay(!mainHwnd ? "no encuentro ventana GeneXus" : "GeneXus minimizado")
        return
    }

    ; Mantener la capa justo encima de GeneXus en el orden de ventanas:
    ; asi otros programas la tapan junto con GeneXus y nunca queda debajo.
    if (lastRect != "") {
        above := WindowAboveGX()
        if (above != host.Hwnd) {
            ; Capa justo debajo de la primera ventana ajena visible (0 = HWND_TOP)
            ; SWP_NOSIZE | SWP_NOMOVE | SWP_NOACTIVATE
            DllCall("SetWindowPos", "ptr", host.Hwnd, "ptr", above, "int", 0, "int", 0, "int", 0, "int", 0, "uint", 0x0013)
            if DEBUG
                Log("Capa reubicada (debajo de " Format("0x{:X}", above) ") -> ok=" (WindowAboveGX() = host.Hwnd))
        }
    }

    ; En segundo plano basta refrescar el contenido ~10 veces por segundo
    if !gxActive && lastRect != "" {
        slowCount := Mod(slowCount + 1, 6)
        if slowCount
            return
    }

    ; Bordes visibles reales (sin la sombra invisible de Windows 10)
    rc := Buffer(16, 0)
    if DllCall("dwmapi\DwmGetWindowAttribute", "ptr", mainHwnd, "uint", 9, "ptr", rc, "uint", 16) != 0
        DllCall("GetWindowRect", "ptr", mainHwnd, "ptr", rc)
    L := NumGet(rc, 0, "int"), T := NumGet(rc, 4, "int"), Rt := NumGet(rc, 8, "int"), Bt := NumGet(rc, 12, "int")
    W := Rt - L, H := Bt - T
    if (W < 50 || H < 50) {
        HideOverlay()
        return
    }

    key := L "," T "," W "," H
    if (key != lastRect) {
        ; Posicion + mostrar, encima del grupo de GeneXus (SWP_NOACTIVATE | SWP_SHOWWINDOW)
        above := WindowAboveGX()
        if (above = host.Hwnd)
            DllCall("SetWindowPos", "ptr", host.Hwnd, "ptr", 0, "int", L, "int", T, "int", W, "int", H, "uint", 0x0054)  ; + SWP_NOZORDER
        else
            DllCall("SetWindowPos", "ptr", host.Hwnd, "ptr", above, "int", L, "int", T, "int", W, "int", H, "uint", 0x0050)
        DllCall("SetWindowPos", "ptr", hMag, "ptr", 0, "int", 0, "int", 0, "int", W, "int", H, "uint", 0x0014)
        lastRect := key
    } else if !DllCall("IsWindowVisible", "ptr", host.Hwnd) {
        DllCall("ShowWindow", "ptr", host.Hwnd, "int", 4)   ; SW_SHOWNOACTIVATE
    }

    ; Area de pantalla a mostrar invertida
    if (A_PtrSize = 8)
        DllCall("Magnification\MagSetWindowSource", "ptr", hMag, "ptr", rc)
    else
        DllCall("Magnification\MagSetWindowSource", "ptr", hMag, "int", L, "int", T, "int", Rt, "int", Bt)
    DllCall("InvalidateRect", "ptr", hMag, "ptr", 0, "int", 1)
}

; Recorre hacia arriba desde GeneXus saltando sus propias ventanas y las invisibles.
; Devuelve host.Hwnd si la capa ya esta bien ubicada, la primera ventana ajena
; visible que hay encima, o 0 si no hay ninguna.
WindowAboveGX() {
    gxPid := 0, pid := 0
    DllCall("GetWindowThreadProcessId", "ptr", mainHwnd, "uint*", &gxPid)
    w := DllCall("GetWindow", "ptr", mainHwnd, "uint", 3, "ptr")   ; GW_HWNDPREV
    while w {
        if (w = host.Hwnd)
            return w
        DllCall("GetWindowThreadProcessId", "ptr", w, "uint*", &pid)
        if (pid != gxPid && DllCall("IsWindowVisible", "ptr", w))
            return w
        w := DllCall("GetWindow", "ptr", w, "uint", 3, "ptr")
    }
    return 0
}

FindMainWindow() {
    for hwnd in WinGetList("ahk_exe " TARGET_EXE) {
        if DllCall("GetWindow", "ptr", hwnd, "uint", 4, "ptr")   ; tiene owner: es un dialogo
            continue
        try {
            if InStr(WinGetTitle(hwnd), "GeneXus")
                return hwnd
        }
    }
    return 0
}

HideOverlay(reason := "desactivado") {
    global lastRect
    if DllCall("IsWindowVisible", "ptr", host.Hwnd) {
        DllCall("ShowWindow", "ptr", host.Hwnd, "int", 0)
        Log("Capa OCULTA: " reason)
    }
    lastRect := ""
}

Log(msg) {
    if DEBUG
        try FileAppend(FormatTime(, "HH:mm:ss") "." A_MSec "  " msg "`n", LOG_FILE, "UTF-8")
}

ApplyMode() {
    m := MODES[modeIndex].m
    eff := Buffer(100, 0)
    for i, v in m
        NumPut("float", v, eff, (i - 1) * 4)
    DllCall("Magnification\MagSetColorEffect", "ptr", hMag, "ptr", eff)
}

ToggleEnabled() {
    global enabled
    enabled := !enabled
    A_TrayMenu.ToggleCheck("Activado`tCtrl+Alt+I")
    RefreshModeUI()
    ToolTip "GeneXus Dark: " (enabled ? "ON" : "OFF")
    SetTimer(() => ToolTip(), -1200)
}

NextMode() {
    SetMode(Mod(modeIndex, MODES.Length) + 1)
}

SetModeFromMenu(i, *) {
    SetMode(i)
}

SetMode(i) {
    global modeIndex
    modeIndex := i
    ApplyMode()
    RefreshModeUI()
    try IniWrite(modeIndex, INI_FILE, "General", "Tema")
    ToolTip "Tema: " MODES[modeIndex].name
    SetTimer(() => ToolTip(), -1500)
}

; Tilde en el tema activo y nombre del tema en el tooltip del icono
RefreshModeUI() {
    for i, md in MODES {
        if (i = modeIndex)
            themeMenu.Check(md.name)
        else
            themeMenu.Uncheck(md.name)
    }
    A_IconTip := "GeneXus Dark - " MODES[modeIndex].name (enabled ? "" : " (desactivado)")
}

Cleanup(*) {
    SetTimer(Tick, 0)
    try host.Destroy()
    DllCall("Magnification\MagUninitialize")
}
