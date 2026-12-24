local _, Private = ...

if not Private.ElvUI then
	return
end

local unpack = unpack

local E = unpack(ElvUI)
local S = E:GetModule('Skins')

local function Skin_NovaWorldBuffs()
	if not Private.Addon.db.profile.skins.NovaWorldBuffs then return end

	local layerFrame = MinimapLayerFrame
	if not layerFrame then return end

	S:HandleFrame(layerFrame)

	-- NWB gives its version window tooltip the same global name
	S:HandleFrame(layerFrame.tooltip)

	layerFrame:ClearAllPoints()
	layerFrame:Point('BOTTOMLEFT', Minimap, -1, -1)

	layerFrame:SetMovable(false)

	-- Adjust the actual size to fit our template, NWB re-applies .width on every layer update
	layerFrame.width = E:Scale(52)
	layerFrame:Size(52, 18)
end

S:AddCallbackForAddon('NovaWorldBuffs', 'LuckyoneUI_NovaWorldBuffs', Skin_NovaWorldBuffs)
