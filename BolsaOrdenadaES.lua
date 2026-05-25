local ADDON = "BolsaOrdenadaES"

local DB
local frame
local buttons = {}
local items = {}
local filterButtons = {}
local bindChecks = {}
local bagStats = { total = 0, free = 0, used = 0 }
local bagDetails = {}
local UpdateView
local originalBagFunctions = {}
local replacementInstalled = false

-- Locale helpers / Ayudantes de idioma
-- The addon keeps the internal folder/API names stable, but UI text follows the game locale.
-- El addon mantiene nombres internos estables, pero los textos visibles siguen el idioma del juego.
local GAME_LOCALE = (GetLocale and GetLocale()) or "enUS"
local IS_ES = string.sub(GAME_LOCALE, 1, 2) == "es"

local L = {
    title = IS_ES and "Mochila Arcana" or "Arcane Satchel",
    chatPrefix = IS_ES and "[Mochila Arcana]" or "[Arcane Satchel]",
    loaded = IS_ES and "Cargado. Usa /bo o asigna una tecla a Mochila Arcana en Atajos de teclado." or "Loaded. Use /bo or bind Arcane Satchel in Key Bindings.",
    updated = IS_ES and "Vista actualizada." or "View updated.",
    replaceOn = IS_ES and "Atajo aplicado: B abre Mochila Arcana. Shift+B queda para abrir todas las bolsas." or "Binding applied: B opens Arcane Satchel. Shift+B remains open all bags.",
    replaceOff = IS_ES and "Reemplazo automatico desactivado." or "Automatic replacement disabled.",
    bindBlocked = IS_ES and "No se pueden cambiar atajos en combate." or "Key bindings cannot be changed in combat.",
    bindFailed = IS_ES and "No se pudieron aplicar los atajos. Configuralos manualmente en Atajos de teclado." or "Could not apply bindings. Set them manually in Key Bindings.",
    bindStatus = IS_ES and "Atajos actuales" or "Current bindings",
    reset = IS_ES and "Posicion reiniciada." or "Position reset.",
    cannotSell = IS_ES and "Ese objeto no se puede vender." or "That item cannot be sold.",
    favoriteAdded = IS_ES and "Agregado a favoritos." or "Added to favorites.",
    favoriteRemoved = IS_ES and "Quitado de favoritos." or "Removed from favorites.",
    favoriteProtected = IS_ES and "Favorito protegido: no se vendera desde Mochila Arcana." or "Protected favorite: Arcane Satchel will not sell it.",
    favorite = IS_ES and "Favorito" or "Favorite",
    search = IS_ES and "Buscar" or "Search",
    update = IS_ES and "Actualizar" or "Refresh",
    deleteDrop = IS_ES and "Soltar para borrar" or "Drop to delete",
    deleteTitle = IS_ES and "Borrar objeto" or "Delete item",
    deleteHelp1 = IS_ES and "Arrastra un item aqui para eliminarlo." or "Drag an item here to delete it.",
    deleteHelp2 = IS_ES and "El juego pedira confirmacion si el objeto lo requiere." or "The game will ask for confirmation if required.",
    bindFilter = IS_ES and "Estado:" or "Bind:",
    bindAll = IS_ES and "Todos" or "All",
    bindBoe = IS_ES and "Liga al equipar" or "BoE",
    bindBound = IS_ES and "Ligados" or "Bound",
    bindUnbound = IS_ES and "No ligados" or "Unbound",
    spaces = IS_ES and "Espacios libres: " or "Free slots: ",
    visible = IS_ES and "visibles" or "visible",
    vendibles = IS_ES and "vendibles" or "sellable",
    bag = IS_ES and "Bolsa" or "Bag",
    libres = IS_ES and "libres" or "free",
    gold = IS_ES and "Oro" or "Gold",
    honor = IS_ES and "Honor" or "Honor",
    bagFallback = IS_ES and "Bolsa " or "Bag ",
    backpack = IS_ES and "Mochila" or "Backpack",
    merchantSell = IS_ES and "Click derecho: vender al mercader" or "Right-click: sell to vendor",
    merchantLocked = IS_ES and "Bloqueado: este objeto no tiene precio de venta" or "Locked: this item has no sell price",
    clickHelp = IS_ES and "Click: tomar | Click derecho: favorito | Shift/Ctrl: funcion normal" or "Click: pick up | Right-click: favorite | Shift/Ctrl: normal action",
    clickHelpOpen = IS_ES and "Click: tomar | Click derecho: abrir/usar | Shift/Ctrl: funcion normal" or "Click: pick up | Right-click: open/use | Shift/Ctrl: normal action",
}

BINDING_HEADER_MOCHILA_ARCANA = L.title
BINDING_NAME_MOCHILA_ARCANA_TOGGLE = L.title

local C = {
    bg = {0.04, 0.035, 0.03, 0.96},
    panel = {0.12, 0.10, 0.08, 0.96},
    border = {0.78, 0.56, 0.18, 1},
    gold = "|cffffcc33",
    red = "|cffb02018",
    gray = "|cffaaaaaa",
}

local FILTERS = {
    { id = "all", label = IS_ES and "Todo" or "All" },
    { id = "purple", label = IS_ES and "Morado" or "Purple" },
    { id = "blue", label = IS_ES and "Azul" or "Blue" },
    { id = "green", label = IS_ES and "Verde" or "Green" },
    { id = "gray", label = IS_ES and "Gris" or "Gray" },
    { id = "food", label = IS_ES and "Comida" or "Food" },
    { id = "quest", label = IS_ES and "Mision" or "Quest" },
    { id = "material", label = IS_ES and "Materiales" or "Materials" },
    { id = "potion", label = IS_ES and "Pociones" or "Potions" },
    { id = "glyph", label = IS_ES and "Glifos" or "Glyphs" },
    { id = "stone", label = IS_ES and "Piedras" or "Stones" },
}

