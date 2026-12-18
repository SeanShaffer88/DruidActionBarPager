-- Builds the state-driver condition that tells the game which page each form
-- wants, yielding to override/vehicle/possess/temp-shapeshift bars first.
-- Pure: uses the settings, the player's forms, and known native modifiers.
local _, ns = ...
local C = ns.Constants

local Cd = {}
ns.Conditions = Cd

function Cd.ProwlSupported()
    if type(SecureCmdOptionParse) ~= "function" then return false end
    local ok, result = pcall(SecureCmdOptionParse, "[stealth]1;0")
    return ok and (result == "1" or result == "0")
end

-- Recognize only the three explicit modifier rules EllesmereUI registers.
function Cd.EllesmereModifiers(conditions)
    local configured = {}
    if type(conditions) ~= "string" then return configured end
    if issecretvalue and issecretvalue(conditions) then return configured end
    for clause in conditions:gmatch("[^;]+") do
        local modifier, page = clause:match("^%s*%[mod:(%a+)%]%s*(%d+)%s*$")
        if (modifier == "alt" or modifier == "shift" or modifier == "ctrl")
            and tonumber(page) and tonumber(page) > 0 then
            configured[#configured + 1] = modifier
        end
    end
    return configured
end

-- Special bars first, then mapped forms, then the normal bar.
function Cd.Build(settings, modifiers)
    if not settings or not settings.enabled then
        return "0"
    end

    local formParts = {}
    local function AddForm(conditions, page)
        -- A negative page keeps the form choice for extra bars and lets the
        -- main bar fall back to EllesmereUI's native modifier page.
        if modifiers and #modifiers > 0 then
            local clauses = {}
            for _, modifier in ipairs(modifiers) do
                clauses[#clauses + 1] = ("[%s,mod:%s]"):format(conditions, modifier)
            end
            formParts[#formParts + 1] = table.concat(clauses) .. (-page)
        end
        formParts[#formParts + 1] = ("[%s]%d"):format(conditions, page)
    end
    for i = 1, ns.Forms.Count() do
        local key = ns.Forms.Classify(i)
        local page = key and settings.pages[key]
        if key == "cat" and settings.prowlPage and settings.prowlPage > 0 and Cd.ProwlSupported() then
            AddForm(("form:%d,stealth"):format(i), settings.prowlPage)
        end
        if page and page > 0 then
            AddForm(("form:%d"):format(i), page)
        end
    end
    if #formParts == 0 then
        return "0"
    end

    local parts = { C.OVERRIDE_CONDITION }
    for i = 1, #formParts do parts[#parts + 1] = formParts[i] end
    parts[#parts + 1] = "0"
    return table.concat(parts, ";")
end
