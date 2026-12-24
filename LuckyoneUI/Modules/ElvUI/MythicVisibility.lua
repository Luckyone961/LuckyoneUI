local _, Private = ...

if not Private.ElvUI then
	return
end

local ipairs = ipairs
local unpack = unpack

local GetInstanceInfo = GetInstanceInfo

local E = unpack(ElvUI)
local UF = E:GetModule('UnitFrames')

local DefaultVisibility = {
	party = '[@raid6,exists][@party1,noexists] hide;show',
	raid1 = '[@raid6,noexists][@raid21,exists] hide;show',
	raid2 = '[@raid21,noexists][@raid31,exists] hide;show',
	raid3 = '[@raid31,noexists] hide;show',
}

local MythicVisibility = {
	party = 'hide',
	raid1 = '[nogroup] hide;show',
	raid2 = 'hide',
	raid3 = 'hide',
}

local GroupFrames = { 'party', 'raid1', 'raid2', 'raid3' }

local function HasVisibility(preset)
	local units = E.db.unitframe.units
	for _, frame in ipairs(GroupFrames) do
		if units[frame].visibility ~= preset[frame] then return end
	end

	return true
end

local function ApplyVisibility(preset)
	if HasVisibility(preset) then return end

	local units = E.db.unitframe.units
	for _, frame in ipairs(GroupFrames) do
		units[frame].visibility = preset[frame]
	end

	-- The headers are secure, ElvUI rebuilds them through its coroutine which waits for combat to end
	-- Skip mode still registers the visibility drivers, the frames themselves did not change
	UF:UpdateAllHeaders(true)
end

local function UpdateRaidVisibility()
	E.db.unitframe.maxAllowedGroups = true

	UF:ZONE_CHANGED_NEW_AREA()

	local _, instanceType, difficultyID = GetInstanceInfo()
	local isMythicRaid = (instanceType == 'raid' and difficultyID == 16)

	ApplyVisibility(isMythicRaid and MythicVisibility or DefaultVisibility)
end

function Private:MythicVisibility()
	-- UpdateAllHeaders hides Blizzard's party frames even with ElvUI unitframes off
	if not UF.Initialized then return end

	if Private.Addon.db.profile.misc.mythicVisibility then
		E:Delay(1, UpdateRaidVisibility)
	elseif HasVisibility(MythicVisibility) then
		ApplyVisibility(DefaultVisibility)
	end
end