local STONE_IDS = {
    [6948] = true, -- Piedra de hogar
    [6265] = true, -- Fragmento de alma
    [5512] = true, -- Piedra de salud
    [19004] = true, -- Piedra de salud menor antigua/privada si existe en DB
    [19005] = true,
    [19006] = true,
    [19007] = true,
    [19008] = true,
    [19009] = true,
    [19010] = true,
    [19011] = true,
    [19012] = true,
    [19013] = true,
}

local CATEGORY_ORDER = {
    purple = 1,
    blue = 2,
    green = 3,
    quest = 4,
    material = 5,
    potion = 6,
    glyph = 7,
    food = 8,
    stone = 9,
    gray = 10,
    other = 11,
}

local PROFESSION_ORDER = {
    potion = 1,
    glyph = 2,
    herb = 3,
    ore = 4,
    cloth = 5,
    leather = 6,
    enchanting = 7,
    jewel = 8,
    engineering = 9,
    other = 10,
}

local QUALITY_COLORS = {
    [0] = {0.62, 0.62, 0.62, 1},
    [1] = {1, 1, 1, 1},
    [2] = {0.12, 1, 0, 1},
    [3] = {0, 0.44, 0.87, 1},
    [4] = {0.64, 0.21, 0.93, 1},
    [5] = {1, 0.5, 0, 1},
}

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage(C.gold .. L.chatPrefix .. "|r " .. tostring(msg))
end

local function FormatMoneyText(copper)
    copper = tonumber(copper) or 0
    local gold = math.floor(copper / 10000)
    local silver = math.floor((copper - (gold * 10000)) / 100)
    local copperOnly = copper % 100
    return string.format("|cffffd700%dg|r |cffc7c7cf%ds|r |cffeda55f%dc|r", gold, silver, copperOnly)
end

local function GetHonorText()
    local honor = 0
    if GetHonorCurrency then
        honor = GetHonorCurrency() or 0
    elseif GetCurrencyInfo then
        local _, amount = GetCurrencyInfo(392)
        honor = amount or 0
    end
    return tostring(honor)
end

local function UpdateWallet()
    if not frame or not frame.wallet then return end
    frame.wallet:SetText(L.gold .. ": " .. FormatMoneyText(GetMoney()) .. "   " .. L.honor .. ": |cff66ccff" .. GetHonorText() .. "|r")
end

local function UpdateBagDetails()
    if not frame or not frame.bagDetails then return end
    local parts = {}
    for _, info in ipairs(bagDetails) do
        if info.total and info.total > 0 then
            table.insert(parts, string.format("B%d %d/%d", info.bag, info.free, info.total))
        end
    end
    frame.bagDetails:SetText(L.spaces .. table.concat(parts, "  "))
end

local function UpdateDeleteMode()
    if not frame or not frame.deleteZone or not frame.deleteToggle then return end
    DB.deleteMode = false
    frame.deleteZone:Hide()
    frame.deleteToggle:Hide()
end

local function MerchantIsOpen()
    return MerchantFrame and MerchantFrame:IsShown()
end

local function FavoriteKey(item)
    if not item or not item.itemId or item.itemId == 0 then return nil end
    return tostring(item.itemId)
end

local function IsFavorite(item)
    local key = FavoriteKey(item)
    return key and DB and DB.favorites and DB.favorites[key]
end

local function ToggleFavorite(item)
    local key = FavoriteKey(item)
    if not key then return end
    DB.favorites = DB.favorites or {}
    if DB.favorites[key] then
        DB.favorites[key] = nil
        Print(L.favoriteRemoved)
    else
        DB.favorites[key] = true
        Print(L.favoriteAdded)
    end
    UpdateView()
end

local function GetBagNameSafe(bag)
    if bag == 0 then return L.backpack end
    local name = GetBagName and GetBagName(bag)
    if name and name ~= "" then return name end
    return L.bagFallback .. bag
end

local function ItemIdFromLink(link)
    if not link then return nil end
    local id = string.match(link, "item:(%d+)")
    if id then return tonumber(id) end
    return nil
end

local function Lower(text)
    if not text then return "" end
    return string.lower(text)
end

local EQUIP_SLOT_LABELS = {
    INVTYPE_HEAD = "cabeza cabezas head casco cascos",
    INVTYPE_NECK = "cuello neck collar",
    INVTYPE_SHOULDER = "hombro hombros shoulder shoulders hombreras",
    INVTYPE_CHEST = "pecho chest torso coraza tunica robe",
    INVTYPE_ROBE = "pecho chest torso tunica robe",
    INVTYPE_WAIST = "cintura waist cinturon",
    INVTYPE_LEGS = "piernas legs pantalones perneras",
    INVTYPE_FEET = "pies feet botas",
    INVTYPE_WRIST = "muneca wrist bracers brazales",
    INVTYPE_HAND = "manos hands guantes",
    INVTYPE_FINGER = "dedo finger anillo",
    INVTYPE_TRINKET = "abalorio trinket",
    INVTYPE_CLOAK = "capa cloak espalda back",
    INVTYPE_WEAPON = "arma weapon mano onehand una mano",
    INVTYPE_2HWEAPON = "arma weapon dos manos twohand two-hand",
    INVTYPE_WEAPONMAINHAND = "arma principal mainhand mano principal",
    INVTYPE_WEAPONOFFHAND = "arma secundaria offhand mano izquierda",
    INVTYPE_HOLDABLE = "sostener offhand held mano izquierda",
    INVTYPE_SHIELD = "escudo shield",
    INVTYPE_RANGED = "distancia ranged arco bow rifle arma distancia",
    INVTYPE_THROWN = "arrojadiza thrown",
    INVTYPE_RANGEDRIGHT = "distancia ranged wand varita arco rifle",
    INVTYPE_RELIC = "reliquia relic idolo idol libram totem sigilo",
    INVTYPE_TABARD = "tabardo tabard",
    INVTYPE_BAG = "bolsa bag mochila",
}

