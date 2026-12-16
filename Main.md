 --[[
    Coconut Cheat / MVSD — v1.0.0
    Removed No Reload, Added Config Delete, Added ESP Player/Cheater Check above Name,
    Added Noclip, Recoil Control & Smooth Sprint, Updated v1.0.0 Changelog & Labels
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local SCRIPT_VERSION = "1.0.0"

if getgenv().CoconutMVSD_Conns then
    for _, c in ipairs(getgenv().CoconutMVSD_Conns) do
        pcall(function() c:Disconnect() end)
    end
end
getgenv().CoconutMVSD_Conns = {}

if getgenv().CoconutMVSD_ESP then
    pcall(function() getgenv().CoconutMVSD_ESP:Destroy() end)
    getgenv().CoconutMVSD_ESP = nil
end

if getgenv().CoconutMVSD_UI then
    pcall(function() getgenv().CoconutMVSD_UI:Destroy() end)
    getgenv().CoconutMVSD_UI = nil
end

local function track(conn)
    table.insert(getgenv().CoconutMVSD_Conns, conn)
    return conn
end

local function anim(obj, dur, style, dir, props)
    local info = TweenInfo.new(
        dur or 0.22,
        style or Enum.EasingStyle.Quint,
        dir or Enum.EasingDirection.Out
    )
    local tw = TweenService:Create(obj, info, props)
    tw:Play()
    return tw
end

local function getGuiRoot()
    local ok, g = pcall(function() return gethui and gethui() end)
    if ok and g then return g end
    local ok2, cg = pcall(function() return CoreGui end)
    if ok2 and cg then return cg end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local GuiRoot = getGuiRoot()

----------------------------------------------------------------
-- 1. ЯЗЫКИ (5 ОСНОВНЫХ ЯЗЫКОВ)
----------------------------------------------------------------
local LANGS = {
    RU = {
        banner = "Coconut Team — v1.0.0",
        tapShow = "Нажми чтобы открыть",
        tabAim = "Aim & Cam",
        tabHitbox = "Hitboxes",
        tabVisual = "Visual ESP",
        tabMove = "Movement",
        tabConfig = "Config",
        tabLog = "Changelog",
        freeCam = "Свободная камера",
        freeCamDesc = "Ручной обзор без захвата цели",
        fovToggle = "Кастомный FOV",
        fovDesc = "Плавная настройка угла обзора",
        fovSlider = "Значение FOV",
        recoilToggle = "Улучшение отдачи",
        recoilDesc = "Мягко сглаживает резкий подброс камеры при выстреле",
        hbToggle = "Хитбоксы целей",
        hbDesc = "Изменение размера хитбокса противников (без коллизии)",
        hbSize = "Размер хитбокса",
        hbAlpha = "Прозрачность хитбокса",
        hbColor = "Цвет хитбокса",
        espToggle = "ESP противников",
        espDesc = "Только игроки (боты на спавне скрыты)",
        espCheckToggle = "ESP: Проверка Игрок/Читер",
        espCheckDesc = "Крупная надпись выше ника (Игрок или Читер / Delta)",
        espNameToggle = "ESP: Имя",
        espNameDesc = "Отображать имя игрока над боксом",
        espDistToggle = "ESP: Дистанция (м)",
        espDistDesc = "Отображать расстояние в метрах/стадах",
        espHpToggle = "ESP: Полоска HP",
        espHpDesc = "Вертикальный индикатор здоровья слева",
        espWepToggle = "ESP: Оружие",
        espWepDesc = "Вертикальный тип оружия справа по редкости",
        espGunStateToggle = "ESP: Статус Gun",
        espGunStateDesc = "Показывает готовность или перезарядку снизу",
        boxToggle = "ESP: Боксы",
        boxDesc = "2D-рамка вокруг игрока выбранным цветом",
        skelToggle = "ESP: Скелет",
        skelDesc = "Линии костей и суставов игрока",
        espDistSlider = "Дистанция ESP",
        espThickSlider = "Толщина линий ESP",
        noclipToggle = "Noclip",
        noclipDesc = "Проход сквозь стены и препятствия",
        sprintToggle = "Плавный спринт",
        sprintDesc = "Небольшой плавный прирост скорости в движении",
        spdToggle = "Скорость персонажа",
        spdDesc = "Регулировка скорости передвижения",
        spdSlider = "Скорость",
        jmpToggle = "Jump Boost",
        jmpDesc = "Увеличение прыжка персонажа",
        jmpSlider = "Сила прыжка",
        autoJumpToggle = "Авто-прыжок",
        autoJumpDesc = "Прыжок при касании земли",
        langTitle = "Язык / Language",
        colorTitle = "Цвет ESP",
        cfgTitle = "Конфигурации и авто-загрузка",
        cfgPlaceholder = "Имя конфига...",
        cfgSaveBtn = "Добавить",
        cfgApplyBtn = "Применить",
        cfgAutoBtn = "Авто",
        cfgDelBtn = "Del",
        cfgAutoActive = "Авто-загрузка: ",
        cfgNoneAuto = "Авто-загрузка: выкл",
        cfgSavedStatus = "Сохранено: ",
        cfgAppliedStatus = "Применён: ",
        cfgDeletedStatus = "Удалён: ",
        tagPlayer = "Игрок",
        tagCheater = "Читер",
        logHeader = "Версия чита: 1.0.0 — Релиз",
        logBody = "• v1.0.0 (Релиз): Свободная камера, Кастомный FOV, Улучшение отдачи; Хитбоксы целей; Полный ESP (проверка Игрок/Читер, имя, дистанция, HP, оружие, статус Gun, боксы, скелет); Noclip, Плавный спринт, Скорость, Jump Boost, Авто-прыжок; Конфиги с удалением и авто-загрузкой.",
        readyGun = "Готов",
        reloadGun = "Перезарядка",
        closeTitle = "Закрыть скрипт?",
        closeList = "Отключится: Hitboxes, Noclip, Recoil Control, Speed, Jump Boost, FOV, ESP, потоки и интерфейс.",
        cancelBtn = "Отмена",
        confirmBtn = "Принять",
    },
    EN = {
        banner = "Coconut Team — v1.0.0",
        tapShow = "Tap to show",
        tabAim = "Aim & Cam",
        tabHitbox = "Hitboxes",
        tabVisual = "Visual ESP",
        tabMove = "Movement",
        tabConfig = "Config",
        tabLog = "Changelog",
        freeCam = "Free Camera",
        freeCamDesc = "Manual camera rotation without lock",
        fovToggle = "Custom FOV",
        fovDesc = "Smooth camera field-of-view control",
        fovSlider = "FOV Value",
        recoilToggle = "Recoil Control",
        recoilDesc = "Smoothly dampens sharp camera kick on shot",
        hbToggle = "Target Hitboxes",
        hbDesc = "Adjust enemy hitbox size (no collision)",
        hbSize = "Hitbox Size",
        hbAlpha = "Hitbox Transparency",
        hbColor = "Hitbox Color",
        espToggle = "Enemy ESP",
        espDesc = "Players only (spawn bots filtered out)",
        espCheckToggle = "ESP: Player/Cheater Check",
        espCheckDesc = "Larger label above name (Player or Cheater / Delta)",
        espNameToggle = "ESP: Name",
        espNameDesc = "Show player name above box",
        espDistToggle = "ESP: Distance (m)",
        espDistDesc = "Show distance in meters/studs",
        espHpToggle = "ESP: HP Bar",
        espHpDesc = "Vertical health bar on the left",
        espWepToggle = "ESP: Weapon",
        espWepDesc = "Vertical weapon type by rarity on the right",
        espGunStateToggle = "ESP: Gun Status",
        espGunStateDesc = "Show ready or reloading state below",
        boxToggle = "ESP: Boxes",
        boxDesc = "2D box around target in selected color",
        skelToggle = "ESP: Skeleton",
        skelDesc = "Skeleton bone lines on target",
        espDistSlider = "ESP Distance",
        espThickSlider = "ESP Line Thickness",
        noclipToggle = "Noclip",
        noclipDesc = "Pass through walls and obstacles",
        sprintToggle = "Smooth Sprint",
        sprintDesc = "Subtle smooth speed boost while moving",
        spdToggle = "Character Speed",
        spdDesc = "Adjust movement speed value",
        spdSlider = "Move Speed",
        jmpToggle = "Jump Boost",
        jmpDesc = "Increase character jump power",
        jmpSlider = "Jump Power",
        autoJumpToggle = "Auto Jump",
        autoJumpDesc = "Jump automatically when grounded",
        langTitle = "Language",
        colorTitle = "ESP Color",
        cfgTitle = "Configs & Auto-Load",
        cfgPlaceholder = "Config name...",
        cfgSaveBtn = "Add",
        cfgApplyBtn = "Apply",
        cfgAutoBtn = "Auto",
        cfgDelBtn = "Del",
        cfgAutoActive = "Auto-Load: ",
        cfgNoneAuto = "Auto-Load: off",
        cfgSavedStatus = "Saved: ",
        cfgAppliedStatus = "Applied: ",
        cfgDeletedStatus = "Deleted: ",
        tagPlayer = "Player",
        tagCheater = "Cheater",
        logHeader = "Cheat Version: 1.0.0 — Release",
        logBody = "• v1.0.0 (Release): Free Camera, Custom FOV, Recoil Control; Target Hitboxes; Full ESP (Player/Cheater check, name, distance, HP, weapon, Gun status, boxes, skeleton); Noclip, Smooth Sprint, Speed, Jump Boost, Auto Jump; Configs with delete & auto-load.",
        readyGun = "Ready",
        reloadGun = "Reloading",
        closeTitle = "Close script?",
        closeList = "Will disable: Hitboxes, Noclip, Recoil Control, Speed, Jump Boost, FOV, ESP, loops & UI.",
        cancelBtn = "Cancel",
        confirmBtn = "Accept",
    },
    ES = {
        banner = "Coconut Team — v1.0.0",
        tapShow = "Toca para mostrar",
        tabAim = "Aim & Cam",
        tabHitbox = "Hitboxes",
        tabVisual = "Visual ESP",
        tabMove = "Movement",
        tabConfig = "Config",
        tabLog = "Changelog",
        freeCam = "Cámara libre",
        freeCamDesc = "Control manual sin bloqueo",
        fovToggle = "FOV personalizado",
        fovDesc = "Cambio suave del campo de visión",
        fovSlider = "Valor FOV",
        recoilToggle = "Control retroceso",
        recoilDesc = "Suaviza el golpe brusco de cámara al disparar",
        hbToggle = "Hitboxes rivales",
        hbDesc = "Ajusta el tamaño del hitbox (sin colisión)",
        hbSize = "Tamaño hitbox",
        hbAlpha = "Transparencia hitbox",
        hbColor = "Color hitbox",
        espToggle = "ESP rivales",
        espDesc = "Solo jugadores (sin bots de spawn)",
        espCheckToggle = "ESP: Jugador/Cheater",
        espCheckDesc = "Texto mayor sobre el nombre (Jugador o Cheater / Delta)",
        espNameToggle = "ESP: Nombre",
        espNameDesc = "Muestra el nombre sobre la caja",
        espDistToggle = "ESP: Distancia (m)",
        espDistDesc = "Muestra la distancia en metros/studs",
        espHpToggle = "ESP: Barra HP",
        espHpDesc = "Barra vertical de vida a la izquierda",
        espWepToggle = "ESP: Arma",
        espWepDesc = "Tipo de arma vertical por rareza a la derecha",
        espGunStateToggle = "ESP: Estado Gun",
        espGunStateDesc = "Muestra listo o recargando abajo",
        boxToggle = "ESP: Cajas",
        boxDesc = "Marco 2D con el color elegido",
        skelToggle = "ESP: Esqueleto",
        skelDesc = "Líneas de huesos del objetivo",
        espDistSlider = "Distancia ESP",
        espThickSlider = "Grosor líneas ESP",
        noclipToggle = "Noclip",
        noclipDesc = "Atravesar muros y obstáculos",
        sprintToggle = "Sprint suave",
        sprintDesc = "Impulso suave de velocidad al moverse",
        spdToggle = "Velocidad personaje",
        spdDesc = "Ajusta la velocidad de movimiento",
        spdSlider = "Velocidad",
        jmpToggle = "Jump Boost",
        jmpDesc = "Aumenta el salto del personaje",
        jmpSlider = "Fuerza de salto",
        autoJumpToggle = "Auto salto",
        autoJumpDesc = "Salta automáticamente al tocar el suelo",
        langTitle = "Idioma",
        colorTitle = "Color ESP",
        cfgTitle = "Configs y Auto-Carga",
        cfgPlaceholder = "Nombre config...",
        cfgSaveBtn = "Añadir",
        cfgApplyBtn = "Aplicar",
        cfgAutoBtn = "Auto",
        cfgDelBtn = "Del",
        cfgAutoActive = "Auto-Carga: ",
        cfgNoneAuto = "Auto-Carga: off",
        cfgSavedStatus = "Guardado: ",
        cfgAppliedStatus = "Aplicado: ",
        cfgDeletedStatus = "Eliminado: ",
        tagPlayer = "Jugador",
        tagCheater = "Cheater",
        logHeader = "Versión del cheat: 1.0.0 — Lanzamiento",
        logBody = "• v1.0.0 (Lanzamiento): Cámara libre, FOV, Control retroceso; Hitboxes; ESP completo (Jugador/Cheater, nombre, distancia, HP, arma, estado Gun, cajas, esqueleto); Noclip, Sprint suave, Velocidad, Jump Boost, Auto salto; Configs con borrar y auto-carga.",
        readyGun = "Listo",
        reloadGun = "Recargando",
        closeTitle = "¿Cerrar script?",
        closeList = "Se desactivará: Hitboxes, Noclip, Control retroceso, Speed, Jump Boost, FOV, ESP, bucles y UI.",
        cancelBtn = "Cancelar",
        confirmBtn = "Aceptar",
    },
    PT = {
        banner = "Coconut Team — v1.0.0",
        tapShow = "Toque para abrir",
        tabAim = "Aim & Cam",
        tabHitbox = "Hitboxes",
        tabVisual = "Visual ESP",
        tabMove = "Movement",
        tabConfig = "Config",
        tabLog = "Changelog",
        freeCam = "Câmera livre",
        freeCamDesc = "Controle manual sem travar",
        fovToggle = "FOV customizado",
        fovDesc = "Ajuste suave do campo de visão",
        fovSlider = "Valor do FOV",
        recoilToggle = "Controle de recuo",
        recoilDesc = "Suaviza trancos bruscos da câmera ao atirar",
        hbToggle = "Hitboxes alvos",
        hbDesc = "Altera o tamanho da hitbox (sem colisão)",
        hbSize = "Tamanho hitbox",
        hbAlpha = "Transparência hitbox",
        hbColor = "Cor hitbox",
        espToggle = "ESP alvos",
        espDesc = "Apenas jogadores (sem bots de spawn)",
        espCheckToggle = "ESP: Jogador/Cheater",
        espCheckDesc = "Texto maior acima do nome (Jogador ou Cheater / Delta)",
        espNameToggle = "ESP: Nome",
        espNameDesc = "Mostra nome acima da caixa",
        espDistToggle = "ESP: Distância (m)",
        espDistDesc = "Mostra distância em metros/studs",
        espHpToggle = "ESP: Barra HP",
        espHpDesc = "Barra vertical de vida à esquerda",
        espWepToggle = "ESP: Arma",
        espWepDesc = "Tipo de arma vertical por raridade à direita",
        espGunStateToggle = "ESP: Status Gun",
        espGunStateDesc = "Mostra pronto ou recarregando embaixo",
        boxToggle = "ESP: Caixas",
        boxDesc = "Caixa 2D na cor escolhida",
        skelToggle = "ESP: Esqueleto",
        skelDesc = "Linhas dos ossos do alvo",
        espDistSlider = "Distância ESP",
        espThickSlider = "Espessura linhas ESP",
        noclipToggle = "Noclip",
        noclipDesc = "Atravessar paredes e obstáculos",
        sprintToggle = "Sprint suave",
        sprintDesc = "Aumento leve e suave de velocidade ao andar",
        spdToggle = "Velocidade jogador",
        spdDesc = "Ajusta a velocidade de movimento",
        spdSlider = "Velocidade",
        jmpToggle = "Jump Boost",
        jmpDesc = "Aumenta o pulo do personagem",
        jmpSlider = "Força do pulo",
        autoJumpToggle = "Auto pulo",
        autoJumpDesc = "Pula automaticamente ao tocar o chão",
        langTitle = "Idioma",
        colorTitle = "Cor ESP",
        cfgTitle = "Configs e Auto-Load",
        cfgPlaceholder = "Nome da config...",
        cfgSaveBtn = "Adicionar",
        cfgApplyBtn = "Aplicar",
        cfgAutoBtn = "Auto",
        cfgDelBtn = "Del",
        cfgAutoActive = "Auto-Load: ",
        cfgNoneAuto = "Auto-Load: off",
        cfgSavedStatus = "Salvo: ",
        cfgAppliedStatus = "Aplicado: ",
        cfgDeletedStatus = "Removido: ",
        tagPlayer = "Jogador",
        tagCheater = "Cheater",
        logHeader = "Versão do cheat: 1.0.0 — Lançamento",
        logBody = "• v1.0.0 (Lançamento): Câmera livre, FOV, Controle de recuo; Hitboxes; ESP completo (Jogador/Cheater, nome, distância, HP, arma, status Gun, caixas, esqueleto); Noclip, Sprint suave, Velocidade, Jump Boost, Auto pulo; Configs com excluir e auto-load.",
        readyGun = "Pronto",
        reloadGun = "Recarregando",
        closeTitle = "Fechar script?",
        closeList = "Será desativado: Hitboxes, Noclip, Controle de recuo, Speed, Jump Boost, FOV, ESP, loops e UI.",
        cancelBtn = "Cancelar",
        confirmBtn = "Aceitar",
    },
    DE = {
        banner = "Coconut Team — v1.0.0",
        tapShow = "Tippen zum Öffnen",
        tabAim = "Aim & Cam",
        tabHitbox = "Hitboxes",
        tabVisual = "Visual ESP",
        tabMove = "Movement",
        tabConfig = "Config",
        tabLog = "Changelog",
        freeCam = "Freie Kamera",
        freeCamDesc = "Freie Kamerasteuerung jederzeit",
        fovToggle = "Eigenes FOV",
        fovDesc = "Sanfter Übergang des Sichtfelds",
        fovSlider = "FOV-Wert",
        recoilToggle = "Rückstoßkontrolle",
        recoilDesc = "Glättet plötzlichen Kameraschlag beim Schießen",
        hbToggle = "Ziel-Hitboxen",
        hbDesc = "Größe der Hitbox anpassen (ohne Kollision)",
        hbSize = "Hitbox-Größe",
        hbAlpha = "Hitbox-Transparenz",
        hbColor = "Hitbox-Farbe",
        espToggle = "Gegner-ESP",
        espDesc = "Nur Spieler (Spawn-Bots ausgeblendet)",
        espCheckToggle = "ESP: Spieler/Cheater",
        espCheckDesc = "Größere Anzeige über Namen (Spieler oder Cheater / Delta)",
        espNameToggle = "ESP: Name",
        espNameDesc = "Spielername über der Box anzeigen",
        espDistToggle = "ESP: Distanz (m)",
        espDistDesc = "Distanz in Metern/Studs anzeigen",
        espHpToggle = "ESP: HP-Leiste",
        espHpDesc = "Vertikale HP-Leiste links",
        espWepToggle = "ESP: Waffe",
        espWepDesc = "Vertikaler Waffentyp nach Seltenheit rechts",
        espGunStateToggle = "ESP: Gun-Status",
        espGunStateDesc = "Bereit oder Nachladen unten anzeigen",
        boxToggle = "ESP: Boxen",
        boxDesc = "2D-Rahmen in gewählter Farbe",
        skelToggle = "ESP: Skelett",
        skelDesc = "Knochenlinien des Ziels",
        espDistSlider = "ESP-Distanz",
        espThickSlider = "ESP-Linienstärke",
        noclipToggle = "Noclip",
        noclipDesc = "Durch Wände und Hindernisse gehen",
        sprintToggle = "Sanfter Sprint",
        sprintDesc = "Leichter, gleichmäßiger Tempobonus in Bewegung",
        spdToggle = "Spielertempo",
        spdDesc = "Bewegungsgeschwindigkeit einstellen",
        spdSlider = "Tempo",
        jmpToggle = "Jump Boost",
        jmpDesc = "Sprungkraft des Charakters erhöhen",
        jmpSlider = "Sprungkraft",
        autoJumpToggle = "Auto-Sprung",
        autoJumpDesc = "Springt automatisch am Boden",
        langTitle = "Sprache",
        colorTitle = "ESP-Farbe",
        cfgTitle = "Configs & Auto-Load",
        cfgPlaceholder = "Config-Name...",
        cfgSaveBtn = "Hinzufügen",
        cfgApplyBtn = "Anwenden",
        cfgAutoBtn = "Auto",
        cfgDelBtn = "Del",
        cfgAutoActive = "Auto-Load: ",
        cfgNoneAuto = "Auto-Load: aus",
        cfgSavedStatus = "Gespeichert: ",
        cfgAppliedStatus = "Angewendet: ",
        cfgDeletedStatus = "Gelöscht: ",
        tagPlayer = "Spieler",
        tagCheater = "Cheater",
        logHeader = "Cheat-Version: 1.0.0 — Release",
        logBody = "• v1.0.0 (Release): Freie Kamera, FOV, Rückstoßkontrolle; Hitboxen; Voll-ESP (Spieler/Cheater-Check, Name, Distanz, HP, Waffe, Gun-Status, Boxen, Skelett); Noclip, Sanfter Sprint, Tempo, Jump Boost, Auto-Sprung; Configs mit Löschen & Auto-Load.",
        readyGun = "Bereit",
        reloadGun = "Nachladen",
        closeTitle = "Skript schließen?",
        closeList = "Deaktiviert: Hitboxes, Noclip, Rückstoßkontrolle, Speed, Jump Boost, FOV, ESP, Loops & UI.",
        cancelBtn = "Abbrechen",
        confirmBtn = "Annehmen",
    },
}

local PALETTE = {
    { name = "White",  color = Color3.fromRGB(248, 248, 250) },
    { name = "Cyan",   color = Color3.fromRGB(115, 225, 255) },
    { name = "Amber",  color = Color3.fromRGB(255, 185, 85) },
    { name = "Mint",   color = Color3.fromRGB(120, 240, 175) },
    { name = "Violet", color = Color3.fromRGB(185, 145, 255) },
    { name = "Rose",   color = Color3.fromRGB(255, 125, 165) },
}

local RARITY_COLORS = {
    Common    = Color3.fromRGB(210, 215, 222),
    Rare      = Color3.fromRGB(115, 195, 255),
    Epic      = Color3.fromRGB(190, 125, 255),
    Legendary = Color3.fromRGB(255, 195, 75),
    Mythic    = Color3.fromRGB(255, 105, 130),
}

local UI_COLORS = {
    WinBg      = Color3.fromRGB(13, 13, 15),
    SideBg     = Color3.fromRGB(17, 17, 20),
    PaneBg     = Color3.fromRGB(22, 22, 25),
    CardBg     = Color3.fromRGB(29, 29, 34),
    CardOn     = Color3.fromRGB(38, 38, 45),
    PillOn     = Color3.fromRGB(246, 246, 248),
    PillOff    = Color3.fromRGB(54, 54, 62),
    TextWhite  = Color3.fromRGB(248, 248, 250),
    TextGray   = Color3.fromRGB(165, 165, 173),
    TextDark   = Color3.fromRGB(13, 13, 15),
    Line       = Color3.fromRGB(68, 68, 78),
    LineBright = Color3.fromRGB(235, 235, 242),
    HpWhite    = Color3.fromRGB(250, 250, 252),
    HpTrack    = Color3.fromRGB(36, 36, 42),
}

local DEFAULT_SPEED = 16
local DEFAULT_JUMP = 50
local DEFAULT_FOV = 70

local State = {
    Lang = "RU",
    FreeCamera = true,
    FovEnabled = false,
    FovValue = 85,
    RecoilEnabled = false,
    HitboxEnabled = false,
    HitboxSize = 16,
    HitboxAlpha = 0.72,
    HitboxColor = PALETTE[1].color,
    EspEnabled = true,
    EspShowCheck = true,
    EspShowName = true,
    EspShowDist = true,
    EspShowHp = true,
    EspShowWeapon = true,
    EspShowGunState = true,
    EspColor = PALETTE[1].color,
    BoxEnabled = true,
    SkeletonEnabled = true,
    EspDistance = 100,
    EspThickness = 1.5,
    NoclipEnabled = false,
    SmoothSprint = false,
    SpeedEnabled = false,
    SpeedValue = 28,
    JumpEnabled = false,
    JumpValue = 90,
    AutoJump = false,
}

local function tr(key)
    local pack = LANGS[State.Lang] or LANGS.RU
    return pack[key] or LANGS.RU[key] or key
end

----------------------------------------------------------------
-- 2. СОХРАНЕНИЕ И УДАЛЕНИЕ КОНФИГУРАЦИЙ
----------------------------------------------------------------
local CONFIG_STORE_FILE = "CoconutMVSD_Configs_v1.json"

getgenv().CoconutMVSD_ConfigStore = getgenv().CoconutMVSD_ConfigStore or {
    AutoLoadName = nil,
    Configs = {},
}

local function colorToTable(c)
    return { math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5) }
end

local function tableToColor(t, fallback)
    if type(t) == "table" and #t >= 3 then
        return Color3.fromRGB(t[1] or 248, t[2] or 248, t[3] or 250)
    end
    return fallback
end

local function snapshotState()
    return {
        Lang = State.Lang,
        FreeCamera = State.FreeCamera,
        FovEnabled = State.FovEnabled,
        FovValue = State.FovValue,
        RecoilEnabled = State.RecoilEnabled,
        HitboxEnabled = State.HitboxEnabled,
        HitboxSize = State.HitboxSize,
        HitboxAlpha = State.HitboxAlpha,
        HitboxColor = colorToTable(State.HitboxColor),
        EspEnabled = State.EspEnabled,
        EspShowCheck = State.EspShowCheck,
        EspShowName = State.EspShowName,
        EspShowDist = State.EspShowDist,
        EspShowHp = State.EspShowHp,
        EspShowWeapon = State.EspShowWeapon,
        EspShowGunState = State.EspShowGunState,
        EspColor = colorToTable(State.EspColor),
        BoxEnabled = State.BoxEnabled,
        SkeletonEnabled = State.SkeletonEnabled,
        EspDistance = State.EspDistance,
        EspThickness = State.EspThickness,
        NoclipEnabled = State.NoclipEnabled,
        SmoothSprint = State.SmoothSprint,
        SpeedEnabled = State.SpeedEnabled,
        SpeedValue = State.SpeedValue,
        JumpEnabled = State.JumpEnabled,
        JumpValue = State.JumpValue,
        AutoJump = State.AutoJump,
    }
end

local function persistConfigStore()
    local store = getgenv().CoconutMVSD_ConfigStore
    pcall(function()
        if type(writefile) == "function" then
            writefile(CONFIG_STORE_FILE, HttpService:JSONEncode({
                AutoLoadName = store.AutoLoadName,
                Configs = store.Configs,
            }))
        end
    end)
end

local function loadConfigStoreFromDisk()
    local store = getgenv().CoconutMVSD_ConfigStore
    pcall(function()
        if type(isfile) == "function" and type(readfile) == "function" and isfile(CONFIG_STORE_FILE) then
            local raw = readfile(CONFIG_STORE_FILE)
            local decoded = HttpService:JSONDecode(raw)
            if type(decoded) == "table" then
                if type(decoded.Configs) == "table" then
                    store.Configs = {}
                    for k, v in pairs(decoded.Configs) do
                        if type(k) == "string" and type(v) == "table" then
                            store.Configs[k] = v
                        end
                    end
                end
                if type(decoded.AutoLoadName) == "string" and store.Configs[decoded.AutoLoadName] then
                    store.AutoLoadName = decoded.AutoLoadName
                else
                    store.AutoLoadName = nil
                end
            end
        end
    end)
    if not next(store.Configs) then
        store.Configs["Default"] = snapshotState()
    end
end

loadConfigStoreFromDisk()

----------------------------------------------------------------
-- 3. ПОМОЩНИКИ, ОРУЖИЕ, ПРОВЕРКА DELTA/ЧИТЕРА И ОТДАЧА
----------------------------------------------------------------
local function getChar(plr)
    local p = plr or LocalPlayer
    return p and p.Character
end

local function getHum(char)
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function getRoot(char)
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function isRealActiveEnemy(plr)
    if not plr or plr == LocalPlayer then return false end
    if plr.Parent ~= Players then return false end
    if LocalPlayer.Team and plr.Team and LocalPlayer.Team == plr.Team then
        return false
    end
    local char = plr.Character
    if not char or not char.Parent then return false end
    local hum = getHum(char)
    local hrp = getRoot(char)
    if not hum or not hrp then return false end
    if hum.Health <= 0 or hum:GetState() == Enum.HumanoidStateType.Dead then
        return false
    end
    return true
end

local function isSuspectedCheater(plr, char, hum, hrp)
    if not plr or not char or not hum or not hrp then return false end
    local attrFlag = plr:GetAttribute("Delta") or plr:GetAttribute("Executor") or char:GetAttribute("Delta") or char:GetAttribute("Exploit")
    if attrFlag == true then
        return true
    end
    if hum.WalkSpeed > 26 or hum.JumpPower > 72 then
        return true
    end
    local horizVel = Vector3.new(hrp.AssemblyLinearVelocity.X, 0, hrp.AssemblyLinearVelocity.Z).Magnitude
    if horizVel > 34 then
        return true
    end
    if hrp.Size.X > 6 or hrp.Size.Y > 6 or hrp.Size.Z > 6 then
        return true
    end
    return false
end

local function getTool(char)
    if not char then return nil end
    for _, item in ipairs(char:GetChildren()) do
        if item:IsA("Tool") then
            return item
        end
    end
    return nil
end

local function detectWeaponKind(tool)
    if not tool then return nil end
    local low = string.lower(tool.Name)
    if string.find(low, "knife", 1, true)
        or string.find(low, "blade", 1, true)
        or string.find(low, "dagger", 1, true)
        or string.find(low, "melee", 1, true) then
        return "Knife"
    end
    if string.find(low, "gun", 1, true)
        or string.find(low, "pistol", 1, true)
        or string.find(low, "revolver", 1, true)
        or string.find(low, "deagle", 1, true)
        or string.find(low, "shotgun", 1, true)
        or string.find(low, "rifle", 1, true)
        or string.find(low, "smg", 1, true) then
        return "Gun"
    end
    local ammoAttr = tool:GetAttribute("Ammo") or tool:GetAttribute("Mag") or tool:GetAttribute("Bullets") or tool:GetAttribute("CurrentAmmo")
    if ammoAttr ~= nil then
        return "Gun"
    end
    return "Knife"
end

local function detectSkinRarityColor(tool)
    if not tool then return RARITY_COLORS.Common end
    local attr = tool:GetAttribute("Rarity") or tool:GetAttribute("Tier")
    if type(attr) == "string" then
        local cap = string.upper(string.sub(attr, 1, 1)) .. string.lower(string.sub(attr, 2))
        if RARITY_COLORS[cap] then
            return RARITY_COLORS[cap]
        end
    end
    local low = string.lower(tool.Name)
    if string.find(low, "myth", 1, true) or string.find(low, "dark", 1, true) or string.find(low, "void", 1, true) then
        return RARITY_COLORS.Mythic
    elseif string.find(low, "leg", 1, true) or string.find(low, "gold", 1, true) or string.find(low, "dragon", 1, true) then
        return RARITY_COLORS.Legendary
    elseif string.find(low, "epic", 1, true) or string.find(low, "neon", 1, true) or string.find(low, "cyber", 1, true) then
        return RARITY_COLORS.Epic
    elseif string.find(low, "rare", 1, true) or string.find(low, "ice", 1, true) or string.find(low, "frost", 1, true) then
        return RARITY_COLORS.Rare
    end
    return RARITY_COLORS.Common
end

local function isGunReloading(char, tool)
    if not tool then return false end
    if tool:GetAttribute("Reloading") == true
        or tool:GetAttribute("IsReloading") == true
        or tool:GetAttribute("Reload") == true then
        return true
    end
    local ammo = tool:GetAttribute("Ammo")
        or tool:GetAttribute("Mag")
        or tool:GetAttribute("CurrentAmmo")
        or tool:GetAttribute("Bullets")
    if type(ammo) == "number" and ammo <= 0 then
        return true
    end

    for _, container in ipairs({ tool, char }) do
        if container then
            for _, desc in ipairs(container:GetDescendants()) do
                local nLow = string.lower(desc.Name)
                if desc:IsA("BoolValue") and (string.find(nLow, "reload", 1, true) or string.find(nLow, "reloading", 1, true)) then
                    if desc.Value == true then return true end
                elseif (desc:IsA("IntValue") or desc:IsA("NumberValue")) and (nLow == "ammo" or nLow == "mag" or nLow == "currentammo" or nLow == "bullets") then
                    if desc.Value <= 0 then return true end
                elseif desc:IsA("Sound") and desc.IsPlaying and string.find(nLow, "reload", 1, true) then
                    return true
                end
            end
        end
    end

    local hum = getHum(char)
    local animator = hum and hum:FindFirstChildOfClass("Animator")
    if animator then
        for _, trackObj in ipairs(animator:GetPlayingAnimationTracks()) do
            local aName = string.lower(trackObj.Name or "")
            if string.find(aName, "reload", 1, true) then
                return true
            end
        end
    end

    return false
end

-- Улучшение отдачи: сглаживает резкие рывки камеры при выстреле
local prevCamLook = nil
local function applyRecoilControl(dt)
    if not State.RecoilEnabled or not Camera then
        prevCamLook = Camera and Camera.CFrame.LookVector or nil
        return
    end
    local curLook = Camera.CFrame.LookVector
    if prevCamLook then
        local dot = math.clamp(prevCamLook:Dot(curLook), -1, 1)
        local angle = math.acos(dot)
        if angle > 0.015 and angle < 0.35 then
            local damp = math.clamp((dt or 0.016) * 14, 0.12, 0.55)
            local blended = prevCamLook:Lerp(curLook, 1 - damp).Unit
            pcall(function()
                Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, Camera.CFrame.Position + blended)
            end)
            curLook = Camera.CFrame.LookVector
        end
    end
    prevCamLook = curLook
