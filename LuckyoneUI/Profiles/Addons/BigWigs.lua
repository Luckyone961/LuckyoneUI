local _, Private = ...
local L = Private.L

-- Runs only after successful profile import
local function CallbackFunction(accepted)
	if not accepted then return end

	-- Minimap icon
	BigWigsIconDB.hide = true
	Private.Libs.LDBI:Hide('BigWigs')

	-- 1080p
	local scaled = Private.Addon.db.global.scaled
	local bres = BigWigsLoader.db:GetNamespace('BigWigs_Plugins_BattleRes', true)
	if (scaled and bres) then
		bres.profile.position[3] = -489 -- 1440p: -709
		bres.profile.position[4] = -514 -- 1440p: -694
	end

	local block = BigWigsLoader.db:GetNamespace('BigWigs_Plugins_BossBlock', true)
	if block then -- LuckyoneUI hides talking head while keeping its audio
		block.profile.blockTalkingHeads = { false, false, false, false, false, false }
	end

	local auras = BigWigsLoader.db:GetNamespace('BigWigs_Plugins_Auras', true)
	if auras then -- We use ElvUI player frame debuffs with filter strings
		auras.profile.player.disabled = true
	end

	local mplus = BigWigsLoader.db:GetNamespace('MythicPlus', true)
	if mplus then -- MPlusTimer already adds tooltip progress
		mplus.profile.progressTooltip = false
	end

	-- Personal: no alarm and victory sounds
	if Private.itsLuckyone then
		local sounds = BigWigsLoader.db:GetNamespace('BigWigs_Plugins_Sounds', true)
		if sounds then
			sounds.profile.media.Alarm = 'None'
		end

		local victory = BigWigsLoader.db:GetNamespace('BigWigs_Plugins_Victory', true)
		if victory then
			victory.profile.soundName = 'None'
		end
	end
end

-- BigWigs profile
function Private:Setup_BigWigs()
	if not BigWigsAPI then Private:Print('BigWigs ' .. L["is not installed or enabled."]) return end

	-- Profile name
	local name = 'Luckyone'

	-- Profile string
	local importString = [[BW2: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]]

	-- Profile import
	BigWigsAPI.RegisterProfile('LuckyoneUI', importString, name, CallbackFunction)
end
