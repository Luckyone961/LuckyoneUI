local _, Private = ...
local L = Private.L

if not Private.ElvUI then
	return
end

local ipairs = ipairs
local pairs = pairs
local unpack = unpack

local E = unpack(ElvUI)

local function Add(list, ids)
	for _, id in ipairs(ids) do
		list[id] = list[id] or { enabled = true, color = { r = 1, g = 1, b = 1 } }
	end
end

function Private:Setup_Filters(installer)
	local aurawatch = E.global.unitframe.aurawatch

	local ids = {
		DRUID = { 21849, 467, 1126, 8936, 408120, 774, 29166 },
		PALADIN = { 19740, 25894, 1044, 25782, 6940, 19746, 1022, 19742, 19977, 465 },
		PRIEST = { 6346, 139, 27683, 1243, 10060, 402004, 17, 27681, 14752, 401877, 21562, 976 },
		SHAMAN = { 8072, 25909, 10596, 8182, 29203, 8185, 16237, 16191, 5677, 5672, 408521 },
		MAGE = { 1008, 604, 1459, 23028, 130, 400735 },
		WARLOCK = { 2970, 6512, 11743, 5697 },
		HUNTER = { 19506, 13159, 20043 },
		WARRIOR = { 6673 }
	}

	for class, classIDs in pairs(ids) do
		Add(aurawatch[class], classIDs)
	end

	aurawatch['PRIEST'][6346] = { -- Fear Ward
		['enabled'] = true,
		['color'] = { r = 0.89, g = 0.45, b = 0 },
		['point'] = 'BOTTOMRIGHT',
		['yOffset'] = -1,
		['anyUnit'] = true,
		['style'] = 'texturedIcon',
		['xOffset'] = 1,
	}
	aurawatch['PRIEST'][139] = { -- Renew
		['enabled'] = true,
		['point'] = 'TOPLEFT',
		['yOffset'] = 1,
		['style'] = 'texturedIcon',
		['xOffset'] = -1,
	}
	aurawatch['PRIEST'][27683] = { -- Prayer of Shadow Protection
		['enabled'] = true,
		['yOffset'] = -1,
		['style'] = 'texturedIcon',
		['xOffset'] = 25,
	}
	aurawatch['PRIEST'][1243] = { -- Power Word: Fortitude
		['enabled'] = true,
		['point'] = 'BOTTOMLEFT',
		['yOffset'] = -1,
		['style'] = 'texturedIcon',
		['xOffset'] = -1,
	}
	aurawatch['PRIEST'][10060] = { -- Power Infusion
		['enabled'] = true,
		['color'] = { r = 0.17, g = 1, b = 0.45 },
		['point'] = 'TOP',
		['yOffset'] = 1,
		['style'] = 'texturedIcon',
	}
	aurawatch['PRIEST'][402004] = { -- Pain Suppression
		['enabled'] = true,
		['color'] = { r = 0, g = 0, b = 0.83 },
		['point'] = 'TOP',
		['yOffset'] = 1,
		['style'] = 'texturedIcon',
	}
	aurawatch['PRIEST'][17] = { -- Power Word: Shield
		['enabled'] = true,
		['point'] = 'TOPLEFT',
		['yOffset'] = 1,
		['style'] = 'texturedIcon',
		['xOffset'] = 25,
	}
	aurawatch['PRIEST'][27681] = { -- Prayer of Spirit
		['enabled'] = true,
		['point'] = 'BOTTOMLEFT',
		['yOffset'] = -1,
		['style'] = 'texturedIcon',
		['xOffset'] = 12,
	}
	aurawatch['PRIEST'][14752] = { -- Divine Spirit
		['enabled'] = true,
		['point'] = 'BOTTOMLEFT',
		['yOffset'] = -1,
		['style'] = 'texturedIcon',
		['xOffset'] = 12,
	}
	aurawatch['PRIEST'][401877] = { -- Prayer of Mending
		['enabled'] = true,
		['includeIDs'] = { 1240848, 1240849 },
		['color'] = { r = 0, g = 0, b = 0.9 },
		['point'] = 'TOPLEFT',
		['yOffset'] = 1,
		['countY'] = 0,
		['style'] = 'texturedIcon',
		['countX'] = 0,
		['xOffset'] = 12,
	}
	aurawatch['PRIEST'][21562] = { -- Prayer of Fortitude
		['enabled'] = true,
		['point'] = 'BOTTOMLEFT',
		['yOffset'] = -1,
		['style'] = 'texturedIcon',
		['xOffset'] = -1,
	}
	aurawatch['PRIEST'][976] = { -- Shadow Protection
		['enabled'] = true,
		['yOffset'] = -1,
		['style'] = 'texturedIcon',
		['xOffset'] = 25,
	}

	-- Forever matches indicators by id only, entries without an ElvUI default get none back on reload
	-- TBC and Forever watch some ranks through another entry's includeIDs, ours would be a duplicate
	for class, classIDs in pairs(ids) do
		for _, id in ipairs(classIDs) do
			local mainID = E.Filters.Included[id]
			if mainID and aurawatch[class][mainID] then
				aurawatch[class][id] = nil
			else
				aurawatch[class][id].id = id
			end
		end

		for _, aura in pairs(aurawatch[class]) do
			aura.style = 'texturedIcon'
		end
	end

	Private:Print(L["Custom ElvUI aura filters loaded."], installer)
end