end

----------------------------------------------------------------
-- 4. ХИТБОКСЫ, NOCLIP, ПЛАВНЫЙ СПРИНТ, СКОРОСТЬ, JUMP И FOV
----------------------------------------------------------------
local SavedBoxes = {}
local SavedNoclipParts = {}

local function restoreBoxes()
    for part, orig in pairs(SavedBoxes) do
        if part and part.Parent then
            pcall(function()
                part.Size = orig.Size
                part.Transparency = orig.Transparency
                part.CanCollide = orig.CanCollide
                part.Color = orig.Color
            end)
        end
        SavedBoxes[part] = nil
    end
end

local function restoreSingleBox(part)
    local orig = SavedBoxes[part]
    if orig and part and part.Parent then
        pcall(function()
            part.Size = orig.Size
            part.Transparency = orig.Transparency
            part.CanCollide = orig.CanCollide
            part.Color = orig.Color
        end)
    end
    SavedBoxes[part] = nil
end

local function restoreNoclip()
    for part, origCollide in pairs(SavedNoclipParts) do
        if part and part.Parent then
            pcall(function()
                part.CanCollide = origCollide
            end)
        end
        SavedNoclipParts[part] = nil
    end
end

local function updateNoclip()
    if not State.NoclipEnabled then
        restoreNoclip()
        return
    end
    local char = getChar(LocalPlayer)
    if not char then return end
    for _, desc in ipairs(char:GetDescendants()) do
        if desc:IsA("BasePart") then
            if SavedNoclipParts[desc] == nil then
                SavedNoclipParts[desc] = desc.CanCollide
            end
            pcall(function()
                desc.CanCollide = false
            end)
        end
    end
