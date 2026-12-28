local _, AutoQueue = ...
local aqset = nil
local DEFAULT_WIDTH = 640
local DEFAULT_HEIGHT = 400
function AutoQueue:ToggleSettings()
	if aqset == nil then return end
	aqset:Toggle()
end

local function GetCollapsed(key)
	if key == nil then return nil end
	if type(AQTAB) ~= "table" then return nil end
	if type(AQTAB["COLLAPSED"]) ~= "table" then return nil end
	return AQTAB["COLLAPSED"][key]
end

local function SetCollapsed(key, collapsed)
	if key == nil then return end
	if type(AQTAB) ~= "table" then return end
	if type(AQTAB["COLLAPSED"]) ~= "table" then AQTAB["COLLAPSED"] = {} end
	if collapsed then
		AQTAB["COLLAPSED"][key] = true
	else
		AQTAB["COLLAPSED"][key] = nil
	end
end

local function AddCheckbox(key, default, func)
	aqset:AddCheckbox({
		["label"] = "LID_" .. key,
		["search"] = key,
		["value"] = AutoQueue:GV(AQTAB, key, default),
		["func"] = function(value)
			AutoQueue:SV(AQTAB, key, value)
			if func then func(value) end
		end
	})
end

function AutoQueue:InitSettings()
	AQTAB = AQTAB or {}
	AutoQueue:SetVersion()
	AutoQueue:InitLanguage({
		["getDB"] = function() return AQTAB end,
		["key"] = "LANGUAGE"
	})
	AutoQueue:InitAddonDesign({
		["getDB"] = function() return AQTAB end,
		["key"] = "DESIGN",
		["default"] = "modern"
	})
	AQTAB["WHATSNEW"] = AQTAB["WHATSNEW"] or {}
	AutoQueue.WhatsNew = AutoQueue:CreateUIWhatsNew({
		["name"] = "AutoQueueWhatsNew",
		["title"] = format("|T%s:16:16:0:0|t AutoQueue v%s", AutoQueue:GetAddonIcon(), AutoQueue:GetVersion()),
		["db"] = AQTAB["WHATSNEW"],
		["since"] = "2026-12-28",
		["getSettings"] = function() return aqset end
	})
	AutoQueue:AddSlash("aq", AutoQueue.ToggleSettings)
	AutoQueue:AddSlash("autoqueue", AutoQueue.ToggleSettings)
	local savedWidth = AutoQueue:GV(AQTAB, "WINDOWWIDTH", DEFAULT_WIDTH)
	if savedWidth < 560 then savedWidth = DEFAULT_WIDTH end
	aqset = AutoQueue:CreateUIWindow({
		["name"] = "AutoQueueSettings",
		["pTab"] = {"CENTER"},
		["width"] = savedWidth,
		["height"] = AutoQueue:GV(AQTAB, "WINDOWHEIGHT", DEFAULT_HEIGHT),
		["minWidth"] = 560,
		["minHeight"] = 300,
		["navigation"] = "pages",
		["navWidth"] = 192,
		["design"] = AutoQueue:GetDesign(),
		["onResize"] = function(width, height)
			AutoQueue:SV(AQTAB, "WINDOWWIDTH", width)
			AutoQueue:SV(AQTAB, "WINDOWHEIGHT", height)
		end,
		["getCollapsed"] = function(key) return GetCollapsed(key) end,
		["setCollapsed"] = function(key, collapsed) SetCollapsed(key, collapsed) end,
		["title"] = format("|T%s:16:16:0:0|t AutoQueue v%s", AutoQueue:GetAddonIcon(), AutoQueue:GetVersion())
	})

	aqset:SuspendLayout()
	aqset:AddSearch()
	aqset:AddDiscordFooter("https://discord.gg/ANzs7J9ZpA")
	aqset:AddCategory({
		["label"] = "LID_NAV_FEATURES",
		["key"] = "FEATURES",
		["search"] = "FEATURES REQUEUE",
		["level"] = 1,
		["navIcon"] = "Interface\\Icons\\INV_Misc_GroupLooking",
		["navSection"] = "LID_NAV_FEATURES"
	})
	AddCheckbox("REQUEUE", true, function()
		AutoQueue:UpdateDelistBtn()
		AutoQueue:UpdateRelistBtn()
	end)

	aqset:AddCategory({
		["label"] = "LID_GENERAL",
		["key"] = "GENERAL",
		["search"] = "GENERAL",
		["level"] = 1,
		["navIcon"] = "Interface\\Icons\\Trade_Engineering",
		["navSection"] = "LID_NAV_ADDON"
	})
	aqset:AddAddonGeneralSettings({
		["getDB"] = function() return AQTAB end,
		["mmBtnName"] = "AutoQueue",
		["mmBtnKey"] = "MMBTN",
		["mmBtnDefault"] = AutoQueue:GetWoWBuild() ~= "RETAIL",
		["compKey"] = "ADDONCOMPARTMENT",
		["designAdded"] = "2026-12-28",
		["compAdded"] = "2026-12-28",
		["whatsNew"] = AutoQueue.WhatsNew,
		["whatsNewAdded"] = "2026-12-28"
	})

	aqset:ResumeLayout()
	AutoQueue:CreateMinimapButton({
		["name"] = "AutoQueue",
		["icon"] = AutoQueue:GetAddonIcon(),
		["dbtab"] = AQTAB,
		["addoncompEnabled"] = AutoQueue:GV(AQTAB, "ADDONCOMPARTMENT", true),
		["vTT"] = {{format("|T%s:16:16:0:0|t AutoQueue", AutoQueue:GetAddonIcon()), "v" .. AutoQueue:GetVersion()}, {AutoQueue:Trans("LID_LEFTCLICK"), AutoQueue:Trans("LID_OPENSETTINGS")}, {AutoQueue:Trans("LID_RIGHTCLICK"), AutoQueue:Trans("LID_OPENSETTINGS")}, {AutoQueue:Trans("LID_SHIFTRIGHTCLICK"), AutoQueue:Trans("LID_HIDEMINIMAPBUTTON")}},
		["funcL"] = function() AutoQueue:ToggleSettings() end,
		["funcR"] = function() AutoQueue:ToggleSettings() end,
		["funcSR"] = function()
			AutoQueue:SV(AQTAB, "MMBTN", false)
			AutoQueue:MSG("Minimap Button is now hidden.")
			AutoQueue:HideMMBtn("AutoQueue")
			if aqset then aqset:SyncMMBtn("AutoQueue", false) end
		end,
		["dbkey"] = "MMBTN"
	})
	if C_Timer and C_Timer.After then
		C_Timer.After(2, function()
			if not InCombatLockdown() and AutoQueue.WhatsNew then AutoQueue.WhatsNew:ShowIfNew() end
		end)
	elseif not InCombatLockdown() and AutoQueue.WhatsNew then
		AutoQueue.WhatsNew:ShowIfNew()
	end
end