local function IsFood(itemType, itemSubType)
    itemType = Lower(itemType)
    itemSubType = Lower(itemSubType)
    if itemType == "consumible" or itemType == "consumable" then
        if string.find(itemSubType, "comida") or string.find(itemSubType, "bebida") or string.find(itemSubType, "food") or string.find(itemSubType, "drink") then
            return true
        end
    end
    return false
end

local function HasAny(text, ...)
    text = Lower(text)
    for i = 1, select("#", ...) do
        local needle = select(i, ...)
        if needle and needle ~= "" and string.find(text, needle, 1, true) then
            return true
        end
    end
    return false
end

local function TextLooksOpenable(text)
    return HasAny(text,
        "haz clic derecho para abrir",
        "clic derecho para abrir",
        "haz click derecho para abrir",
        "click derecho para abrir",
        "right click to open",
        "right-click to open",
        "uso:",
        "use:"
    )
end

local function AnalyzeTooltipText(text, boe, bound, openable)
    text = Lower(text or "")
    if text == "" then
        return boe, bound, openable
    end

    if HasAny(text, "se liga al equipar", "binds when equipped") then
        boe = true
    elseif HasAny(text, "se liga al recoger", "se liga al usar", "binds when picked up", "binds when used", "ligado", "soulbound") and not HasAny(text, "cuenta", "account") then
        bound = true
    end

    if TextLooksOpenable(text) then
        openable = true
    end

    return boe, bound, openable
end

local function VisibleTooltipHasOpenAction()
    if not GameTooltip or not GameTooltip.NumLines then return false end
    local count = GameTooltip:NumLines() or 0
    for i = 1, count do
        local line = _G["GameTooltipTextLeft" .. i]
        local text = line and line:GetText()
        if text and TextLooksOpenable(text) then
            return true
        end
    end
    return false
end

local function ScanVisibleTooltipFlags()
    if not GameTooltip or not GameTooltip.NumLines then return false, false, false end
    local boe = false
    local bound = false
    local openable = false
    local count = GameTooltip:NumLines() or 0
    for i = 1, count do
        local left = _G["GameTooltipTextLeft" .. i]
        local right = _G["GameTooltipTextRight" .. i]
        boe, bound, openable = AnalyzeTooltipText(left and left:GetText(), boe, bound, openable)
        boe, bound, openable = AnalyzeTooltipText(right and right:GetText(), boe, bound, openable)
    end
    return boe, bound, openable
end

local function SearchTextForItem(item)
    if not item then return "" end
    local slotLabels = EQUIP_SLOT_LABELS[item.equipSlot or ""] or ""
    local subtype = Lower(item.itemSubType or "")
    local specific = ""
    if HasAny(subtype, "cuero", "leather") then specific = specific .. " cuero leather" end
    if HasAny(subtype, "tela", "cloth") then specific = specific .. " tela cloth ropa" end
    if HasAny(subtype, "malla", "mail") then specific = specific .. " malla mail" end
    if HasAny(subtype, "placa", "placas", "plate") then specific = specific .. " placa placas plate" end
    if HasAny(subtype, "maza", "mace") then specific = specific .. " maza mace" end
    if HasAny(subtype, "espada", "sword") then specific = specific .. " espada sword" end
    if HasAny(subtype, "hacha", "axe") then specific = specific .. " hacha axe" end
    if HasAny(subtype, "daga", "dagger") then specific = specific .. " daga dagger" end
    if HasAny(subtype, "baston", "staff") then specific = specific .. " baston staff" end
    return table.concat({
        item.name or "",
        item.itemType or "",
        item.itemSubType or "",
        item.equipSlot or "",
        slotLabels,
        specific,
        item.isBoe and "boe se liga al equipar binds when equipped" or "",
        item.isBound and "ligado soulbound bound" or "",
        item.category or "",
        item.professionGroup or "",
    }, " ")
end

local tooltipScanner

local function GetTooltipScanner()
    if tooltipScanner then return tooltipScanner end
    tooltipScanner = CreateFrame("GameTooltip", "MochilaArcanaTooltipScanner", UIParent, "GameTooltipTemplate")
    tooltipScanner:SetOwner(UIParent, "ANCHOR_NONE")
    return tooltipScanner
end

local function ScanTooltipFlags(bag, slot)
    local scanner = GetTooltipScanner()
    scanner:ClearLines()
    scanner:SetOwner(UIParent, "ANCHOR_NONE")
    scanner:SetBagItem(bag, slot)
    scanner:Show()

    local boe = false
    local bound = false
    local openable = false
    local count = scanner.NumLines and scanner:NumLines() or 30
    if count < 1 then count = 30 end
    for i = 1, count do
        local left = _G["MochilaArcanaTooltipScannerTextLeft" .. i]
        local right = _G["MochilaArcanaTooltipScannerTextRight" .. i]
        boe, bound, openable = AnalyzeTooltipText(left and left:GetText(), boe, bound, openable)
        boe, bound, openable = AnalyzeTooltipText(right and right:GetText(), boe, bound, openable)
    end
    scanner:Hide()
    return boe, bound, openable
