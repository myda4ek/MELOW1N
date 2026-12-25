-- FAST ROB | common Roblox UI helpers
local U = {}
local translations = {
    ["Home"] = "Главная",
    ["Combat"] = "Бой",
    ["Rage"] = "Движение",
    ["Redux"] = "Редукс",
    ["Visuals"] = "Визуалы",
    ["World"] = "Мир",
    ["Config"] = "Профили",
    ["Settings"] = "Настройки",
    ["NAVIGATION"] = "РАЗДЕЛЫ",
    ["PURPLE EDITION"] = "ИНТЕРФЕЙС",
    ["MELON X  /  CONTROL CENTER"] = "MELON X  /  ПАНЕЛЬ УПРАВЛЕНИЯ",
    ["Search settings"] = "Поиск настроек",
    ["Search all settings"] = "Поиск по всем настройкам",
    ["GLOBAL SEARCH"] = "ГЛОБАЛЬНЫЙ ПОИСК",
    ["No matches across pages"] = "Во всех разделах ничего не найдено",
    ["No matching settings"] = "Ничего не найдено",
    ["Customize"] = "Оформление",
    ["Back to Home"] = "На главную",
    ["Quiet mode   •   On"] = "Тихий режим включён",
    ["Quiet mode   •   Off"] = "Тихий режим выключен",
    ["APPEARANCE"] = "ОФОРМЛЕНИЕ",
    ["MENU AND DISPLAY"] = "МЕНЮ И ЭКРАН",
    ["Accent"] = "Акцент",
    ["UI scale"] = "Масштаб",
    ["Transparency (%)"] = "Прозрачность (%)",
    ["Reset appearance"] = "Сброс оформления",
    ["THEMES"] = "ТЕМЫ",
    ["SESSION TIME"] = "ВРЕМЯ В ИГРЕ",
    ["FRAME RATE  /  30 SEC"] = "ЧАСТОТА КАДРОВ  /  30 С",
    ["NETWORK"] = "ПИНГ",
    ["KEYBINDS"] = "КЛАВИШИ",
    ["RECENT SEARCHES"] = "НЕДАВНИЕ ЗАПРОСЫ",
    ["No searches this session"] = "Вы ещё ничего не искали",
    ["INTERFACE"] = "ИНТЕРФЕЙС",
    ["CLIENT APPEARANCE"] = "ОФОРМЛЕНИЕ МЕНЮ",
    ["Accent color"] = "Цвет акцента",
    ["Notifications"] = "Уведомления",
    ["Menu visibility key"] = "Клавиша меню",
    ["CLIENT CONTROL"] = "УПРАВЛЕНИЕ",
    ["SESSION MANAGEMENT"] = "ТЕКУЩИЙ СЕАНС",
    ["Shutdown Melon X"] = "Выключить Melon X",
    ["RESET"] = "СБРОС",
    ["EXIT"] = "ВЫХОД",
    ["PLAY"] = "ТЕСТ",
    ["SHOW"] = "ПОКАЗАТЬ",
    ["HIDE"] = "СКРЫТЬ",
    ["SCAN"] = "НАЙТИ",
    ["APPLY"] = "ПРИМЕНИТЬ",
    ["SAVE"] = "СОХР.",
    ["LOAD"] = "ОТКРЫТЬ",
    ["DELETE"] = "УДАЛИТЬ",
    ["SKYBOX & SNOW"] = "НЕБО И СНЕГ",
    ["LOCAL WEATHER"] = "ПОГОДА НА ВАШЕМ ЭКРАНЕ",
    ["Skybox"] = "Небо",
    ["Snow"] = "Снег",
    ["Gentle wind"] = "Лёгкий ветер",
    ["Snow intensity"] = "Интенсивность снега",
    ["Restore weather"] = "Вернуть погоду",
    ["Original"] = "Исходное",
    ["Glacier"] = "Ледник",
    ["Sunset"] = "Закат",
    ["Midnight"] = "Полночь",
    ["CAMERA & ENVIRONMENT"] = "КАМЕРА И МИР",
    ["LIVE CAMERA FOV"] = "УГОЛ ОБЗОРА",
    ["Enable custom camera FOV"] = "Свой угол обзора",
    ["Camera FOV"] = "Угол обзора",
    ["Apply camera FOV now"] = "Применить угол обзора",
    ["Fullbright preference"] = "Яркое освещение",
    ["Remove fog preference"] = "Скрыть туман",
    ["MOVEMENT PRESET"] = "ДВИЖЕНИЕ",
    ["SAVED VALUES ONLY"] = "ТОЛЬКО СОХРАНЕНИЕ ЗНАЧЕНИЙ",
    ["Custom speed preference"] = "Своя скорость",
    ["Walk speed value"] = "Скорость ходьбы",
    ["Custom jump preference"] = "Свой прыжок",
    ["Jump power value"] = "Сила прыжка",
    ["FPS BOOST"] = "УСКОРЕНИЕ FPS",
    ["REVERSIBLE GRAPHICS OPTIMIZATION"] = "ОПТИМИЗАЦИЯ ГРАФИКИ",
    ["Enable FPS Boost"] = "Включить FPS Boost",
    ["Boost mode"] = "Режим оптимизации",
    ["Restore game graphics"] = "Вернуть графику игры",
    ["Light"] = "Лёгкий",
    ["Balanced"] = "Сбалансированный",
    ["Maximum"] = "Максимальный",
    ["RESTORE"] = "ВЕРНУТЬ",
    ["REDUX VISUALS"] = "ЭФФЕКТЫ REDUX",
    ["CLIENT-SIDE COLOR GRADING"] = "ВИЗУАЛЬНАЯ ЦВЕТОКОРРЕКЦИЯ",
    ["Enable Redux"] = "Включить Redux",
    ["Visual style"] = "Стиль эффектов",
    ["Effect strength"] = "Сила эффектов",
    ["EXTRA EFFECTS"] = "ДОПОЛНИТЕЛЬНЫЕ ЭФФЕКТЫ",
    ["BLOOM AND LIGHT"] = "СВЕЧЕНИЕ И СВЕТ",
    ["Soft bloom"] = "Мягкое свечение",
    ["Sun rays"] = "Солнечные лучи",
    ["Reset Redux"] = "Сбросить Redux",
    ["Clean"] = "Чистый",
    ["Vibrant"] = "Насыщенный",
    ["Cinematic"] = "Кино",
    ["Noir"] = "Нуар",
    ["Frost"] = "Мороз",
    ["Sunset"] = "Закат",
    ["BULLET TRACERS"] = "СЛЕДЫ ВЫСТРЕЛОВ",
    ["LOCAL EFFECTS"] = "ЛОКАЛЬНЫЕ ЭФФЕКТЫ",
    ["My shots"] = "Мои выстрелы",
    ["My color"] = "Мой цвет",
    ["Enemy shots"] = "Выстрелы врагов",
    ["Enemy color"] = "Цвет врагов",
    ["Trail time (s)"] = "Длительность следа (с)",
    ["Hit rings"] = "Кольца попаданий",
    ["Ring color"] = "Цвет колец",
    ["Ring time (s)"] = "Длительность колец (с)",
    ["Preview colors"] = "Проверить цвета",
    ["Theme"] = "Из темы",
    ["RED"] = "Красный",
    ["GOLD"] = "Золотой",
    ["ICE"] = "Ледяной",
    ["MINT"] = "Мятный",
    ["PINK"] = "Розовый",
    ["PURPLE"] = "Фиолетовый",
    ["CYAN"] = "Голубой",
    ["PLAYER ESP"] = "ИГРОКИ",
    ["CLIENT-SIDE PLAYER VISUALS"] = "ОТОБРАЖЕНИЕ ИГРОКОВ",
    ["Enable player ESP"] = "Подсветка игроков",
    ["Bounding boxes"] = "Рамки",
    ["Player names"] = "Имена игроков",
    ["Player dollar amount"] = "Деньги игроков",
    ["Distance"] = "Расстояние",
    ["Health bar"] = "Полоса здоровья",
    ["Chams / through-wall highlight"] = "Подсветка сквозь стены",
    ["Max distance"] = "Дальность",
    ["SCREEN HUD"] = "ИНТЕРФЕЙС ИГРЫ",
    ["LOCAL DISPLAY ELEMENTS"] = "ЭЛЕМЕНТЫ НА ЭКРАНЕ",
    ["Center crosshair"] = "Прицел в центре",
    ["Crosshair length"] = "Длина прицела",
    ["Crosshair gap"] = "Зазор прицела",
    ["Watermark"] = "Водяной знак",
    ["WALLET DISPLAY"] = "БАЛАНС",
    ["YOUR IN-GAME DOLLAR BALANCE"] = "ДЕНЬГИ В ИГРЕ",
    ["Dollar counter"] = "Счётчик денег",
    ["Rescan money source"] = "Обновить баланс",
    ["PREVIEW"] = "ПРОСМОТР",
    ["LOCAL HUD"] = "ИНТЕРФЕЙС",
    ["Show crosshair"] = "Показать прицел",
    ["Hide crosshair"] = "Скрыть прицел",
    ["CONFIGURATION FILES"] = "ПРОФИЛИ",
    ["SAVE / LOAD NAMED PROFILES"] = "СОХРАНЕНИЕ И ЗАГРУЗКА",
    ["Config name"] = "Название профиля",
    ["Save current config"] = "Сохранить профиль",
    ["Load config"] = "Загрузить профиль",
    ["Delete named config"] = "Удалить профиль",
    ["AUTOMATIC SAVE"] = "АВТОСОХРАНЕНИЕ",
    ["LAST SETTINGS RESTORE ON NEXT START"] = "ВОССТАНОВЛЕНИЕ ПРИ ЗАПУСКЕ",
    ["Save last settings now"] = "Сохранить настройки",
    ["Load last settings"] = "Загрузить настройки",
    ["Reset all settings"] = "Сбросить все настройки",
    ["AIMBOT"] = "НАВЕДЕНИЕ",
    ["HOLD YOUR KEY TO TRACK A TARGET"] = "УДЕРЖИВАЙТЕ КЛАВИШУ",
    ["Enable aimbot"] = "Автонаведение",
    ["Sticky target"] = "Удерживать цель",
    ["Visible check"] = "Проверка видимости",
    ["FOV circle"] = "Круг обзора",
    ["Aim FOV"] = "Радиус наведения",
    ["Smoothness"] = "Плавность",
    ["Aim part"] = "Часть тела",
    ["Aim key"] = "Клавиша наведения",
    ["CONTROL"] = "УПРАВЛЕНИЕ",
    ["CAMERA AIMBOT"] = "КАМЕРА",
    ["Reset aim settings"] = "Сбросить наведение",
    ["NOCLIP"] = "ПРОХОД СКВОЗЬ СТЕНЫ",
    ["50% WALK SPEED WHILE ACTIVE"] = "ПОЛОВИНА СКОРОСТИ ХОДЬБЫ",
    ["Enable noclip"] = "Проход сквозь стены",
    ["Noclip toggle key"] = "Клавиша прохода",
    ["FLY"] = "ПОЛЁТ",
    ["WASD / SPACE UP / LEFT CTRL DOWN"] = "WASD / ПРОБЕЛ ВВЕРХ / CTRL ВНИЗ",
    ["Enable fly"] = "Включить полёт",
    ["Fly toggle key"] = "Клавиша полёта",
    ["Flight speed"] = "Скорость полёта",
    ["HOME"] = "ГЛАВНАЯ",
    ["COMBAT"] = "БОЙ",
    ["RAGE"] = "ДВИЖЕНИЕ",
    ["REDUX"] = "РЕДУКС",
    ["VISUALS"] = "ВИЗУАЛЫ",
    ["WORLD"] = "МИР",
    ["CONFIG"] = "ПРОФИЛИ",
    ["SETTINGS"] = "НАСТРОЙКИ",
}
local bindings = setmetatable({}, {__mode="k"})
local russian = false
function U.T(value)
    return russian and translations[value] or value