end

local function updateBoxes()
    if not State.HitboxEnabled then
        restoreBoxes()
        return
    end
    local sz = math.clamp(tonumber(State.HitboxSize) or 16, 2, 200)
    local targetVec = Vector3.new(sz, sz, sz)
    local active = {}

    for _, plr in ipairs(Players:GetPlayers()) do
        if isRealActiveEnemy(plr) then
            local hrp = getRoot(plr.Character)
            if hrp then
                active[hrp] = true
                if not SavedBoxes[hrp] then
                    SavedBoxes[hrp] = {
                        Size = hrp.Size,
                        Transparency = hrp.Transparency,
                        CanCollide = hrp.CanCollide,
                        Color = hrp.Color,
                    }
                end
                pcall(function()
                    hrp.Size = targetVec
                    hrp.Transparency = math.clamp(State.HitboxAlpha, 0, 0.98)
                    hrp.Color = State.HitboxColor
                    hrp.CanCollide = false
                end)
            end
        end
    end

    for part in pairs(SavedBoxes) do
        if not active[part] then
            restoreSingleBox(part)
        end
    end
end

local function applyMovementAndFov(dt)
    local hum = getHum(getChar(LocalPlayer))
    if hum then
        local baseSpeed = State.SpeedEnabled and math.clamp(State.SpeedValue, 0, 100) or DEFAULT_SPEED
        if State.SmoothSprint and hum.MoveDirection.Magnitude > 0.05 then
            baseSpeed = math.clamp(baseSpeed + 4, 0, 100)
        end
        if math.abs(hum.WalkSpeed - baseSpeed) > 0.05 then
            pcall(function()
                hum.WalkSpeed = baseSpeed
            end)
        end

        local desiredJump = State.JumpEnabled and math.clamp(State.JumpValue, 0, 300) or DEFAULT_JUMP
        if hum.UseJumpPower then
            if math.abs(hum.JumpPower - desiredJump) > 0.05 then
                pcall(function()
                    hum.JumpPower = desiredJump
                end)
            end
        else
            local hVal = math.clamp(desiredJump * 0.14, 0, 45)
            if math.abs(hum.JumpHeight - hVal) > 0.05 then
                pcall(function()
                    hum.JumpHeight = hVal
                end)
            end
        end

        if State.AutoJump and hum.FloorMaterial ~= Enum.Material.Air then
            pcall(function()
                hum.Jump = true
            end)
        end
    end

    if Camera then
        local targetFov = State.FovEnabled and math.clamp(State.FovValue, 40, 130) or DEFAULT_FOV
        local alpha = math.clamp((dt or 0.016) * 9, 0.06, 0.4)
        if math.abs(Camera.FieldOfView - targetFov) > 0.05 then
            pcall(function()
                Camera.FieldOfView = Camera.FieldOfView + (targetFov - Camera.FieldOfView) * alpha
            end)
        end
    end
end

----------------------------------------------------------------
-- 5. КАСТОМНЫЙ ESP С ПРОВЕРКОЙ ИГРОК / ЧИТЕР
----------------------------------------------------------------
local EspRoot = Instance.new("ScreenGui")
EspRoot.Name = "CoconutMVSD_CustomESP"
EspRoot.ResetOnSpawn = false
EspRoot.IgnoreGuiInset = true
EspRoot.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
EspRoot.Parent = GuiRoot
getgenv().CoconutMVSD_ESP = EspRoot

local PlayerVisuals = {}

local function clearAllVisuals()
    for name, entry in pairs(PlayerVisuals) do
        if entry.holder then
            pcall(function() entry.holder:Destroy() end)
        end
        PlayerVisuals[name] = nil
    end
end

local function makeLineFrame(parent, zIdx)
    local f = Instance.new("Frame")
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.BorderSizePixel = 0
    f.ZIndex = zIdx or 4
    f.Parent = parent
    Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
    return f
end

local function positionLine(frame, p1, p2, thickness, color)
    local dx = p2.X - p1.X
    local dy = p2.Y - p1.Y
    local len = math.sqrt(dx * dx + dy * dy)
    if len < 1 then
        frame.Visible = false
        return
    end
    frame.Visible = true
    frame.BackgroundColor3 = color
    frame.Size = UDim2.new(0, len, 0, thickness)
    frame.Position = UDim2.new(0, (p1.X + p2.X) * 0.5, 0, (p1.Y + p2.Y) * 0.5)
    frame.Rotation = math.deg(math.atan2(dy, dx))
end

local function getOrCreateVisual(plrName)
    if PlayerVisuals[plrName] then
        return PlayerVisuals[plrName]
    end

    local holder = Instance.new("Frame")
    holder.Name = "ESP_" .. plrName
    holder.Size = UDim2.new(1, 0, 1, 0)
    holder.BackgroundTransparency = 1
    holder.Visible = false
    holder.Parent = EspRoot

    local boxTop = makeLineFrame(holder, 4)
    local boxBot = makeLineFrame(holder, 4)
    local boxLeft = makeLineFrame(holder, 4)
    local boxRight = makeLineFrame(holder, 4)

    local bones = {}
    for i = 1, 6 do
        bones[i] = makeLineFrame(holder, 3)
    end

    local checkLbl = Instance.new("TextLabel")
    checkLbl.AnchorPoint = Vector2.new(0.5, 1)
    checkLbl.BackgroundTransparency = 1
    checkLbl.Font = Enum.Font.GothamBold
    checkLbl.TextSize = 14
    checkLbl.TextStrokeTransparency = 0.2
    checkLbl.TextStrokeColor3 = Color3.fromRGB(10, 10, 12)
    checkLbl.ZIndex = 7
    checkLbl.Parent = holder

    local nameLbl = Instance.new("TextLabel")
    nameLbl.AnchorPoint = Vector2.new(0.5, 1)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Font = Enum.Font.GothamBold
    nameLbl.TextSize = 12
    nameLbl.TextStrokeTransparency = 0.25
    nameLbl.TextStrokeColor3 = Color3.fromRGB(10, 10, 12)
    nameLbl.ZIndex = 6
    nameLbl.Parent = holder

    local distLbl = Instance.new("TextLabel")
    distLbl.AnchorPoint = Vector2.new(0.5, 1)
    distLbl.BackgroundTransparency = 1
    distLbl.Font = Enum.Font.GothamSemibold
    distLbl.TextSize = 10
    distLbl.TextStrokeTransparency = 0.3
    distLbl.TextStrokeColor3 = Color3.fromRGB(10, 10, 12)
    distLbl.ZIndex = 6
    distLbl.Parent = holder

    local hpBg = Instance.new("Frame")
    hpBg.BackgroundColor3 = UI_COLORS.HpTrack
    hpBg.BorderSizePixel = 0
    hpBg.ZIndex = 5
    hpBg.Parent = holder
    Instance.new("UICorner", hpBg).CornerRadius = UDim.new(1, 0)
    local hpSt = Instance.new("UIStroke", hpBg)
    hpSt.Color = Color3.fromRGB(10, 10, 12)
    hpSt.Thickness = 1

    local hpFill = Instance.new("Frame")
    hpFill.AnchorPoint = Vector2.new(0, 1)
    hpFill.Position = UDim2.new(0, 0, 1, 0)
    hpFill.Size = UDim2.new(1, 0, 1, 0)
    hpFill.BackgroundColor3 = UI_COLORS.HpWhite
    hpFill.BorderSizePixel = 0
    hpFill.ZIndex = 6
    hpFill.Parent = hpBg
    Instance.new("UICorner", hpFill).CornerRadius = UDim.new(1, 0)

    local wepVert = Instance.new("TextLabel")
    wepVert.AnchorPoint = Vector2.new(0.5, 0.5)
    wepVert.BackgroundTransparency = 1
    wepVert.Font = Enum.Font.GothamBold
    wepVert.TextSize = 11
    wepVert.Rotation = 90
    wepVert.TextStrokeTransparency = 0.25
    wepVert.TextStrokeColor3 = Color3.fromRGB(10, 10, 12)
    wepVert.ZIndex = 6
    wepVert.Parent = holder

    local gunStateLbl = Instance.new("TextLabel")
    gunStateLbl.AnchorPoint = Vector2.new(0.5, 0)
    gunStateLbl.BackgroundTransparency = 1
    gunStateLbl.Font = Enum.Font.GothamBold
    gunStateLbl.TextSize = 10
    gunStateLbl.TextStrokeTransparency = 0.25
    gunStateLbl.TextStrokeColor3 = Color3.fromRGB(10, 10, 12)
    gunStateLbl.Visible = false
    gunStateLbl.ZIndex = 6
    gunStateLbl.Parent = holder

    local entry = {
        holder = holder,
        boxTop = boxTop,
        boxBot = boxBot,
        boxLeft = boxLeft,
        boxRight = boxRight,
        bones = bones,
        checkLbl = checkLbl,
        nameLbl = nameLbl,
        distLbl = distLbl,
        hpBg = hpBg,
        hpFill = hpFill,
        wepVert = wepVert,
        gunStateLbl = gunStateLbl,
    }
    PlayerVisuals[plrName] = entry
    return entry