end

local function ItemHasOpenAction(item)
    if not item then return false end
    if item.isOpenable then return true end
    if item.itemId == 6948 then return true end
    if HasAny(item.itemType, "consumible", "consumable") then return true end
    if HasAny(item.name, "piedra de hogar", "hearthstone") then return true end
    if VisibleTooltipHasOpenAction() then
        item.isOpenable = true
        return true
    end
    local _, _, openable = ScanTooltipFlags(item.bag, item.slot)
    item.isOpenable = openable
    return openable
end

local O_ACCENT = string.char(195, 179)

local function IsQuestItem(itemType, itemSubType)
    local mission = "misi" .. O_ACCENT .. "n"
    return HasAny(itemType, "quest", "mision", mission) or HasAny(itemSubType, "quest", "mision", mission)
end

local function IsPotion(itemType, itemSubType, name)
    if HasAny(itemType, "consumible", "consumable") then
        local potion = "poci" .. O_ACCENT .. "n"
        return HasAny(itemSubType, "pocion", potion, "potion", "elixir", "frasco", "flask")
            or HasAny(name, "pocion", potion, "potion", "elixir", "frasco", "flask")
    end
    return false
end

local function IsGlyph(itemType, itemSubType, name)
    return HasAny(itemType, "glifo", "glyph") or HasAny(itemSubType, "glifo", "glyph") or HasAny(name, "glifo", "glyph")
end

local function IsProfessionMaterial(itemType, itemSubType, name)
    if HasAny(itemType, "trade goods", "objeto comerciable", "comercio", "material") then
        return true
    end

    return HasAny(itemSubType,
        "tela", "cloth",
        "cuero", "leather",
        "metal", "barra", "bar", "mineral", "ore",
        "hierba", "herb",
        "elemental",
        "encantamiento", "enchanting",
        "joyeria", "jewelcrafting",
        "ingenieria", "engineering",
        "inscripcion", "inscripci" .. O_ACCENT .. "n", "inscription"
    ) or HasAny(name,
        "tela", "cloth",
        "cuero", "leather",
        "barra", "bar", "mena", "ore",
        "hierba", "herb"
    )
end

local function GetProfessionGroup(itemType, itemSubType, name)
    if IsPotion(itemType, itemSubType, name) then return "potion" end
    if IsGlyph(itemType, itemSubType, name) then return "glyph" end
    if HasAny(itemSubType, "hierba", "herb") or HasAny(name, "hierba", "herb") then return "herb" end
    if HasAny(itemSubType, "mineral", "ore", "metal") or HasAny(name, "mena", "ore", "barra", "bar") then return "ore" end
    if HasAny(itemSubType, "tela", "cloth") or HasAny(name, "tela", "cloth") then return "cloth" end
    if HasAny(itemSubType, "cuero", "leather") or HasAny(name, "cuero", "leather") then return "leather" end
    if HasAny(itemSubType, "encantamiento", "enchanting") then return "enchanting" end
    if HasAny(itemSubType, "joyeria", "jewelcrafting") then return "jewel" end
    if HasAny(itemSubType, "ingenieria", "engineering") then return "engineering" end
    return "other"
end

local function IsSellable(item)
    if not item then return false end
    if IsFavorite(item) then return false end
    if item.locked then return false end
    if not item.sellPrice or item.sellPrice <= 0 then return false end
    return true
end

local function GetCategory(item)
    if item.quality == 4 then return "purple" end
    if item.quality == 3 then return "blue" end
    if item.quality == 2 then return "green" end
    if item.quality == 0 then return "gray" end
    if IsQuestItem(item.itemType, item.itemSubType) then return "quest" end
    if IsGlyph(item.itemType, item.itemSubType, item.name) then return "glyph" end
    if IsPotion(item.itemType, item.itemSubType, item.name) then return "potion" end
    if IsProfessionMaterial(item.itemType, item.itemSubType, item.name) then return "material" end
    if STONE_IDS[item.itemId] or string.find(Lower(item.name), "piedra") or string.find(Lower(item.name), "stone") then
        return "stone"
    end
    if IsFood(item.itemType, item.itemSubType) then return "food" end
    return "other"
end

-- Filter matching / Coincidencia de filtros
-- Search uses item name, type, subtype, equip slot and localized synonyms.
-- La busqueda usa nombre, tipo, subtipo, ranura de equipo y sinonimos localizados.
local function MatchesFilter(item)
    local active = DB.filter or "all"
    if active ~= "all" then
        local ok = false
        if active == "purple" then ok = item.quality == 4 end
        if active == "blue" then ok = item.quality == 3 end
        if active == "green" then ok = item.quality == 2 end
        if active == "gray" then ok = item.quality == 0 end
        if active == "food" then ok = IsFood(item.itemType, item.itemSubType) end
        if active == "quest" then ok = IsQuestItem(item.itemType, item.itemSubType) end
        if active == "material" then ok = IsProfessionMaterial(item.itemType, item.itemSubType, item.name) or IsPotion(item.itemType, item.itemSubType, item.name) or IsGlyph(item.itemType, item.itemSubType, item.name) end
        if active == "potion" then ok = IsPotion(item.itemType, item.itemSubType, item.name) end
        if active == "glyph" then ok = IsGlyph(item.itemType, item.itemSubType, item.name) end
        if active == "stone" then ok = STONE_IDS[item.itemId] or string.find(Lower(item.name), "piedra") or string.find(Lower(item.name), "stone") end
        if not ok then
            return false
        end
    end

    local bindFilter = DB.bindFilter or "all"
    if bindFilter == "boe" and not item.isBoe then
        return false
    elseif bindFilter == "bound" and not item.isBound then
        return false
    elseif bindFilter == "unbound" and item.isBound then
        return false
    end

    local search = Lower(DB.search or "")
    if search ~= "" and not string.find(Lower(SearchTextForItem(item)), search, 1, true) then
        return false
    end

    return true