end
function U.SetLanguage(language)
    russian = language == "RU"
    for object,source in pairs(bindings) do
        if object.Parent then object.Text = U.T(source) end
    end
end
function U.Fold(str)
    local s = str:lower():gsub("\208[\144-\175]",function(pair)
        return utf8.char(utf8.codepoint(pair)+32)
    end)
    return (s:gsub("Ё","ё"))
end
function U.SearchTerms(label)
    return U.Fold(label.." "..(translations[label] or ""))
end

-- Smooth native Nunito typography. Leave the original font as a fallback.
local function nunito(weight)
    local ok, face = pcall(Font.new, "rbxasset://fonts/families/Nunito.json", weight, Enum.FontStyle.Normal)
    return ok and face or nil
end
local nunitoMedium = nunito(Enum.FontWeight.Medium)
local nunitoBold = nunito(Enum.FontWeight.Bold)

function U.New(className, parent, props)
    local object = Instance.new(className)
    for key, value in pairs(props or {}) do
        object[key] = value
    end
    if (className=="TextLabel" or className=="TextButton") and translations[object.Text] then
        bindings[object] = object.Text
        object.Text = U.T(object.Text)
        object.TextTruncate = Enum.TextTruncate.AtEnd
        object.TextWrapped = true
        object.Font = props.Font == Enum.Font.GothamBold and Enum.Font.SourceSansBold or Enum.Font.SourceSansSemibold
    end
    if className == "TextLabel" or className == "TextButton" or className == "TextBox" then
        local requested = props and props.Font
        local bold = requested == Enum.Font.GothamBold or requested == Enum.Font.SourceSansBold
            or requested == Enum.Font.GothamBlack
        local face = bold and nunitoBold or nunitoMedium
        if face then object.FontFace = face end
    end
    object.Parent = parent
    return object
