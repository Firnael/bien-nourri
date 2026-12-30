--[[ BienNourri — WoW Forever
     Rend lisible la ligne « Utiliser : » des nourritures et boissons :
     - « Utiliser (assis) : 841 PV en 27 s », PV en vert, mana en bleu, avec une icône ;
     - le buff Bien nourri et son bonus d'XP en doré sur une ligne (« +15 Endurance, +5 % XP · 15 min ») ;
     - le reste du texte du jeu en blanc, une phrase par ligne, la recharge en gris.
     Maj maintenue affiche le texte du jeu.
     Seul le client frFR est pris en charge : ailleurs l'addon ne fait rien.
]]

local _, ns = ...

local GOLD = "|cffffd100"
local GREY = "|cff9d9d9d"
local TEXT = "|cffffffff" -- texte courant, blanc comme le reste du tooltip, au lieu du vert du jeu
local HP = "|cff1eff00" -- « 72 PV », nombre et libellé du même vert vif (celui des objets inhabituels)
local MANA = "|cff40b0ff"
-- Icônes par numéro de fichier, bords rognés, à la hauteur du texte.
local function icon(fileID) return "|T" .. fileID .. ":0:0:0:0:64:64:5:59:5:59|t " end
-- À manger ou boire assis : cuisse de poulet (Cuisse de viande), fiole d'Eau invoquée.
local FOOD_ICONS = { PV = icon(133974), mana = icon(132793) }
-- Le reste (potions, pierres de soins) : fioles rouge et bleue des Potions de soins et de mana.
local POTION_ICONS = { PV = icon(134831), mana = icon(134852) }
local WELL_FED_ICON = icon(136000) -- fromage du buff Bien nourri
local RESET = "|r"

-- Libellés des stats, du plus long au plus court : « puissance d'attaque à distance »
-- doit passer avant « puissance d'attaque ». Clés en minuscules ASCII (string.lower
-- ne touche pas aux lettres accentuées, qui sont déjà en minuscules ici).
local STATS = {
    { "puissance d'attaque à distance", "Puissance d'attaque à distance" },
    { "puissance d'attaque", "Puissance d'attaque" },
    { "dégâts et soins", "Puissance des sorts" },
    { "dégâts des sorts", "Dégâts des sorts" },
    { "puissance des sorts", "Puissance des sorts" },
    { "coup critique", "Critique" },
    { "endurance", "Endurance" },
    { "esprit", "Esprit" },
    { "force", "Force" },
    { "agilité", "Agilité" },
    { "intelligence", "Intelligence" },
    { "toucher", "Toucher" },
    { "armure", "Armure" },
    { "résistance", "Résistance" },
    { "soins", "Soins" },
    { "dégâts", "Dégâts" },
    { "mana", "Mana" },
    { "points de vie", "PV" },
}