end

local function worldToScreen(pos)
    if not Camera then return Vector2.new(0, 0), false end
    local v, onScr = Camera:WorldToViewportPoint(pos)
    return Vector2.new(v.X, v.Y), (onScr and v.Z > 0)
end

local function getPartPos(char, candidates, fallbackRoot)
    for _, n in ipairs(candidates) do
        local p = char:FindFirstChild(n)
        if p and p:IsA("BasePart") then
            return p.Position
        end
    end
    return fallbackRoot and fallbackRoot.Position or nil
end

local function updateCustomEsp()
    if not State.EspEnabled then
        for _, entry in pairs(PlayerVisuals) do
            entry.holder.Visible = false
        end
        return
    end

    local myRoot = getRoot(getChar(LocalPlayer))
    local seen = {}
    local thick = math.clamp(State.EspThickness, 1, 5)

    for _, plr in ipairs(Players:GetPlayers()) do
        if isRealActiveEnemy(plr) then
            local char = plr.Character
            local hum = getHum(char)
            local hrp = getRoot(char)
            if hum and hrp and myRoot then
                local distStuds = (hrp.Position - myRoot.Position).Magnitude
                if distStuds <= State.EspDistance then
                    local headWorld = getPartPos(char, { "Head" }, hrp) + Vector3.new(0, 0.7, 0)
                    local footWorld = getPartPos(char, { "LeftFoot", "RightFoot", "LowerTorso" }, hrp) - Vector3.new(0, 2.4, 0)

                    local pTop, okTop = worldToScreen(headWorld)
                    local pBot, okBot = worldToScreen(footWorld)

                    if okTop and okBot and pBot.Y > pTop.Y then
                        seen[plr.Name] = true
                        local entry = getOrCreateVisual(plr.Name)
                        entry.holder.Visible = true

                        local h = math.clamp(pBot.Y - pTop.Y, 24, 520)
                        local w = math.clamp(h * 0.56, 16, 320)
                        local cx = (pTop.X + pBot.X) * 0.5
                        local leftX = cx - w * 0.5
                        local rightX = cx + w * 0.5
                        local topY = pTop.Y
                        local botY = pBot.Y

                        if State.BoxEnabled then
                            entry.boxTop.Visible = true
                            entry.boxBot.Visible = true
                            entry.boxLeft.Visible = true
                            entry.boxRight.Visible = true
                            positionLine(entry.boxTop, Vector2.new(leftX, topY), Vector2.new(rightX, topY), thick, State.EspColor)
                            positionLine(entry.boxBot, Vector2.new(leftX, botY), Vector2.new(rightX, botY), thick, State.EspColor)
                            positionLine(entry.boxLeft, Vector2.new(leftX, topY), Vector2.new(leftX, botY), thick, State.EspColor)
                            positionLine(entry.boxRight, Vector2.new(rightX, topY), Vector2.new(rightX, botY), thick, State.EspColor)
                        else
                            entry.boxTop.Visible = false
                            entry.boxBot.Visible = false
                            entry.boxLeft.Visible = false
                            entry.boxRight.Visible = false
                        end

                        if State.SkeletonEnabled then
                            local pHead, o1 = worldToScreen(getPartPos(char, { "Head" }, hrp))
                            local pNeck, o2 = worldToScreen(getPartPos(char, { "UpperTorso", "Torso", "HumanoidRootPart" }, hrp))
                            local pPelvis, o3 = worldToScreen(getPartPos(char, { "LowerTorso", "HumanoidRootPart" }, hrp))
                            local pLHand, o4 = worldToScreen(getPartPos(char, { "LeftHand", "Left Arm" }, hrp))
                            local pRHand, o5 = worldToScreen(getPartPos(char, { "RightHand", "Right Arm" }, hrp))
                            local pLFoot, o6 = worldToScreen(getPartPos(char, { "LeftFoot", "Left Leg" }, hrp))
                            local pRFoot, o7 = worldToScreen(getPartPos(char, { "RightFoot", "Right Leg" }, hrp))

                            local segments = {
                                { pHead, pNeck, o1 and o2 },
                                { pNeck, pPelvis, o2 and o3 },
                                { pNeck, pLHand, o2 and o4 },
                                { pNeck, pRHand, o2 and o5 },
                                { pPelvis, pLFoot, o3 and o6 },
                                { pPelvis, pRFoot, o3 and o7 },
                            }
                            for idx, seg in ipairs(segments) do
                                local bFrame = entry.bones[idx]
                                if seg[3] then
                                    positionLine(bFrame, seg[1], seg[2], thick, State.EspColor)
                                else
                                    bFrame.Visible = false
                                end
                            end
                        else
                            for _, bFrame in ipairs(entry.bones) do
                                bFrame.Visible = false
                            end
                        end

                        local nameTopY = topY - 4
                        if State.EspShowCheck then
                            local cheater = isSuspectedCheater(plr, char, hum, hrp)
                            entry.checkLbl.Visible = true
                            entry.checkLbl.Text = cheater and tr("tagCheater") or tr("tagPlayer")
                            entry.checkLbl.TextColor3 = cheater and RARITY_COLORS.Mythic or UI_COLORS.TextWhite
                            entry.checkLbl.Size = UDim2.new(0, math.max(w + 50, 100), 0, 18)
                            entry.checkLbl.Position = UDim2.new(0, cx, 0, topY - 18)
                            nameTopY = topY - 18
                        else
                            entry.checkLbl.Visible = false
                        end

                        if State.EspShowName then
                            entry.nameLbl.Visible = true
                            entry.nameLbl.Text = plr.DisplayName
                            entry.nameLbl.TextColor3 = State.EspColor
                            entry.nameLbl.Size = UDim2.new(0, math.max(w + 40, 90), 0, 16)
                            entry.nameLbl.Position = UDim2.new(0, cx, 0, nameTopY - (State.EspShowCheck and 14 or 0))
                        else
                            entry.nameLbl.Visible = false
                        end

                        if State.EspShowDist then
                            entry.distLbl.Visible = true
                            entry.distLbl.Text = tostring(math.floor(distStuds)) .. "m"
                            entry.distLbl.TextColor3 = UI_COLORS.TextGray
                            entry.distLbl.Size = UDim2.new(0, math.max(w + 20, 60), 0, 13)
                            local distOffset = 0
                            if State.EspShowCheck then distOffset = distOffset + 14 end
                            if State.EspShowName then distOffset = distOffset + 14 end
                            entry.distLbl.Position = UDim2.new(0, cx, 0, topY - distOffset)
                        else
                            entry.distLbl.Visible = false
                        end

                        if State.EspShowHp then
                            entry.hpBg.Visible = true
                            entry.hpBg.Size = UDim2.new(0, 4, 0, h)
                            entry.hpBg.Position = UDim2.new(0, leftX - 8, 0, topY)
                            local hpRatio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                            anim(entry.hpFill, 0.14, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
                                Size = UDim2.new(1, 0, hpRatio, 0)
                            })
                        else
                            entry.hpBg.Visible = false
                        end

                        local tool = getTool(char)
                        local wKind = detectWeaponKind(tool)
                        if State.EspShowWeapon and wKind then
                            entry.wepVert.Visible = true
                            entry.wepVert.Text = wKind
                            entry.wepVert.TextColor3 = detectSkinRarityColor(tool)
                            entry.wepVert.Size = UDim2.new(0, math.max(h, 42), 0, 16)
                            entry.wepVert.Position = UDim2.new(0, rightX + 12, 0, (topY + botY) * 0.5)
                        else
                            entry.wepVert.Visible = false
                        end

                        if State.EspShowGunState and wKind == "Gun" then
                            entry.gunStateLbl.Visible = true
                            local reloading = isGunReloading(char, tool)
                            entry.gunStateLbl.Text = reloading and tr("reloadGun") or tr("readyGun")
                            entry.gunStateLbl.TextColor3 = reloading and UI_COLORS.TextGray or UI_COLORS.TextWhite
                            entry.gunStateLbl.Size = UDim2.new(0, math.max(w + 30, 80), 0, 14)
                            entry.gunStateLbl.Position = UDim2.new(0, cx, 0, botY + 3)
                        else
                            entry.gunStateLbl.Visible = false
                        end
                    end
                end
            end
        end
    end

    for name, entry in pairs(PlayerVisuals) do
        if not seen[name] then
            entry.holder.Visible = false
        end
    end
end

----------------------------------------------------------------
-- 6. ВЕКТОРНЫЕ ИКОНКИ РАЗДЕЛОВ
----------------------------------------------------------------
local function renderIcon(container, kind, col)
    for _, ch in ipairs(container:GetChildren()) do
        ch:Destroy()
    end

    if kind == "aim" then
        local ring = Instance.new("Frame", container)
        ring.AnchorPoint = Vector2.new(0.5, 0.5)
        ring.Size = UDim2.new(0, 11, 0, 11)
        ring.Position = UDim2.new(0.5, 0, 0.5, 0)
        ring.BackgroundTransparency = 1
        Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
        local rSt = Instance.new("UIStroke", ring); rSt.Color = col; rSt.Thickness = 1.4

        local dot = Instance.new("Frame", container)
        dot.AnchorPoint = Vector2.new(0.5, 0.5)
        dot.Size = UDim2.new(0, 3, 0, 3)
        dot.Position = UDim2.new(0.5, 0, 0.5, 0)
        dot.BackgroundColor3 = col; dot.BorderSizePixel = 0
        Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
    elseif kind == "hitbox" then
        local b = Instance.new("Frame", container)
        b.AnchorPoint = Vector2.new(0.5, 0.5)
        b.Size = UDim2.new(0, 13, 0, 13)
        b.Position = UDim2.new(0.5, 0, 0.5, 0)
        b.BackgroundTransparency = 1
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
        local s = Instance.new("UIStroke", b); s.Color = col; s.Thickness = 1.4
    elseif kind == "visual" then
        local e = Instance.new("Frame", container)
        e.AnchorPoint = Vector2.new(0.5, 0.5)
        e.Size = UDim2.new(0, 16, 0, 10)
        e.Position = UDim2.new(0.5, 0, 0.5, 0)
        e.BackgroundTransparency = 1
        Instance.new("UICorner", e).CornerRadius = UDim.new(1, 0)
        local s = Instance.new("UIStroke", e); s.Color = col; s.Thickness = 1.4

        local p = Instance.new("Frame", container)
        p.AnchorPoint = Vector2.new(0.5, 0.5)
        p.Size = UDim2.new(0, 4, 0, 4)
        p.Position = UDim2.new(0.5, 0, 0.5, 0)
        p.BackgroundColor3 = col; p.BorderSizePixel = 0
        Instance.new("UICorner", p).CornerRadius = UDim.new(1, 0)
    elseif kind == "move" then
        for idx, offsetY in ipairs({ -4, 1, 6 }) do
            local bar = Instance.new("Frame", container)
            bar.AnchorPoint = Vector2.new(0.5, 0.5)
            bar.Size = UDim2.new(0, idx == 2 and 10 or 13, 0, 2)
            bar.Position = UDim2.new(0.5, 0, 0.5, offsetY)
            bar.BackgroundColor3 = col; bar.BorderSizePixel = 0
            Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
        end
    elseif kind == "log" then
        for idx, offsetY in ipairs({ -4, 0, 4 }) do
            local l = Instance.new("Frame", container)
            l.AnchorPoint = Vector2.new(0.5, 0.5)
            l.Size = UDim2.new(0, idx == 3 and 8 or 12, 0, 1.5)
            l.Position = UDim2.new(0.5, idx == 3 and -2 or 0, 0.5, offsetY)
            l.BackgroundColor3 = col; l.BorderSizePixel = 0
            Instance.new("UICorner", l).CornerRadius = UDim.new(1, 0)
        end
    else
        local g = Instance.new("Frame", container)
        g.AnchorPoint = Vector2.new(0.5, 0.5)
        g.Size = UDim2.new(0, 12, 0, 12)
        g.Position = UDim2.new(0.5, 0, 0.5, 0)
        g.BackgroundTransparency = 1
        Instance.new("UICorner", g).CornerRadius = UDim.new(1, 0)
        local s = Instance.new("UIStroke", g); s.Color = col; s.Thickness = 1.6
    end
end

----------------------------------------------------------------
-- 7. ИНТЕРФЕЙС: v1.0.0, СНЕЖИНКИ В МЕНЮ, УДАЛЕНИЕ КОНФИГОВ
----------------------------------------------------------------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CoconutCheat_MVSD_MainUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GuiRoot
getgenv().CoconutMVSD_UI = ScreenGui

local StartBanner = Instance.new("Frame")
StartBanner.AnchorPoint = Vector2.new(0.5, 0)
StartBanner.Size = UDim2.new(0, 240, 0, 42)
StartBanner.Position = UDim2.new(0.5, 0, 0, -64)
StartBanner.BackgroundColor3 = UI_COLORS.WinBg
StartBanner.BorderSizePixel = 0
StartBanner.ZIndex = 60
StartBanner.Parent = ScreenGui
Instance.new("UICorner", StartBanner).CornerRadius = UDim.new(1, 0)
local bStroke = Instance.new("UIStroke", StartBanner)
bStroke.Color = UI_COLORS.LineBright; bStroke.Thickness = 1.35

local bCoco = Instance.new("TextLabel", StartBanner)
bCoco.Size = UDim2.new(0, 28, 0, 28)
bCoco.Position = UDim2.new(0, 10, 0.5, -14)
bCoco.BackgroundTransparency = 1
bCoco.Text = "🥥"
bCoco.TextSize = 20
bCoco.Font = Enum.Font.GothamBold
bCoco.ZIndex = 61

local bText = Instance.new("TextLabel", StartBanner)
bText.Size = UDim2.new(1, -44, 1, 0)
bText.Position = UDim2.new(0, 42, 0, 0)
bText.BackgroundTransparency = 1
bText.Text = tr("banner")
bText.TextColor3 = UI_COLORS.TextWhite
bText.Font = Enum.Font.GothamBold
bText.TextSize = 12
bText.TextXAlignment = Enum.TextXAlignment.Left
bText.ZIndex = 61

