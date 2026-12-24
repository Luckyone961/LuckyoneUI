local Name, Private = ...
local L = Private.L
local LDB = Private.Libs.LDB
local LDBI = Private.Libs.LDBI
local LSM = Private.Libs.LSM
local Core = Private.Modules.Core

local gsub = string.gsub
local max = math.max
local min = math.min
local next = next
local pairs = pairs
local print = print
local strfind = string.find
local strlower = string.lower
local tonumber = tonumber
local wipe = table.wipe

local C_UI = C_UI
local CopyTable = CopyTable
local DisableAddOn = C_AddOns.DisableAddOn
local EnableAddOn = C_AddOns.EnableAddOn
local GetAddOnEnableState = C_AddOns.GetAddOnEnableState
local GetAddOnInfo = C_AddOns.GetAddOnInfo
local GetCursorPosition = GetCursorPosition
local GetCVar = C_CVar.GetCVar
local GetCVarBool = C_CVar.GetCVarBool
local GetNumAddOns = C_AddOns.GetNumAddOns
local InCombatLockdown = InCombatLockdown
local IsShiftKeyDown = IsShiftKeyDown
local LoadAddOn = C_AddOns.LoadAddOn
local MergeTable = MergeTable
local SetCVar = C_CVar.SetCVar

local _G = _G
local UIParent = _G.UIParent

local Settings_OpenToCategory = _G.Settings.OpenToCategory
local SlashCmdList = _G.SlashCmdList
local StaticPopup_Show = _G.StaticPopup_Show
local StaticPopup_StandardEditBoxOnEscapePressed = _G.StaticPopup_StandardEditBoxOnEscapePressed
local StaticPopupDialogs = _G.StaticPopupDialogs

local ACCEPT = ACCEPT
local CANCEL = CANCEL
local OKAY = OKAY

-- Keep these enabled in debug mode
local AddOns = {
	ElvUI = true,
	ElvUI_Libraries = true,
	ElvUI_Options = true,
	LuckyoneUI = true
}

function Private:Print(msg, installer)
	print(Private.Name .. ': ' .. msg)

	if installer then
		Private.Installer:ShowStatus(msg)
	end
end

function Private:ResetDefaults(db, defaults)
	local enable = db.enable
	MergeTable(wipe(db), CopyTable(defaults))
	db.enable = enable
end

function Private:SetFont(text, font, size, outline)
	local shadow = strfind(outline, 'SHADOW')
	if shadow then
		outline = gsub(outline, 'SHADOW', '')
	end

	text:SetFont(LSM:Fetch('font', font), size, outline == 'NONE' and '' or outline)
	-- Same as ElvUI - lighter under an outline
	text:SetShadowColor(0, 0, 0, shadow and (outline == '' and 1 or 0.6) or 0)
	text:SetShadowOffset(1, -1)
end

-- The list frame keeps rows, offset, total, visible, dropCount and a marker, its Layout fills the rows from the offset
local function DragList_ScrollTo(frame, offset)
	offset = min(max(offset, 0), max(frame.total - frame.visible, 0))
	if offset == frame.offset then return end

	frame.offset = offset
	frame.Layout(frame)

	frame.dropIndex = nil
end

local function DragList_OnMouseWheel(frame, delta)
	DragList_ScrollTo(frame, frame.offset - delta)
end

local function DropIndex(frame, y)
	for index = 1, frame.dropCount do
		if y >= frame.rows[index]:GetBottom() then
			return frame.offset + index
		end
	end

	return frame.offset + frame.dropCount
end

local function DragScroll(frame, y, elapsed)
	-- Nothing to scroll, spare rows past the end have no position either
	if frame.total <= frame.visible then return end

	local direction = 0

	if y > frame.rows[1]:GetTop() then
		direction = -1
	elseif y < frame.rows[frame.visible]:GetBottom() then
		direction = 1
	end

	if direction == 0 then
		frame.scrollWait = nil
		return
	end

	frame.scrollWait = (frame.scrollWait or 0.15) - elapsed
	if frame.scrollWait > 0 then return end

	frame.scrollWait = 0.15
	DragList_ScrollTo(frame, frame.offset + direction)
end