end

-- Bag scanner / Escaner de bolsas
-- Builds a virtual sorted item list. It never moves real bag items.
-- Construye una lista virtual ordenada. No mueve items reales de las bolsas.
local function ScanBags()
    local found = {}
    local totalSlots = 0
    local freeSlots = 0
    local details = {}

    for bag = 0, 4 do
        local slots = GetContainerNumSlots(bag) or 0
        local free = GetContainerNumFreeSlots(bag) or 0
        totalSlots = totalSlots + slots
        freeSlots = freeSlots + free
        table.insert(details, {
            bag = bag,
            name = GetBagNameSafe(bag),
            total = slots,
            free = free,
            used = slots - free,
        })
        for slot = 1, slots do
            local link = GetContainerItemLink(bag, slot)
            if link then
                local texture, count, locked, quality = GetContainerItemInfo(bag, slot)
                local name, _, itemQuality, itemLevel, reqLevel, itemType, itemSubType, maxStack, equipSlot, itemTexture, sellPrice = GetItemInfo(link)
                local itemId = ItemIdFromLink(link)
                local isBoe, isBound, isOpenable = ScanTooltipFlags(bag, slot)
                local item = {
                    bag = bag,
                    slot = slot,
                    link = link,
                    itemId = itemId or 0,
                    name = name or link,
                    texture = texture,
                    count = count or 1,
                    locked = locked,
                    quality = itemQuality or quality or 1,
                    itemLevel = itemLevel or 0,
                    itemType = itemType or "",
                    itemSubType = itemSubType or "",
                    equipSlot = equipSlot or "",
                    maxStack = maxStack or 1,
                    sellPrice = sellPrice or 0,
                    isBoe = isBoe,
                    isBound = isBound,
                    isOpenable = isOpenable,
                }
                item.category = GetCategory(item)
                item.professionGroup = GetProfessionGroup(item.itemType, item.itemSubType, item.name)
                table.insert(found, item)
            end
        end
    end

    table.sort(found, function(a, b)
        if (DB.filter or "all") == "material" then
            local ap = PROFESSION_ORDER[a.professionGroup or "other"] or PROFESSION_ORDER.other
            local bp = PROFESSION_ORDER[b.professionGroup or "other"] or PROFESSION_ORDER.other
            if ap ~= bp then return ap < bp end
        end
        local ac = CATEGORY_ORDER[a.category] or CATEGORY_ORDER.other
        local bc = CATEGORY_ORDER[b.category] or CATEGORY_ORDER.other
        if ac ~= bc then return ac < bc end
        if (a.itemLevel or 0) ~= (b.itemLevel or 0) then return (a.itemLevel or 0) > (b.itemLevel or 0) end
        if (a.quality or 0) ~= (b.quality or 0) then return (a.quality or 0) > (b.quality or 0) end
        if a.name ~= b.name then return a.name < b.name end
        if a.bag ~= b.bag then return a.bag < b.bag end
        return a.slot < b.slot
    end)

    items = found
    bagStats.total = totalSlots
    bagStats.free = freeSlots
    bagStats.used = totalSlots - freeSlots
    bagDetails = details
end

local function SetBorder(button, quality)
    local color = QUALITY_COLORS[quality or 1] or QUALITY_COLORS[1]
    button.border:SetVertexColor(color[1], color[2], color[3], 1)
end

local function UpdateFilterButtons()
    for id, button in pairs(filterButtons) do
        if id == (DB.filter or "all") then
            button:SetText(C.gold .. button.rawLabel .. "|r")
        else
            button:SetText(button.rawLabel)
        end
    end
end

local function UpdateBindChecks()
    local active = DB.bindFilter or "all"
    for id, check in pairs(bindChecks) do
        check:SetChecked(id == active)
    end
end