local FloatBtn = Instance.new("TextButton")
FloatBtn.Name = "CoconutFloatBtn"
FloatBtn.Size = UDim2.new(0, 188, 0, 48)
FloatBtn.Position = UDim2.new(0.36, 0, 0.22, 0)
FloatBtn.BackgroundColor3 = UI_COLORS.WinBg
FloatBtn.Text = ""
FloatBtn.AutoButtonColor = false
FloatBtn.Visible = false
FloatBtn.ZIndex = 45
FloatBtn.Parent = ScreenGui
Instance.new("UICorner", FloatBtn).CornerRadius = UDim.new(1, 0)
local fStroke = Instance.new("UIStroke", FloatBtn)
fStroke.Color = UI_COLORS.LineBright; fStroke.Thickness = 1.35
local fScale = Instance.new("UIScale", FloatBtn)
fScale.Scale = 1

local fCoco = Instance.new("TextLabel", FloatBtn)
fCoco.Size = UDim2.new(0, 30, 0, 30)
fCoco.Position = UDim2.new(0, 10, 0.5, -15)
fCoco.BackgroundTransparency = 1
fCoco.Text = "🥥"
fCoco.TextSize = 21
fCoco.Font = Enum.Font.GothamBold
fCoco.ZIndex = 46

local fTitle = Instance.new("TextLabel", FloatBtn)
fTitle.Size = UDim2.new(1, -48, 0, 18)
fTitle.Position = UDim2.new(0, 44, 0, 6)
fTitle.BackgroundTransparency = 1
fTitle.Text = "COCONUT CHEAT v1.0.0"
fTitle.TextColor3 = UI_COLORS.TextWhite
fTitle.Font = Enum.Font.GothamBold
fTitle.TextSize = 11
fTitle.TextXAlignment = Enum.TextXAlignment.Left
fTitle.ZIndex = 46

local fSub = Instance.new("TextLabel", FloatBtn)
fSub.Size = UDim2.new(1, -48, 0, 14)
fSub.Position = UDim2.new(0, 44, 0, 24)
fSub.BackgroundTransparency = 1
fSub.Text = tr("tapShow")
fSub.TextColor3 = UI_COLORS.TextGray
fSub.Font = Enum.Font.Gotham
fSub.TextSize = 10
fSub.TextXAlignment = Enum.TextXAlignment.Left
fSub.ZIndex = 46

local MainWin = Instance.new("Frame")
MainWin.Name = "CoconutMainWin"
MainWin.AnchorPoint = Vector2.new(0.5, 0.5)
MainWin.Size = UDim2.new(0, 512, 0, 324)
MainWin.Position = UDim2.new(0.5, 0, 0.56, 0)
MainWin.BackgroundColor3 = UI_COLORS.WinBg
MainWin.BorderSizePixel = 0
MainWin.ClipsDescendants = true
MainWin.ZIndex = 10
MainWin.Parent = ScreenGui
Instance.new("UICorner", MainWin).CornerRadius = UDim.new(0, 14)
local wStroke = Instance.new("UIStroke", MainWin)
wStroke.Color = UI_COLORS.Line; wStroke.Thickness = 1.25
local wScale = Instance.new("UIScale", MainWin)
wScale.Scale = 0.55

-- Слой падающих снежинок внутри открытого меню чита (сверху вниз)
local SnowLayer = Instance.new("Frame", MainWin)
SnowLayer.Name = "MenuSnowLayer"
SnowLayer.Size = UDim2.new(1, 0, 1, 0)
SnowLayer.Position = UDim2.new(0, 0, 0, 0)
SnowLayer.BackgroundTransparency = 1
SnowLayer.BorderSizePixel = 0
SnowLayer.ClipsDescendants = true
SnowLayer.ZIndex = 22

local Snowflakes = {}
local rng = Random.new()

local function spawnFlake(randomY)
    local sizePx = rng:NextInteger(3, 6)
    local flake = Instance.new("Frame")
    flake.Size = UDim2.new(0, sizePx, 0, sizePx)
    flake.BackgroundColor3 = UI_COLORS.TextWhite
    flake.BackgroundTransparency = rng:NextNumber(0.25, 0.72)
    flake.BorderSizePixel = 0
    flake.ZIndex = 22
    flake.Parent = SnowLayer
    Instance.new("UICorner", flake).CornerRadius = UDim.new(1, 0)

    local winW = math.max(MainWin.AbsoluteSize.X, 512)
    local winH = math.max(MainWin.AbsoluteSize.Y, 324)
    local startX = rng:NextNumber(6, winW - 6)
    local startY = randomY and rng:NextNumber(-20, winH) or -rng:NextNumber(6, 26)
    flake.Position = UDim2.new(0, startX, 0, startY)

    table.insert(Snowflakes, {
        frame = flake,
        x = startX,
        y = startY,
        vy = rng:NextNumber(26, 62),
        swayAmp = rng:NextNumber(6, 18),
        swayFreq = rng:NextNumber(1.4, 3.2),
        phase = rng:NextNumber(0, math.pi * 2),
    })
end

for i = 1, 28 do
    spawnFlake(true)
end

local openState = true

local function updateSnowflakes(dt)
    local menuOpen = MainWin.Visible and openState
    SnowLayer.Visible = menuOpen
    if not menuOpen then return end

    local winW = math.max(MainWin.AbsoluteSize.X, 512)
    local winH = math.max(MainWin.AbsoluteSize.Y, 324)
    local now = os.clock()

    while #Snowflakes < 28 do
        spawnFlake(false)
    end

    for i = #Snowflakes, 1, -1 do
        local f = Snowflakes[i]
        if not f.frame or not f.frame.Parent then
            table.remove(Snowflakes, i)
        else
            f.y = f.y + f.vy * dt
            local curX = math.clamp(f.x + math.sin(now * f.swayFreq + f.phase) * f.swayAmp, 4, winW - 8)
            f.frame.Position = UDim2.new(0, curX, 0, f.y)
            if f.y > winH + 10 then
                f.x = rng:NextNumber(6, winW - 6)
                f.y = -rng:NextNumber(6, 24)
                f.vy = rng:NextNumber(26, 62)
                f.phase = rng:NextNumber(0, math.pi * 2)
                f.frame.Position = UDim2.new(0, f.x, 0, f.y)
            end
        end
    end
end

local Header = Instance.new("Frame", MainWin)
Header.Size = UDim2.new(1, -14, 0, 40)
Header.Position = UDim2.new(0, 7, 0, 6)
Header.BackgroundColor3 = UI_COLORS.SideBg
Header.BorderSizePixel = 0
Header.ZIndex = 12
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 10)
local headSt = Instance.new("UIStroke", Header)
headSt.Color = UI_COLORS.Line; headSt.Thickness = 1

local hCoco = Instance.new("TextLabel", Header)
hCoco.Size = UDim2.new(0, 26, 0, 26)
hCoco.Position = UDim2.new(0, 10, 0.5, -13)
hCoco.BackgroundTransparency = 1
hCoco.Text = "🥥"
hCoco.TextSize = 19
hCoco.Font = Enum.Font.GothamBold
hCoco.ZIndex = 13

local hTitle = Instance.new("TextLabel", Header)
hTitle.Size = UDim2.new(1, -116, 1, 0)
hTitle.Position = UDim2.new(0, 42, 0, 0)
hTitle.BackgroundTransparency = 1
hTitle.Text = "COCONUT CHEAT v" .. SCRIPT_VERSION
hTitle.TextColor3 = UI_COLORS.TextWhite
hTitle.Font = Enum.Font.GothamBold
hTitle.TextSize = 12
hTitle.TextXAlignment = Enum.TextXAlignment.Left
hTitle.ZIndex = 13

local MinBtn = Instance.new("TextButton", Header)
MinBtn.Size = UDim2.new(0, 28, 0, 28)
MinBtn.Position = UDim2.new(1, -68, 0.5, -14)
MinBtn.BackgroundColor3 = UI_COLORS.CardBg
MinBtn.Text = "—"
MinBtn.TextColor3 = UI_COLORS.TextWhite
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 13
MinBtn.AutoButtonColor = false
MinBtn.ZIndex = 14
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 8)

local CloseBtn = Instance.new("TextButton", Header)
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -36, 0.5, -14)
CloseBtn.BackgroundColor3 = UI_COLORS.PillOn
CloseBtn.Text = "X"
CloseBtn.TextColor3 = UI_COLORS.TextDark
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.AutoButtonColor = false
CloseBtn.ZIndex = 14
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)

local BodyWrap = Instance.new("Frame", MainWin)
BodyWrap.Size = UDim2.new(1, -14, 1, -58)
BodyWrap.Position = UDim2.new(0, 7, 0, 52)
BodyWrap.BackgroundTransparency = 1
BodyWrap.ZIndex = 11

local Sidebar = Instance.new("Frame", BodyWrap)
Sidebar.Size = UDim2.new(0, 134, 1, 0)
Sidebar.BackgroundColor3 = UI_COLORS.SideBg
Sidebar.BorderSizePixel = 0
Sidebar.ZIndex = 12
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 10)
local sideSt = Instance.new("UIStroke", Sidebar)
sideSt.Color = UI_COLORS.Line; sideSt.Thickness = 1

local NavList = Instance.new("Frame", Sidebar)
NavList.Size = UDim2.new(1, -8, 1, -8)
NavList.Position = UDim2.new(0, 4, 0, 4)
NavList.BackgroundTransparency = 1
NavList.ZIndex = 13

local navLay = Instance.new("UIListLayout", NavList)
navLay.Padding = UDim.new(0, 3)
navLay.SortOrder = Enum.SortOrder.LayoutOrder

local ContentPane = Instance.new("Frame", BodyWrap)
ContentPane.Size = UDim2.new(1, -142, 1, 0)
ContentPane.Position = UDim2.new(0, 142, 0, 0)
ContentPane.BackgroundColor3 = UI_COLORS.PaneBg
ContentPane.BorderSizePixel = 0
ContentPane.ZIndex = 12
Instance.new("UICorner", ContentPane).CornerRadius = UDim.new(0, 10)
local paneSt = Instance.new("UIStroke", ContentPane)
paneSt.Color = UI_COLORS.Line; paneSt.Thickness = 1

-- Модальное окно подтверждения закрытия по крестику X
local ConfirmBackdrop = Instance.new("Frame")
ConfirmBackdrop.Size = UDim2.new(1, 0, 1, 0)
ConfirmBackdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
ConfirmBackdrop.BackgroundTransparency = 1
ConfirmBackdrop.BorderSizePixel = 0
ConfirmBackdrop.Visible = false
ConfirmBackdrop.ZIndex = 80
ConfirmBackdrop.Parent = ScreenGui

local ConfirmBox = Instance.new("Frame", ConfirmBackdrop)
ConfirmBox.AnchorPoint = Vector2.new(0.5, 0.5)
ConfirmBox.Size = UDim2.new(0, 326, 0, 156)
ConfirmBox.Position = UDim2.new(0.5, 0, 0.5, 12)
ConfirmBox.BackgroundColor3 = UI_COLORS.WinBg
ConfirmBox.BorderSizePixel = 0
ConfirmBox.ZIndex = 81
Instance.new("UICorner", ConfirmBox).CornerRadius = UDim.new(0, 12)
local cBoxSt = Instance.new("UIStroke", ConfirmBox)
cBoxSt.Color = UI_COLORS.LineBright; cBoxSt.Thickness = 1.25
local cScale = Instance.new("UIScale", ConfirmBox)
cScale.Scale = 0.72

local cTitle = Instance.new("TextLabel", ConfirmBox)
cTitle.Size = UDim2.new(1, -24, 0, 22)
cTitle.Position = UDim2.new(0, 12, 0, 12)
cTitle.BackgroundTransparency = 1
cTitle.Text = tr("closeTitle")
cTitle.TextColor3 = UI_COLORS.TextWhite
cTitle.Font = Enum.Font.GothamBold
cTitle.TextSize = 14
cTitle.TextXAlignment = Enum.TextXAlignment.Left
cTitle.ZIndex = 82

local cDesc = Instance.new("TextLabel", ConfirmBox)
cDesc.Size = UDim2.new(1, -24, 0, 54)
cDesc.Position = UDim2.new(0, 12, 0, 38)
cDesc.BackgroundTransparency = 1
cDesc.Text = tr("closeList")
cDesc.TextColor3 = UI_COLORS.TextGray
cDesc.Font = Enum.Font.Gotham
cDesc.TextSize = 11
cDesc.TextWrapped = true
cDesc.TextXAlignment = Enum.TextXAlignment.Left
cDesc.TextYAlignment = Enum.TextYAlignment.Top
cDesc.ZIndex = 82

local CancelBtn = Instance.new("TextButton", ConfirmBox)
CancelBtn.Size = UDim2.new(0, 142, 0, 34)
CancelBtn.Position = UDim2.new(0, 12, 1, -46)
CancelBtn.BackgroundColor3 = UI_COLORS.CardBg
CancelBtn.Text = tr("cancelBtn")
CancelBtn.TextColor3 = UI_COLORS.TextWhite
CancelBtn.Font = Enum.Font.GothamBold
CancelBtn.TextSize = 12
CancelBtn.AutoButtonColor = false
CancelBtn.ZIndex = 82
Instance.new("UICorner", CancelBtn).CornerRadius = UDim.new(0, 9)
local cancelSt = Instance.new("UIStroke", CancelBtn)
cancelSt.Color = UI_COLORS.Line; cancelSt.Thickness = 1

local AcceptBtn = Instance.new("TextButton", ConfirmBox)
AcceptBtn.Size = UDim2.new(0, 142, 0, 34)
AcceptBtn.Position = UDim2.new(1, -154, 1, -46)
AcceptBtn.BackgroundColor3 = UI_COLORS.PillOn
AcceptBtn.Text = tr("confirmBtn")
AcceptBtn.TextColor3 = UI_COLORS.TextDark
AcceptBtn.Font = Enum.Font.GothamBold
AcceptBtn.TextSize = 12
AcceptBtn.AutoButtonColor = false
AcceptBtn.ZIndex = 82
Instance.new("UICorner", AcceptBtn).CornerRadius = UDim.new(0, 9)

local Tabs = {}
local Translatables = {}
local ToggleSyncCallbacks = {}
local SliderSyncCallbacks = {}

local function registerTranslatable(fn)
    table.insert(Translatables, fn)
end

registerTranslatable(function()
    cTitle.Text = tr("closeTitle")
    cDesc.Text = tr("closeList")
    CancelBtn.Text = tr("cancelBtn")
    AcceptBtn.Text = tr("confirmBtn")
end)