end

function U.Corner(parent, radius)
    return U.New("UICorner", parent, {
        CornerRadius = UDim.new(0, radius or 8),
    })
end

function U.Stroke(parent, color, transparency, thickness)
    return U.New("UIStroke", parent, {
        Color = color,
        Transparency = transparency or 0,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
end

function U.Label(parent, props)
    props = props or {}
    props.BackgroundTransparency = 1
    props.BorderSizePixel = 0
    props.Font = props.Font or Enum.Font.Gotham
    props.TextColor3 = props.TextColor3 or Color3.new(1, 1, 1)
    props.TextSize = props.TextSize or 12
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    props.TextYAlignment = props.TextYAlignment or Enum.TextYAlignment.Center
    return U.New("TextLabel", parent, props)
end

function U.Button(parent, props)
    props = props or {}
    props.BorderSizePixel = 0
    props.AutoButtonColor = false
    props.Font = props.Font or Enum.Font.Gotham
    props.TextColor3 = props.TextColor3 or Color3.new(1, 1, 1)
    props.TextSize = props.TextSize or 12
    return U.New("TextButton", parent, props)
end

function U.Tween(service, object, duration, props, style)
    if not object or not object.Parent then return end
    local info = TweenInfo.new(
        duration or 0.2,
        style or Enum.EasingStyle.Quart,
        Enum.EasingDirection.Out
    )
    local tween = service:Create(object, info, props)
    tween:Play()
    return tween
end

function U.Gradient(parent, colorA, colorB, rotation)
    return U.New("UIGradient", parent, {
        Color = ColorSequence.new(colorA, colorB),
        Rotation = rotation or 0,
    })
end

return U