function UpdateView()
    if not frame then return end
    ScanBags()
    UpdateFilterButtons()
    UpdateBindChecks()

    local visible = {}
    for _, item in ipairs(items) do
        if MatchesFilter(item) then
            table.insert(visible, item)
        end
    end

    local cols = DB.columns or 12
    local size = 36
    local gap = 5
    local startX = 18
    local startY = -178

    for i = 1, #buttons do
        buttons[i]:Hide()
        buttons[i].item = nil
    end

    for i, item in ipairs(visible) do
        local button = buttons[i]
        if not button then
            button = CreateFrame("Button", nil, frame)
            button:SetWidth(size)
            button:SetHeight(size)
            button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
            button:RegisterForDrag("LeftButton")

            button.icon = button:CreateTexture(nil, "BACKGROUND")
            button.icon:SetAllPoints(button)

            button.border = button:CreateTexture(nil, "OVERLAY")
            button.border:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
            button.border:SetBlendMode("ADD")
            button.border:SetWidth(size + 18)
            button.border:SetHeight(size + 18)
            button.border:SetPoint("CENTER", button, "CENTER", 0, 0)

            button.count = button:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
            button.count:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -2, 2)

            button.lockedShade = button:CreateTexture(nil, "ARTWORK")
            button.lockedShade:SetAllPoints(button)
            button.lockedShade:SetTexture(0.12, 0.12, 0.12, 0.68)
            button.lockedShade:Hide()

            button.lockedText = button:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
            button.lockedText:SetPoint("CENTER", button, "CENTER", 0, 0)
            button.lockedText:SetText("|cffbbbbbbX|r")
            button.lockedText:Hide()

            button.favoriteText = button:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
            button.favoriteText:SetPoint("TOPLEFT", button, "TOPLEFT", 1, -1)
            button.favoriteText:SetText("|cffffd700*|r")
            button.favoriteText:Hide()

            button:SetScript("OnEnter", function(self)
                if not self.item then return end
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetBagItem(self.item.bag, self.item.slot)
                self.item.isOpenable = self.item.isOpenable or VisibleTooltipHasOpenAction()
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine("Bolsa " .. self.item.bag .. " / Slot " .. self.item.slot, 1, 0.82, 0)
                if IsFavorite(self.item) then
                    GameTooltip:AddLine(L.favorite, 1, 0.82, 0)
                end
                if MerchantIsOpen() then
                    if IsSellable(self.item) then
                        GameTooltip:AddLine(L.merchantSell, 0.2, 1, 0.2)
                    else
                        GameTooltip:AddLine(L.merchantLocked, 0.75, 0.75, 0.75)
                    end
                elseif ItemHasOpenAction(self.item) then
                    GameTooltip:AddLine(L.clickHelpOpen, 0.8, 0.8, 0.8)
                else
                    GameTooltip:AddLine(L.clickHelp, 0.8, 0.8, 0.8)
                end
                GameTooltip:Show()
            end)

            button:SetScript("OnLeave", function()
                GameTooltip:Hide()
            end)

            button:SetScript("OnClick", function(self, mouseButton)
                if not self.item then return end
                if IsShiftKeyDown() or IsControlKeyDown() or IsAltKeyDown() then
                    HandleModifiedItemClick(self.item.link)
                    return
                end
                if mouseButton == "RightButton" then
                    if MerchantIsOpen() then
                        if not IsSellable(self.item) then
                            Print(IsFavorite(self.item) and L.favoriteProtected or L.cannotSell)
                            return
                        end
                        if CursorHasItem() then
                            ClearCursor()
                        end
                        UseContainerItem(self.item.bag, self.item.slot)
                        UpdateView()
                    elseif ItemHasOpenAction(self.item) then
                        UseContainerItem(self.item.bag, self.item.slot)
                        UpdateView()
                    else
                        ToggleFavorite(self.item)
                    end
                else
                    PickupContainerItem(self.item.bag, self.item.slot)
                end
            end)

            button:SetScript("OnDragStart", function(self)
                if not self.item then return end
                PickupContainerItem(self.item.bag, self.item.slot)
            end)

            buttons[i] = button
        end

        button.item = item
        button.icon:SetTexture(item.texture)
        button.count:SetText(item.count and item.count > 1 and item.count or "")
        SetBorder(button, item.quality)
        if MerchantIsOpen() and not IsSellable(item) then
            button.icon:SetDesaturated(true)
            button.icon:SetVertexColor(0.45, 0.45, 0.45, 1)
            button.lockedShade:Show()
            button.lockedText:Show()
        else
            button.icon:SetDesaturated(false)
            button.icon:SetVertexColor(1, 1, 1, 1)
            button.lockedShade:Hide()
            button.lockedText:Hide()
        end
        if IsFavorite(item) then
            button.favoriteText:Show()
        else
            button.favoriteText:Hide()
        end
        button:SetPoint("TOPLEFT", frame, "TOPLEFT", startX + ((i - 1) % cols) * (size + gap), startY - math.floor((i - 1) / cols) * (size + gap))
        button:Show()
    end

    if MerchantIsOpen() then
        local sellable = 0
        for _, item in ipairs(visible) do
            if IsSellable(item) then sellable = sellable + 1 end
        end
        frame.summary:SetText(C.gold .. #visible .. "|r " .. L.visible .. " / " .. sellable .. " " .. L.vendibles .. " / " .. L.bag .. " " .. bagStats.used .. "/" .. bagStats.total .. " (" .. bagStats.free .. " " .. L.libres .. ")")
    else
        frame.summary:SetText(C.gold .. #visible .. "|r " .. L.visible .. " / " .. L.bag .. " " .. bagStats.used .. "/" .. bagStats.total .. " (" .. bagStats.free .. " " .. L.libres .. ")")
    end
    UpdateWallet()
    UpdateBagDetails()
    UpdateDeleteMode()
end

local function MakeButton(parent, text, width, height)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetWidth(width or 80)
    b:SetHeight(height or 22)
    b:SetText(text)
    return b
end

local function MakeBindCheck(parent, id, label, x, y)
    local check = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    check:SetWidth(22)
    check:SetHeight(22)
    check:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    check.text = check:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    check.text:SetPoint("LEFT", check, "RIGHT", 0, 1)
    check.text:SetText(label)
    check:SetScript("OnClick", function(self)
        DB.bindFilter = id
        for checkId, other in pairs(bindChecks) do
            other:SetChecked(checkId == id)
        end
        UpdateView()
    end)
    bindChecks[id] = check
    return check
end

local function CreateMainFrame()
    frame = CreateFrame("Frame", "BolsaOrdenadaESFrame", UIParent)
    frame:SetWidth(545)
    frame:SetHeight(545)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        DB.point, _, DB.relativePoint, DB.x, DB.y = self:GetPoint()
    end)
    frame:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true,
        tileSize = 32,
        edgeSize = 32,
        insets = { left = 8, right = 8, top = 8, bottom = 8 },
    })
    frame:SetBackdropColor(C.bg[1], C.bg[2], C.bg[3], C.bg[4])
    frame:Hide()
    table.insert(UISpecialFrames, "BolsaOrdenadaESFrame")

    frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    frame.title:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, -16)
    frame.title:SetText(C.gold .. L.title .. "|r")

    frame.close = MakeButton(frame, "X", 24, 22)
    frame.close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -16, -14)
    frame.close:SetScript("OnClick", function() frame:Hide() end)

    frame.searchLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.searchLabel:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, -48)
    frame.searchLabel:SetText(L.search)

    frame.search = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
    frame.search:SetWidth(230)
    frame.search:SetHeight(24)
    frame.search:SetAutoFocus(false)
    frame.search:SetPoint("TOPLEFT", frame, "TOPLEFT", 68, -44)
    frame.search:SetText(DB.search or "")
    frame.search:SetScript("OnTextChanged", function(self)
        DB.search = self:GetText() or ""
        UpdateView()
    end)
    frame.search:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
    end)

    frame.refresh = MakeButton(frame, L.update, 118, 22)
    frame.refresh:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -50, -44)
    frame.refresh:SetScript("OnClick", function()
        UpdateView()
        Print(L.updated)
    end)

    frame.bindLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.bindLabel:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, -72)
    frame.bindLabel:SetText(L.bindFilter)
    MakeBindCheck(frame, "all", L.bindAll, 66, -68)
    MakeBindCheck(frame, "boe", L.bindBoe, 128, -68)
    MakeBindCheck(frame, "bound", L.bindBound, 244, -68)
    MakeBindCheck(frame, "unbound", L.bindUnbound, 326, -68)

    local x = 18
    local y = -102
    for index, f in ipairs(FILTERS) do
        local width = 68
        if f.id == "material" then width = 86 end
        local b = MakeButton(frame, f.label, width, 22)
        b.rawLabel = f.label
        b:SetPoint("TOPLEFT", frame, "TOPLEFT", x, y)
        b:SetScript("OnClick", function()
            DB.filter = f.id
            UpdateView()
        end)
        filterButtons[f.id] = b
        x = x + width + 4
        if index == 6 then
            x = 18
            y = -128
        end
    end

    frame.summary = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.summary:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 18, 56)
    frame.summary:SetWidth(350)
    frame.summary:SetJustifyH("LEFT")
    frame.summary:SetText("")

    frame.bagDetails = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.bagDetails:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 18, 38)
    frame.bagDetails:SetWidth(350)
    frame.bagDetails:SetJustifyH("LEFT")
    frame.bagDetails:SetText("")

    frame.wallet = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.wallet:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 18, 20)
    frame.wallet:SetWidth(350)
    frame.wallet:SetJustifyH("LEFT")
    frame.wallet:SetText("")

    frame.deleteToggle = MakeButton(frame, "Modo borrar: OFF", 132, 22)
    frame.deleteToggle:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -18, 56)
    frame.deleteToggle:SetScript("OnClick", function()
        DB.deleteMode = not DB.deleteMode
        UpdateDeleteMode()
    end)
    frame.deleteToggle:Hide()

    frame.deleteZone = CreateFrame("Button", nil, frame)
    frame.deleteZone:SetWidth(132)
    frame.deleteZone:SetHeight(28)
    frame.deleteZone:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -18, 24)
    frame.deleteZone:EnableMouse(true)
    frame.deleteZone:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true,
        tileSize = 16,
        edgeSize = 12,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })
    frame.deleteZone:SetBackdropColor(0.18, 0.02, 0.02, 0.88)
    frame.deleteZone:SetBackdropBorderColor(0.8, 0.1, 0.1, 1)
    frame.deleteZone.text = frame.deleteZone:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.deleteZone.text:SetPoint("CENTER", frame.deleteZone, "CENTER", 0, 0)
    frame.deleteZone.text:SetText("|cffff5555" .. L.deleteDrop .. "|r")
    frame.deleteZone:SetScript("OnReceiveDrag", function()
        if CursorHasItem() then
            DeleteCursorItem()
            UpdateView()
        end
    end)
    frame.deleteZone:SetScript("OnMouseUp", function()
        if CursorHasItem() then
            DeleteCursorItem()
            UpdateView()
        end
    end)
    frame.deleteZone:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine(L.deleteTitle, 1, 0.25, 0.25)
        GameTooltip:AddLine(L.deleteHelp1, 0.8, 0.8, 0.8)
        GameTooltip:AddLine(L.deleteHelp2, 0.8, 0.8, 0.8)
        GameTooltip:Show()
    end)
    frame.deleteZone:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    frame.deleteZone:Hide()

    local help = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    help:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -18, 8)
    help:SetText(C.gray .. "/bo|r")

    if DB.point then
        frame:ClearAllPoints()
        frame:SetPoint(DB.point, UIParent, DB.relativePoint or DB.point, DB.x or 0, DB.y or 0)
    end