local function createTab(idName, langKey, iconKind)
    local page = Instance.new("ScrollingFrame", ContentPane)
    page.Name = idName
    page.Size = UDim2.new(1, -12, 1, -10)
    page.Position = UDim2.new(0, 6, 0, 5)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = UI_COLORS.TextWhite
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.ZIndex = 13

    local lay = Instance.new("UIListLayout", page)
    lay.Padding = UDim.new(0, 6)
    lay.SortOrder = Enum.SortOrder.LayoutOrder

    local navBtn = Instance.new("TextButton", NavList)
    navBtn.Size = UDim2.new(1, 0, 0, 32)
    navBtn.BackgroundColor3 = UI_COLORS.SideBg
    navBtn.Text = ""
    navBtn.AutoButtonColor = false
    navBtn.ZIndex = 14
    Instance.new("UICorner", navBtn).CornerRadius = UDim.new(0, 8)

    local iconBox = Instance.new("Frame", navBtn)
    iconBox.Size = UDim2.new(0, 20, 0, 20)
    iconBox.Position = UDim2.new(0, 8, 0.5, -10)
    iconBox.BackgroundTransparency = 1
    iconBox.ZIndex = 15

    local lbl = Instance.new("TextLabel", navBtn)
    lbl.Size = UDim2.new(1, -34, 1, 0)
    lbl.Position = UDim2.new(0, 32, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = tr(langKey)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.ZIndex = 15

    registerTranslatable(function()
        lbl.Text = tr(langKey)
    end)

    local tabEntry = {
        Page = page,
        Btn = navBtn,
        IconBox = iconBox,
        IconKind = iconKind,
        Lbl = lbl,
    }
    table.insert(Tabs, tabEntry)

    local function selectTab()
        for _, t in ipairs(Tabs) do
            local active = (t == tabEntry)
            t.Page.Visible = active
            if active then
                anim(t.Btn, 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
                    BackgroundColor3 = UI_COLORS.CardBg
                })
                t.Lbl.TextColor3 = UI_COLORS.TextWhite
                renderIcon(t.IconBox, t.IconKind, UI_COLORS.TextWhite)
                t.Page.Position = UDim2.new(0, 16, 0, 5)
                anim(t.Page, 0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
                    Position = UDim2.new(0, 6, 0, 5)
                })
            else
                anim(t.Btn, 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                    BackgroundColor3 = UI_COLORS.SideBg
                })
                t.Lbl.TextColor3 = UI_COLORS.TextGray
                renderIcon(t.IconBox, t.IconKind, UI_COLORS.TextGray)
            end
        end
    end

    track(navBtn.MouseButton1Click:Connect(selectTab))
    return page, selectTab
end

local function addToggleCard(parent, titleKey, descKey, iconKind, initialVal, onToggle)
    local card = Instance.new("TextButton", parent)
    card.Size = UDim2.new(1, 0, 0, 48)
    card.BackgroundColor3 = UI_COLORS.CardBg
    card.Text = ""
    card.AutoButtonColor = false
    card.ZIndex = 14
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)
    local st = Instance.new("UIStroke", card)
    st.Color = UI_COLORS.Line; st.Thickness = 1

    local ic = Instance.new("Frame", card)
    ic.Size = UDim2.new(0, 20, 0, 20)
    ic.Position = UDim2.new(0, 10, 0.5, -10)
    ic.BackgroundTransparency = 1
    ic.ZIndex = 15
    renderIcon(ic, iconKind, UI_COLORS.TextWhite)

    local tLbl = Instance.new("TextLabel", card)
    tLbl.Size = UDim2.new(1, -98, 0, 16)
    tLbl.Position = UDim2.new(0, 36, 0, 7)
    tLbl.BackgroundTransparency = 1
    tLbl.Text = tr(titleKey)
    tLbl.TextColor3 = UI_COLORS.TextWhite
    tLbl.Font = Enum.Font.GothamBold
    tLbl.TextSize = 11
    tLbl.TextXAlignment = Enum.TextXAlignment.Left
    tLbl.TextTruncate = Enum.TextTruncate.AtEnd
    tLbl.ZIndex = 15

    local dLbl = Instance.new("TextLabel", card)
    dLbl.Size = UDim2.new(1, -98, 0, 14)
    dLbl.Position = UDim2.new(0, 36, 0, 25)
    dLbl.BackgroundTransparency = 1
    dLbl.Text = tr(descKey)
    dLbl.TextColor3 = UI_COLORS.TextGray
    dLbl.Font = Enum.Font.Gotham
    dLbl.TextSize = 10
    dLbl.TextXAlignment = Enum.TextXAlignment.Left
    dLbl.TextTruncate = Enum.TextTruncate.AtEnd
    dLbl.ZIndex = 15

    registerTranslatable(function()
        tLbl.Text = tr(titleKey)
        dLbl.Text = tr(descKey)
    end)

    local swBg = Instance.new("Frame", card)
    swBg.Size = UDim2.new(0, 42, 0, 20)
    swBg.Position = UDim2.new(1, -52, 0.5, -10)
    swBg.BorderSizePixel = 0
    swBg.ZIndex = 15
    Instance.new("UICorner", swBg).CornerRadius = UDim.new(1, 0)

    local swKnob = Instance.new("Frame", swBg)
    swKnob.Size = UDim2.new(0, 14, 0, 14)
    swKnob.Position = UDim2.new(0, 3, 0.5, -7)
    swKnob.BorderSizePixel = 0
    swKnob.ZIndex = 16
    Instance.new("UICorner", swKnob).CornerRadius = UDim.new(1, 0)

    local active = initialVal == true

    local function paintSwitch(instant)
        local d = instant and 0 or 0.16
        if active then
            anim(card, d, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, { BackgroundColor3 = UI_COLORS.CardOn })
            anim(st, d, nil, nil, { Color = UI_COLORS.LineBright })
            anim(swBg, d, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, { BackgroundColor3 = UI_COLORS.PillOn })
            anim(swKnob, d, Enum.EasingStyle.Back, Enum.EasingDirection.Out, {
                Position = UDim2.new(1, -17, 0.5, -7),
                BackgroundColor3 = UI_COLORS.TextDark
            })
        else
            anim(card, d, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, { BackgroundColor3 = UI_COLORS.CardBg })
            anim(st, d, nil, nil, { Color = UI_COLORS.Line })
            anim(swBg, d, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, { BackgroundColor3 = UI_COLORS.PillOff })
            anim(swKnob, d, Enum.EasingStyle.Back, Enum.EasingDirection.Out, {
                Position = UDim2.new(0, 3, 0.5, -7),
                BackgroundColor3 = UI_COLORS.TextWhite
            })
        end
    end

    local function setValSilent(newVal)
        active = (newVal == true)
        paintSwitch(false)
    end

    table.insert(ToggleSyncCallbacks, { key = titleKey, fn = setValSilent })
    paintSwitch(true)

    track(card.MouseButton1Click:Connect(function()
        active = not active
        paintSwitch(false)
        if onToggle then
            pcall(onToggle, active)
        end
    end))

    return card
end

local function addSliderCard(parent, labelKey, minVal, maxVal, initVal, stepSize, unitText, onVal)
    local card = Instance.new("Frame", parent)
    card.Size = UDim2.new(1, 0, 0, 60)
    card.BackgroundColor3 = UI_COLORS.CardBg
    card.BorderSizePixel = 0
    card.ZIndex = 14
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)
    local st = Instance.new("UIStroke", card)
    st.Color = UI_COLORS.Line; st.Thickness = 1

    local topLbl = Instance.new("TextLabel", card)
    topLbl.Size = UDim2.new(1, -22, 0, 18)
    topLbl.Position = UDim2.new(0, 11, 0, 6)
    topLbl.BackgroundTransparency = 1
    topLbl.TextColor3 = UI_COLORS.TextWhite
    topLbl.Font = Enum.Font.GothamBold
    topLbl.TextSize = 11
    topLbl.TextXAlignment = Enum.TextXAlignment.Left
    topLbl.ZIndex = 15

    local bar = Instance.new("Frame", card)
    bar.Size = UDim2.new(1, -22, 0, 10)
    bar.Position = UDim2.new(0, 11, 0, 33)
    bar.BackgroundColor3 = UI_COLORS.PillOff
    bar.BorderSizePixel = 0
    bar.ZIndex = 15
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame", bar)
    fill.Size = UDim2.new(0.2, 0, 1, 0)
    fill.BackgroundColor3 = UI_COLORS.PillOn
    fill.BorderSizePixel = 0
    fill.ZIndex = 16
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local thumb = Instance.new("Frame", bar)
    thumb.Size = UDim2.new(0, 15, 0, 15)
    thumb.AnchorPoint = Vector2.new(0.5, 0.5)
    thumb.Position = UDim2.new(0.2, 0, 0.5, 0)
    thumb.BackgroundColor3 = UI_COLORS.TextWhite
    thumb.BorderSizePixel = 0
    thumb.ZIndex = 17
    Instance.new("UICorner", thumb).CornerRadius = UDim.new(1, 0)
    local thSt = Instance.new("UIStroke", thumb)
    thSt.Color = UI_COLORS.TextDark; thSt.Thickness = 1.5

    local step = stepSize or 1
    local cur = initVal or minVal

    local function formatVal(v)
        if step < 1 then
            return string.format("%.2f", v)
        end
        return tostring(math.floor(v + 0.5))
    end

    local function syncSlider(val, animateMove, fireCallback)
        local snapped = minVal + math.floor(((val - minVal) / step) + 0.5) * step
        local clamped = math.clamp(snapped, minVal, maxVal)
        cur = clamped
        local ratio = (maxVal > minVal) and ((clamped - minVal) / (maxVal - minVal)) or 0
        ratio = math.clamp(ratio, 0, 1)

        topLbl.Text = string.format("%s: %s %s", tr(labelKey), formatVal(clamped), unitText or "")

        if animateMove then
            anim(fill, 0.14, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, { Size = UDim2.new(ratio, 0, 1, 0) })
            anim(thumb, 0.14, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, { Position = UDim2.new(ratio, 0, 0.5, 0) })
        else
            fill.Size = UDim2.new(ratio, 0, 1, 0)
            thumb.Position = UDim2.new(ratio, 0, 0.5, 0)
        end

        if fireCallback ~= false and onVal then
            pcall(onVal, clamped)
        end
    end

    table.insert(SliderSyncCallbacks, {
        key = labelKey,
        fn = function(v) syncSlider(v, true, false) end,
    })

    registerTranslatable(function()
        syncSlider(cur, false, false)
    end)

    local dragging = false
    local function updateFromX(px)
        local rel = (px - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1)
        local raw = minVal + math.clamp(rel, 0, 1) * (maxVal - minVal)
        syncSlider(raw, false, true)
    end

    track(bar.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            anim(thumb, 0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Size = UDim2.new(0, 19, 0, 19) })
            updateFromX(inp.Position.X)
        end
    end))

    track(UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            updateFromX(inp.Position.X)
        end
    end))

    track(UserInputService.InputEnded:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            anim(thumb, 0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Size = UDim2.new(0, 15, 0, 15) })
        end
    end))

    syncSlider(cur, false, true)
end

local function addColorPickerCard(parent, titleKey, getCol, setCol)
    local card = Instance.new("Frame", parent)
    card.Size = UDim2.new(1, 0, 0, 56)
    card.BackgroundColor3 = UI_COLORS.CardBg
    card.BorderSizePixel = 0
    card.ZIndex = 14
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)
    local st = Instance.new("UIStroke", card)
    st.Color = UI_COLORS.Line; st.Thickness = 1

    local lbl = Instance.new("TextLabel", card)
    lbl.Size = UDim2.new(1, -20, 0, 16)
    lbl.Position = UDim2.new(0, 10, 0, 7)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = UI_COLORS.TextWhite
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 15

    registerTranslatable(function()
        lbl.Text = tr(titleKey)
    end)

    local row = Instance.new("Frame", card)
    row.Size = UDim2.new(1, -20, 0, 22)
    row.Position = UDim2.new(0, 10, 0, 27)
    row.BackgroundTransparency = 1
    row.ZIndex = 15

    local lay = Instance.new("UIListLayout", row)
    lay.FillDirection = Enum.FillDirection.Horizontal
    lay.Padding = UDim.new(0, 8)
    lay.SortOrder = Enum.SortOrder.LayoutOrder

    local btns = {}
    for _, item in ipairs(PALETTE) do
        local sb = Instance.new("TextButton", row)
        sb.Size = UDim2.new(0, 22, 0, 22)
        sb.BackgroundColor3 = item.color
        sb.Text = ""
        sb.AutoButtonColor = false
        sb.ZIndex = 16
        Instance.new("UICorner", sb).CornerRadius = UDim.new(1, 0)
        local sSt = Instance.new("UIStroke", sb)
        sSt.Color = UI_COLORS.Line; sSt.Thickness = 1.3

        table.insert(btns, { btn = sb, stroke = sSt, col = item.color })

        track(sb.MouseButton1Click:Connect(function()
            if setCol then
                pcall(setCol, item.color)
            end
            local curCol = getCol and getCol() or item.color
            for _, b in ipairs(btns) do
                local sel = (b.col == curCol)
                anim(b.btn, 0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out, {
                    Size = sel and UDim2.new(0, 24, 0, 24) or UDim2.new(0, 22, 0, 22)
                })
                b.stroke.Color = sel and UI_COLORS.TextWhite or UI_COLORS.Line
                b.stroke.Thickness = sel and 2.1 or 1.3
            end
        end))
    end
end

-- Кнопки смены языка БЕЗ обводки
local refreshLangUI = nil
local function addLangCard(parent)
    local card = Instance.new("Frame", parent)
    card.Size = UDim2.new(1, 0, 0, 62)
    card.BackgroundColor3 = UI_COLORS.CardBg
    card.BorderSizePixel = 0
    card.ZIndex = 14
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)
    local st = Instance.new("UIStroke", card)
    st.Color = UI_COLORS.Line; st.Thickness = 1

    local lbl = Instance.new("TextLabel", card)
    lbl.Size = UDim2.new(1, -20, 0, 16)
    lbl.Position = UDim2.new(0, 10, 0, 7)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = UI_COLORS.TextWhite
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 15

    registerTranslatable(function()
        lbl.Text = tr("langTitle")
    end)

    local row = Instance.new("Frame", card)
    row.Size = UDim2.new(1, -20, 0, 26)
    row.Position = UDim2.new(0, 10, 0, 28)
    row.BackgroundTransparency = 1
    row.ZIndex = 15

    local lay = Instance.new("UIListLayout", row)
    lay.FillDirection = Enum.FillDirection.Horizontal
    lay.Padding = UDim.new(0, 6)
    lay.SortOrder = Enum.SortOrder.LayoutOrder

    local codes = { "RU", "EN", "ES", "PT", "DE" }
    local lBtns = {}

    local function refreshLang()
        for _, item in ipairs(lBtns) do
            local sel = (item.code == State.Lang)
            anim(item.btn, 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
                BackgroundColor3 = sel and UI_COLORS.PillOn or UI_COLORS.PaneBg
            })
            item.btn.TextColor3 = sel and UI_COLORS.TextDark or UI_COLORS.TextWhite
        end
        bText.Text = tr("banner")
        fSub.Text = tr("tapShow")
        for _, fn in ipairs(Translatables) do
            pcall(fn)
        end
        pcall(updateCustomEsp)
    end

    refreshLangUI = refreshLang

    for _, code in ipairs(codes) do
        local lb = Instance.new("TextButton", row)
        lb.Size = UDim2.new(0, 56, 0, 26)
        lb.Text = code
        lb.Font = Enum.Font.GothamBold
        lb.TextSize = 11
        lb.BorderSizePixel = 0
        lb.AutoButtonColor = false
        lb.ZIndex = 16
        Instance.new("UICorner", lb).CornerRadius = UDim.new(0, 8)

        table.insert(lBtns, { code = code, btn = lb })

        track(lb.MouseButton1Click:Connect(function()
            State.Lang = code
            refreshLang()
        end))
    end

    refreshLang()
