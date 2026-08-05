--
-- StickLook Camera
--
-- Getrenntes Achsen-Mapping des Joysticks auf die Fahrzeugkamera:
--   X-Achse (links/rechts): Blick nach links/rechts, voller Ausschlag = nach hinten.
--   Y-Achse (vorne/hinten): nach vorne = Blick nach unten, nach hinten = Blick nach oben.
--
-- Blickpunkt = Ruhelage bei zentriertem Stick. Voller Ausschlag fuehrt IMMER bis
-- zum absoluten Maximalwinkel (Interpolation vom Blickpunkt zum Maximum).
--
-- Eigene Tasten (im Menue "Joystick-Kamera - ..."):
--   * Blickpunkt setzen
--   * Blickpunkt zuruecksetzen (Standard)
--   * Aus/Ein
--   * Rueckblick 180 Grad (gedrueckt halten = nach hinten, loslassen = zurueck)
-- Zusaetzlich Halte-Taste: 2s setzen / 3s Standard / 4s aus-ein.
--
-- Aus-Zustand ist global (alle Fahrzeuge): dann schwenkt der Joystick die Kamera
-- inkrementell wie im Standard-Spiel und haelt die Position (kein Zuruckspringen).
--
-- Author: Erich
--

JoystickCamera = {}
print("[StickLook] Script geladen - Version 0.15.13")

-- global (fahrzeuguebergreifend): ist die Joystick-Steuerung aktiv?
JoystickCamera.enabled = true
JoystickCamera.debugYaw = false

local modName = g_currentModName
local specKey = ("spec_%s.joystickCamera"):format(modName)
local SAVE_HOLD_MS   = 2000
local RESET_HOLD_MS  = 3000
local TOGGLE_HOLD_MS = 4000

local function getSpec(self)
    return self[specKey]
end

local function sign(v)
    if v < 0 then return -1 end
    return 1
end

local function clamp(v, lo, hi)
    return math.max(lo, math.min(hi, v))
end

local function showInfo(key)
    if g_currentMission ~= nil then
        g_currentMission:showBlinkingWarning(g_i18n:getText(key), 1500)
    end
end

-- Standard-Einstellungen (werden aus modSettings/<Mod>/settings.xml ueberschrieben)
-- Winkel in GRAD; werden erst in onLoad in Radiant umgerechnet.
JoystickCamera.DEFAULTS = {
    maxYaw = 180, maxPitch = 45, yawSensitivity = 1.0, yawExponent = 1.0, pitchSensitivity = 1.0,
    deadzone = 0, smoothSpeed = 4.0, standardSpeed = 120, inputSmoothSpeed = 12.0,
    invertX = false, invertY = false,
    twistFovSpeed = 40, fovMin = 60, fovMax = 90, twistZoomSpeed = 40, invertTwist = false,
    zoomMinClamp = 5, zoomMaxClamp = 100, zoomProportional = true, zoomRefDistance = 15,
    zoomScaleMin = 0.3, zoomScaleMax = 20, zoomScaleExponent = 0.5,
    fovStepDeg = 2, zoomStep = 0.15, zoomAccelWindow = 250, zoomAccelStep = 0.6,
    zoomAccelMax = 6, zoomAccelRampPerSec = 3, zoomAccelDecayPerSec = 8,
    showInfo = true,
}

-- aktuelle Werte = Kopie der Defaults (werden aus settings.xml/Konsole ueberschrieben)
JoystickCamera.settings = {}
for k, v in pairs(JoystickCamera.DEFAULTS) do JoystickCamera.settings[k] = v end

-- Zuordnung Einstellung <-> XML-Pfad <-> Typ ("f" Zahl, "b" Boolean)
JoystickCamera.SETTINGS_MAP = {
    {"maxYaw","stickLookCamera.look#maxYaw","f"},
    {"maxPitch","stickLookCamera.look#maxPitch","f"},
    {"yawSensitivity","stickLookCamera.look#yawSensitivity","f"},
    {"yawExponent","stickLookCamera.look#yawExponent","f"},
    {"pitchSensitivity","stickLookCamera.look#pitchSensitivity","f"},
    {"deadzone","stickLookCamera.look#deadzone","f"},
    {"smoothSpeed","stickLookCamera.look#smoothSpeed","f"},
    {"standardSpeed","stickLookCamera.look#standardSpeed","f"},
    {"inputSmoothSpeed","stickLookCamera.look#inputSmoothSpeed","f"},
    {"invertX","stickLookCamera.look#invertX","b"},
    {"invertY","stickLookCamera.look#invertY","b"},
    {"twistFovSpeed","stickLookCamera.twist#twistFovSpeed","f"},
    {"fovMin","stickLookCamera.twist#fovMin","f"},
    {"fovMax","stickLookCamera.twist#fovMax","f"},
    {"twistZoomSpeed","stickLookCamera.twist#twistZoomSpeed","f"},
    {"invertTwist","stickLookCamera.twist#invertTwist","b"},
    {"zoomMinClamp","stickLookCamera.zoom#zoomMinClamp","f"},
    {"zoomMaxClamp","stickLookCamera.zoom#zoomMaxClamp","f"},
    {"zoomProportional","stickLookCamera.zoom#zoomProportional","b"},
    {"zoomRefDistance","stickLookCamera.zoom#zoomRefDistance","f"},
    {"zoomScaleMin","stickLookCamera.zoom#zoomScaleMin","f"},
    {"zoomScaleMax","stickLookCamera.zoom#zoomScaleMax","f"},
    {"zoomScaleExponent","stickLookCamera.zoom#zoomScaleExponent","f"},
    {"fovStepDeg","stickLookCamera.impulse#fovStepDeg","f"},
    {"zoomStep","stickLookCamera.impulse#zoomStep","f"},
    {"zoomAccelWindow","stickLookCamera.impulse#zoomAccelWindow","f"},
    {"zoomAccelStep","stickLookCamera.impulse#zoomAccelStep","f"},
    {"zoomAccelMax","stickLookCamera.impulse#zoomAccelMax","f"},
    {"zoomAccelRampPerSec","stickLookCamera.impulse#zoomAccelRampPerSec","f"},
    {"zoomAccelDecayPerSec","stickLookCamera.impulse#zoomAccelDecayPerSec","f"},
    {"showInfo","stickLookCamera.display#showInfo","b"},
}