-- Un nombre, éventuellement suivi d'un pourcentage (espace normale ou insécable).
local function findNumbers(text)
    local numbers = {}
    local pos = 1
    while true do
        local s, e, n = text:find("(%d+)", pos)
        if not s then break end
        local pe = text:match("^[ \194\160\226\128\175]*%%()", e + 1)
        numbers[#numbers + 1] = { pos = s, value = pe and (n .. " %") or n }
        pos = (pe or e + 1)
    end
    return numbers
end

local function findStats(lower)
    local found, taken = {}, {}
    for _, stat in ipairs(STATS) do
        local s, e = lower:find(stat[1], 1, true)
        while s do
            local free = true
            for i = s, e do if taken[i] then free = false break end end
            if free then
                for i = s, e do taken[i] = true end
                found[#found + 1] = { pos = s, stop = e, label = stat[2] }
            end
            s, e = lower:find(stat[1], e + 1, true)
        end
    end
    table.sort(found, function(a, b) return a.pos < b.pos end)
    return found
end

local function shortDuration(n, unit)
    unit = unit:lower()
    if unit:find("^min") then unit = "min"
    elseif unit:find("^h") then unit = "h"
    elseif unit:find("^s") then unit = "s" end
    return n .. " " .. unit
end

local function trim(text)
    return (text:gsub("^[%s\194\160]+", ""):gsub("[%s\194\160%.]+$", ""))
end

--- « à la compétence en pêche » -> « Pêche », « à l'Endurance » -> « Endurance ».
local function statLabel(target)
    -- Article : « la », « le », « les », « l' » ou « l’ » (apostrophe typographique).
    target = trim(target):gsub("^les? ", ""):gsub("^la ", ""):gsub("^l'", ""):gsub("^l\226\128\153", "")
        :gsub("^[Cc]omp\195\169tence en ", "") -- « compétence en pêche » -> « Pêche »
    for _, stat in ipairs(STATS) do
        if target:lower() == stat[1] then return stat[2] end
    end
    return (target:gsub("^%l", string.upper))
end

--- Bonus à partir du texte qui suit « Bien nourri », durée retirée. Renvoie
--- « +15 Endurance » ou « +12 Endurance, +12 Esprit », ou nil si non reconnu.
local function parseBonuses(clause)
    local lower = clause:lower()

    -- « bénéficierez d'un bonus de 12 à la compétence en pêche », « de 14 aux dégâts des
    -- sorts » : n'importe quelle stat, libellé entier.
    local _, e, n = lower:find("bonus de (%d+)")
    if n then
        local pct = lower:match("^[ \194\160\226\128\175]*%%()", e + 1)
        local first, after
        for _, word in ipairs({ " \195\160 ", " au ", " aux " }) do
            local s2, e2 = lower:find(word, e + 1, true)
            if s2 and (not first or s2 < first) then first, after = s2, e2 + 1 end
        end
        if after then
            return "+" .. n .. (pct and " %" or "") .. " " .. statLabel(clause:sub(after))
        end
    end

    -- « 6 points de mana toutes les 5 s » : le 5 n'est pas un bonus.
    local per5
    lower = lower:gsub("toutes les %d+ ?%a*", function() per5 = true return "" end)

    local numbers, stats = findNumbers(lower), findStats(lower)
    if #stats == 0 or #numbers == 0 then return nil end
    if #numbers ~= 1 and #numbers ~= #stats then return nil end

    local bonuses = {}
    for i, stat in ipairs(stats) do
        local label = stat.label
        if label == "Dégâts" then
            -- « dégâts aux bêtes », « dégâts du Feu »… : une précision inconnue ne doit pas
            -- disparaître, on garde la phrase du jeu.
            local rest = trim(lower:sub(stat.stop + 1))
            if rest ~= "" and not rest:find("^,") and not rest:find("^et ") and not rest:find("^de %d") then
                return nil
            end
        end
        if per5 and (label == "Mana" or label == "PV") then label = label .. " / 5 s" end
        bonuses[i] = "+" .. (numbers[i] or numbers[1]).value .. " " .. label
    end
    return table.concat(bonuses, ", ")
end

--- Lit la phrase Bien nourri. Renvoie le délai pour l'obtenir, les bonus (ou nil),
--- la durée, et le texte brut de l'effet pour quand les bonus ne sont pas reconnus.
local function parseWellFed(sentence)
    local lower = sentence:lower()
    local _, afterBuff = lower:find("bien nourri", 1, true)
    if not afterBuff then return nil end

    local delay = lower:match("au moins (%d+) s")
    local clause = sentence:sub(afterBuff + 1) -- casse d'origine, mêmes positions
    local duration
    local cut, _, n, unit = clause:lower():find("pendant (%d+) ?(%a+)")
    if cut then
        duration = shortDuration(n, unit)
        clause = clause:sub(1, cut - 1)
    end
    local raw = trim(clause):gsub("^et ", ""):gsub("^%l", string.upper)
    return delay, parseBonuses(clause), duration, raw
end

-- Les espaces peuvent être insécables (U+00A0, U+202F) selon les objets.
local SP = "[ \194\160\226\128\175]+"
local A = SP .. "\195\160" .. SP -- « à », dans « 280 à 360 »
local RESOURCES = { -- fin du libellé du jeu, libellé court, couleur
    { "mana", "mana", MANA },
    { "vie", "PV", HP },
}

--- « 1344 points de mana » -> « 1344 mana » en bleu, « 280 à 360 points de vie » -> « 280-360 PV »
--- en vert, précédés de l'icône de la table icons (indexée par libellé court) si elle est donnée.
--- « 720 à 880 points de mana et de vie » -> « 720-880 PV et mana », le nombre commun en blanc.
local function colourResources(text, icons)
    for _, pair in ipairs({ { "mana", "vie" }, { "vie", "mana" } }) do
        local tail = SP .. "points?" .. SP .. "de" .. SP .. pair[1] .. SP .. "et" .. SP .. "de" .. SP .. pair[2]
        for _, num in ipairs({ "(%d+" .. A .. "%d+)", "(%d+)" }) do
            text = text:gsub(num .. tail, function(n)
                return (icons and (icons.PV .. icons.mana) or "") .. TEXT .. n:gsub(A, "-") .. RESET .. " "
                    .. HP .. "PV" .. RESET .. " et " .. MANA .. "mana" .. RESET
            end)
        end
    end
    for _, res in ipairs(RESOURCES) do
        local tail = SP .. "points?" .. SP .. "de" .. SP .. res[1]
        -- La fourchette d'abord : ensuite il ne reste plus de « points de … » à prendre.
        for _, num in ipairs({ "(%d+" .. A .. "%d+)", "(%d+)" }) do
            text = text:gsub(num .. tail, function(n)
                return (icons and icons[res[2]] or "") .. res[3] .. n:gsub(A, "-") .. " " .. res[2] .. RESET
            end)
        end
    end
    return text
end

--- « Rend 841 points de vie en 27 sec. » -> « 841 PV en 27 s »,
--- « Rend 280 à 360 points de vie. » -> « 280-360 PV », « Rend instantanément 600 points de vie. »
--- -> « 600 PV », en couleur avec leur icône ; nil si la phrase ne rend ni PV ni mana.
local function shortRestore(sentence, icons)
    local what, n, unit = sentence:match("^[Rr]end" .. SP .. "(.-)" .. SP .. "en" .. SP
        .. "(%d+)" .. SP .. "(%a+)%.?$")
    local over = what and (" en " .. shortDuration(n, unit)) or ""
    if not what then
        what = sentence:match("^[Rr]end" .. SP .. "(.-)%.?$")
        if not what then return nil end
        what = what:gsub("^instantan\195\169ment" .. SP, "")
    end
    local short = colourResources(what, icons)
    if short == what then return nil end -- ni PV ni mana : la phrase reste telle quelle
    return short .. over
end

local function splitSentences(text)
    text = text:gsub("%. ([%u%(])", ".\n%1"):gsub("%. (\195\137)", ".\n%1")
    local sentences = {}
    for s in text:gmatch("[^\n]+") do sentences[#sentences + 1] = s end
    return sentences
end

--- « rester assis » ou « rester en position assise ».
local function isSeated(lower)
    return lower:find("rester", 1, true) and lower:find("assis", 1, true) and true or false
end

--- Réécrit le texte qui suit « Utiliser : ». Renvoie le détail (lignes sous « Utiliser : »),
--- si l'objet se consomme assis, et ce qu'il rend en bref (ou nil).
--- Le buff Bien nourri et le bonus d'XP qui va avec tiennent sur une ligne dorée :
--- « [fromage] +12 Pêche, +5 % XP · 15 min ».
local function rewrite(body)
    local restore, buff, duration, recharge
    local seated = isSeated(body:lower()) -- devient « (assis) » à côté de « Utiliser »
    local icons = seated and FOOD_ICONS or POTION_ICONS
    local lines = {}
    for _, sentence in ipairs(splitSentences(body)) do
        local lower = sentence:lower()
        local short = not restore and shortRestore(sentence, icons)
        -- Une phrase sur la position assise est déjà rendue par « (assis) ».
        if not isSeated(lower) then
            if short then
                restore = short -- va sur la ligne « Utiliser (assis) : »
            elseif lower:find("recharge", 1, true) then
                recharge = GREY .. sentence .. RESET
            elseif lower:find("bien nourri", 1, true) then
                -- Le délai (« au moins 10 s ») est le même pour toutes : on le laisse tomber.
                local _, bonuses, d, raw = parseWellFed(sentence)
                buff = buff or {}
                table.insert(buff, 1, bonuses or raw)
                duration = d
            elseif lower:find("expérience", 1, true) and lower:find("élimin", 1, true)
                and findNumbers(sentence)[1] then
                buff = buff or {}
                buff[#buff + 1] = "+" .. findNumbers(sentence)[1].value .. " XP"
            else
                lines[#lines + 1] = colourResources(sentence)
            end
        end
    end
    if buff then
        table.insert(lines, 1, WELL_FED_ICON .. GOLD .. table.concat(buff, ", ")
            .. (duration and (" · " .. duration) or "") .. RESET)
    end
    lines[#lines + 1] = recharge
    return table.concat(lines, "\n"), seated, restore
end
ns.rewrite = rewrite

--- Texte courant en blanc : chaque |r revient au blanc, pas au vert de la ligne.
local function plain(text)
    return TEXT .. text:gsub("|r", TEXT) .. RESET
end

local PREFIX = ITEM_SPELL_TRIGGER_ONUSE or "Utiliser :"
-- « Utiliser » et « : » (avec son espace, peut-être insécable), pour glisser « (assis) » entre les deux.
local USE, COLON = PREFIX:match("^(.-)([ \194\160\226\128\175]*:)$")
if not USE then USE, COLON = PREFIX, "" end

--- Texte de remplacement pour une ligne de tooltip, ou nil si elle ne concerne ni une
--- nourriture ou une boisson, ni un objet qui rend des PV ou du mana (potion, pierre de soins).
local function transform(text)
    if type(text) ~= "string" or text:find("\n", 1, true) then return nil end
    if text:sub(1, #PREFIX) ~= PREFIX then return nil end

    local body = text:sub(#PREFIX + 1):gsub("^[ \194\160]+", "")
    local detail, seated, restore = rewrite(body)
    if not (seated or restore or text:lower():find("bien nourri", 1, true)) then return nil end
    return USE .. (seated and (" " .. GREY .. "(assis)" .. RESET) or "") .. COLON
        .. (restore and (" " .. plain(restore)) or "")
        .. (detail ~= "" and ("\n" .. plain(detail)) or "")
end
ns.transform = transform

if GetLocale and GetLocale() ~= "frFR" then return end
if not GameTooltip then return end -- chargé hors du jeu, pour les tests

-- Dernière ligne réécrite de chaque tooltip : { line, original, short }.
local rewritten = setmetatable({}, { __mode = "k" })

-- Valeur « secrète » : le jeu interdit aux addons de la comparer.
local function isSecret(value)
    return issecretvalue ~= nil and issecretvalue(value)
end

local function processTooltip(tooltip)
    local name = tooltip and tooltip.GetName and tooltip:GetName()
    if not name then return end
    for i = 1, tooltip:NumLines() do
        local line = _G[name .. "TextLeft" .. i]
        local original = line and line:GetText()
        local short = line and not isSecret(original) and transform(original)
        if short then
            rewritten[tooltip] = { line = line, original = original, short = short }
            if IsShiftKeyDown() then return end -- Maj : texte du jeu
            line:SetText(short)
            tooltip:Show() -- recalcule la hauteur avec les nouvelles lignes
            return
        end
    end
end

-- Maj enfoncée ou relâchée pendant qu'un tooltip est affiché : bascule entre le texte du
-- jeu et le nôtre. La comparaison évite de toucher une ligne qui sert maintenant à autre chose.
local watcher = CreateFrame("Frame")
watcher:RegisterEvent("MODIFIER_STATE_CHANGED")
watcher:SetScript("OnEvent", function(_, _, key)
    if key ~= "LSHIFT" and key ~= "RSHIFT" then return end
    local shift = IsShiftKeyDown()
    for tooltip, entry in pairs(rewritten) do
        local from = shift and entry.short or entry.original
        if tooltip:IsShown() and entry.line:IsShown() then
            local current = entry.line:GetText()
            if not isSecret(current) and current == from then
                entry.line:SetText(shift and entry.original or entry.short)
                tooltip:Show()
            end
        end
    end
end)

if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum.TooltipDataType
    and GameTooltip.GetPrimaryTooltipData then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, processTooltip)
else
    for _, tooltip in ipairs({ GameTooltip, ItemRefTooltip }) do
        tooltip:HookScript("OnTooltipSetItem", processTooltip)
    end
end