end

-- Менеджер конфигураций с поддержкой авто-загрузки и удаления
local applySavedConfigByName = nil
local function addConfigManagerCard(parent)
    local card = Instance.new("Frame", parent)
    card.Size = UDim2.new(1, 0, 0, 146)
    card.BackgroundColor3 = UI_COLORS.CardBg
    card.BorderSizePixel = 0
    card.ZIndex = 14
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)
    local st = Instance.new("UIStroke", card)
    st.Color = UI_COLORS.Line; st.Thickness = 1

    local titleLbl = Instance.new("TextLabel", card)
    titleLbl.Size = UDim2.new(1, -20, 0, 16)
    titleLbl.Position = UDim2.new(0, 10, 0, 7)
    titleLbl.BackgroundTransparency = 1
    titleLbl.TextColor3 = UI_COLORS.TextWhite
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextSize = 11
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.ZIndex = 15

    local autoLbl = Instance.new("TextLabel", card)
    autoLbl.Size = UDim2.new(1, -20, 0, 14)
    autoLbl.Position = UDim2.new(0, 10, 0, 112)
    autoLbl.BackgroundTransparency = 1
    autoLbl.TextColor3 = UI_COLORS.TextWhite
    autoLbl.Font = Enum.Font.GothamSemibold
    autoLbl.TextSize = 10
    autoLbl.TextXAlignment = Enum.TextXAlignment.Left
    autoLbl.ZIndex = 15

    local statusLbl = Instance.new("TextLabel", card)
    statusLbl.Size = UDim2.new(1, -20, 0, 14)
    statusLbl.Position = UDim2.new(0, 10, 0, 126)
    statusLbl.BackgroundTransparency = 1
    statusLbl.Text = ""
    statusLbl.TextColor3 = UI_COLORS.TextGray
    statusLbl.Font = Enum.Font.Gotham
    statusLbl.TextSize = 10
    statusLbl.TextXAlignment = Enum.TextXAlignment.Left
    statusLbl.ZIndex = 15

    local nameBox = Instance.new("TextBox", card)
    nameBox.Size = UDim2.new(0, 214, 0, 26)
    nameBox.Position = UDim2.new(0, 10, 0, 26)
    nameBox.BackgroundColor3 = UI_COLORS.PaneBg
    nameBox.Text = "PvP"
    nameBox.TextColor3 = UI_COLORS.TextWhite
    nameBox.PlaceholderColor3 = UI_COLORS.TextGray
    nameBox.Font = Enum.Font.GothamSemibold
    nameBox.TextSize = 11
    nameBox.ClearTextOnFocus = false
    nameBox.ZIndex = 16
    Instance.new("UICorner", nameBox).CornerRadius = UDim.new(0, 8)
    local nbSt = Instance.new("UIStroke", nameBox)
    nbSt.Color = UI_COLORS.Line; nbSt.Thickness = 1

    local saveBtn = Instance.new("TextButton", card)
    saveBtn.Size = UDim2.new(0, 88, 0, 26)
    saveBtn.Position = UDim2.new(1, -98, 0, 26)
    saveBtn.BackgroundColor3 = UI_COLORS.PillOn
    saveBtn.TextColor3 = UI_COLORS.TextDark
    saveBtn.Font = Enum.Font.GothamBold
    saveBtn.TextSize = 10
    saveBtn.AutoButtonColor = false
    saveBtn.ZIndex = 16
    Instance.new("UICorner", saveBtn).CornerRadius = UDim.new(0, 8)

    local listScroll = Instance.new("ScrollingFrame", card)
    listScroll.Size = UDim2.new(1, -20, 0, 50)
    listScroll.Position = UDim2.new(0, 10, 0, 57)
    listScroll.BackgroundColor3 = UI_COLORS.PaneBg
    listScroll.BorderSizePixel = 0
    listScroll.ScrollBarThickness = 2
    listScroll.ScrollBarImageColor3 = UI_COLORS.TextWhite
    listScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    listScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    listScroll.ZIndex = 15
    Instance.new("UICorner", listScroll).CornerRadius = UDim.new(0, 8)

    local listLay = Instance.new("UIListLayout", listScroll)
    listLay.Padding = UDim.new(0, 4)
    listLay.SortOrder = Enum.SortOrder.LayoutOrder

    local function refreshAutoLabel()
        local autoN = getgenv().CoconutMVSD_ConfigStore.AutoLoadName
        if autoN and getgenv().CoconutMVSD_ConfigStore.Configs[autoN] then
            autoLbl.Text = tr("cfgAutoActive") .. autoN
        else
            autoLbl.Text = tr("cfgNoneAuto")
        end
    end

    local function applySavedConfig(cfgName, cfgData)
        if type(cfgData) ~= "table" then return end
        State.Lang = cfgData.Lang or State.Lang
        State.FreeCamera = (cfgData.FreeCamera ~= nil) and cfgData.FreeCamera or State.FreeCamera
        State.FovEnabled = (cfgData.FovEnabled == true)
        State.FovValue = tonumber(cfgData.FovValue) or State.FovValue
        State.RecoilEnabled = (cfgData.RecoilEnabled == true)
        State.HitboxEnabled = (cfgData.HitboxEnabled == true)
        State.HitboxSize = tonumber(cfgData.HitboxSize) or State.HitboxSize
        State.HitboxAlpha = tonumber(cfgData.HitboxAlpha) or State.HitboxAlpha
        State.HitboxColor = tableToColor(cfgData.HitboxColor, State.HitboxColor)
        State.EspEnabled = (cfgData.EspEnabled ~= false)
        State.EspShowCheck = (cfgData.EspShowCheck ~= false)
        State.EspShowName = (cfgData.EspShowName ~= false)
        State.EspShowDist = (cfgData.EspShowDist ~= false)
        State.EspShowHp = (cfgData.EspShowHp ~= false)
        State.EspShowWeapon = (cfgData.EspShowWeapon ~= false)
        State.EspShowGunState = (cfgData.EspShowGunState ~= false)
        State.EspColor = tableToColor(cfgData.EspColor, State.EspColor)
        State.BoxEnabled = (cfgData.BoxEnabled ~= false)
        State.SkeletonEnabled = (cfgData.SkeletonEnabled ~= false)
        State.EspDistance = tonumber(cfgData.EspDistance) or State.EspDistance
        State.EspThickness = tonumber(cfgData.EspThickness) or State.EspThickness
        State.NoclipEnabled = (cfgData.NoclipEnabled == true)
        State.SmoothSprint = (cfgData.SmoothSprint == true)
        State.SpeedEnabled = (cfgData.SpeedEnabled == true)
        State.SpeedValue = tonumber(cfgData.SpeedValue) or State.SpeedValue
        State.JumpEnabled = (cfgData.JumpEnabled == true)
        State.JumpValue = tonumber(cfgData.JumpValue) or State.JumpValue
        State.AutoJump = (cfgData.AutoJump == true)

        local mapVals = {
            freeCam = State.FreeCamera,
            fovToggle = State.FovEnabled,
            recoilToggle = State.RecoilEnabled,
            hbToggle = State.HitboxEnabled,
            espToggle = State.EspEnabled,
            espCheckToggle = State.EspShowCheck,
            espNameToggle = State.EspShowName,
            espDistToggle = State.EspShowDist,
            espHpToggle = State.EspShowHp,
            espWepToggle = State.EspShowWeapon,
            espGunStateToggle = State.EspShowGunState,
            boxToggle = State.BoxEnabled,
            skelToggle = State.SkeletonEnabled,
            noclipToggle = State.NoclipEnabled,
            sprintToggle = State.SmoothSprint,
            spdToggle = State.SpeedEnabled,
            jmpToggle = State.JumpEnabled,
            autoJumpToggle = State.AutoJump,
        }
        for _, entry in ipairs(ToggleSyncCallbacks) do
            if mapVals[entry.key] ~= nil then
                entry.fn(mapVals[entry.key])
            end
        end

        local sliderVals = {
            fovSlider = State.FovValue,
            hbSize = State.HitboxSize,
            hbAlpha = State.HitboxAlpha,
            espDistSlider = State.EspDistance,
            espThickSlider = State.EspThickness,
            spdSlider = State.SpeedValue,
            jmpSlider = State.JumpValue,
        }
        for _, entry in ipairs(SliderSyncCallbacks) do
            if sliderVals[entry.key] ~= nil then
                entry.fn(sliderVals[entry.key])
            end
        end

        if refreshLangUI then
            refreshLangUI()
        end
        applyMovementAndFov(0.016)
        pcall(updateBoxes)
        pcall(updateNoclip)
        pcall(updateCustomEsp)
        statusLbl.Text = tr("cfgAppliedStatus") .. tostring(cfgName)
    end

    applySavedConfigByName = function(name)
        local data = getgenv().CoconutMVSD_ConfigStore.Configs[name]
        if data then
            applySavedConfig(name, data)
        end
    end

    local function rebuildConfigRows()
        for _, ch in ipairs(listScroll:GetChildren()) do
            if ch:IsA("Frame") then
                ch:Destroy()
            end
        end

        local names = {}
        for k in pairs(getgenv().CoconutMVSD_ConfigStore.Configs) do
            table.insert(names, k)
        end
        table.sort(names)

        local curAuto = getgenv().CoconutMVSD_ConfigStore.AutoLoadName

        for _, cfgName in ipairs(names) do
            local isAuto = (curAuto == cfgName)
            local row = Instance.new("Frame", listScroll)
            row.Size = UDim2.new(1, -6, 0, 22)
            row.BackgroundColor3 = UI_COLORS.CardBg
            row.BorderSizePixel = 0
            row.ZIndex = 16
            Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

            local rLbl = Instance.new("TextLabel", row)
            rLbl.Size = UDim2.new(1, -146, 1, 0)
            rLbl.Position = UDim2.new(0, 8, 0, 0)
            rLbl.BackgroundTransparency = 1
            rLbl.Text = cfgName
            rLbl.TextColor3 = UI_COLORS.TextWhite
            rLbl.Font = Enum.Font.GothamBold
            rLbl.TextSize = 10
            rLbl.TextXAlignment = Enum.TextXAlignment.Left
            rLbl.TextTruncate = Enum.TextTruncate.AtEnd
            rLbl.ZIndex = 17

            local autoBtn = Instance.new("TextButton", row)
            autoBtn.Size = UDim2.new(0, 38, 0, 18)
            autoBtn.Position = UDim2.new(1, -140, 0.5, -9)
            autoBtn.BackgroundColor3 = isAuto and UI_COLORS.PillOn or UI_COLORS.PaneBg
            autoBtn.Text = tr("cfgAutoBtn")
            autoBtn.TextColor3 = isAuto and UI_COLORS.TextDark or UI_COLORS.TextWhite
            autoBtn.Font = Enum.Font.GothamBold
            autoBtn.TextSize = 9
            autoBtn.AutoButtonColor = false
            autoBtn.ZIndex = 17
            Instance.new("UICorner", autoBtn).CornerRadius = UDim.new(0, 6)

            local appBtn = Instance.new("TextButton", row)
            appBtn.Size = UDim2.new(0, 62, 0, 18)
            appBtn.Position = UDim2.new(1, -98, 0.5, -9)
            appBtn.BackgroundColor3 = UI_COLORS.PillOn
            appBtn.Text = tr("cfgApplyBtn")
            appBtn.TextColor3 = UI_COLORS.TextDark
            appBtn.Font = Enum.Font.GothamBold
            appBtn.TextSize = 9
            appBtn.AutoButtonColor = false
            appBtn.ZIndex = 17
            Instance.new("UICorner", appBtn).CornerRadius = UDim.new(0, 6)

            local delBtn = Instance.new("TextButton", row)
            delBtn.Size = UDim2.new(0, 28, 0, 18)
            delBtn.Position = UDim2.new(1, -32, 0.5, -9)
            delBtn.BackgroundColor3 = UI_COLORS.PaneBg
            delBtn.Text = tr("cfgDelBtn")
            delBtn.TextColor3 = UI_COLORS.TextWhite
            delBtn.Font = Enum.Font.GothamBold
            delBtn.TextSize = 9
            delBtn.AutoButtonColor = false
            delBtn.ZIndex = 17
            Instance.new("UICorner", delBtn).CornerRadius = UDim.new(0, 6)

            track(autoBtn.MouseButton1Click:Connect(function()
                if getgenv().CoconutMVSD_ConfigStore.AutoLoadName == cfgName then
                    getgenv().CoconutMVSD_ConfigStore.AutoLoadName = nil
                else
                    getgenv().CoconutMVSD_ConfigStore.AutoLoadName = cfgName
                end
                persistConfigStore()
                refreshAutoLabel()
                rebuildConfigRows()
            end))

            track(appBtn.MouseButton1Click:Connect(function()
                applySavedConfigByName(cfgName)
            end))

            track(delBtn.MouseButton1Click:Connect(function()
                getgenv().CoconutMVSD_ConfigStore.Configs[cfgName] = nil
                if getgenv().CoconutMVSD_ConfigStore.AutoLoadName == cfgName then
                    getgenv().CoconutMVSD_ConfigStore.AutoLoadName = nil
                end
                if not next(getgenv().CoconutMVSD_ConfigStore.Configs) then
                    getgenv().CoconutMVSD_ConfigStore.Configs["Default"] = snapshotState()
                end
                persistConfigStore()
                rebuildConfigRows()
                statusLbl.Text = tr("cfgDeletedStatus") .. tostring(cfgName)
            end))
        end
        refreshAutoLabel()
    end

    registerTranslatable(function()
        titleLbl.Text = tr("cfgTitle")
        nameBox.PlaceholderText = tr("cfgPlaceholder")
        saveBtn.Text = tr("cfgSaveBtn")
        rebuildConfigRows()
    end)

    track(saveBtn.MouseButton1Click:Connect(function()
        local rawName = string.match(nameBox.Text or "", "^%s*(.-)%s*$")
        if not rawName or rawName == "" then
            rawName = "Preset_" .. tostring(#listScroll:GetChildren() + 1)
        end
        getgenv().CoconutMVSD_ConfigStore.Configs[rawName] = snapshotState()
        persistConfigStore()
        rebuildConfigRows()
        statusLbl.Text = tr("cfgSavedStatus") .. rawName
    end))

    titleLbl.Text = tr("cfgTitle")
    nameBox.PlaceholderText = tr("cfgPlaceholder")
    saveBtn.Text = tr("cfgSaveBtn")
    rebuildConfigRows()
end

-- Карточка списка изменений версии 1.0.0
local function addChangelogCard(parent)
    local card = Instance.new("Frame", parent)
    card.Size = UDim2.new(1, 0, 0, 174)
    card.BackgroundColor3 = UI_COLORS.CardBg
    card.BorderSizePixel = 0
    card.ZIndex = 14
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)
    local st = Instance.new("UIStroke", card)
    st.Color = UI_COLORS.Line; st.Thickness = 1

    local verLbl = Instance.new("TextLabel", card)
    verLbl.Size = UDim2.new(1, -20, 0, 18)
    verLbl.Position = UDim2.new(0, 10, 0, 8)
    verLbl.BackgroundTransparency = 1
    verLbl.TextColor3 = UI_COLORS.TextWhite
    verLbl.Font = Enum.Font.GothamBold
    verLbl.TextSize = 12
    verLbl.TextXAlignment = Enum.TextXAlignment.Left
    verLbl.ZIndex = 15

    local bodyLbl = Instance.new("TextLabel", card)
    bodyLbl.Size = UDim2.new(1, -20, 1, -34)
    bodyLbl.Position = UDim2.new(0, 10, 0, 28)
    bodyLbl.BackgroundTransparency = 1
    bodyLbl.TextColor3 = UI_COLORS.TextGray
    bodyLbl.Font = Enum.Font.Gotham
    bodyLbl.TextSize = 10
    bodyLbl.TextWrapped = true
    bodyLbl.TextXAlignment = Enum.TextXAlignment.Left
    bodyLbl.TextYAlignment = Enum.TextYAlignment.Top
    bodyLbl.ZIndex = 15

    local function refreshLog()
        verLbl.Text = tr("logHeader")
        bodyLbl.Text = tr("logBody")
    end

    registerTranslatable(refreshLog)
    refreshLog()