function JoystickCamera.buildSettingsXml(S)
    local function b(v) if v then return "true" else return "false" end end
    local L = {}
    local function add(x) L[#L + 1] = x end
    add('<?xml version="1.0" encoding="utf-8" standalone="no" ?>')
    add('<!-- ================= StickLook Camera - Einstellungen =================')
    add('     Ablage: Documents/My Games/FarmingSimulator2025/modSettings/FS25_StickLookCamera/settings.xml')
    add('     Winkel in GRAD. Nach dem Aendern: Spiel neu starten ODER Konsole: slReload')
    add('==================================================================== -->')
    add('<stickLookCamera>')
    add('')
    add('    <!-- ===== Umschauen (Absolut-Modus) =====')
    add('         maxYaw           voller X-Ausschlag in Grad, 180 = Blick nach hinten   (Standard: 180)')
    add('         maxPitch         voller Y-Ausschlag in Grad, hoch/runter                (Standard: 45)')
    add('         yawSensitivity   Empfindlichkeit links/rechts, >1 = Maximum frueher     (Standard: 1.0)')
    add('         yawExponent      X-Achsen-Kurve: 1=linear, >1 fein um Mitte + schnell zum Rand  (Standard: 1.0)')
    add('         pitchSensitivity Empfindlichkeit hoch/runter                            (Standard: 1.0)')
    add('         deadzone         Totzone in der Stick-Mitte, 0..1                       (Standard: 0)')
    add('         smoothSpeed      Glaettung Absolut-Modus, niedrig = weich               (Standard: 4.0)')
    add('         standardSpeed    Schwenktempo im AUS-/Standard-Modus, Grad pro Sekunde  (Standard: 120)')
    add('         inputSmoothSpeed Eingangsfilter gegen Achs-Zittern, niedrig = ruhiger   (Standard: 12.0)')
    add('         invertX          links/rechts umkehren                                  (Standard: false)')
    add('         invertY          hoch/runter umkehren                                   (Standard: false) -->')
    add('    <look')
    add('        maxYaw="' .. S.maxYaw .. '"')
    add('        maxPitch="' .. S.maxPitch .. '"')
    add('        yawSensitivity="' .. S.yawSensitivity .. '"')
    add('        yawExponent="' .. S.yawExponent .. '"')
    add('        pitchSensitivity="' .. S.pitchSensitivity .. '"')
    add('        deadzone="' .. S.deadzone .. '"')
    add('        smoothSpeed="' .. S.smoothSpeed .. '"')
    add('        standardSpeed="' .. S.standardSpeed .. '"')
    add('        inputSmoothSpeed="' .. S.inputSmoothSpeed .. '"')
    add('        invertX="' .. b(S.invertX) .. '"')
    add('        invertY="' .. b(S.invertY) .. '"')
    add('    />')
    add('')
    add('    <!-- ===== Twist: innen = FOV, aussen = Zoom-Tempo =====')
    add('         twistFovSpeed  FOV-Aenderung innen, Grad pro Sekunde bei vollem Twist   (Standard: 40)')
    add('         fovMin         engstes Blickfeld innen, Grad (Spiel-Minimum 60)          (Standard: 60)')
    add('         fovMax         weitestes Blickfeld innen, Grad                          (Standard: 90)')
    add('         twistZoomSpeed Zoom-Geschwindigkeit aussen                              (Standard: 40)')
    add('         invertTwist    Twist-Richtung umkehren                                  (Standard: false) -->')
    add('    <twist')
    add('        twistFovSpeed="' .. S.twistFovSpeed .. '"')
    add('        fovMin="' .. S.fovMin .. '"')
    add('        fovMax="' .. S.fovMax .. '"')
    add('        twistZoomSpeed="' .. S.twistZoomSpeed .. '"')
    add('        invertTwist="' .. b(S.invertTwist) .. '"')
    add('    />')
    add('')
    add('    <!-- ===== Zoom (Aussenkamera) =====')
    add('         zoomMinClamp      naehester Zoom                                        (Standard: 5)')
    add('         zoomMaxClamp      weitester Zoom                                        (Standard: 100)')
    add('         zoomProportional  true = Schritt an Distanz koppeln (nah/fern gleich)   (Standard: true)')
    add('         zoomRefDistance   Referenzdistanz fuer die Skalierung                   (Standard: 15)')
    add('         zoomScaleMin      min. Distanz-Skalierung (ganz nah)                    (Standard: 0.3)')
    add('         zoomScaleMax      max. Distanz-Skalierung (ganz fern)                   (Standard: 20)')
    add('         zoomScaleExponent Staerke Distanz-Effekt, 1.0=stark, kleiner=fern langsamer (Standard: 0.5) -->')
    add('    <zoom')
    add('        zoomMinClamp="' .. S.zoomMinClamp .. '"')
    add('        zoomMaxClamp="' .. S.zoomMaxClamp .. '"')
    add('        zoomProportional="' .. b(S.zoomProportional) .. '"')
    add('        zoomRefDistance="' .. S.zoomRefDistance .. '"')
    add('        zoomScaleMin="' .. S.zoomScaleMin .. '"')
    add('        zoomScaleMax="' .. S.zoomScaleMax .. '"')
    add('        zoomScaleExponent="' .. S.zoomScaleExponent .. '"')
    add('    />')
    add('')
    add('    <!-- ===== Impuls / Beschleunigung =====')
    add('         fovStepDeg           FOV-Schritt innen pro einzelnem Impuls, Grad       (Standard: 2)')
    add('         zoomStep             Zoom-Schritt aussen pro einzelnem Impuls           (Standard: 0.15)')
    add('         zoomAccelWindow      ms: Impulse in dieser Zeit gelten als "schnell"    (Standard: 250)')
    add('         zoomAccelStep        Zuwachs des Faktors pro schnellem Impuls           (Standard: 0.6)')
    add('         zoomAccelMax         max. Beschleunigungsfaktor, 1.0 = keine            (Standard: 6)')
    add('         zoomAccelRampPerSec  wie schnell die Beschleunigung aufbaut             (Standard: 3)')
    add('         zoomAccelDecayPerSec wie schnell sie bei Pause zurueckfaellt            (Standard: 8) -->')
    add('    <impulse')
    add('        fovStepDeg="' .. S.fovStepDeg .. '"')
    add('        zoomStep="' .. S.zoomStep .. '"')
    add('        zoomAccelWindow="' .. S.zoomAccelWindow .. '"')
    add('        zoomAccelStep="' .. S.zoomAccelStep .. '"')
    add('        zoomAccelMax="' .. S.zoomAccelMax .. '"')
    add('        zoomAccelRampPerSec="' .. S.zoomAccelRampPerSec .. '"')
    add('        zoomAccelDecayPerSec="' .. S.zoomAccelDecayPerSec .. '"')
    add('    />')
    add('')
    add('    <!-- ===== Anzeige =====')
    add('         showInfo  FOV-/Zoom-Wert beim Aendern kurz einblenden (true/false)  (Standard: true) -->')
    add('    <display')
    add('        showInfo="' .. b(S.showInfo) .. '"')
    add('    />')
    add('')
    add('</stickLookCamera>')
    return table.concat(L, "\n") .. "\n"
end

function JoystickCamera.writeSettingsFile(path, S)
    local content = JoystickCamera.buildSettingsXml(S)
    if io ~= nil and io.open ~= nil then
        local f = io.open(path, "w")
        if f ~= nil then
            f:write(content)
            f:close()
            return
        end
    end
    -- Fallback: kompakt ueber die XML-API
    if type(XMLFile) == "table" and XMLFile.create ~= nil then
        local xf = XMLFile.create("slCreate", path, "stickLookCamera")
        if xf ~= nil then
            for _, e in ipairs(JoystickCamera.SETTINGS_MAP) do
                if e[3] == "b" then xf:setBool(e[2], S[e[1]]) else xf:setFloat(e[2], S[e[1]]) end
            end
            xf:save()
            xf:delete()
        end
    end
end

-- Aktuelle Einstellungen in die settings.xml schreiben (ueberschreibt formatiert)
function JoystickCamera.saveSettingsToFile()
    local ok = pcall(function()
        if type(getUserProfileAppPath) ~= "function" then return false end
        local base = getUserProfileAppPath()
        if base == nil or base == "" or modName == nil then return false end
        local dir  = base .. "modSettings/" .. modName .. "/"
        local path = dir .. "settings.xml"
        if type(createFolder) == "function" then
            createFolder(base .. "modSettings")
            createFolder(dir:sub(1, #dir - 1))
        end
        JoystickCamera.writeSettingsFile(path, JoystickCamera.settings)
    end)
    return ok
end

function JoystickCamera.loadSettings()
    local ok = pcall(function()
        if type(getUserProfileAppPath) ~= "function" then return end
        local base = getUserProfileAppPath()
        if base == nil or base == "" or modName == nil then return end

        local dir  = base .. "modSettings/" .. modName .. "/"
        local path = dir .. "settings.xml"

        if type(createFolder) == "function" then
            createFolder(base .. "modSettings")
            createFolder(dir:sub(1, #dir - 1))
        end

        local S = JoystickCamera.settings
        local exists = type(fileExists) == "function" and fileExists(path)

        if not exists then
            JoystickCamera.writeSettingsFile(path, S)
        elseif type(XMLFile) == "table" and XMLFile.load ~= nil then
            local xf = XMLFile.load("slLoad", path)
            if xf ~= nil then
                for _, e in ipairs(JoystickCamera.SETTINGS_MAP) do
                    if e[3] == "b" then
                        S[e[1]] = xf:getBool(e[2], S[e[1]])
                    else
                        S[e[1]] = xf:getFloat(e[2], S[e[1]])
                    end
                end
                xf:delete()
            end
        end
    end)
    if not ok then
        print("[StickLook] settings.xml uebersprungen - nutze Defaults")
    end
end

function JoystickCamera.prerequisitesPresent(specializations)
    return SpecializationUtil.hasSpecialization(Enterable, specializations)
end

function JoystickCamera.registerEventListeners(vehicleType)
    SpecializationUtil.registerEventListener(vehicleType, "onLoad", JoystickCamera)
    SpecializationUtil.registerEventListener(vehicleType, "onRegisterActionEvents", JoystickCamera)
    SpecializationUtil.registerEventListener(vehicleType, "onUpdate", JoystickCamera)
    SpecializationUtil.registerEventListener(vehicleType, "onLeaveVehicle", JoystickCamera)
    SpecializationUtil.registerEventListener(vehicleType, "onDraw", JoystickCamera)
end

function JoystickCamera:onLoad(savegame)
    local spec = getSpec(self)
    if spec == nil then return end

    -- Einstellungen einmalig einlesen (crash-sicher; nutzt Defaults falls Datei/Pfad fehlt)
    if not JoystickCamera.settingsLoaded then
        JoystickCamera.settingsLoaded = true
        JoystickCamera.loadSettings()
    end

    spec.axisX        = 0
    spec.axisY        = 0
    spec.axisTwist    = 0
    spec.zoomInHeld   = false
    spec.zoomOutHeld  = false
    spec.zoomImpulse  = 0
    spec.zoomAccel    = 1.0
    spec.zoomBoost    = 1.0
    spec.lastZoomStepTime = 0
    spec.filtX        = 0
    spec.filtY        = 0
    spec.filtTwist    = 0
    spec.currentYaw   = 0
    spec.currentPitch = 0
    spec.lookBack     = false
    spec.infoText  = nil
    spec.infoUntil = 0

    -- gespeicherter Blickpunkt (Offset relativ zur Standard-Blickrichtung)
    spec.baseYaw      = 0
    spec.basePitch    = 0

    -- Zustand der Halte-Taste
    spec.zeroPressTime = nil
    spec.saveFired     = false
    spec.resetFired    = false
    spec.toggleFired   = false
end

function JoystickCamera:onRegisterActionEvents(isActiveForInput, isActiveForInputIgnoreSelection)
    if self.isClient then
        local spec = getSpec(self)
        self:clearActionEventsTable(spec.actionEvents)

        if isActiveForInputIgnoreSelection then
            -- Achsen: jeden Frame ausgewertet -> triggerAlways = true
            local _, xId = self:addActionEvent(spec.actionEvents, InputAction.JOYCAM_AXIS_X, self,
                JoystickCamera.actionAxisX, false, false, true, true, nil)
            local _, yId = self:addActionEvent(spec.actionEvents, InputAction.JOYCAM_AXIS_Y, self,
                JoystickCamera.actionAxisY, false, false, true, true, nil)
            g_inputBinding:setActionEventTextVisibility(xId, false)
            g_inputBinding:setActionEventTextVisibility(yId, false)

            -- Twist-Achse (Zoom/FOV)
            local _, twId = self:addActionEvent(spec.actionEvents, InputAction.JOYCAM_AXIS_TWIST, self,
                JoystickCamera.actionAxisTwist, false, false, true, true, nil)
            g_inputBinding:setActionEventTextVisibility(twId, false)

            -- Zoom/FOV per Tasten (halten)
            local _, ziId = self:addActionEvent(spec.actionEvents, InputAction.JOYCAM_ZOOM_IN, self,
                JoystickCamera.actionZoomIn, true, true, false, true, nil)
            g_inputBinding:setActionEventText(ziId, g_i18n:getText("input_JOYCAM_ZOOM_IN"))
            g_inputBinding:setActionEventTextVisibility(ziId, true)
            g_inputBinding:setActionEventTextPriority(ziId, GS_PRIO_LOW)
            local _, zoId = self:addActionEvent(spec.actionEvents, InputAction.JOYCAM_ZOOM_OUT, self,
                JoystickCamera.actionZoomOut, true, true, false, true, nil)
            g_inputBinding:setActionEventText(zoId, g_i18n:getText("input_JOYCAM_ZOOM_OUT"))
            g_inputBinding:setActionEventTextVisibility(zoId, true)
            g_inputBinding:setActionEventTextPriority(zoId, GS_PRIO_LOW)

            -- Eigene Tasten (Druck)
            local function addBtn(action, cb)
                local _, id = self:addActionEvent(spec.actionEvents, action, self, cb, false, true, false, true, nil)
                g_inputBinding:setActionEventTextVisibility(id, true)
                g_inputBinding:setActionEventTextPriority(id, GS_PRIO_LOW)
                return id
            end
            local hId = addBtn(InputAction.JOYCAM_SET_HOME,   JoystickCamera.actionSetHome)
            local rId = addBtn(InputAction.JOYCAM_RESET_HOME, JoystickCamera.actionResetHome)
            local tId = addBtn(InputAction.JOYCAM_TOGGLE,     JoystickCamera.actionToggle)
            g_inputBinding:setActionEventText(hId, g_i18n:getText("input_JOYCAM_SET_HOME"))
            g_inputBinding:setActionEventText(rId, g_i18n:getText("input_JOYCAM_RESET_HOME"))
            g_inputBinding:setActionEventText(tId, g_i18n:getText("input_JOYCAM_TOGGLE"))

            -- Rueckblick: gedrueckt halten (Druck UND Loslassen)
            local _, bId = self:addActionEvent(spec.actionEvents, InputAction.JOYCAM_LOOKBACK, self,
                JoystickCamera.actionLookBack, true, true, false, true, nil)
            g_inputBinding:setActionEventText(bId, g_i18n:getText("input_JOYCAM_LOOKBACK"))
            g_inputBinding:setActionEventTextVisibility(bId, true)
            g_inputBinding:setActionEventTextPriority(bId, GS_PRIO_LOW)

            -- Halte-Taste (3s/5s/7s): auf Druck UND Loslassen reagieren
            local _, zId = self:addActionEvent(spec.actionEvents, InputAction.JOYCAM_SETZERO, self,
                JoystickCamera.actionSetZero, true, true, false, true, nil)
            g_inputBinding:setActionEventText(zId, g_i18n:getText("input_JOYCAM_SETZERO"))
            g_inputBinding:setActionEventTextVisibility(zId, true)
            g_inputBinding:setActionEventTextPriority(zId, GS_PRIO_LOW)
        end
    end
end

function JoystickCamera.actionAxisX(self, actionName, inputValue)
    getSpec(self).axisX = inputValue
end

function JoystickCamera.actionAxisY(self, actionName, inputValue)
    getSpec(self).axisY = inputValue
end

function JoystickCamera.actionAxisTwist(self, actionName, inputValue)
    getSpec(self).axisTwist = inputValue
end

function JoystickCamera.actionZoomIn(self, actionName, inputValue)
    local spec = getSpec(self)
    local held = inputValue > 0.5
    if held and not spec.zoomInHeld then
        JoystickCamera.zoomImpulse(self, 1)   -- neue Flanke -> ein Impuls
    end
    spec.zoomInHeld = held
end

function JoystickCamera.actionZoomOut(self, actionName, inputValue)
    local spec = getSpec(self)
    local held = inputValue > 0.5
    if held and not spec.zoomOutHeld then
        JoystickCamera.zoomImpulse(self, -1)
    end
    spec.zoomOutHeld = held
end

-- Ein Tasten-/Encoder-Impuls: Beschleunigung je nach Impuls-Abstand
function JoystickCamera.zoomImpulse(self, dir)
    local spec = getSpec(self)
    local now = g_time
    local interval = now - (spec.lastZoomStepTime or 0)
    spec.lastZoomStepTime = now
    if interval <= JoystickCamera.settings.zoomAccelWindow then
        spec.zoomAccel = math.min((spec.zoomAccel or 1) + JoystickCamera.settings.zoomAccelStep, JoystickCamera.settings.zoomAccelMax)
    else
        spec.zoomAccel = 1.0
    end
    spec.zoomImpulse = (spec.zoomImpulse or 0) + dir * spec.zoomAccel
end

function JoystickCamera.actionSetHome(self)
    JoystickCamera.setHome(self)
end

function JoystickCamera.actionResetHome(self)
    JoystickCamera.resetHome(self)
end

function JoystickCamera.actionToggle(self)
    JoystickCamera.toggleEnabled(self)
end

function JoystickCamera.actionLookBack(self, actionName, inputValue)
    getSpec(self).lookBack = inputValue > 0.5
end

function JoystickCamera.actionSetZero(self, actionName, inputValue)
    local spec = getSpec(self)
    if inputValue > 0.5 then
        spec.zeroPressTime = g_time
        spec.saveFired   = false
        spec.resetFired  = false
        spec.toggleFired = false
    else
        spec.zeroPressTime = nil
    end
end

-- Halteschwellen pruefen (jeden Frame aufgerufen)
function JoystickCamera.updateHoldTimers(self)
    local spec = getSpec(self)
    if spec.zeroPressTime == nil then
        return
    end
    local held = g_time - spec.zeroPressTime
    if not spec.saveFired and held >= SAVE_HOLD_MS then
        spec.saveFired = true
        JoystickCamera.setHome(self)
    end
    if not spec.resetFired and held >= RESET_HOLD_MS then
        spec.resetFired = true
        JoystickCamera.resetHome(self)
    end
    if not spec.toggleFired and held >= TOGGLE_HOLD_MS then
        spec.toggleFired = true
        JoystickCamera.toggleEnabled(self)
    end
end

-- aktuellen Blick als Blickpunkt speichern
function JoystickCamera.setHome(self)
    local spec = getSpec(self)
    spec.baseYaw = spec.currentYaw
    spec.basePitch = spec.currentPitch
    showInfo("info_JOYCAM_HOME_SET")
end

-- Blickpunkt auf Standard (geradeaus) zuruecksetzen
function JoystickCamera.resetHome(self)
    local spec = getSpec(self)
    spec.baseYaw = 0
    spec.basePitch = 0
    -- FOV der aktiven Innenkamera auf den urspruenglichen (Einstellungs-)Wert zuruecksetzen
    local camera = JoystickCamera.getActiveVehicleCamera(self)
    if camera ~= nil and camera.isInside == true and camera.cameraNode ~= nil
       and camera.jcOrigFov ~= nil and setFovY ~= nil then
        setFovY(camera.cameraNode, camera.jcOrigFov)
    end
    showInfo("info_JOYCAM_HOME_RESET")
end

-- Joystick-Steuerung global ein-/ausschalten
function JoystickCamera.toggleEnabled(self)
    JoystickCamera.enabled = not JoystickCamera.enabled
    -- im Aus-Zustand die Kamera NICHT zuruecksetzen -> normale Steuerung uebernimmt
    -- an dieser Stelle einfach dort belassen, wo sie gerade ist.
    showInfo(JoystickCamera.enabled and "info_JOYCAM_ON" or "info_JOYCAM_OFF")
end

-- Twist-Achse anwenden: Innenkamera = FOV, Aussenkamera = Zoom (rate-basiert)
function JoystickCamera.applyTwist(self, camera, dt)
    local spec = getSpec(self)
    local dz = math.max(JoystickCamera.settings.deadzone, 0.001)   -- Mindest-Totzone, damit deadzone=0 nicht "immer aktiv" bedeutet
    local st = JoystickCamera.settings
    local twistZoomSpeed = st.twistZoomSpeed
    local twistFovSpeed  = st.twistFovSpeed
    local fovMin, fovMax = st.fovMin, st.fovMax
    local zoomMinClamp   = st.zoomMinClamp
    local zoomMaxClamp   = st.zoomMaxClamp
    local zoomRefDist    = st.zoomRefDistance
    local zoomScaleMin   = st.zoomScaleMin
    local zoomScaleMax   = st.zoomScaleMax
    local zoomScaleExp   = st.zoomScaleExponent or 1.0
    local zoomAccelMax   = st.zoomAccelMax
    local zoomAccelRamp  = st.zoomAccelRampPerSec
    local zoomAccelDecay = st.zoomAccelDecayPerSec
    local fovStepDeg     = st.fovStepDeg
    local zoomStep       = st.zoomStep
    local invertTwist    = st.invertTwist
    local zoomProportional = st.zoomProportional

    -- kontinuierlich: Achse (analog) + gehaltene Taste
    local raw = invertTwist and -spec.axisTwist or spec.axisTwist
    if spec.zoomInHeld  then raw = raw + 1 end
    if spec.zoomOutHeld then raw = raw - 1 end
    raw = clamp(raw, -1, 1)
    local ft = math.min(dt / 1000 * JoystickCamera.settings.inputSmoothSpeed, 1)
    spec.filtTwist = spec.filtTwist + (raw - spec.filtTwist) * ft
    local tw = spec.filtTwist

    local impulse = spec.zoomImpulse or 0
    spec.zoomImpulse = 0

    local hasCont = math.abs(tw) >= dz

    -- Beschleunigung nur fuer Zoom: aktiv gezoomt => rampt hoch, sonst faellt zurueck
    if hasCont then
        spec.zoomBoost = math.min((spec.zoomBoost or 1) + zoomAccelRamp * dt / 1000, zoomAccelMax)
    else
        spec.zoomBoost = math.max(1.0, (spec.zoomBoost or 1) - zoomAccelDecay * dt / 1000)
    end

    if not hasCont and impulse == 0 then
        return
    end


    if camera.isInside == true then
        -- Innenkamera: Blickfeld (FOV), OHNE Beschleunigung
        local node = camera.cameraNode
        if node ~= nil and node ~= 0 and getFovY ~= nil and setFovY ~= nil then
            if camera.jcOrigFov == nil then
                camera.jcOrigFov = getFovY(node)   -- Einstellungs-FOV merken
            end
            local deg = math.deg(getFovY(node))
            if hasCont then
                deg = deg - tw * twistFovSpeed * dt / 1000
            end
            deg = deg - impulse * fovStepDeg
            deg = clamp(deg, fovMin, fovMax)
            setFovY(node, math.rad(deg))
            spec.infoText  = ("FOV %d°"):format(math.floor(deg + 0.5))
            spec.infoUntil = g_time + 1500
            self:raiseActive()
        end
    else
        -- Aussenkamera: Zoom (Distanz), mit Beschleunigung + proportionaler Skalierung
        local delta = 0
        if hasCont then
            delta = delta + tw * twistZoomSpeed * spec.zoomBoost * dt / 1000
        end
        delta = delta + impulse * zoomStep
        if zoomProportional then
            local cur = camera.zoomTarget or camera.zoom or zoomRefDist
            local scale = clamp((math.abs(cur) / zoomRefDist) ^ zoomScaleExp, zoomScaleMin, zoomScaleMax)
            delta = delta * scale
        end
        if delta ~= 0 then
            if camera.zoomTarget ~= nil then
                camera.zoomTarget = clamp(camera.zoomTarget - delta, zoomMinClamp, zoomMaxClamp)
                if camera.zoom ~= nil then
                    camera.zoom = clamp(camera.zoom, zoomMinClamp, zoomMaxClamp)
                end
                self:raiseActive()
            elseif camera.zoom ~= nil then
                camera.zoom = clamp(camera.zoom - delta, zoomMinClamp, zoomMaxClamp)
                self:raiseActive()
            end
            local zv = camera.zoomTarget or camera.zoom
            if zv ~= nil then
                spec.infoText  = ("Zoom %d"):format(math.floor(zv + 0.5))
                spec.infoUntil = g_time + 1500
            end
        end
    end
end

-- aktuelle VehicleCamera ermitteln (robust ueber mehrere API-Varianten)
function JoystickCamera.getActiveVehicleCamera(self)
    if self.getActiveCamera ~= nil then
        local cam = self:getActiveCamera()
        if cam ~= nil then
            return cam
        end
    end
    local enterable = self.spec_enterable
    if enterable ~= nil and enterable.cameras ~= nil and enterable.camIndex ~= nil then
        return enterable.cameras[enterable.camIndex]
    end
    return nil
end

function JoystickCamera:onUpdate(dt, isActiveForInput, isActiveForInputIgnoreSelection, isSelected)
    local spec = getSpec(self)
    if spec == nil then return end
    JoystickCamera.lastVehicle = self
    local dz = math.max(JoystickCamera.settings.deadzone, 0.001)

    -- Halte-Timer zuerst pruefen (funktioniert auch bei deaktivierter Steuerung)
    JoystickCamera.updateHoldTimers(self)

    -- nur fuer das aktuell betretene/gesteuerte Fahrzeug
    if not isActiveForInputIgnoreSelection then
        return
    end

    local camera = JoystickCamera.getActiveVehicleCamera(self)
    if camera == nil or camera.isRotatable == false or camera.origRotY == nil then
        return
    end

    -- Zoom/FOV (Twist + Tasten/Encoder) laeuft UNABHAENGIG von An/Aus
    JoystickCamera.applyTwist(self, camera, dt)

    -- Rohwerte lesen (inkl. Invertierung) und gegen Achs-Zittern low-pass-filtern
    local rawX = JoystickCamera.settings.invertX and -spec.axisX or spec.axisX
    local rawY = JoystickCamera.settings.invertY and -spec.axisY or spec.axisY
    local ft = math.min(dt / 1000 * JoystickCamera.settings.inputSmoothSpeed, 1)
    spec.filtX = spec.filtX + (rawX - spec.filtX) * ft
    spec.filtY = spec.filtY + (rawY - spec.filtY) * ft
    local x = spec.filtX
    local y = spec.filtY

    -- === Steuerung AUS: Standard-Modus =================================
    -- Joystick schwenkt die Kamera inkrementell wie gewohnt und HAELT die
    -- Position (kein Zuruckspringen zum Blickpunkt). Bei zentriertem Stick
    -- wird nichts angefasst -> Maus/Standardsteuerung bleibt frei.
    if not JoystickCamera.enabled then
        local step = (math.rad(JoystickCamera.settings.standardSpeed)) * dt / 1000
        local moved = false
        if math.abs(x) >= dz then
            camera.rotY = camera.rotY - x * step
            moved = true
        end
        if camera.origRotX ~= nil and math.abs(y) >= dz then
            camera.rotX = clamp(camera.rotX - y * step,
                camera.origRotX - math.rad(85), camera.origRotX + math.rad(85))
            moved = true
        end
        if moved then
            self:raiseActive()
        end
        return
    end

    -- === Steuerung AN: Absolut-Modus ===================================
    local targetYaw, targetPitch

    if spec.lookBack then
        -- Rueckblick: fest 180 Grad nach hinten (Pitch bleibt auf Blickpunkt)
        targetYaw = math.pi
        targetPitch = spec.basePitch
    else
        -- Ziel = Interpolation vom Blickpunkt (Stick-Mitte) zum absoluten Maximalwinkel
        targetYaw = spec.baseYaw
        spec.dbgX = math.abs(x)
        spec.dbgAmt = 0
        if math.abs(x) >= dz then
            local amount  = math.min(math.abs(x) * JoystickCamera.settings.yawSensitivity, 1)
            amount = amount ^ (JoystickCamera.settings.yawExponent or 1)   -- nichtlineare X-Kurve
            spec.dbgAmt = amount
            local extreme = sign(x) * (math.rad(JoystickCamera.settings.maxYaw))
            targetYaw = spec.baseYaw + (extreme - spec.baseYaw) * amount
        end

        targetPitch = spec.basePitch
        if math.abs(y) >= dz then
            local amount  = math.min(math.abs(y) * JoystickCamera.settings.pitchSensitivity, 1)
            local extreme = -sign(y) * (math.rad(JoystickCamera.settings.maxPitch))   -- vorne = runter, hinten = hoch
            targetPitch = spec.basePitch + (extreme - spec.basePitch) * amount
        end
    end

    targetYaw   = clamp(targetYaw,   -(math.rad(JoystickCamera.settings.maxYaw)),   (math.rad(JoystickCamera.settings.maxYaw)))
    targetPitch = clamp(targetPitch, -math.rad(89),  math.rad(89))

    -- weiches Nachfuehren
    local t = math.min(dt / 1000 * JoystickCamera.settings.smoothSpeed, 1)
    spec.currentYaw   = spec.currentYaw   + (targetYaw   - spec.currentYaw)   * t
    spec.currentPitch = spec.currentPitch + (targetPitch - spec.currentPitch) * t

    local deflected = math.abs(x) >= dz or math.abs(y) >= dz
    local hasHome   = math.abs(spec.baseYaw) > 0.001 or math.abs(spec.basePitch) > 0.001

    if spec.lookBack or deflected or hasHome
       or math.abs(spec.currentYaw) > 0.01 or math.abs(spec.currentPitch) > 0.01 then
        camera.rotY = camera.origRotY - spec.currentYaw
        if camera.origRotX ~= nil then
            camera.rotX = camera.origRotX + spec.currentPitch
        end
        self:raiseActive()
    else
        spec.currentYaw = 0
        spec.currentPitch = 0
    end
end

function JoystickCamera:onDraw(isActiveForInput, isActiveForInputIgnoreSelection, isSelected)
    local spec = getSpec(self)
    if spec == nil then return end
    if not isActiveForInputIgnoreSelection then return end
    if JoystickCamera.debugYaw then
        setTextColor(0.6, 1, 0.6, 1)
        setTextAlignment(RenderText.ALIGN_CENTER)
        renderText(0.5, 0.085, 0.013, ("x=%.2f  amount=%.3f  exp=%s"):format(spec.dbgX or 0, spec.dbgAmt or 0, tostring(JoystickCamera.settings.yawExponent)))
        setTextAlignment(RenderText.ALIGN_LEFT)
        setTextColor(1, 1, 1, 1)
    end
    if spec.infoText == nil then return end
    if JoystickCamera.settings.showInfo == false then return end
    local remain = (spec.infoUntil or 0) - g_time
    if remain <= 0 then return end
    local a = 0.70
    if remain < 400 then a = a * (remain / 400) end     -- sanftes Ausblenden
    setTextColor(1, 1, 1, math.max(0, math.min(1, a)))
    setTextBold(false)
    setTextAlignment(RenderText.ALIGN_CENTER)
    renderText(0.5, 0.115, 0.013, spec.infoText)        -- kleiner + weiter unten
    -- Render-Status zuruecksetzen
    setTextAlignment(RenderText.ALIGN_LEFT)
    setTextColor(1, 1, 1, 1)
end

function JoystickCamera:onLeaveVehicle()
    local spec = getSpec(self)
    spec.lookBack = false
    spec.zoomInHeld = false
    spec.zoomOutHeld = false
    spec.currentYaw = 0
    spec.currentPitch = 0
end


-- ============================ Konsolenbefehle ============================
-- Live-Tuning: fuer JEDE Einstellung ein eigener Befehl "slSet_<name>".
-- Tippe "slSet_" in der Konsole -> alle Einstellungen werden vorgeschlagen.
--   Beispiele:  slSet_maxYaw 200    slSet_deadzone 0.05    slSet_showInfo false
--   slInfo        alle aktuellen Werte anzeigen
--   slReload      settings.xml neu einlesen (auch nach manueller Aenderung)
--   slSaveConfig  aktuelle Werte in settings.xml speichern
--   slSaveConfig          aktuelle (per slSet geaenderte) Werte in settings.xml speichern
function JoystickCamera.setSetting(key, value)
    local cur = JoystickCamera.settings[key]
    if cur == nil then
        return "StickLook: unbekannte Einstellung '" .. tostring(key) .. "' (Liste: slInfo)"
    end
    if value == nil or value == "" then
        return ("StickLook: %s = %s (aktuell)"):format(key, tostring(cur))
    end
    local v
    if type(cur) == "boolean" then
        v = (value == "true" or value == "1" or value == "on")
    else
        v = tonumber(value)
        if v == nil then return "StickLook: Zahl erwartet fuer " .. key end
    end
    JoystickCamera.settings[key] = v
    return ("StickLook: %s = %s"):format(key, tostring(v))
end

function JoystickCamera:consoleReload()
    JoystickCamera.loadSettings()
    return "StickLook: settings.xml neu eingelesen"
end

function JoystickCamera:consoleSave()
    local ok = pcall(function()
        if type(getUserProfileAppPath) ~= "function" then return end
        local base = getUserProfileAppPath()
        if base == nil or base == "" or modName == nil then return end
        local dir = base .. "modSettings/" .. modName .. "/"
        if type(createFolder) == "function" then
            createFolder(base .. "modSettings")
            createFolder(dir:sub(1, #dir - 1))
        end
        JoystickCamera.writeSettingsFile(dir .. "settings.xml", JoystickCamera.settings)
    end)
    if ok then
        return "StickLook: aktuelle Werte in settings.xml gespeichert"
    end
    return "StickLook: Speichern fehlgeschlagen"
end

function JoystickCamera.resetSettings()
    for k, v in pairs(JoystickCamera.DEFAULTS) do
        JoystickCamera.settings[k] = v
    end
end

function JoystickCamera:consoleReset()
    JoystickCamera.resetSettings()
    return "StickLook: Standardwerte wiederhergestellt (dauerhaft mit slSaveConfig speichern)"
end

function JoystickCamera:consoleDebug(value)
    JoystickCamera.debugYaw = (value == "on" or value == "1" or value == "true")
    return "StickLook: Yaw-Debug " .. (JoystickCamera.debugYaw and "AN" or "AUS")
end

function JoystickCamera:consoleState()
    local out = ("enabled=%s (An=Absolut, Aus=Standard/linear)"):format(tostring(JoystickCamera.enabled))
    local v = JoystickCamera.lastVehicle
    if v == nil then
        return out .. " | kein aktives Fahrzeug erkannt (einmal ins Fahrzeug und Stick bewegen)"
    end
    local spec = getSpec(v)
    if spec == nil then
        return out .. " | spec=nil"
    end
    return out .. (" | live: yawExponent=%s yawSensitivity=%s deadzone=%s maxYaw=%.0f Grad")
        :format(tostring(JoystickCamera.settings.yawExponent), tostring(JoystickCamera.settings.yawSensitivity), tostring(JoystickCamera.settings.deadzone), math.deg((math.rad(JoystickCamera.settings.maxYaw)) or 0))
end

function JoystickCamera:consoleInfo()
    local t = {}
    for _, e in ipairs(JoystickCamera.SETTINGS_MAP) do
        t[#t + 1] = e[1] .. "=" .. tostring(JoystickCamera.settings[e[1]])
    end
    return "StickLook Werte: " .. table.concat(t, "  ")
end

if addConsoleCommand ~= nil and not JoystickCamera.consoleRegistered then
    JoystickCamera.consoleRegistered = true
    addConsoleCommand("slReload", "StickLook: settings.xml neu laden", "consoleReload", JoystickCamera)
    addConsoleCommand("slSaveConfig", "StickLook: aktuelle Werte in settings.xml speichern", "consoleSave", JoystickCamera)
    addConsoleCommand("slResetConfig", "StickLook: Standardwerte wiederherstellen", "consoleReset", JoystickCamera)
    addConsoleCommand("slInfo",   "StickLook: alle Werte anzeigen", "consoleInfo", JoystickCamera)
    addConsoleCommand("slState",  "StickLook: live angewendeten Zustand zeigen", "consoleState", JoystickCamera)
    addConsoleCommand("slDebug",  "StickLook: Yaw-Debug on/off", "consoleDebug", JoystickCamera)
    -- fuer JEDE Einstellung einen eigenen Befehl: sl_<name>
    for _, e in ipairs(JoystickCamera.SETTINGS_MAP) do
        local key = e[1]
        JoystickCamera["consoleSet_" .. key] = function(self, value) return JoystickCamera.setSetting(key, value) end
        addConsoleCommand("slSet_" .. key, "StickLook: " .. key .. " setzen (Wert)", "consoleSet_" .. key, JoystickCamera)
    end
end
