local _, Private = ...

if not Private.ElvUI then
	return
end

local next = next
local unpack = unpack

local hooksecurefunc = hooksecurefunc
local RunNextFrame = RunNextFrame

local E = unpack(ElvUI)
local S = E:GetModule('Skins')

local function SkinPanel()
	local panel = LayerSwapPanel
	if not panel or panel.IsSkinned then return end

	panel.bg:Hide()

	-- The Panel edges option toggles their shown state
	for _, edge in next, panel.edges do
		edge:SetAlpha(0)
	end

	panel:SetTemplate('Transparent')
	S:HandleCloseButton(panel.closeButton, panel, 0, -4)

	for _, button in next, { panel.lineButton, panel.swapButton, panel.hostButton } do
		S:HandleButton(button)
	end

	panel.IsSkinned = true
end

local function HookMiniBar()
	hooksecurefunc(LayerSwapMini, 'IsShown', SkinPanel)
end

local function Skin_LayerSwap()
	if not Private.Addon.db.profile.skins.LayerSwap then return end

	-- The mini bar is built in the addon's PLAYER_LOGIN handler
	RunNextFrame(HookMiniBar)
end

S:AddCallbackForAddon('LayerSwap', 'LuckyoneUI_LayerSwap', Skin_LayerSwap)
