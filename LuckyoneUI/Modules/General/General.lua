local _, Private = ...
local General = Private.Modules.General

local hooksecurefunc = hooksecurefunc

local _G = _G

local DELETE_ITEM_CONFIRM_STRING = DELETE_ITEM_CONFIRM_STRING
local StaticPopupDialogs = StaticPopupDialogs

local function PreventLootAutoShow()
	if not (Private.isRetail and Private.Addon.db.profile.qualityOfLife.preventLootAutoShow) then return end

	local GroupLootHistoryFrame = _G.GroupLootHistoryFrame
	if GroupLootHistoryFrame then
		GroupLootHistoryFrame:UnregisterEvent('LOOT_HISTORY_GO_TO_ENCOUNTER')
	end
end

local function EasyDelete_OnShow(frame)
	frame.EditBox:SetText(DELETE_ITEM_CONFIRM_STRING)
end

local function EasyDelete()
	if not Private.Addon.db.profile.qualityOfLife.easyDelete then return end

	hooksecurefunc(StaticPopupDialogs.DELETE_GOOD_ITEM, 'OnShow', EasyDelete_OnShow)
	hooksecurefunc(StaticPopupDialogs.DELETE_GOOD_QUEST_ITEM, 'OnShow', EasyDelete_OnShow)
end

-- This sets (NamePlateFriendlyFrameOptions.updateNameUsesGetUnitName = nil) without tainting
local function RemoveNameplateRealm()
	if not (Private.isModern and Private.Addon.db.profile.misc.removeNameplateRealm) then return end
	_G.TextureLoadingGroupMixin.RemoveTexture({textures = _G.NamePlateFriendlyFrameOptions}, 'updateNameUsesGetUnitName')
end

function General:OnLogin()
	if Private.isRetail or Private.isMists then
		Private:AutoAcceptRole()
	end
	if Private.isRetail then
		Private:AutoDismount()
	end
	EasyDelete()
	Private:ExpandMerchant()
	if Private.isClassic or Private.isTBC then
		Private:ExpandQuestLog()
	end
	Private:FasterLoot()
	Private:MovableFrames()
	PreventLootAutoShow()
	Private:PrivacyOverlay()
	if Private.isRetail or Private.isMists then
		Private:QuickSignup()
	end
	RemoveNameplateRealm()
end

function General:OnEnable()
	Private:DisabledFrames()
end