end

local function Toggle()
    if not frame then CreateMainFrame() end
    if frame:IsShown() then
        frame:Hide()
    else
        frame:Show()
        UpdateView()
    end
end

MochilaArcana_Toggle = Toggle

local function EnsureBindingButtons()
    if not MochilaArcanaToggleButton then
        local toggleButton = CreateFrame("Button", "MochilaArcanaToggleButton", UIParent)
        toggleButton:SetScript("OnClick", function()
            MochilaArcana_Toggle()
        end)
        toggleButton:Hide()
    end
end

local function ApplyPreferredBindings()
    if InCombatLockdown and InCombatLockdown() then
        Print(L.bindBlocked)
        return
    end

    EnsureBindingButtons()
    SetBinding("B")

    local ok1 = SetBindingClick("B", "MochilaArcanaToggleButton")
    if ok1 then
        SaveBindings(GetCurrentBindingSet())
        Print(L.replaceOn)
    else
        Print(L.bindFailed)
    end
end

local function ShowBags()
    if not frame then CreateMainFrame() end
    frame:Show()
    UpdateView()
end

local function HideBags()
    if frame then frame:Hide() end
end

local function HideDefaultBags()
    for i = 1, 13 do
        local container = _G["ContainerFrame" .. i]
        if container and container:IsShown() then
            container:Hide()
        end
    end