local function DragList_OnUpdate(frame, elapsed)
	local _, y = GetCursorPosition()
	y = y / frame:GetEffectiveScale()

	DragScroll(frame, y, elapsed or 0)

	local index = DropIndex(frame, y)
	if index == frame.dropIndex then return end

	local row = frame.rows[index - frame.offset]
	if not row then return end

	frame.dropIndex = index

	local marker = frame.marker
	marker:ClearAllPoints()

	if index <= frame.dragIndex then
		marker:SetPoint('BOTTOMLEFT', row, 'TOPLEFT', 0, 0)
		marker:SetPoint('BOTTOMRIGHT', row, 'TOPRIGHT', 0, 0)
	else
		marker:SetPoint('TOPLEFT', row, 'BOTTOMLEFT', 0, 0)
		marker:SetPoint('TOPRIGHT', row, 'BOTTOMRIGHT', 0, 0)
	end
end

function Private:DragList_Init(frame, layout)
	frame.Layout = layout
	frame.rows = {}
	frame.offset, frame.total, frame.visible = 0, 0, 0

	frame:EnableMouseWheel(true)
	frame:SetScript('OnMouseWheel', DragList_OnMouseWheel)
end

function Private:DragList_Start(frame, row)
	frame.dragIndex = row.index
	frame.dropIndex = nil
	frame.scrollWait = nil

	row:SetAlpha(0.4)
	frame.marker:Show()
	frame:SetScript('OnUpdate', DragList_OnUpdate)

	DragList_OnUpdate(frame)
end

function Private:DragList_Stop(frame)
	local from, to = frame.dragIndex, frame.dropIndex

	frame:SetScript('OnUpdate', nil)
	frame.dragIndex, frame.dropIndex, frame.scrollWait = nil, nil, nil
	frame.marker:Hide()

	return from, to
end

local function OpenSettings()
	if Private.ElvUI then
		local E = ElvUI[1]
		E:ToggleOptions('LuckyoneUI')
		E:Config_UpdateSize(true)
	elseif Private.SettingsCategoryID then
		if InCombatLockdown() then return end

		Settings_OpenToCategory(Private.SettingsCategoryID)
	end
end

local function ToggleInstaller()
	if Private.Installer:IsShown() then
		Private.Installer:Hide()
	else
		Private.Installer:Show()
	end
end

local function SetMinimapHidden(hide)
	Private.Addon.db.profile.minimap.hide = hide

	if hide then
		LDBI:Hide(Name)
	else
		LDBI:Show(Name)
	end
end

local LuckyoneLDB = LDB:NewDataObject(Name, {
	type = 'data source',
	text = Private.Name,
	icon = 'Interface\\AddOns\\LuckyoneUI\\Media\\Textures\\Compartment.png',
	OnClick = function(_, button)
		if button == 'LeftButton' then
			OpenSettings()
		elseif button == 'RightButton' then
			if IsShiftKeyDown() then
				SetMinimapHidden(true)
			else
				ToggleInstaller()
			end
		end
	end,
	OnTooltipShow = function(tooltip)
		tooltip:AddLine(Private.Name)
		tooltip:AddLine('\n')
		tooltip:AddLine(L["Minimap_Tooltip"])
	end,
})

LuckyoneUI_OnAddonCompartmentClick = OpenSettings

StaticPopupDialogs['LUCKYONE_RL'] = {
	text = L["Reload required - continue?"],
	button1 = ACCEPT,
	button2 = CANCEL,
	OnAccept = function() C_UI.Reload() end,
	whileDead = 1,
	hideOnEscape = false,
}

StaticPopupDialogs['LUCKYONE_EDITBOX'] = {
	text = Private.Name,
	button1 = OKAY,
	hasEditBox = 1,
	-- Pooled dialogs keep the letter limit of the last popup, 0 lifts it for long strings
	maxLetters = 0,
	-- Blizzard sets the box width again on every show
	OnShow = function(self, data)
		local editBox = self.EditBox
		editBox:SetAutoFocus(false)
		editBox:SetWidth(280)
		editBox.temptxt = data
		editBox:SetText(data)
		editBox:SetJustifyH('CENTER')
	end,
	-- The pooled editbox goes back to Blizzard's defaults for the next popup
	OnHide = function(self)
		local editBox = self.EditBox
		editBox:SetAutoFocus(true)
		editBox:SetJustifyH('LEFT')
		editBox.temptxt = nil
	end,
	EditBoxOnEnterPressed = StaticPopup_StandardEditBoxOnEscapePressed,
	EditBoxOnEscapePressed = StaticPopup_StandardEditBoxOnEscapePressed,
	EditBoxOnTextChanged = function(self)
		if self.temptxt and self:GetText() ~= self.temptxt then
			self:SetText(self.temptxt)
		end
		self:HighlightText()
	end,
	whileDead = 1,
	hideOnEscape = 1,
}

