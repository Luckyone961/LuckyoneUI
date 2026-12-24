local _, Private = ...
local LSM = Private.Libs.LSM

if not Private.ElvUI then
	return
end

local ipairs = ipairs
local next = next
local pairs = pairs
local unpack = unpack
local wipe = table.wipe

local hooksecurefunc = hooksecurefunc
local UnitExists = UnitExists
local C_NamePlate_GetNamePlateForUnit = C_NamePlate.GetNamePlateForUnit

local E = unpack(ElvUI)
local NP = E:GetModule('NamePlates')

local units = {
	{ unit = 'target', enable = 'targetTextureEnable', texture = 'targetTexture' },
	{ unit = 'focus', enable = 'focusTextureEnable', texture = 'focusTexture' },
}

local desiredPlates = {}
local styledPlates = {}

-- The GUID can be secret, so plates are resolved by unit
local function GetUnitNameplate(unit)
	if not UnitExists(unit) then return end

	local blizzPlate = C_NamePlate_GetNamePlateForUnit(unit)
	local plate = blizzPlate and blizzPlate.unitFrame

	if plate and plate.Health and not plate.widgetsOnly then
		return plate
	end
end

function Private:TargetTextures_Update()
	if not NP.Plates or not E.private.nameplates.enable then return end

	local db = Private.Addon.db.profile.nameplates

	-- Both textures off and nothing left to restore, every plate that spawns lands here
	if not (db.targetTextureEnable or db.focusTextureEnable) and not next(styledPlates) then return end

	-- The units order gives target priority over focus
	wipe(desiredPlates)
	for _, entry in ipairs(units) do
		if db[entry.enable] then
			local plate = GetUnitNameplate(entry.unit)
			if plate and not desiredPlates[plate] then
				desiredPlates[plate] = LSM:Fetch('statusbar', db[entry.texture])
			end
		end
	end

	local defaultTexture
	for plate in pairs(styledPlates) do
		if not desiredPlates[plate] then
			defaultTexture = defaultTexture or LSM:Fetch('statusbar', NP.db.statusbar) or E.media.normTex
			plate.Health:SetStatusBarTexture(defaultTexture)
			styledPlates[plate] = nil
		end
	end

	for plate, texture in pairs(desiredPlates) do
		if styledPlates[plate] ~= texture then
			plate.Health:SetStatusBarTexture(texture)
			styledPlates[plate] = texture
		end
	end
end

function Private:TargetTextures()
	if not E.private.nameplates.enable then return end

	hooksecurefunc(NP, 'Update_StatusBars', function()
		wipe(styledPlates)
		Private:TargetTextures_Update()
	end)

	-- Plates are recycled and keep the last texture, so re-resolve whenever a unit is assigned
	hooksecurefunc(NP, 'UpdatePlateBase', Private.TargetTextures_Update)
end
