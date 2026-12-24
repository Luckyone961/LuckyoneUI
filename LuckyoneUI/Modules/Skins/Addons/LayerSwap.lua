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

local skinned, numChildren

local function SkinPanel(panel)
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
end

-- The panel is unnamed and built on first use
local function FindPanel()
	if skinned then return end

	-- The mini bar gets here every second, only scan after a change
	local count = UIParent:GetNumChildren()
	if count == numChildren then return end
	numChildren = count

	for _, child in next, { UIParent:GetChildren() } do
		if not child:IsForbidden() and child.swapButton and child.hostButton then
			skinned = true
			SkinPanel(child)
			break
		end
	end
end

local function HookMiniBar()
	hooksecurefunc(LayerSwapMini, 'IsShown', FindPanel)
end

local function Skin_LayerSwap()
	if not Private.Addon.db.profile.skins.LayerSwap then return end

	-- The mini bar is built in the addon's PLAYER_LOGIN handler
	RunNextFrame(HookMiniBar)
end

S:AddCallbackForAddon('LayerSwap', 'LuckyoneUI_LayerSwap', Skin_LayerSwap)