end

local aimPage, openAimTab = createTab("AimCam", "tabAim", "aim")
local hitboxPage = createTab("Hitboxes", "tabHitbox", "hitbox")
local visualPage = createTab("VisualESP", "tabVisual", "visual")
local movePage = createTab("Movement", "tabMove", "move")
local configPage = createTab("Config", "tabConfig", "config")
local logPage = createTab("Changelog", "tabLog", "log")

-- Aim & Cam
addToggleCard(aimPage, "freeCam", "freeCamDesc", "aim", State.FreeCamera, function(v)
    State.FreeCamera = v
end)
addToggleCard(aimPage, "fovToggle", "fovDesc", "aim", State.FovEnabled, function(v)
    State.FovEnabled = v
    applyMovementAndFov(0.016)
end)
addSliderCard(aimPage, "fovSlider", 40, 130, State.FovValue, 1, "fov", function(val)
    State.FovValue = val
    applyMovementAndFov(0.016)
end)
addToggleCard(aimPage, "recoilToggle", "recoilDesc", "aim", State.RecoilEnabled, function(v)
    State.RecoilEnabled = v
end)

-- Hitboxes
addToggleCard(hitboxPage, "hbToggle", "hbDesc", "hitbox", State.HitboxEnabled, function(v)
    State.HitboxEnabled = v
    pcall(updateBoxes)
end)
addSliderCard(hitboxPage, "hbSize", 2, 200, State.HitboxSize, 1, "studs", function(val)
    State.HitboxSize = val
    pcall(updateBoxes)
end)
addSliderCard(hitboxPage, "hbAlpha", 0, 0.98, State.HitboxAlpha, 0.02, "", function(val)
    State.HitboxAlpha = val
    pcall(updateBoxes)
end)
addColorPickerCard(hitboxPage, "hbColor", function()
    return State.HitboxColor
end, function(col)
    State.HitboxColor = col
    pcall(updateBoxes)
end)

-- Visual ESP
addToggleCard(visualPage, "espToggle", "espDesc", "visual", State.EspEnabled, function(v)
    State.EspEnabled = v
    pcall(updateCustomEsp)
end)
addToggleCard(visualPage, "espCheckToggle", "espCheckDesc", "visual", State.EspShowCheck, function(v)
    State.EspShowCheck = v
    pcall(updateCustomEsp)
end)
addToggleCard(visualPage, "espNameToggle", "espNameDesc", "visual", State.EspShowName, function(v)
    State.EspShowName = v
    pcall(updateCustomEsp)
end)
addToggleCard(visualPage, "espDistToggle", "espDistDesc", "visual", State.EspShowDist, function(v)
    State.EspShowDist = v
    pcall(updateCustomEsp)
end)
addToggleCard(visualPage, "espHpToggle", "espHpDesc", "visual", State.EspShowHp, function(v)
    State.EspShowHp = v
    pcall(updateCustomEsp)
end)
addToggleCard(visualPage, "espWepToggle", "espWepDesc", "visual", State.EspShowWeapon, function(v)
    State.EspShowWeapon = v
    pcall(updateCustomEsp)
end)
addToggleCard(visualPage, "espGunStateToggle", "espGunStateDesc", "visual", State.EspShowGunState, function(v)
    State.EspShowGunState = v
    pcall(updateCustomEsp)
end)
addToggleCard(visualPage, "boxToggle", "boxDesc", "visual", State.BoxEnabled, function(v)
    State.BoxEnabled = v
    pcall(updateCustomEsp)
end)
addToggleCard(visualPage, "skelToggle", "skelDesc", "visual", State.SkeletonEnabled, function(v)
    State.SkeletonEnabled = v
    pcall(updateCustomEsp)
end)
addSliderCard(visualPage, "espDistSlider", 10, 1000, State.EspDistance, 10, "m", function(val)
    State.EspDistance = val
    pcall(updateCustomEsp)
end)
addSliderCard(visualPage, "espThickSlider", 1, 5, State.EspThickness, 0.5, "px", function(val)
    State.EspThickness = val
    pcall(updateCustomEsp)
end)

-- Movement
addToggleCard(movePage, "noclipToggle", "noclipDesc", "move", State.NoclipEnabled, function(v)
    State.NoclipEnabled = v
    pcall(updateNoclip)
end)
addToggleCard(movePage, "sprintToggle", "sprintDesc", "move", State.SmoothSprint, function(v)
    State.SmoothSprint = v
    applyMovementAndFov(0.016)
end)
addToggleCard(movePage, "spdToggle", "spdDesc", "move", State.SpeedEnabled, function(v)
    State.SpeedEnabled = v
    applyMovementAndFov(0.016)
end)
addSliderCard(movePage, "spdSlider", 0, 100, State.SpeedValue, 1, "ws", function(val)
    State.SpeedValue = val
    applyMovementAndFov(0.016)
end)
addToggleCard(movePage, "jmpToggle", "jmpDesc", "move", State.JumpEnabled, function(v)
    State.JumpEnabled = v
    applyMovementAndFov(0.016)
end)
addSliderCard(movePage, "jmpSlider", 0, 300, State.JumpValue, 5, "jp", function(val)
    State.JumpValue = val
    applyMovementAndFov(0.016)
end)
addToggleCard(movePage, "autoJumpToggle", "autoJumpDesc", "move", State.AutoJump, function(v)
    State.AutoJump = v
end)

-- Config
addColorPickerCard(configPage, "colorTitle", function()
    return State.EspColor
end, function(col)
    State.EspColor = col
    pcall(updateCustomEsp)
end)
addLangCard(configPage)
addConfigManagerCard(configPage)

-- Changelog
addChangelogCard(logPage)

openAimTab()

-- Авто-загрузка выбранной конфигурации при запуске
if getgenv().CoconutMVSD_ConfigStore.AutoLoadName and applySavedConfigByName then
    task.defer(function()
        pcall(applySavedConfigByName, getgenv().CoconutMVSD_ConfigStore.AutoLoadName)
    end)
end

-- Анимация старта
task.spawn(function()
    anim(StartBanner, 0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out, {
        Position = UDim2.new(0.5, 0, 0, 18)
    })
    anim(wScale, 0.48, Enum.EasingStyle.Back, Enum.EasingDirection.Out, {
        Scale = 1
    })
    anim(MainWin, 0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
        Position = UDim2.new(0.5, 0, 0.5, 0)
    })

    task.wait(1.9)
    local outTw = anim(StartBanner, 0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.In, {
        Position = UDim2.new(0.5, 0, 0, -64)
    })
    outTw.Completed:Connect(function()
        pcall(function() StartBanner:Destroy() end)
    end)
end)

-- Сворачивание и возврат
local busy = false

local function minimizeMenu()
    if not openState or busy then return end
    openState = false
    busy = true
    SnowLayer.Visible = false

    local tw = anim(wScale, 0.22, Enum.EasingStyle.Back, Enum.EasingDirection.In, { Scale = 0.72 })
    anim(MainWin, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In, {
        Position = UDim2.new(0.5, 0, 0.5, 20)
    })

    tw.Completed:Connect(function()
        MainWin.Visible = false
        MainWin.Position = UDim2.new(0.5, 0, 0.5, 0)
        wScale.Scale = 1

        FloatBtn.Visible = true
        fScale.Scale = 0.62
        anim(fScale, 0.34, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out, { Scale = 1 })
        busy = false
    end)
end

local function restoreMenu()
    if openState or busy then return end
    openState = true
    busy = true

    local outTw = anim(fScale, 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Scale = 0.7 })
    outTw.Completed:Connect(function()
        FloatBtn.Visible = false
        fScale.Scale = 1

        MainWin.Position = UDim2.new(0.5, 0, 0.5, 24)
        wScale.Scale = 0.78
        MainWin.Visible = true
        SnowLayer.Visible = true

        local inTw = anim(wScale, 0.36, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out, { Scale = 1 })
        anim(MainWin, 0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, { Position = UDim2.new(0.5, 0, 0.5, 0) })
        inTw.Completed:Connect(function()
            busy = false
        end)
    end)
end

track(MinBtn.MouseButton1Click:Connect(minimizeMenu))

do
    local drag, moved, sPos, wPos
    track(FloatBtn.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            drag = true; moved = false; sPos = inp.Position; wPos = FloatBtn.Position
            anim(fScale, 0.12, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, { Scale = 0.93 })
            inp.Changed:Connect(function()
                if inp.UserInputState == Enum.UserInputState.End then
                    drag = false
                    anim(fScale, 0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 })
                end
            end)
        end
    end))
    track(UserInputService.InputChanged:Connect(function(inp)
        if drag and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local d = inp.Position - sPos
            if d.Magnitude > 6 then moved = true end
            FloatBtn.Position = UDim2.new(wPos.X.Scale, wPos.X.Offset + d.X, wPos.Y.Scale, wPos.Y.Offset + d.Y)
        end
    end))
    track(FloatBtn.MouseButton1Click:Connect(function()
        if not moved then
            restoreMenu()
        end
    end))
end

do
    local drag, sPos, wPos
    track(Header.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            drag = true; sPos = inp.Position; wPos = MainWin.Position
            inp.Changed:Connect(function()
                if inp.UserInputState == Enum.UserInputState.End then
                    drag = false
                end
            end)
        end
    end))
    track(UserInputService.InputChanged:Connect(function(inp)
        if drag and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local d = inp.Position - sPos
            MainWin.Position = UDim2.new(wPos.X.Scale, wPos.X.Offset + d.X, wPos.Y.Scale, wPos.Y.Offset + d.Y)
        end
    end))
end

-- Подтверждение закрытия по крестику X
local confirmBusy = false

local function openConfirmModal()
    if confirmBusy or ConfirmBackdrop.Visible then return end
    confirmBusy = true
    ConfirmBackdrop.Visible = true
    ConfirmBackdrop.BackgroundTransparency = 1
    ConfirmBox.Position = UDim2.new(0.5, 0, 0.5, 16)
    cScale.Scale = 0.72

    anim(ConfirmBackdrop, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { BackgroundTransparency = 0.55 })
    anim(ConfirmBox, 0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, { Position = UDim2.new(0.5, 0, 0.5, 0) })
    local tw = anim(cScale, 0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 })
    tw.Completed:Connect(function()
        confirmBusy = false
    end)
end

local function closeConfirmModal()
    if confirmBusy or not ConfirmBackdrop.Visible then return end
    confirmBusy = true

    anim(ConfirmBackdrop, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { BackgroundTransparency = 1 })
    anim(ConfirmBox, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Position = UDim2.new(0.5, 0, 0.5, 14) })
    local tw = anim(cScale, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Scale = 0.75 })
    tw.Completed:Connect(function()
        ConfirmBackdrop.Visible = false
        cScale.Scale = 1
        confirmBusy = false
    end)
end

track(CloseBtn.MouseButton1Click:Connect(openConfirmModal))
track(CancelBtn.MouseButton1Click:Connect(closeConfirmModal))

track(AcceptBtn.MouseButton1Click:Connect(function()
    if confirmBusy then return end
    confirmBusy = true

    State.HitboxEnabled = false
    State.NoclipEnabled = false
    State.SmoothSprint = false
    State.RecoilEnabled = false
    State.SpeedEnabled = false
    State.JumpEnabled = false
    State.AutoJump = false
    State.FovEnabled = false
    State.EspEnabled = false
    restoreBoxes()
    restoreNoclip()

    local hum = getHum(getChar(LocalPlayer))
    if hum then
        pcall(function()
            hum.WalkSpeed = DEFAULT_SPEED
            hum.Jump = false
            if hum.UseJumpPower then
                hum.JumpPower = DEFAULT_JUMP
            else
                hum.JumpHeight = 7.2
            end
        end)
    end
    if Camera then
        pcall(function() Camera.FieldOfView = DEFAULT_FOV end)
    end

    anim(ConfirmBackdrop, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { BackgroundTransparency = 1 })
    anim(wScale, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Scale = 0.75 })
    local outTw = anim(cScale, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Scale = 0.75 })
    outTw.Completed:Connect(function()
        for _, c in ipairs(getgenv().CoconutMVSD_Conns) do
            pcall(function() c:Disconnect() end)
        end
        getgenv().CoconutMVSD_Conns = {}
        Snowflakes = {}
        clearAllVisuals()
        pcall(function() EspRoot:Destroy() end)
        pcall(function() ScreenGui:Destroy() end)
        getgenv().CoconutMVSD_ESP = nil
        getgenv().CoconutMVSD_UI = nil
        confirmBusy = false
    end)
end))

local lastSlow = 0
track(RunService.RenderStepped:Connect(function(dt)
    Camera = workspace.CurrentCamera
    applyMovementAndFov(dt)
    pcall(applyRecoilControl, dt)
    pcall(updateNoclip)
    pcall(updateCustomEsp)
    pcall(updateSnowflakes, dt)

    local now = os.clock()
    if now - lastSlow >= 0.14 then
        lastSlow = now
        pcall(updateBoxes)
    end
end))

track(Players.PlayerRemoving:Connect(function(plr)
    local entry = PlayerVisuals[plr.Name]
    if entry and entry.holder then
        pcall(function() entry.holder:Destroy() end)
    end
    PlayerVisuals[plr.Name] = nil
end))

pcall(updateCustomEsp)