end

local function ToggleBags()
    if frame and frame:IsShown() then
        HideBags()
    else
        ShowBags()
    end
    HideDefaultBags()
end

-- Bag replacement / Reemplazo de bolsas
-- We hook the default bag functions so pressing B opens Arcane Satchel.
-- Guardamos las funciones originales para poder restaurarlas con /bo replace off.
local function CaptureOriginalBagFunctions()
    if originalBagFunctions.ready then return end
    originalBagFunctions.ToggleBackpack = ToggleBackpack
    originalBagFunctions.OpenBackpack = OpenBackpack
    originalBagFunctions.CloseBackpack = CloseBackpack
    originalBagFunctions.ToggleBag = ToggleBag
    originalBagFunctions.OpenBag = OpenBag
    originalBagFunctions.CloseBag = CloseBag
    originalBagFunctions.ToggleAllBags = ToggleAllBags
    originalBagFunctions.OpenAllBags = OpenAllBags
    originalBagFunctions.CloseAllBags = CloseAllBags
    originalBagFunctions.ready = true
end

local function InstallBagReplacement()
    if replacementInstalled then return end
    CaptureOriginalBagFunctions()

    ToggleBackpack = function() ToggleBags() end
    OpenBackpack = function() ShowBags(); HideDefaultBags() end
    CloseBackpack = function() HideBags(); HideDefaultBags() end
    ToggleBag = function() ToggleBags() end
    OpenBag = function() ShowBags(); HideDefaultBags() end
    CloseBag = function() HideBags(); HideDefaultBags() end
    ToggleAllBags = function() ToggleBags() end
    OpenAllBags = function() ShowBags(); HideDefaultBags() end
    CloseAllBags = function() HideBags(); HideDefaultBags() end

    replacementInstalled = true
end

local function RestoreBagReplacement()
    if not replacementInstalled or not originalBagFunctions.ready then return end

    ToggleBackpack = originalBagFunctions.ToggleBackpack
    OpenBackpack = originalBagFunctions.OpenBackpack
    CloseBackpack = originalBagFunctions.CloseBackpack
    ToggleBag = originalBagFunctions.ToggleBag
    OpenBag = originalBagFunctions.OpenBag
    CloseBag = originalBagFunctions.CloseBag
    ToggleAllBags = originalBagFunctions.ToggleAllBags
    OpenAllBags = originalBagFunctions.OpenAllBags
    CloseAllBags = originalBagFunctions.CloseAllBags

    replacementInstalled = false
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("BAG_UPDATE")
eventFrame:RegisterEvent("PLAYERBANKSLOTS_CHANGED")
eventFrame:RegisterEvent("ITEM_LOCK_CHANGED")
eventFrame:RegisterEvent("MERCHANT_SHOW")
eventFrame:RegisterEvent("MERCHANT_CLOSED")
eventFrame:RegisterEvent("PLAYER_MONEY")
eventFrame:RegisterEvent("HONOR_CURRENCY_UPDATE")
eventFrame:RegisterEvent("CURRENCY_DISPLAY_UPDATE")
eventFrame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON then
        BolsaOrdenadaESDB = BolsaOrdenadaESDB or {}
        DB = BolsaOrdenadaESDB
        DB.filter = DB.filter or "all"
        DB.search = DB.search or ""
        DB.bindFilter = DB.bindFilter or "all"
        DB.columns = DB.columns or 12
        DB.favorites = DB.favorites or {}
        DB.replaceBags = false
        if DB.deleteMode == nil then DB.deleteMode = false end
        EnsureBindingButtons()
        CreateMainFrame()
        Print(L.loaded)
        return
    end

    if DB and frame and frame:IsShown() then
        UpdateView()
    end
end)

SLASH_BOLSAORDENADAES1 = "/bo"
SLASH_BOLSAORDENADAES2 = "/bolsaordenada"
SlashCmdList["BOLSAORDENADAES"] = function(msg)
    msg = Lower(msg or "")
    if msg == "replace on" then
        DB.replaceBags = false
        RestoreBagReplacement()
        ApplyPreferredBindings()
        return
    end
    if msg == "teclas" or msg == "bind" or msg == "bindings" then
        ApplyPreferredBindings()
        return
    end
    if msg == "teclas?" or msg == "bind?" or msg == "bindings?" then
        Print(L.bindStatus .. ": B=" .. tostring(GetBindingAction("B")) .. " / Shift+B=" .. tostring(GetBindingAction("SHIFT-B")))
        return
    end
    if msg == "replace off" then
        DB.replaceBags = false
        RestoreBagReplacement()
        Print(L.replaceOff)
        return
    end
    if msg == "reset" then
        if frame then
            frame:ClearAllPoints()
            frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        end
        DB.point, DB.relativePoint, DB.x, DB.y = nil, nil, nil, nil
        Print(L.reset)
        return
    end
    Toggle()
end
