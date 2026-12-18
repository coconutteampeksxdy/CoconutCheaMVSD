--[[ Coconut Cheat / MVSD v1.0.0 ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local SCRIPT_VERSION = "1.0.0"

-- Метка пользователя Coconut Cheat для отображения 🥥 в ESP у всех
pcall(function()
    LocalPlayer:SetAttribute("CoconutCheatUser", true)
    LocalPlayer:SetAttribute("CoconutCheatVersion", SCRIPT_VERSION)
end)
local function isCoconutCheatUser(plr)
    if not plr then return false end
    if plr:GetAttribute("CoconutCheatUser") == true then return true end
    if plr:GetAttribute("CoconutUser") == true then return true end
    local ch = plr.Character
    if ch and (ch:GetAttribute("CoconutCheatUser") == true or ch:FindFirstChild("CoconutCheatTag")) then
        return true
    end
    return false
end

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

local Remotes = {}
do
    local targetNames = {
        "RenderBullet",
        "Shoot",
        "ShootGun",
        "Teleport",
        "OnTeleport",
        "RequestTeleport",
        "TeleportToLobby",
        "JoinRound",
        "RoundStarted",
        "RoundJoined",
        "JoinPlace",
    }
    local wanted = {}
    for _, n in ipairs(targetNames) do
        wanted[n] = true
    end
    pcall(function()
        for _, inst in ipairs(ReplicatedStorage:GetDescendants()) do
            if (inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction")) and wanted[inst.Name] then
                Remotes[inst.Name] = inst
            end
        end
    end)
end

local LANGS = {
    RU = {
        banner = "Coconut Team — v1.0.0",
        tapShow = "Нажми чтобы открыть",
        tabAim = "Aim & Cam",
        tabHitbox = "Hitboxes",
        tabVisual = "Visual ESP",
        tabMove = "Movement",
        tabHotkeys = "Hotkeys",
        tabConfig = "Config",
        fovToggle = "Кастомный FOV",
        fovDesc = "Плавная настройка угла обзора",
        fovSlider = "Значение FOV",
        hbToggle = "Хитбоксы целей",
        hbDesc = "Активны только в игре (в лобби отключены)",
        hbSize = "Размер хитбокса",
        hbAlpha = "Прозрачность хитбокса",
        hbColor = "Цвет хитбокса",
        espToggle = "ESP противников",
        espDesc = "Зелёный — открыто и видно, красный — за препятствием",
        espNameToggle = "ESP: Имя",
        espNameDesc = "Отображать имя игрока над боксом",
        espDistToggle = "ESP: Дистанция (м)",
        espDistDesc = "Отображать расстояние в метрах/стадах",
        espHpToggle = "ESP: Перезарядка Gun",
        espHpDesc = "Полоска перезарядки оружия вместо HP",
        boxToggle = "ESP: 3D-Боксы",
        boxDesc = "Фиксированный 3D-бокс вокруг игрока (зелёный/красный)",
        skelToggle = "ESP: Скелет",
        skelDesc = "Линии костей и суставов игрока",
        arrowToggle = "Стрелки к целям у центра",
        arrowDesc = "Стрелки у прицела к противникам вне зоны камеры",
        espDistSlider = "Дистанция ESP",
        espThickSlider = "Толщина линий ESP",
        antiTpToggle = "Анти-телепорт",
        antiTpDesc = "Запрещает телепортацию игрока и переносы",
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
        hkHeader = "Экранные кнопки (перетаскиваются)",
        hkEsp = "Кнопка: ESP противников",
        hkArrows = "Кнопка: Стрелки у центра",
        hkHitbox = "Кнопка: Хитбоксы целей",
        hkAntiTp = "Кнопка: Анти-телепорт",
        hkNoclip = "Кнопка: Noclip",
        hkSpeed = "Кнопка: Скорость персонажа",
        hkJump = "Кнопка: Jump Boost",
        hkConfig = "Кнопка: Смена конфига",
        hkDesc = "Показать перетаскиваемую кнопку на экране",
        langTitle = "Язык / Language",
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
        closeTitle = "Закрыть скрипт?",
        closeList = "Отключится: Hitboxes, Noclip, Анти-телепорт, Speed, Jump Boost, FOV, ESP, Стрелки и UI.",
        cancelBtn = "Отмена",
        confirmBtn = "Принять",
        hbVisToggle = "Проверка видимости (ESP)",
        hbVisDesc = "Блокирует урон по хитбоксу при видимости (зелёный/красный)",
        hbChanceSlider = "Шанс попадания (%)",
        hkFov = "Кнопка: Кастомный FOV",
        hkEspName = "Кнопка: ESP Имя",
        hkEspDist = "Кнопка: ESP Дистанция",
        hkEspHp = "Кнопка: ESP Перезарядка",
        hkBox = "Кнопка: ESP 3D-Боксы",
        hkSkel = "Кнопка: ESP Скелет",
        hkSprint = "Кнопка: Плавный спринт",
        hkJumpBoost = "Кнопка: Авто-прыжок",
        hkHbVis = "Кнопка: Проверка видимости HB",
    },
    EN = {
        banner = "Coconut Team — v1.0.0",
        tapShow = "Tap to show",
        tabAim = "Aim & Cam",
        tabHitbox = "Hitboxes",
        tabVisual = "Visual ESP",
        tabMove = "Movement",
        tabHotkeys = "Hotkeys",
        tabConfig = "Config",
        fovToggle = "Custom FOV",
        fovDesc = "Smooth camera field-of-view control",
        fovSlider = "FOV Value",
        hbToggle = "Target Hitboxes",
        hbDesc = "Active in-game only (disabled in lobby)",
        hbSize = "Hitbox Size",
        hbAlpha = "Hitbox Transparency",
        hbColor = "Hitbox Color",
        espToggle = "Enemy ESP",
        espDesc = "Green — visible & clear, Red — behind cover",
        espNameToggle = "ESP: Name",
        espNameDesc = "Show player name above box",
        espDistToggle = "ESP: Distance (m)",
        espDistDesc = "Show distance in meters/studs",
        espHpToggle = "ESP: Gun Reload",
        espHpDesc = "Gun reload progress bar instead of HP",
        boxToggle = "ESP: 3D Boxes",
        boxDesc = "Fixed 3D box around target (green/red)",
        skelToggle = "ESP: Skeleton",
        skelDesc = "Skeleton bone lines on target",
        arrowToggle = "Center Target Arrows",
        arrowDesc = "Arrows near crosshair pointing off-camera",
        espDistSlider = "ESP Distance",
        espThickSlider = "ESP Line Thickness",
        antiTpToggle = "Anti-Teleport",
        antiTpDesc = "Prevents player teleports and forced warps",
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
        hkHeader = "On-Screen Buttons (draggable)",
        hkEsp = "Button: Enemy ESP",
        hkArrows = "Button: Center Arrows",
        hkHitbox = "Button: Target Hitboxes",
        hkAntiTp = "Button: Anti-Teleport",
        hkNoclip = "Button: Noclip",
        hkSpeed = "Button: Character Speed",
        hkJump = "Button: Jump Boost",
        hkConfig = "Button: Cycle Config",
        hkDesc = "Show draggable toggle button on screen",
        langTitle = "Language",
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
        closeTitle = "Close script?",
        closeList = "Will disable: Hitboxes, Noclip, Anti-Teleport, Speed, Jump Boost, FOV, ESP, Arrows & UI.",
        cancelBtn = "Cancel",
        confirmBtn = "Accept",
        hbVisToggle = "Visibility Check (ESP)",
        hbVisDesc = "Blocks hitbox damage when visible (green/red state)",
        hbChanceSlider = "Hit Chance (%)",
        hkFov = "Button: Custom FOV",
        hkEspName = "Button: ESP Name",
        hkEspDist = "Button: ESP Distance",
        hkEspHp = "Button: ESP Reload Bar",
        hkBox = "Button: ESP 3D Boxes",
        hkSkel = "Button: ESP Skeleton",
        hkSprint = "Button: Smooth Sprint",
        hkJumpBoost = "Button: Auto Jump",
        hkHbVis = "Button: HB Vis Check",
    },
    ES = {
        banner = "Coconut Team — v1.0.0",
        tapShow = "Toca para mostrar",
        tabAim = "Aim & Cam",
        tabHitbox = "Hitboxes",
        tabVisual = "Visual ESP",
        tabMove = "Movement",
        tabHotkeys = "Hotkeys",
        tabConfig = "Config",
        fovToggle = "FOV personalizado",
        fovDesc = "Cambio suave del campo de visión",
        fovSlider = "Valor FOV",
        hbToggle = "Hitboxes rivales",
        hbDesc = "Activos solo en partida (en lobby apagados)",
        hbSize = "Tamaño hitbox",
        hbAlpha = "Transparencia hitbox",
        hbColor = "Color hitbox",
        espToggle = "ESP rivales",
        espDesc = "Verde — visible y libre, rojo — tras cobertura",
        espNameToggle = "ESP: Nombre",
        espNameDesc = "Muestra el nombre sobre la caja",
        espDistToggle = "ESP: Distancia (m)",
        espDistDesc = "Muestra la distancia en metros/studs",
        espHpToggle = "ESP: Recarga Gun",
        espHpDesc = "Barra de recarga del arma en vez de HP",
        boxToggle = "ESP: Cajas 3D",
        boxDesc = "Caja 3D fija alrededor del rival (verde/rojo)",
        skelToggle = "ESP: Esqueleto",
        skelDesc = "Líneas de huesos del objetivo",
        arrowToggle = "Flechas al centro",
        arrowDesc = "Flechas cerca de la mira hacia rivales fuera de cámara",
        espDistSlider = "Distancia ESP",
        espThickSlider = "Grosor líneas ESP",
        antiTpToggle = "Anti-Teleport",
        antiTpDesc = "Bloquea teletransportes y traslados del jugador",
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
        hkHeader = "Botones en pantalla (arrastrables)",
        hkEsp = "Botón: ESP rivales",
        hkArrows = "Botón: Flechas al centro",
        hkHitbox = "Botón: Hitboxes rivales",
        hkAntiTp = "Botón: Anti-Teleport",
        hkNoclip = "Botón: Noclip",
        hkSpeed = "Botón: Velocidad personaje",
        hkJump = "Botón: Jump Boost",
        hkConfig = "Botón: Cambiar config",
        hkDesc = "Mostrar botón arrastrable en pantalla",
        langTitle = "Idioma",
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
        closeTitle = "¿Cerrar script?",
        closeList = "Se desactivará: Hitboxes, Noclip, Anti-Teleport, Speed, Jump Boost, FOV, ESP, Flechas y UI.",
        cancelBtn = "Cancelar",
        confirmBtn = "Aceptar",
        hbVisToggle = "Verificación visibilidad (ESP)",
        hbVisDesc = "Bloquea daño en hitbox si es visible (verde/rojo)",
        hbChanceSlider = "Probabilidad de acierto (%)",
        hkFov = "Botón: FOV personalizado",
        hkEspName = "Botón: ESP Nombre",
        hkEspDist = "Botón: ESP Distancia",
        hkEspHp = "Botón: ESP Recarga",
        hkBox = "Botón: ESP Cajas 3D",
        hkSkel = "Botón: ESP Esqueleto",
        hkSprint = "Botón: Sprint suave",
        hkJumpBoost = "Botón: Auto salto",
        hkHbVis = "Botón: Visibilidad HB",
    },
    PT = {
        banner = "Coconut Team — v1.0.0",
        tapShow = "Toque para abrir",
        tabAim = "Aim & Cam",
        tabHitbox = "Hitboxes",
        tabVisual = "Visual ESP",
        tabMove = "Movement",
        tabHotkeys = "Hotkeys",
        tabConfig = "Config",
        fovToggle = "FOV customizado",
        fovDesc = "Ajuste suave do campo de visão",
        fovSlider = "Valor do FOV",
        hbToggle = "Hitboxes alvos",
        hbDesc = "Ativos só na partida (desativados no lobby)",
        hbSize = "Tamanho hitbox",
        hbAlpha = "Transparência hitbox",
        hbColor = "Cor hitbox",
        espToggle = "ESP alvos",
        espDesc = "Verde — visível e livre, vermelho — atrás de obstáculo",
        espNameToggle = "ESP: Nome",
        espNameDesc = "Mostra nome acima da caixa",
        espDistToggle = "ESP: Distância (m)",
        espDistDesc = "Mostra distância em metros/studs",
        espHpToggle = "ESP: Recarga Gun",
        espHpDesc = "Barra de recarga da arma em vez de HP",
        boxToggle = "ESP: Caixas 3D",
        boxDesc = "Caixa 3D fixa ao redor do alvo (verde/vermelho)",
        skelToggle = "ESP: Esqueleto",
        skelDesc = "Linhas dos ossos do alvo",
        arrowToggle = "Setas no centro",
        arrowDesc = "Setas perto da mira para alvos fora da câmera",
        espDistSlider = "Distância ESP",
        espThickSlider = "Espessura linhas ESP",
        antiTpToggle = "Anti-Teleport",
        antiTpDesc = "Bloqueia teleportes e deslocamentos do jogador",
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
        hkHeader = "Botões na tela (arrastáveis)",
        hkEsp = "Botão: ESP alvos",
        hkArrows = "Botão: Setas no centro",
        hkHitbox = "Botão: Hitboxes alvos",
        hkAntiTp = "Botão: Anti-Teleport",
        hkNoclip = "Botão: Noclip",
        hkSpeed = "Botão: Velocidade jogador",
        hkJump = "Botão: Jump Boost",
        hkConfig = "Botão: Trocar config",
        hkDesc = "Mostrar botão arrastável na tela",
        langTitle = "Idioma",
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
        closeTitle = "Fechar script?",
        closeList = "Será desativado: Hitboxes, Noclip, Anti-Teleport, Speed, Jump Boost, FOV, ESP, Setas e UI.",
        cancelBtn = "Cancelar",
        confirmBtn = "Aceitar",
        hbVisToggle = "Verificação visibilidade (ESP)",
        hbVisDesc = "Bloqueia dano na hitbox se visível (verde/vermelho)",
        hbChanceSlider = "Chance de acerto (%)",
        hkFov = "Botão: FOV customizado",
        hkEspName = "Botão: ESP Nome",
        hkEspDist = "Botão: ESP Distância",
        hkEspHp = "Botão: ESP Recarga",
        hkBox = "Botão: ESP Caixas 3D",
        hkSkel = "Botão: ESP Esqueleto",
        hkSprint = "Botão: Sprint suave",
        hkJumpBoost = "Botão: Auto pulo",
        hkHbVis = "Botão: Visibilidade HB",
    },
    DE = {
        banner = "Coconut Team — v1.0.0",
        tapShow = "Tippen zum Öffnen",
        tabAim = "Aim & Cam",
        tabHitbox = "Hitboxes",
        tabVisual = "Visual ESP",
        tabMove = "Movement",
        tabHotkeys = "Hotkeys",
        tabConfig = "Config",
        fovToggle = "Eigenes FOV",
        fovDesc = "Sanfter Übergang des Sichtfelds",
        fovSlider = "FOV-Wert",
        hbToggle = "Ziel-Hitboxen",
        hbDesc = "Nur im Spiel aktiv (in Lobby aus)",
        hbSize = "Hitbox-Größe",
        hbAlpha = "Hitbox-Transparenz",
        hbColor = "Hitbox-Farbe",
        espToggle = "Gegner-ESP",
        espDesc = "Grün — frei & sichtbar, Rot — hinter Deckung",
        espNameToggle = "ESP: Name",
        espNameDesc = "Spielername über der Box anzeigen",
        espDistToggle = "ESP: Distanz (m)",
        espDistDesc = "Distanz in Metern/Studs anzeigen",
        espHpToggle = "ESP: Gun-Nachladen",
        espHpDesc = "Nachladebalken der Waffe statt HP",
        boxToggle = "ESP: 3D-Boxen",
        boxDesc = "Feste 3D-Box um Ziel (Grün/Rot)",
        skelToggle = "ESP: Skelett",
        skelDesc = "Knochenlinien des Ziels",
        arrowToggle = "Pfeile in der Mitte",
        arrowDesc = "Pfeile am Fadenkreuz zu Zielen außerhalb der Kamera",
        espDistSlider = "ESP-Distanz",
        espThickSlider = "ESP-Linienstärke",
        antiTpToggle = "Anti-Teleport",
        antiTpDesc = "Verhindert Teleports und Versetzen des Spielers",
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
        hkHeader = "Bildschirm-Buttons (verschiebbar)",
        hkEsp = "Button: Gegner-ESP",
        hkArrows = "Button: Pfeile in der Mitte",
        hkHitbox = "Button: Ziel-Hitboxen",
        hkAntiTp = "Button: Anti-Teleport",
        hkNoclip = "Button: Noclip",
        hkSpeed = "Button: Spielertempo",
        hkJump = "Button: Jump Boost",
        hkConfig = "Button: Config wechseln",
        hkDesc = "Verschiebbaren Button auf dem Bildschirm zeigen",
        langTitle = "Sprache",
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
        closeTitle = "Skript schließen?",
        closeList = "Deaktiviert: Hitboxes, Noclip, Anti-Teleport, Speed, Jump Boost, FOV, ESP, Pfeile & UI.",
        cancelBtn = "Abbrechen",
        confirmBtn = "Annehmen",
        hbVisToggle = "Sichtprüfung (ESP)",
        hbVisDesc = "Blockiert Hitbox-Schaden bei Sicht (Grün/Rot)",
        hbChanceSlider = "Trefferchance (%)",
        hkFov = "Button: Eigenes FOV",
        hkEspName = "Button: ESP Name",
        hkEspDist = "Button: ESP Distanz",
        hkEspHp = "Button: ESP Nachladen",
        hkBox = "Button: ESP 3D-Boxen",
        hkSkel = "Button: ESP Skelett",
        hkSprint = "Button: Sanfter Sprint",
        hkJumpBoost = "Button: Auto-Sprung",
        hkHbVis = "Button: HB Sichtprüfung",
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
    EspVisible = Color3.fromRGB(85, 235, 125),
    EspHidden  = Color3.fromRGB(245, 85, 95),
}

local DEFAULT_SPEED = 16
local DEFAULT_JUMP = 50
local DEFAULT_FOV = 70

-- Все функции по умолчанию выключены
local State = {
    Lang = "RU",
    FovEnabled = false,
    FovValue = 85,
    HitboxEnabled = false,
    HitboxSize = 16,
    HitboxAlpha = 0.72,
    HitboxColor = PALETTE[1].color,
    EspEnabled = false,
    EspShowName = false,
    EspShowDist = false,
    EspShowHp = false,
    BoxEnabled = false,
    SkeletonEnabled = false,
    ArrowsEnabled = false,
    EspDistance = 150,
    EspThickness = 1.5,
    AntiTeleport = false,
    NoclipEnabled = false,
    SmoothSprint = false,
    SpeedEnabled = false,
    SpeedValue = 28,
    JumpEnabled = false,
    JumpValue = 90,
    AutoJump = false,
    HkEsp = false,
    HkArrows = false,
    HkHitbox = false,
    HkAntiTp = false,
    HkNoclip = false,
    HkSpeed = false,
    HkJump = false,
    HkConfig = false,
    HkFov = false,
    HkEspName = false,
    HkEspDist = false,
    HkEspHp = false,
    HkBox = false,
    HkSkel = false,
    HkSprint = false,
    HkAutoJump = false,
    HotkeyPositions = {},
}

local function tr(key)
    local pack = LANGS[State.Lang] or LANGS.RU
    return pack[key] or LANGS.RU[key] or key
end

local CONFIG_STORE_FILE = "CoconutMVSD_Configs_v3.json"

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
        FovEnabled = State.FovEnabled,
        FovValue = State.FovValue,
        HitboxEnabled = State.HitboxEnabled,
        HitboxSize = State.HitboxSize,
        HitboxAlpha = State.HitboxAlpha,
        HitboxColor = colorToTable(State.HitboxColor),
        EspEnabled = State.EspEnabled,
        EspShowName = State.EspShowName,
        EspShowDist = State.EspShowDist,
        EspShowHp = State.EspShowHp,
        BoxEnabled = State.BoxEnabled,
        SkeletonEnabled = State.SkeletonEnabled,
        ArrowsEnabled = State.ArrowsEnabled,
        EspDistance = State.EspDistance,
        EspThickness = State.EspThickness,
        AntiTeleport = State.AntiTeleport,
        NoclipEnabled = State.NoclipEnabled,
        SmoothSprint = State.SmoothSprint,
        SpeedEnabled = State.SpeedEnabled,
        SpeedValue = State.SpeedValue,
        JumpEnabled = State.JumpEnabled,
        JumpValue = State.JumpValue,
        AutoJump = State.AutoJump,
        HkEsp = State.HkEsp,
        HkArrows = State.HkArrows,
        HkHitbox = State.HkHitbox,
        HkAntiTp = State.HkAntiTp,
        HkNoclip = State.HkNoclip,
        HkSpeed = State.HkSpeed,
        HkJump = State.HkJump,
        HkConfig = State.HkConfig,
        HkFov = State.HkFov,
        HkEspName = State.HkEspName,
        HkEspDist = State.HkEspDist,
        HkEspHp = State.HkEspHp,
        HkBox = State.HkBox,
        HkSkel = State.HkSkel,
        HkSprint = State.HkSprint,
        HkAutoJump = State.HkAutoJump,
        HotkeyPositions = (function()
            local out = {}
            for k, p in pairs(State.HotkeyPositions or {}) do
                if type(p) == "table" then
                    out[k] = { p[1] or 0, p[2] or 0, p[3] or 0, p[4] or 0 }
                end
            end
            return out
        end)(),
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

local function hasAnyTool(char)
    if not char then return false end
    for _, item in ipairs(char:GetChildren()) do
        if item:IsA("Tool") then
            return true
        end
    end
    local bp = LocalPlayer and LocalPlayer:FindFirstChild("Backpack")
    if bp then
        for _, item in ipairs(bp:GetChildren()) do
            if item:IsA("Tool") then
                return true
            end
        end
    end
    return false
end

local function isInActiveMatch()
    local myChar = getChar(LocalPlayer)
    local myHum = getHum(myChar)
    local myRoot = getRoot(myChar)
    if not myChar or not myHum or not myRoot or myHum.Health <= 0 then
        return false
    end

    local lobbyAttr = LocalPlayer:GetAttribute("InLobby") or LocalPlayer:GetAttribute("Lobby")
    if lobbyAttr == true then
        return false
    end
    local matchAttr = LocalPlayer:GetAttribute("InRound") or LocalPlayer:GetAttribute("InMatch") or LocalPlayer:GetAttribute("Playing")
    if matchAttr == false then
        return false
    end

    if hasAnyTool(myChar) then
        return true
    end

    local enemyCount = 0
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local eHum = getHum(plr.Character)
            local eRoot = getRoot(plr.Character)
            if eHum and eRoot and eHum.Health > 0 then
                enemyCount = enemyCount + 1
            end
        end
    end

    return enemyCount >= 1 and (LocalPlayer.Team ~= nil or hasAnyTool(myChar))
end

-- Отсеиваем ботов и персонажей в технических комнатах / за картой / вне активного раунда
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

    local pLow = string.lower(plr.Name .. " " .. plr.DisplayName)
    if string.find(pLow, "bot", 1, true)
        or string.find(pLow, "dummy", 1, true)
        or string.find(pLow, "lobby", 1, true)
        or string.find(pLow, "spawn", 1, true)
    then
        return false
    end

    if plr:GetAttribute("InLobby") == true
        or plr:GetAttribute("Spectating") == true
        or plr:GetAttribute("Dead") == true
        or plr:GetAttribute("InRound") == false
    then
        return false
    end
    if char:GetAttribute("InLobby") == true
        or char:GetAttribute("Bot") == true
        or char:GetAttribute("SpawnRoom") == true
    then
        return false
    end

    if LocalPlayer.Team ~= nil and plr.Team == nil then
        return false
    end

    local myRoot = getRoot(getChar(LocalPlayer))
    if myRoot then
        local d = (hrp.Position - myRoot.Position).Magnitude
        if d > 550 then
            return false
        end
    end

    return true
end

local function isTargetClearAndVisible(char, hrp)
    if not Camera or not char or not hrp then return false end
    local myChar = getChar(LocalPlayer)
    local myRoot = getRoot(myChar)

    local targetPos = hrp.Position
    local head = char:FindFirstChild("Head")
    if head and head:IsA("BasePart") then
        targetPos = head.Position
    end

    local camOrigin = Camera.CFrame.Position
    local camDelta = targetPos - camOrigin
    local camDist = camDelta.Magnitude
    if camDist > 0.5 then
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        local ignoreList = {}
        if myChar then table.insert(ignoreList, myChar) end
        table.insert(ignoreList, char)
        params.FilterDescendantsInstances = ignoreList

        local res = workspace:Raycast(camOrigin, camDelta.Unit * camDist, params)
        if res then
            return false
        end
    end

    if myRoot then
        local rootOrigin = myRoot.Position + Vector3.new(0, 1.2, 0)
        local rootDelta = targetPos - rootOrigin
        local rootDist = rootDelta.Magnitude
        if rootDist > 0.5 then
            local params2 = RaycastParams.new()
            params2.FilterType = Enum.RaycastFilterType.Exclude
            local ignoreList2 = {}
            if myChar then table.insert(ignoreList2, myChar) end
            table.insert(ignoreList2, char)
            params2.FilterDescendantsInstances = ignoreList2

            local res2 = workspace:Raycast(rootOrigin, rootDelta.Unit * rootDist, params2)
            if res2 then
                return false
            end
        end
    end

    return true
end

local lastSafeCFrame = nil
local lastSafeClock = 0

local function updateAntiTeleport(dt)
    local char = getChar(LocalPlayer)
    local hrp = getRoot(char)
    local hum = getHum(char)
    if not hrp or not hum or hum.Health <= 0 then
        lastSafeCFrame = nil
        return
    end

    local now = os.clock()
    if not State.AntiTeleport then
        lastSafeCFrame = hrp.CFrame
        lastSafeClock = now
        return
    end

    if lastSafeCFrame then
        local elapsed = math.max(now - lastSafeClock, dt or 0.016, 0.01)
        local dist = (hrp.Position - lastSafeCFrame.Position).Magnitude
        local maxAllowed = math.max((hum.WalkSpeed + 18) * elapsed * 1.45, 16)
        if dist > maxAllowed and not State.NoclipEnabled then
            pcall(function()
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                hrp.CFrame = lastSafeCFrame
            end)
            lastSafeClock = now
            return
        end
    end

    lastSafeCFrame = hrp.CFrame
    lastSafeClock = now
end

local SavedBoxes = {}
local SavedNoclipParts = {}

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

local function restoreBoxes()
    for part in pairs(SavedBoxes) do
        restoreSingleBox(part)
    end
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
    if not State.HitboxEnabled or not isInActiveMatch() then
        restoreBoxes()
        return
    end
    local sz = math.clamp(tonumber(State.HitboxSize) or 16, 2, 500)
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
                local espCol = isTargetClearAndVisible(plr.Character, hrp) and UI_COLORS.EspVisible or UI_COLORS.EspHidden
                pcall(function()
                    hrp.Size = targetVec
                    hrp.Transparency = math.clamp(State.HitboxAlpha, 0, 0.98)
                    hrp.Color = espCol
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

local EspRoot = Instance.new("ScreenGui")
EspRoot.Name = "CoconutMVSD_CustomESP"
EspRoot.ResetOnSpawn = false
EspRoot.IgnoreGuiInset = true
EspRoot.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
EspRoot.Parent = GuiRoot
getgenv().CoconutMVSD_ESP = EspRoot

local ArrowsHolder = Instance.new("Frame")
ArrowsHolder.Name = "CenterTargetArrows"
ArrowsHolder.Size = UDim2.new(1, 0, 1, 0)
ArrowsHolder.BackgroundTransparency = 1
ArrowsHolder.Visible = false
ArrowsHolder.ZIndex = 9
ArrowsHolder.Parent = EspRoot

local ArrowItems = {}

local function getOrCreateArrow(key)
    if ArrowItems[key] then
        return ArrowItems[key]
    end
    local arrow = Instance.new("TextLabel")
    arrow.Name = "Arrow_" .. key
    arrow.AnchorPoint = Vector2.new(0.5, 0.5)
    arrow.Size = UDim2.new(0, 22, 0, 22)
    arrow.BackgroundTransparency = 1
    arrow.Font = Enum.Font.GothamBold
    arrow.Text = "➤"
    arrow.TextSize = 18
    arrow.TextColor3 = UI_COLORS.EspHidden
    arrow.TextStrokeTransparency = 0.25
    arrow.TextStrokeColor3 = Color3.fromRGB(10, 10, 12)
    arrow.ZIndex = 10
    arrow.Parent = ArrowsHolder
    ArrowItems[key] = arrow
    return arrow
end

local PlayerVisuals = {}

local function clearAllVisuals()
    for name, entry in pairs(PlayerVisuals) do
        if entry.holder then
            pcall(function() entry.holder:Destroy() end)
        end
        PlayerVisuals[name] = nil
    end
    for key, arr in pairs(ArrowItems) do
        pcall(function() arr:Destroy() end)
        ArrowItems[key] = nil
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

local function positionLine(frame, p1, p2, thickness, color, transp)
    local dx = p2.X - p1.X
    local dy = p2.Y - p1.Y
    local len = math.sqrt(dx * dx + dy * dy)
    if len < 1 then
        frame.Visible = false
        return
    end
    frame.Visible = true
    frame.BackgroundColor3 = color
    frame.BackgroundTransparency = transp or 0
    frame.Size = UDim2.new(0, len, 0, thickness)
    frame.Position = UDim2.new(0, (p1.X + p2.X) * 0.5, 0, (p1.Y + p2.Y) * 0.5)
    frame.Rotation = math.deg(math.atan2(dy, dx))
end

local function makeLabel(parent, anchor, font, size, strokeTransp, zIdx)
    local l = Instance.new("TextLabel")
    l.AnchorPoint = anchor
    l.BackgroundTransparency = 1
    l.Font = font
    l.TextSize = size
    l.TextStrokeTransparency = strokeTransp
    l.TextStrokeColor3 = Color3.fromRGB(10, 10, 12)
    l.ZIndex = zIdx
    l.Parent = parent
    return l
end

-- 12 рёбер 3D-бокса (фиксированная объёмная форма персонажа)
local BOX3D_EDGES = {
    { 1, 2 }, { 2, 3 }, { 3, 4 }, { 4, 1 },
    { 5, 6 }, { 6, 7 }, { 7, 8 }, { 8, 5 },
    { 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 },
}

local function getHeldWeaponKind(char)
    if not char then return nil end
    local tool = nil
    for _, it in ipairs(char:GetChildren()) do
        if it:IsA("Tool") then
            tool = it
            break
        end
    end
    if not tool then return nil end

    local n = string.lower(tool.Name .. " " .. (tool:GetAttribute("WeaponType") or "") .. " " .. (tool:GetAttribute("Category") or ""))
    if string.find(n, "knife", 1, true)
        or string.find(n, "blade", 1, true)
        or string.find(n, "dagger", 1, true)
        or string.find(n, "melee", 1, true)
        or string.find(n, "murder", 1, true)
    then
        return "knife"
    end

    if string.find(n, "pistol", 1, true)
        or string.find(n, "gun", 1, true)
        or string.find(n, "revolver", 1, true)
        or string.find(n, "sheriff", 1, true)
        or string.find(n, "deagle", 1, true)
        or string.find(n, "glock", 1, true)
    then
        return "pistol"
    end

    -- В MVSD у огнестрельного оружия обычно есть Shoot/Ammo/Muzzle/Barrel
    for _, d in ipairs(tool:GetDescendants()) do
        if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
            local dn = string.lower(d.Name)
            if string.find(dn, "shoot", 1, true) or string.find(dn, "fire", 1, true) then
                return "pistol"
            end
        elseif d:IsA("BasePart") then
            local dn = string.lower(d.Name)
            if string.find(dn, "muzzle", 1, true) or string.find(dn, "barrel", 1, true) then
                return "pistol"
            end
        end
    end

    return "pistol"
end

local function buildPistolIcon(parent)
    local icon = Instance.new("Frame")
    icon.Name = "PistolIcon"
    icon.AnchorPoint = Vector2.new(0.5, 0.5)
    icon.Position = UDim2.new(0.5, 0, 0.5, 0)
    icon.Size = UDim2.fromOffset(36, 22)
    icon.BackgroundTransparency = 1
    icon.ZIndex = 7
    icon.Parent = parent

    local scale = Instance.new("UIScale")
    scale.Scale = 36 / 180
    scale.Parent = icon

    local parts = {}
    local function part(name, x, y, w, h, rotation, color, zIdx)
        local p = Instance.new("Frame")
        p.Name = name
        p.AnchorPoint = Vector2.new(0.5, 0.5)
        p.Position = UDim2.fromOffset(x, y)
        p.Size = UDim2.fromOffset(w, h)
        p.Rotation = rotation or 0
        p.BackgroundColor3 = color or Color3.fromRGB(255, 255, 255)
        p.BorderSizePixel = 0
        p.ZIndex = zIdx or 7
        p.Parent = icon

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 3)
        corner.Parent = p

        table.insert(parts, p)
        return p
    end

    -- Силуэт пистолета по образцу из фото (затвор, ствол, рукоятка, скоба, крючок)
    part("Slide", 87, 30, 160, 37, -12, Color3.fromRGB(255, 255, 255), 7)
    part("Barrel", 163, 40, 20, 23, -12, Color3.fromRGB(255, 255, 255), 7)
    part("Rear", 8, 44, 18, 19, -12, Color3.fromRGB(255, 255, 255), 7)
    part("Grip", 65, 75, 43, 76, 12, Color3.fromRGB(255, 255, 255), 7)
    part("GripBase", 62, 108, 48, 7, 0, Color3.fromRGB(255, 255, 255), 7)
    part("TriggerGuard", 105, 57, 34, 5, -5, Color3.fromRGB(255, 255, 255), 7)
    part("Trigger", 105, 67, 5, 20, -12, Color3.fromRGB(255, 255, 255), 8)
    -- Прорезь на затворе как на фото
    part("SlideCut", 128, 32, 58, 4, -12, Color3.fromRGB(13, 13, 15), 8)

    return {
        root = icon,
        setColor = function(col)
            for _, p in ipairs(parts) do
                if p.Name ~= "SlideCut" then
                    p.BackgroundColor3 = col
                end
            end
        end,
    }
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

    local boxEdges = {}
    for i = 1, 12 do
        boxEdges[i] = makeLineFrame(holder, 4)
    end

    local bones = {}
    for i = 1, 6 do
        bones[i] = makeLineFrame(holder, 3)
    end

    local weaponHolder = Instance.new("Frame")
    weaponHolder.Name = "WeaponIconHolder"
    weaponHolder.AnchorPoint = Vector2.new(0.5, 1)
    weaponHolder.Size = UDim2.new(0, 42, 0, 24)
    weaponHolder.BackgroundTransparency = 1
    weaponHolder.Visible = false
    weaponHolder.ZIndex = 7
    weaponHolder.Parent = holder
    local pistolIcon = buildPistolIcon(weaponHolder)

    local nameLbl = makeLabel(holder, Vector2.new(0.5, 1), Enum.Font.GothamBold, 12, 0.25, 6)
    local distLbl = makeLabel(holder, Vector2.new(0.5, 1), Enum.Font.GothamSemibold, 10, 0.3, 6)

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

    local entry = {
        holder = holder,
        boxEdges = boxEdges,
        bones = bones,
        weaponHolder = weaponHolder,
        pistolIcon = pistolIcon,
        nameLbl = nameLbl,
        distLbl = distLbl,
        hpBg = hpBg,
        hpFill = hpFill,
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

local function updateCenterArrows()
    ArrowsHolder.Visible = State.ArrowsEnabled
    if not State.ArrowsEnabled or not Camera then
        for _, arr in pairs(ArrowItems) do
            arr.Visible = false
        end
        return
    end

    local myRoot = getRoot(getChar(LocalPlayer))
    if not myRoot then
        for _, arr in pairs(ArrowItems) do
            arr.Visible = false
        end
        return
    end

    local vp = Camera.ViewportSize
    local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
    local ringRadius = 56
    local seenArrows = {}

    for _, plr in ipairs(Players:GetPlayers()) do
        if isRealActiveEnemy(plr) then
            local char = plr.Character
            local hrp = getRoot(char)
            if hrp then
                local distStuds = (hrp.Position - myRoot.Position).Magnitude
                if distStuds <= State.EspDistance then
                    local vPos, onScr = Camera:WorldToViewportPoint(hrp.Position)
                    local inBounds = onScr and vPos.Z > 0
                        and vPos.X >= 0 and vPos.X <= vp.X
                        and vPos.Y >= 0 and vPos.Y <= vp.Y

                    if not inBounds then
                        seenArrows[plr.Name] = true
                        local arr = getOrCreateArrow(plr.Name)
                        arr.Visible = true

                        local rel = Camera.CFrame:PointToObjectSpace(hrp.Position)
                        local screenDir = Vector2.new(rel.X, -rel.Y)
                        if screenDir.Magnitude < 0.001 then
                            screenDir = Vector2.new(0, -1)
                        else
                            screenDir = screenDir.Unit
                        end

                        local pos2D = center + screenDir * ringRadius
                        arr.Position = UDim2.new(0, pos2D.X, 0, pos2D.Y)
                        arr.Rotation = math.deg(math.atan2(screenDir.Y, screenDir.X))

                        local clearVis = isTargetClearAndVisible(char, hrp)
                        arr.TextColor3 = clearVis and UI_COLORS.EspVisible or UI_COLORS.EspHidden
                    end
                end
            end
        end
    end

    for key, arr in pairs(ArrowItems) do
        if not seenArrows[key] then
            arr.Visible = false
        end
    end
end


local GunReloadTracker = {
    lastAmmo = nil,
    maxAmmo = nil,
    reloadStart = 0,
    reloadDuration = 1.6,
    isReloading = false,
    byPlayer = {},
}

local function ensureCoconutTagOnChar(char)
    if not char then return end
    pcall(function()
        char:SetAttribute("CoconutCheatUser", true)
        if not char:FindFirstChild("CoconutCheatTag") then
            local tag = Instance.new("BoolValue")
            tag.Name = "CoconutCheatTag"
            tag.Value = true
            tag.Parent = char
        end
    end)
end
if LocalPlayer.Character then ensureCoconutTagOnChar(LocalPlayer.Character) end
track(LocalPlayer.CharacterAdded:Connect(ensureCoconutTagOnChar))

local function getGunReloadRatio(targetPlr)
    local plr = targetPlr or LocalPlayer
    local char = getChar(plr)
    local now = os.clock()

    local key = plr.Name
    local st = GunReloadTracker.byPlayer[key]
    if not st then
        st = {
            lastAmmo = nil,
            maxAmmo = nil,
            reloadStart = 0,
            reloadDuration = 1.6,
            isReloading = false,
            lastToolName = nil,
            lastEquipTime = 0,
            hadTool = false,
            lastShotTime = 0,
            burstCount = 0,
        }
        GunReloadTracker.byPlayer[key] = st
    end

    local tool = nil
    if char then
        for _, it in ipairs(char:GetChildren()) do
            if it:IsA("Tool") then tool = it break end
        end
    end

    -- 1. Проверка клиентского/серверного GUI перезарядки (для LocalPlayer и общих атрибутов)
    local guiReloadRatio, guiReloadActive = nil, false
    if plr == LocalPlayer then
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        if pg then
            for _, g in ipairs(pg:GetDescendants()) do
                if g:IsA("Frame") or g:IsA("ImageLabel") then
                    local n = string.lower(g.Name)
                    if string.find(n, "reload", 1, true) and g.Visible then
                        local sx = g.Size.X.Scale
                        if sx > 0.01 and sx < 0.99 then
                            guiReloadRatio = math.clamp(sx, 0, 1)
                            guiReloadActive = true
                            break
                        end
                    end
                end
            end
        end
    end

    if not tool then
        st.isReloading = false
        st.lastAmmo = nil
        st.hadTool = false
        st.lastToolName = nil
        -- Без оружия в руках полоска пустая (0)
        return 0, false
    end

    -- Отслеживаем смену / взятие оружия
    if not st.hadTool or st.lastToolName ~= tool.Name then
        st.hadTool = true
        st.lastToolName = tool.Name
        st.lastEquipTime = now
    end

    -- 2. Явные значения патронов/магазина (Value объекты и атрибуты)
    local ammoVal, maxAmmoVal = nil, nil
    for _, desc in ipairs(tool:GetDescendants()) do
        if desc:IsA("IntValue") or desc:IsA("NumberValue") then
            local n = string.lower(desc.Name)
            if string.find(n, "maxammo", 1, true) or string.find(n, "maxmag", 1, true) or string.find(n, "maxclip", 1, true) then
                maxAmmoVal = desc.Value
            elseif string.find(n, "ammo", 1, true) or string.find(n, "mag", 1, true) or string.find(n, "clip", 1, true) or string.find(n, "bullets", 1, true) then
                ammoVal = desc.Value
            end
        end
    end
    if ammoVal == nil then
        for _, attrKey in ipairs({ "Ammo", "Mag", "Clip", "CurrentAmmo", "Bullets", "ammo", "mag" }) do
            local v = tool:GetAttribute(attrKey)
            if type(v) == "number" then ammoVal = v break end
        end
    end
    if maxAmmoVal == nil then
        for _, attrKey in ipairs({ "MaxAmmo", "MaxMag", "MaxClip", "maxAmmo", "maxMag" }) do
            local v = tool:GetAttribute(attrKey)
            if type(v) == "number" then maxAmmoVal = v break end
        end
    end

    -- 3. Атрибуты и BoolValue перезарядки
    local reloadingAttr = tool:GetAttribute("Reloading") or tool:GetAttribute("IsReloading")
        or char:GetAttribute("Reloading") or char:GetAttribute("IsReloading")
        or plr:GetAttribute("Reloading") or plr:GetAttribute("IsReloading")
    if reloadingAttr ~= true then
        for _, desc in ipairs(tool:GetDescendants()) do
            if desc:IsA("BoolValue") then
                local n = string.lower(desc.Name)
                if (string.find(n, "reload", 1, true) or string.find(n, "reloading", 1, true)) and desc.Value == true then
                    reloadingAttr = true
                    break
                end
            end
        end
    end

    -- 4. Проверка анимаций перезарядки на Humanoid
    local hum = getHum(char)
    if hum and not reloadingAttr then
        local animator = hum:FindFirstChildOfClass("Animator")
        if animator then
            for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                local an = string.lower(track.Name or "")
                if string.find(an, "reload", 1, true) then
                    reloadingAttr = true
                    if track.Length and track.Length > 0.2 then
                        st.reloadDuration = math.clamp(track.Length, 0.3, 6)
                    end
                    break
                end
            end
        end
    end

    -- 5. Длительность перезарядки из атрибутов/значений
    local cd = tool:GetAttribute("Cooldown") or tool:GetAttribute("ReloadTime") or tool:GetAttribute("ReloadDuration")
    if type(cd) == "number" and cd > 0 then
        st.reloadDuration = math.clamp(cd, 0.3, 6)
    end

    if guiReloadActive and guiReloadRatio ~= nil then
        return guiReloadRatio, true
    end

    if reloadingAttr == true then
        if not st.isReloading then
            st.isReloading = true
            st.reloadStart = now
        end
        local ratio = math.clamp((now - st.reloadStart) / st.reloadDuration, 0, 1)
        if ratio >= 0.999 then
            st.isReloading = false
            return 1, false
        end
        return ratio, true
    end

    if ammoVal ~= nil then
        if maxAmmoVal and maxAmmoVal > 0 then
            st.maxAmmo = maxAmmoVal
        elseif (st.maxAmmo == nil or ammoVal > st.maxAmmo) and ammoVal > 0 then
            st.maxAmmo = ammoVal
        end
        if st.lastAmmo ~= nil then
            if ammoVal > st.lastAmmo and st.lastAmmo == 0 then
                st.isReloading = true
                st.reloadStart = now
            elseif ammoVal < st.lastAmmo then
                st.lastShotTime = now
            end
        end
        st.lastAmmo = ammoVal

        if st.isReloading then
            local ratio = math.clamp((now - st.reloadStart) / st.reloadDuration, 0, 1)
            if ratio >= 0.999 then
                st.isReloading = false
            else
                return ratio, true
            end
        end

        if st.maxAmmo and st.maxAmmo > 0 then
            return math.clamp(ammoVal / st.maxAmmo, 0, 1), false
        end
    end

    -- 6. Фолбэк для игр (в т.ч. MVSD), где патроны не реплицируются в Tool:
    -- если оружие только что взято в руки, показываем короткий индикатор готовности/перезарядки
    local equipElapsed = now - (st.lastEquipTime or 0)
    if equipElapsed < 0.85 then
        return math.clamp(equipElapsed / 0.85, 0.05, 1), true
    end

    return 1, false
end

local function updateCustomEsp()
    pcall(updateCenterArrows)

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

                        local espCol = isTargetClearAndVisible(char, hrp) and UI_COLORS.EspVisible or UI_COLORS.EspHidden

                        -- Фиксированный 3D-бокс вокруг персонажа (без деформации от движения/поз)
                        local baseCFrame = CFrame.new(hrp.Position)
                        local halfW = 1.95
                        local halfD = 1.35
                        local botY3D = -2.75
                        local topY3D = 3.15

                        local corners3D = {
                            baseCFrame * Vector3.new(-halfW, botY3D, -halfD),
                            baseCFrame * Vector3.new( halfW, botY3D, -halfD),
                            baseCFrame * Vector3.new( halfW, botY3D,  halfD),
                            baseCFrame * Vector3.new(-halfW, botY3D,  halfD),
                            baseCFrame * Vector3.new(-halfW, topY3D, -halfD),
                            baseCFrame * Vector3.new( halfW, topY3D, -halfD),
                            baseCFrame * Vector3.new( halfW, topY3D,  halfD),
                            baseCFrame * Vector3.new(-halfW, topY3D,  halfD),
                        }

                        local proj2D = {}
                        local projOk = {}
                        local minX, maxX, minY, maxY = math.huge, -math.huge, math.huge, -math.huge
                        for i = 1, 8 do
                            local pt, isOk = worldToScreen(corners3D[i])
                            proj2D[i] = pt
                            projOk[i] = isOk
                            if isOk then
                                minX = math.min(minX, pt.X)
                                maxX = math.max(maxX, pt.X)
                                minY = math.min(minY, pt.Y)
                                maxY = math.max(maxY, pt.Y)
                            end
                        end

                        if State.BoxEnabled then
                            for eIdx, edge in ipairs(BOX3D_EDGES) do
                                local idxA, idxB = edge[1], edge[2]
                                if projOk[idxA] and projOk[idxB] then
                                    local isVertical = (eIdx >= 9)
                                    local edgeThick = isVertical and math.max(1.2, thick * 0.85) or thick
                                    local edgeTransp = isVertical and 0.15 or 0
                                    positionLine(entry.boxEdges[eIdx], proj2D[idxA], proj2D[idxB], edgeThick, espCol, edgeTransp)
                                else
                                    entry.boxEdges[eIdx].Visible = false
                                end
                            end
                        else
                            for eIdx = 1, 12 do
                                entry.boxEdges[eIdx].Visible = false
                            end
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
                                    positionLine(bFrame, seg[1], seg[2], thick, espCol, 0)
                                else
                                    bFrame.Visible = false
                                end
                            end
                        else
                            for _, bFrame in ipairs(entry.bones) do
                                bFrame.Visible = false
                            end
                        end

                        local boxLeft = (minX < math.huge) and minX or ((pTop.X + pBot.X) * 0.5 - 20)
                        local boxRight = (maxX > -math.huge) and maxX or ((pTop.X + pBot.X) * 0.5 + 20)
                        local boxTop = (minY < math.huge) and minY or pTop.Y
                        local boxBot = (maxY > -math.huge) and maxY or pBot.Y
                        local cx = (boxLeft + boxRight) * 0.5
                        local h = math.clamp(boxBot - boxTop, 24, 520)
                        local w = math.clamp(boxRight - boxLeft, 16, 320)

                        local heldKind = getHeldWeaponKind(char)
                        local showPistol = (heldKind == "pistol")
                        if entry.weaponHolder then
                            entry.weaponHolder.Visible = showPistol
                            if showPistol then
                                local nameOffset = State.EspShowName and 20 or 4
                                entry.weaponHolder.Position = UDim2.new(0, cx, 0, boxTop - nameOffset)
                                if entry.pistolIcon and entry.pistolIcon.setColor then
                                    entry.pistolIcon.setColor(espCol)
                                end
                            end
                        end

                        if State.EspShowName then
                            entry.nameLbl.Visible = true
                            local suffix = isCoconutCheatUser(plr) and " 🥥" or ""
                            entry.nameLbl.Text = plr.DisplayName .. suffix
                            entry.nameLbl.TextColor3 = espCol
                            entry.nameLbl.Size = UDim2.new(0, math.max(w + 60, 110), 0, 16)
                            entry.nameLbl.Position = UDim2.new(0, cx, 0, boxTop - 4)
                        else
                            entry.nameLbl.Visible = false
                        end

                        if State.EspShowDist then
                            entry.distLbl.Visible = true
                            entry.distLbl.Text = tostring(math.floor(distStuds)) .. "m"
                            entry.distLbl.TextColor3 = UI_COLORS.TextGray
                            entry.distLbl.Size = UDim2.new(0, math.max(w + 20, 60), 0, 13)
                            local heldKindDist = getHeldWeaponKind(char)
                            local extraWeaponGap = (heldKindDist == "pistol") and 22 or 0
                            entry.distLbl.Position = UDim2.new(0, cx, 0, boxTop - (State.EspShowName and 18 or 4) - extraWeaponGap)
                        else
                            entry.distLbl.Visible = false
                        end

                        if State.EspShowHp then
                            entry.hpBg.Visible = true
                            entry.hpBg.Size = UDim2.new(0, 4, 0, h)
                            entry.hpBg.Position = UDim2.new(0, boxLeft - 8, 0, boxTop)
                            local reloadRatio, isRel = getGunReloadRatio(plr)
                            reloadRatio = math.clamp(reloadRatio or 0, 0, 1)
                            if isRel then
                                entry.hpFill.BackgroundColor3 = Color3.fromRGB(255, 195, 70)
                            elseif reloadRatio >= 0.99 then
                                entry.hpFill.BackgroundColor3 = UI_COLORS.EspVisible
                            elseif reloadRatio <= 0.01 then
                                entry.hpFill.BackgroundColor3 = UI_COLORS.EspHidden
                            else
                                entry.hpFill.BackgroundColor3 = UI_COLORS.HpWhite
                            end
                            entry.hpFill.Size = UDim2.new(1, 0, reloadRatio, 0)
                        else
                            entry.hpBg.Visible = false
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
    elseif kind == "hotkeys" then
        local k1 = Instance.new("Frame", container)
        k1.Size = UDim2.new(0, 7, 0, 7)
        k1.Position = UDim2.new(0.5, -8, 0.5, -3)
        k1.BackgroundColor3 = col; k1.BorderSizePixel = 0
        Instance.new("UICorner", k1).CornerRadius = UDim.new(0, 2)

        local k2 = Instance.new("Frame", container)
        k2.Size = UDim2.new(0, 7, 0, 7)
        k2.Position = UDim2.new(0.5, 1, 0.5, -3)
        k2.BackgroundColor3 = col; k2.BorderSizePixel = 0
        Instance.new("UICorner", k2).CornerRadius = UDim.new(0, 2)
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
fTitle.Text = "COCONUT CHEAT v" .. SCRIPT_VERSION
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

for _ = 1, 28 do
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
NavList.Size = UDim2.new(1, -8, 1, -46)
NavList.Position = UDim2.new(0, 4, 0, 4)
NavList.BackgroundTransparency = 1
NavList.ZIndex = 13

local navLay = Instance.new("UIListLayout", NavList)
navLay.Padding = UDim.new(0, 2)
navLay.SortOrder = Enum.SortOrder.LayoutOrder

-- Плашка с именем и аватаром игрока в нижнем левом углу внутри меню чита (имя слева, аватарка после имени)
local MenuUserBadge = Instance.new("Frame", Sidebar)
MenuUserBadge.Name = "MenuUserBadge"
MenuUserBadge.Size = UDim2.new(1, -8, 0, 32)
MenuUserBadge.Position = UDim2.new(0, 4, 1, -36)
MenuUserBadge.BackgroundColor3 = UI_COLORS.CardBg
MenuUserBadge.BorderSizePixel = 0
MenuUserBadge.ZIndex = 14
Instance.new("UICorner", MenuUserBadge).CornerRadius = UDim.new(0, 8)
local mBadgeSt = Instance.new("UIStroke", MenuUserBadge)
mBadgeSt.Color = UI_COLORS.Line; mBadgeSt.Thickness = 1

local mBadgeName = Instance.new("TextLabel", MenuUserBadge)
mBadgeName.Size = UDim2.new(1, -34, 1, 0)
mBadgeName.Position = UDim2.new(0, 7, 0, 0)
mBadgeName.BackgroundTransparency = 1
mBadgeName.Text = LocalPlayer.DisplayName or LocalPlayer.Name or "Player"
mBadgeName.TextColor3 = UI_COLORS.TextWhite
mBadgeName.Font = Enum.Font.GothamBold
mBadgeName.TextSize = 10
mBadgeName.TextXAlignment = Enum.TextXAlignment.Left
mBadgeName.TextTruncate = Enum.TextTruncate.AtEnd
mBadgeName.ZIndex = 15

local mBadgeAvatar = Instance.new("ImageLabel", MenuUserBadge)
mBadgeAvatar.Size = UDim2.new(0, 22, 0, 22)
mBadgeAvatar.Position = UDim2.new(1, -26, 0.5, -11)
mBadgeAvatar.BackgroundColor3 = UI_COLORS.PaneBg
mBadgeAvatar.BorderSizePixel = 0
mBadgeAvatar.ZIndex = 15
Instance.new("UICorner", mBadgeAvatar).CornerRadius = UDim.new(1, 0)
local mAvSt = Instance.new("UIStroke", mBadgeAvatar)
mAvSt.Color = UI_COLORS.LineBright; mAvSt.Thickness = 1

task.spawn(function()
    pcall(function()
        local content, isReady = Players:GetUserThumbnailAsync(
            LocalPlayer.UserId,
            Enum.ThumbnailType.HeadShot,
            Enum.ThumbnailSize.Size100x100
        )
        if isReady and content and mBadgeAvatar and mBadgeAvatar.Parent then
            mBadgeAvatar.Image = content
        end
    end)
end)

local ContentPane = Instance.new("Frame", BodyWrap)
ContentPane.Size = UDim2.new(1, -142, 1, 0)
ContentPane.Position = UDim2.new(0, 142, 0, 0)
ContentPane.BackgroundColor3 = UI_COLORS.PaneBg
ContentPane.BorderSizePixel = 0
ContentPane.ZIndex = 12
Instance.new("UICorner", ContentPane).CornerRadius = UDim.new(0, 10)
local paneSt = Instance.new("UIStroke", ContentPane)
paneSt.Color = UI_COLORS.Line; paneSt.Thickness = 1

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
local ToggleHandlers = {}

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
    navBtn.Size = UDim2.new(1, 0, 0, 30)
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

local function setToggleState(key, newVal, fireCallback)
    local target = (newVal == true)
    for _, entry in ipairs(ToggleSyncCallbacks) do
        if entry.key == key then
            entry.fn(target)
        end
    end
    if fireCallback and ToggleHandlers[key] then
        pcall(ToggleHandlers[key], target)
    end
end

local function addToggleCard(parent, titleKey, descKey, iconKind, initialVal, onToggle)
    if onToggle then
        ToggleHandlers[titleKey] = onToggle
    end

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

    table.insert(ToggleSyncCallbacks, {
        key = titleKey,
        fn = function(newVal)
            active = (newVal == true)
            paintSwitch(false)
        end,
    })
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

local applySavedConfigByName = nil
local cycleSavedConfig = nil
local syncHotkeyButtons = nil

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

    local lastAppliedConfig = nil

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
        lastAppliedConfig = cfgName
        State.Lang = cfgData.Lang or State.Lang
        State.FovEnabled = (cfgData.FovEnabled == true)
        State.FovValue = tonumber(cfgData.FovValue) or State.FovValue
        State.HitboxEnabled = (cfgData.HitboxEnabled == true)
        State.HitboxSize = math.clamp(tonumber(cfgData.HitboxSize) or State.HitboxSize, 2, 500)
        State.HitboxAlpha = tonumber(cfgData.HitboxAlpha) or State.HitboxAlpha
        State.HitboxColor = tableToColor(cfgData.HitboxColor, State.HitboxColor)
        State.EspEnabled = (cfgData.EspEnabled == true)
        State.EspShowName = (cfgData.EspShowName == true)
        State.EspShowDist = (cfgData.EspShowDist == true)
        State.EspShowHp = (cfgData.EspShowHp == true)
        State.BoxEnabled = (cfgData.BoxEnabled == true)
        State.SkeletonEnabled = (cfgData.SkeletonEnabled == true)
        State.ArrowsEnabled = (cfgData.ArrowsEnabled == true)
        State.EspDistance = tonumber(cfgData.EspDistance) or State.EspDistance
        State.EspThickness = tonumber(cfgData.EspThickness) or State.EspThickness
        State.AntiTeleport = (cfgData.AntiTeleport == true)
        State.NoclipEnabled = (cfgData.NoclipEnabled == true)
        State.SmoothSprint = (cfgData.SmoothSprint == true)
        State.SpeedEnabled = (cfgData.SpeedEnabled == true)
        State.SpeedValue = tonumber(cfgData.SpeedValue) or State.SpeedValue
        State.JumpEnabled = (cfgData.JumpEnabled == true)
        State.JumpValue = tonumber(cfgData.JumpValue) or State.JumpValue
        State.AutoJump = (cfgData.AutoJump == true)
        State.HkEsp = (cfgData.HkEsp == true)
        State.HkArrows = (cfgData.HkArrows == true)
        State.HkHitbox = (cfgData.HkHitbox == true)
        State.HkAntiTp = (cfgData.HkAntiTp == true)
        State.HkNoclip = (cfgData.HkNoclip == true)
        State.HkSpeed = (cfgData.HkSpeed == true)
        State.HkJump = (cfgData.HkJump == true)
        State.HkConfig = (cfgData.HkConfig == true)
        State.HkFov = (cfgData.HkFov == true)
        State.HkEspName = (cfgData.HkEspName == true)
        State.HkEspDist = (cfgData.HkEspDist == true)
        State.HkEspHp = (cfgData.HkEspHp == true)
        State.HkBox = (cfgData.HkBox == true)
        State.HkSkel = (cfgData.HkSkel == true)
        State.HkSprint = (cfgData.HkSprint == true)
        State.HkAutoJump = (cfgData.HkAutoJump == true)
        if type(cfgData.HotkeyPositions) == "table" then
            State.HotkeyPositions = {}
            for k, p in pairs(cfgData.HotkeyPositions) do
                if type(p) == "table" and #p >= 4 then
                    State.HotkeyPositions[k] = { p[1], p[2], p[3], p[4] }
                end
            end
        end

        local toggleVals = {
            fovToggle = State.FovEnabled,
            hbToggle = State.HitboxEnabled,
            espToggle = State.EspEnabled,
            espNameToggle = State.EspShowName,
            espDistToggle = State.EspShowDist,
            espHpToggle = State.EspShowHp,
            boxToggle = State.BoxEnabled,
            skelToggle = State.SkeletonEnabled,
            arrowToggle = State.ArrowsEnabled,
            antiTpToggle = State.AntiTeleport,
            noclipToggle = State.NoclipEnabled,
            sprintToggle = State.SmoothSprint,
            spdToggle = State.SpeedEnabled,
            jmpToggle = State.JumpEnabled,
            autoJumpToggle = State.AutoJump,
            hkEsp = State.HkEsp,
            hkArrows = State.HkArrows,
            hkHitbox = State.HkHitbox,
            hkAntiTp = State.HkAntiTp,
            hkNoclip = State.HkNoclip,
            hkSpeed = State.HkSpeed,
            hkJump = State.HkJump,
            hkConfig = State.HkConfig,
            hkFov = State.HkFov,
            hkEspName = State.HkEspName,
            hkEspDist = State.HkEspDist,
            hkEspHp = State.HkEspHp,
            hkBox = State.HkBox,
            hkSkel = State.HkSkel,
            hkSprint = State.HkSprint,
            hkJumpBoost = State.HkAutoJump,
        }
        for _, entry in ipairs(ToggleSyncCallbacks) do
            if toggleVals[entry.key] ~= nil then
                entry.fn(toggleVals[entry.key])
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
        if syncHotkeyButtons then
            pcall(syncHotkeyButtons)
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

    cycleSavedConfig = function()
        local names = {}
        for k in pairs(getgenv().CoconutMVSD_ConfigStore.Configs) do
            table.insert(names, k)
        end
        table.sort(names)
        if #names == 0 then return nil end

        local nextIdx = 1
        if lastAppliedConfig then
            for idx, n in ipairs(names) do
                if n == lastAppliedConfig then
                    nextIdx = (idx % #names) + 1
                    break
                end
            end
        end
        local chosen = names[nextIdx]
        applySavedConfigByName(chosen)
        return chosen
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

-- Экранные горячие кнопки: без обводки текста, со значком раздела перед текстом и полноценным вызовом колбэков
local HotkeyButtons = {}

local function createScreenHotkeyButton(id, shortLabel, sectionIconKind, stateKey, toggleStateName, defaultPos, isCycleConfig)
    local btn = Instance.new("TextButton")
    btn.Name = "ScreenHK_" .. id
    btn.Size = UDim2.new(0, 114, 0, 32)
    btn.Position = defaultPos
    btn.BackgroundColor3 = UI_COLORS.WinBg
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Visible = false
    btn.ZIndex = 50
    btn.Parent = ScreenGui
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    local st = Instance.new("UIStroke", btn)
    st.Color = UI_COLORS.Line; st.Thickness = 1.2

    local secIcon = Instance.new("Frame", btn)
    secIcon.Size = UDim2.new(0, 18, 0, 18)
    secIcon.Position = UDim2.new(0, 8, 0.5, -9)
    secIcon.BackgroundTransparency = 1
    secIcon.ZIndex = 51

    local hkLbl = Instance.new("TextLabel", btn)
    hkLbl.Size = UDim2.new(1, -32, 1, 0)
    hkLbl.Position = UDim2.new(0, 29, 0, 0)
    hkLbl.BackgroundTransparency = 1
    hkLbl.Text = shortLabel
    hkLbl.Font = Enum.Font.GothamBold
    hkLbl.TextSize = 10
    hkLbl.TextXAlignment = Enum.TextXAlignment.Left
    hkLbl.TextTruncate = Enum.TextTruncate.AtEnd
    hkLbl.ZIndex = 51

    local function paint()
        btn.Visible = (State[stateKey] == true)
        local posArr = State.HotkeyPositions and State.HotkeyPositions[id]
        if type(posArr) == "table" and #posArr >= 4 then
            btn.Position = UDim2.new(posArr[1], posArr[2], posArr[3], posArr[4])
        end
        if isCycleConfig then
            btn.BackgroundColor3 = UI_COLORS.CardOn
            hkLbl.TextColor3 = UI_COLORS.TextWhite
            st.Color = UI_COLORS.LineBright
            renderIcon(secIcon, sectionIconKind, UI_COLORS.TextWhite)
            return
        end
        local isOn = (State[toggleStateName] == true)
        btn.BackgroundColor3 = isOn and UI_COLORS.PillOn or UI_COLORS.WinBg
        hkLbl.TextColor3 = isOn and UI_COLORS.TextDark or UI_COLORS.TextGray
        st.Color = isOn and UI_COLORS.LineBright or UI_COLORS.Line
        renderIcon(secIcon, sectionIconKind, isOn and UI_COLORS.TextDark or UI_COLORS.TextWhite)
    end

    local drag, moved, sPos, wPos
    track(btn.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            drag = true; moved = false; sPos = inp.Position; wPos = btn.Position
            inp.Changed:Connect(function()
                if inp.UserInputState == Enum.UserInputState.End then
                    drag = false
                    if moved then
                        State.HotkeyPositions = State.HotkeyPositions or {}
                        local p = btn.Position
                        State.HotkeyPositions[id] = { p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset }
                    end
                end
            end)
        end
    end))
    track(UserInputService.InputChanged:Connect(function(inp)
        if drag and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local d = inp.Position - sPos
            if d.Magnitude > 6 then moved = true end
            btn.Position = UDim2.new(wPos.X.Scale, wPos.X.Offset + d.X, wPos.Y.Scale, wPos.Y.Offset + d.Y)
        end
    end))
    track(btn.MouseButton1Click:Connect(function()
        if not moved then
            if isCycleConfig then
                if cycleSavedConfig then
                    local chosen = cycleSavedConfig()
                    if chosen then
                        hkLbl.Text = "CFG: " .. chosen
                        task.delay(1.4, function()
                            if hkLbl and hkLbl.Parent then
                                hkLbl.Text = shortLabel
                            end
                        end)
                    end
                end
                paint()
                return
            end

            local nextVal = not (State[toggleStateName] == true)
            State[toggleStateName] = nextVal
            setToggleState(toggleStateName, nextVal, true)
            paint()
        end
    end))

    table.insert(HotkeyButtons, { btn = btn, paint = paint })
    paint()
end

syncHotkeyButtons = function()
    for _, hk in ipairs(HotkeyButtons) do
        pcall(hk.paint)
    end
end

local aimPage, openAimTab = createTab("AimCam", "tabAim", "aim")
local hitboxPage = createTab("Hitboxes", "tabHitbox", "hitbox")
local visualPage = createTab("VisualESP", "tabVisual", "visual")
local movePage = createTab("Movement", "tabMove", "move")
local hotkeysPage = createTab("Hotkeys", "tabHotkeys", "hotkeys")
local configPage = createTab("Config", "tabConfig", "config")

-- Aim & Cam
addToggleCard(aimPage, "fovToggle", "fovDesc", "aim", State.FovEnabled, function(v)
    State.FovEnabled = v
    applyMovementAndFov(0.016)
end)
addSliderCard(aimPage, "fovSlider", 40, 130, State.FovValue, 1, "fov", function(val)
    State.FovValue = val
    applyMovementAndFov(0.016)
end)

-- Hitboxes
addToggleCard(hitboxPage, "hbToggle", "hbDesc", "hitbox", State.HitboxEnabled, function(v)
    State.HitboxEnabled = v
    pcall(updateBoxes)
    pcall(syncHotkeyButtons)
end)
addSliderCard(hitboxPage, "hbSize", 2, 500, State.HitboxSize, 1, "studs", function(val)
    State.HitboxSize = val
    pcall(updateBoxes)
end)
addSliderCard(hitboxPage, "hbAlpha", 0, 0.98, State.HitboxAlpha, 0.02, "", function(val)
    State.HitboxAlpha = val
    pcall(updateBoxes)
end)


-- Visual ESP + 3D-боксы + Стрелки у центра экрана
local espToggles = {
    { "espToggle", "espDesc", "EspEnabled" },
    { "espNameToggle", "espNameDesc", "EspShowName" },
    { "espDistToggle", "espDistDesc", "EspShowDist" },
    { "espHpToggle", "espHpDesc", "EspShowHp" },
    { "boxToggle", "boxDesc", "BoxEnabled" },
    { "skelToggle", "skelDesc", "SkeletonEnabled" },
    { "arrowToggle", "arrowDesc", "ArrowsEnabled" },
}
for _, def in ipairs(espToggles) do
    addToggleCard(visualPage, def[1], def[2], "visual", State[def[3]], function(v)
        State[def[3]] = v
        pcall(updateCustomEsp)
        pcall(syncHotkeyButtons)
    end)
end
addSliderCard(visualPage, "espDistSlider", 10, 1000, State.EspDistance, 10, "m", function(val)
    State.EspDistance = val
    pcall(updateCustomEsp)
end)
addSliderCard(visualPage, "espThickSlider", 1, 5, State.EspThickness, 0.5, "px", function(val)
    State.EspThickness = val
    pcall(updateCustomEsp)
end)

-- Movement
addToggleCard(movePage, "antiTpToggle", "antiTpDesc", "move", State.AntiTeleport, function(v)
    State.AntiTeleport = v
    local hrp = getRoot(getChar(LocalPlayer))
    if hrp then
        lastSafeCFrame = hrp.CFrame
        lastSafeClock = os.clock()
    end
    pcall(syncHotkeyButtons)
end)
addToggleCard(movePage, "noclipToggle", "noclipDesc", "move", State.NoclipEnabled, function(v)
    State.NoclipEnabled = v
    pcall(updateNoclip)
    pcall(syncHotkeyButtons)
end)
addToggleCard(movePage, "sprintToggle", "sprintDesc", "move", State.SmoothSprint, function(v)
    State.SmoothSprint = v
    applyMovementAndFov(0.016)
end)
addToggleCard(movePage, "spdToggle", "spdDesc", "move", State.SpeedEnabled, function(v)
    State.SpeedEnabled = v
    applyMovementAndFov(0.016)
    pcall(syncHotkeyButtons)
end)
addSliderCard(movePage, "spdSlider", 0, 100, State.SpeedValue, 1, "ws", function(val)
    State.SpeedValue = val
    applyMovementAndFov(0.016)
end)
addToggleCard(movePage, "jmpToggle", "jmpDesc", "move", State.JumpEnabled, function(v)
    State.JumpEnabled = v
    applyMovementAndFov(0.016)
    pcall(syncHotkeyButtons)
end)
addSliderCard(movePage, "jmpSlider", 0, 300, State.JumpValue, 5, "jp", function(val)
    State.JumpValue = val
    applyMovementAndFov(0.016)
end)
addToggleCard(movePage, "autoJumpToggle", "autoJumpDesc", "move", State.AutoJump, function(v)
    State.AutoJump = v
end)

-- Hotkeys (настройка экранных кнопок включения функций + смена конфига)
local hkDefs = {
    { "hkFov", "hkDesc", "HkFov", "FOV", "aim", "fovToggle", UDim2.new(0.03, 0, 0.25, 0), false },
    { "hkEsp", "hkDesc", "HkEsp", "ESP", "visual", "espToggle", UDim2.new(0.03, 0, 0.30, 0), false },
    { "hkEspName", "hkDesc", "HkEspName", "NAME", "visual", "espNameToggle", UDim2.new(0.03, 0, 0.35, 0), false },
    { "hkEspDist", "hkDesc", "HkEspDist", "DIST", "visual", "espDistToggle", UDim2.new(0.03, 0, 0.40, 0), false },
    { "hkEspHp", "hkDesc", "HkEspHp", "RELOAD", "visual", "espHpToggle", UDim2.new(0.03, 0, 0.45, 0), false },
    { "hkBox", "hkDesc", "HkBox", "3D BOX", "visual", "boxToggle", UDim2.new(0.03, 0, 0.50, 0), false },
    { "hkSkel", "hkDesc", "HkSkel", "SKELETON", "visual", "skelToggle", UDim2.new(0.03, 0, 0.55, 0), false },
    { "hkArrows", "hkDesc", "HkArrows", "ARROWS", "visual", "arrowToggle", UDim2.new(0.03, 0, 0.60, 0), false },
    { "hkHitbox", "hkDesc", "HkHitbox", "HITBOX", "hitbox", "hbToggle", UDim2.new(0.03, 0, 0.65, 0), false },
    { "hkAntiTp", "hkDesc", "HkAntiTp", "ANTI-TP", "move", "antiTpToggle", UDim2.new(0.03, 0, 0.75, 0), false },
    { "hkNoclip", "hkDesc", "HkNoclip", "NOCLIP", "move", "noclipToggle", UDim2.new(0.03, 0, 0.80, 0), false },
    { "hkSprint", "hkDesc", "HkSprint", "SPRINT", "move", "sprintToggle", UDim2.new(0.03, 0, 0.85, 0), false },
    { "hkSpeed", "hkDesc", "HkSpeed", "SPEED", "move", "spdToggle", UDim2.new(0.18, 0, 0.35, 0), false },
    { "hkJump", "hkDesc", "HkJump", "JUMP", "move", "jmpToggle", UDim2.new(0.18, 0, 0.42, 0), false },
    { "hkJumpBoost", "hkDesc", "HkAutoJump", "AUTO JMP", "move", "autoJumpToggle", UDim2.new(0.18, 0, 0.49, 0), false },
    { "hkConfig", "hkDesc", "HkConfig", "CONFIG", "config", nil, UDim2.new(0.18, 0, 0.56, 0), true },
}

for _, def in ipairs(hkDefs) do
    addToggleCard(hotkeysPage, def[1], def[2], "hotkeys", State[def[3]], function(v)
        State[def[3]] = v
        pcall(syncHotkeyButtons)
    end)
    createScreenHotkeyButton(def[1], def[4], def[5], def[3], def[6], def[7], def[8])
end

-- Config
addLangCard(configPage)
addConfigManagerCard(configPage)

openAimTab()

if getgenv().CoconutMVSD_ConfigStore.AutoLoadName and applySavedConfigByName then
    task.defer(function()
        pcall(applySavedConfigByName, getgenv().CoconutMVSD_ConfigStore.AutoLoadName)
    end)
end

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
    State.AntiTeleport = false
    State.SmoothSprint = false
    State.SpeedEnabled = false
    State.JumpEnabled = false
    State.AutoJump = false
    State.FovEnabled = false
    State.EspEnabled = false
    State.ArrowsEnabled = false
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
    pcall(updateAntiTeleport, dt)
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
    local arr = ArrowItems[plr.Name]
    if arr then
        pcall(function() arr:Destroy() end)
        ArrowItems[plr.Name] = nil
    end
end))

pcall(updateCustomEsp)
