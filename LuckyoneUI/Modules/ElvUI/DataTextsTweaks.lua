local _, Private = ...

if not Private.ElvUI then
	return
end

local unpack = unpack

local InCombatLockdown = InCombatLockdown

local E = unpack(ElvUI)
local DT = E:GetModule('DataTexts')

local function UpdateDataTextWidth()
	if InCombatLockdown() or not Private.Addon.db.profile.misc.dataTextsTweaks then return end

	local width = Private.ActionBarsDTWidth[Private:GetActiveLayout()]
	if not width then return end

	local ActionBarsDT = E.global.datatexts.customPanels.Luckyone_ActionBars_DT
	if not ActionBarsDT or ActionBarsDT.width == width then return end

	ActionBarsDT.width = width
	DT:UpdatePanelAttributes('Luckyone_ActionBars_DT', ActionBarsDT)
end

function Private:DataTextsTweaks()
	if not Private.Addon.db.profile.misc.dataTextsTweaks then return end

	if E.data then
		E.data.RegisterCallback(Private, 'OnProfileChanged', UpdateDataTextWidth)
	end

	E:Delay(1, UpdateDataTextWidth)
end
