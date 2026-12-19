local _, Private = ...

if not Private.ElvUI then
	return
end

local next = next
local unpack = unpack

local hooksecurefunc = hooksecurefunc

local E = unpack(ElvUI)
local S = E:GetModule('Skins')

local function SkinSidePanel(panel)
	local closeButton = panel:GetChildren()
	S:HandleCloseButton(closeButton)

	-- Only 20px, keep the full hit area
	closeButton:SetHitRectInsets(0, 0, 0, 0)

	panel:SetTemplate()
	panel.IsSkinned = true
end

-- Slider, checkboxes and text buttons
local function SkinOptions(panel)
	for _, child in next, { panel:GetChildren() } do
		if child:IsObjectType('CheckButton') then
			S:HandleCheckBox(child)
		elseif child:IsObjectType('Slider') then
			S:HandleSliderFrame(child)
		elseif child:IsObjectType('Button') and child:GetText() then
			S:HandleButton(child)
		end
	end
end

-- Settings panel
local function SettingsGear_OnClick()
	local panel = AccountPlayedSettingsPanel
	if panel.IsSkinned then return end

	SkinSidePanel(panel)
	SkinOptions(panel)
end

-- Character list
local function ShowCharPanel()
	local panel = AccountPlayed.charPanel
	if panel.IsSkinned then return end

	SkinSidePanel(panel)
end

-- Runs once the main window and its gear exist
local function AttachSettingsGear(frame)
	if frame.IsSkinned then return end

	-- Main Frame
	local resizeGrip, closeButton = frame:GetChildren()
	frame:SetTemplate('Transparent')
	S:HandleCloseButton(closeButton, frame, 0, 0)
	S:HandleScrollBar(frame.scrollFrame.ScrollBar)
	S:HandleCheckBox(frame.formatCheckbox)

	resizeGrip:Point('BOTTOMRIGHT', -1, 1)

	-- Class bars
	for _, row in next, AccountPlayed.popupRows do
		S:HandleStatusBar(row.bar)
	end

	frame.settingsGear:HookScript('OnClick', SettingsGear_OnClick)
	frame.IsSkinned = true
end

local function Skin_AccountPlayed()
	if not Private.Addon.db.profile.skins.AccountPlayed then return end

	hooksecurefunc(AccountPlayed, 'AttachSettingsGear', AttachSettingsGear)
	hooksecurefunc(AccountPlayed, 'ShowCharPanel', ShowCharPanel)

	-- Blizzard options page, the addon builds it at PLAYER_LOGIN
	local slider = AccountPlayedOptionsTextScaleSlider
	if slider then
		SkinOptions(slider:GetParent())
	end
end

S:AddCallbackForAddon('AccountPlayed', 'LuckyoneUI_AccountPlayed', Skin_AccountPlayed)
