-- Turns game events into settings loads and rebuild requests.
local _, ns = ...
local C, U = ns.Constants, ns.Util

local E = {}
ns.Events = E
local lastFormSignature
local builtOnLogin = false

local function OnAddonLoaded(self, name)
    if ns.Settings.Load(name) then self:UnregisterEvent("ADDON_LOADED") end
end

local function OnPlayerLogin(self)
    if not U.IsDruid() then
        self:UnregisterAllEvents()
        return
    end
    if not ns.Settings.Get() then self:UnregisterAllEvents(); return end
    self:UnregisterEvent("PLAYER_LOGIN")
    self:RegisterEvent("UPDATE_SHAPESHIFT_FORMS")
    self:RegisterEvent("SPELLS_CHANGED")
    self:RegisterEvent("PLAYER_ENTERING_WORLD")
    self:RegisterEvent("PLAYER_REGEN_ENABLED")
    self:RegisterEvent("SPELL_DATA_LOAD_RESULT")
    self:RegisterEvent("UPDATE_BINDINGS")
    self:RegisterEvent("CVAR_UPDATE")
    self:RegisterEvent("UPDATE_SHAPESHIFT_FORM")
    self:RegisterEvent("UPDATE_STEALTH")
    self:RegisterEvent("PLAYER_REGEN_DISABLED")
    self:RegisterEvent("ACTIONBAR_PAGE_CHANGED")
    for _, event in ipairs({ "PLAYER_DEAD", "PLAYER_ALIVE", "PLAYER_UNGHOST", "ACTIONBAR_SLOT_CHANGED",
        "ACTIVE_TALENT_GROUP_CHANGED", "PLAYER_SPECIALIZATION_CHANGED" }) do
        pcall(self.RegisterEvent, self, event)
    end
    if ns.Profiles then ns.Profiles.OnContext() end
    lastFormSignature = ns.Forms.Signature()
    ns.Rebuild.Now(true)
    builtOnLogin = true
    ns.KeyBindings.UpdateClickMode()
    ns.KeyBindings.Refresh()
    -- One short line the first time each character logs in, so a new user
    -- learns paging exists and where it is configured. Never repeated.
    if ns.Settings.IntroSeen and not ns.Settings.IntroSeen() then
        local db = ns.Settings.Get()
        if db and db.enabled then
            U.Print("Form paging is on. Open /dabp config to set form pages and extra bars.")
        else
            U.Print("Form paging is off. Run /dabp on to enable it; /dabp config sets form pages.")
        end
        ns.Settings.MarkIntroSeen()
    end
end

local function OnRegenEnabled()
    if ns.Profiles then ns.Profiles.OnContext() end
    ns.Rebuild.FlushPending()
    ns.KeyBindings.FlushPending()
end

local function OnFormListEvent()
    local signature = ns.Forms.Signature()
    if signature == lastFormSignature and not ns.Rebuild.IsPending() then return end
    lastFormSignature = signature
    ns.Rebuild.Request()
end

local function OnSpellDataLoaded(_, spellID, success)
    if not ns.Forms.TakePendingSpell(spellID) or not success then return end
    OnFormListEvent()
end

local function OnBindingsUpdated()
    ns.KeyBindings.Refresh()
end

local function OnCVarUpdated(_, cvarName)
    ns.KeyBindings.OnCVarUpdate(cvarName)
end

local function NeedsRescan()
    local info = ns.Attach.Info()
    return ns.BarScan.NeedsMainRescan() or info.missingSelected
end

local function OnEnteringWorld()
    if ns.Profiles then ns.Profiles.OnContext() end
    -- Skip a back-to-back rebuild on the initial login when OnPlayerLogin just
    -- attached the live bars; still schedule the delayed check for addons that
    -- finish building or replacing bars a moment after entering the world.
    if builtOnLogin then
        builtOnLogin = false
        if NeedsRescan() then ns.Rebuild.Request(true) end
    else
        ns.Rebuild.Request(true)
    end
    if C_Timer and C_Timer.After then
        C_Timer.After(C.LATE_REBUILD_DELAY, function()
            if NeedsRescan() then ns.Rebuild.Request(true) end
        end)
    end
end

local function OnProfileContext(_, unit)
    if unit == nil or type(unit) ~= "string" or unit == "player" then
        if ns.Profiles then ns.Profiles.OnContext() end
    end
end

-- Registered events that need no work of their own. They still have to be
-- in the table: an event with no entry falls through to OnFormListEvent,
-- and these must not trigger a form-list check. Some exist only so
-- ns.Workflow.OnEvent (called for every event below) can see them.
local function Ignore() end

local handlers = {
    ADDON_LOADED = OnAddonLoaded,
    PLAYER_LOGIN = OnPlayerLogin,
    PLAYER_REGEN_ENABLED = OnRegenEnabled,
    SPELL_DATA_LOAD_RESULT = OnSpellDataLoaded,
    PLAYER_ENTERING_WORLD = OnEnteringWorld,
    UPDATE_BINDINGS = OnBindingsUpdated,
    CVAR_UPDATE = OnCVarUpdated,
    UPDATE_SHAPESHIFT_FORM = Ignore,
    UPDATE_STEALTH = Ignore,
    PLAYER_REGEN_DISABLED = Ignore,
    ACTIONBAR_PAGE_CHANGED = Ignore,
    ACTIONBAR_SLOT_CHANGED = Ignore,
    ACTIVE_TALENT_GROUP_CHANGED = function() if ns.Profiles then ns.Profiles.OnContext() end end,
    PLAYER_SPECIALIZATION_CHANGED = OnProfileContext,
    PLAYER_DEAD = Ignore,
    PLAYER_ALIVE = OnProfileContext,
    PLAYER_UNGHOST = OnProfileContext,
}

-- Game events arrive in bursts, and each one used to refresh the config
-- panel in full. Refresh the first event of a burst at once and run one
-- trailing refresh after the burst settles, like the rebuild debounce.
local panelCooling, panelTrailing = false, false
local function QueuePanelRefresh(urgent)
    if not ns.MappingPanel then return end
    -- Refresh is a no-op while the panel is hidden; don't spend timers on it.
    local panel = ns.MappingPanel.Frame and ns.MappingPanel.Frame()
    if not panel or not panel:IsShown() then return end
    -- Combat transitions toggle the panel's keyboard capture, and capture
    -- must track combat at once: refresh now instead of waiting out the
    -- debounce. This refresh covers any trailing one already queued.
    if urgent then
        panelTrailing = false
        ns.MappingPanel.Refresh()
        return
    end
    if not (C_Timer and C_Timer.After) then
        ns.MappingPanel.Refresh()
        return
    end
    if panelCooling then
        panelTrailing = true
        return
    end
    panelCooling = true
    ns.MappingPanel.Refresh()
    C_Timer.After(C.REBUILD_DEBOUNCE, function()
        panelCooling = false
        if panelTrailing then
            panelTrailing = false
            QueuePanelRefresh()
        end
    end)
end

local function OnEvent(self, event, arg1, arg2)
    local handler = handlers[event]
    if handler then handler(self, arg1, arg2) else OnFormListEvent() end
    if ns.Workflow and ns.Workflow.OnEvent then ns.Workflow.OnEvent(event, arg1, arg2) end
    QueuePanelRefresh(event == "PLAYER_REGEN_ENABLED" or event == "PLAYER_REGEN_DISABLED")
end

function E.Install()
    local frame = ns.Frames.events
    frame:SetScript("OnEvent", OnEvent)
    frame:RegisterEvent("ADDON_LOADED")
    frame:RegisterEvent("PLAYER_LOGIN")
end