function Core:UpdateScale()
	if Private.ElvUI or not GetCVarBool('useUiScale') then return end

	-- UIParent holds protected frames, try again after combat
	if InCombatLockdown() then
		self:RegisterEvent('PLAYER_REGEN_ENABLED', 'UpdateScale')
		return
	end

	self:UnregisterEvent('PLAYER_REGEN_ENABLED')

	local scale = tonumber(GetCVar('uiScale'))
	if scale and scale < UIParent:GetScale() then
		UIParent:SetScale(scale)
	end
end

local function WeeklyRewards()
	LoadAddOn('Blizzard_WeeklyRewards')

	local frame = _G.WeeklyRewardsFrame
	if not frame then return end

	frame:SetShown(not frame:IsShown())
end

local commands = {
	install = ToggleInstaller,
	config = OpenSettings,
	minimap = function() SetMinimapHidden(not Private.Addon.db.profile.minimap.hide) end,
}

local function Toggles(msg)
	local command = commands[strlower(msg)]
	if command then
		command()
	end
end

local function DebugMode(msg)
	local switch = strlower(msg)
	local disabled = Private.Addon.db.global.DebugDisabledAddOns

	-- GUID like Blizzard's AddOn list
	if switch == 'on' then
		for i = 1, GetNumAddOns() do
			local name = GetAddOnInfo(i)
			if not AddOns[name] and GetAddOnEnableState(name, Private.myGUID) > 0 then
				DisableAddOn(name, Private.myGUID)
				disabled[name] = true
			end
		end
		SetCVar('scriptErrors', 1)
		C_UI.Reload()
	elseif switch == 'off' then
		if next(disabled) then
			for name in pairs(disabled) do
				EnableAddOn(name, Private.myGUID)
			end
			wipe(disabled)
			C_UI.Reload()
		end
	else
		Private:Print('/luckydebug on - /luckydebug off')
	end
end

local function LoadCommands()
	_G.SLASH_LUCKYONEUI1 = '/lucky'
	SlashCmdList.LUCKYONEUI = Toggles
	if Private.isModern then
		commands.untrack = function() Private:UntrackAllQuests() end
	end
	if Private.isRetail then
		_G.SLASH_LUCKYONEUI_WEEKLY1 = '/vault'
		_G.SLASH_LUCKYONEUI_WEEKLY2 = '/weekly'
		SlashCmdList.LUCKYONEUI_WEEKLY = WeeklyRewards
	end
	if Private.ElvUI then
		commands.bars = function() Private:ActionBarConverter() end
		if Private.isModern then
			commands.toggle = function() Private:DamageMeter_Toggle() end
		end
		_G.SLASH_LUCKYONEUI_DEBUG1 = '/luckydebug'
		SlashCmdList.LUCKYONEUI_DEBUG = DebugMode
	end
	-- Temporary, undocumented
	_G.SLASH_LUCKYONEUI_BINDS1 = '/lbinds'
	SlashCmdList.LUCKYONEUI_BINDS = function() StaticPopup_Show('LUCKYONE_KEYBINDS') end
	_G.SLASH_LUCKYONEUI_CHARSV1 = '/lcharsv'
	SlashCmdList.LUCKYONEUI_CHARSV = function() StaticPopup_Show('LUCKYONE_CHARSV') end
end

function Core:OnLogin(initLogin)
	-- Debug mode only has to survive a reload
	if initLogin then
		wipe(Private.Addon.db.global.DebugDisabledAddOns)
	end

	if Private.itsLuckyone then
		Private.Addon.db.global.dev = true
	end
end

function Core:OnEnable()
	LDBI:Register(Name, LuckyoneLDB, Private.Addon.db.profile.minimap)
	LoadCommands()

	if not Private.ElvUI then
		self:UpdateScale()
		self:RegisterEvent('UI_SCALE_CHANGED', 'UpdateScale')
	end
end
