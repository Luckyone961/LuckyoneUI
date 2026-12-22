local _, Private = ...

if not Private.ElvUI then
	return
end

local next = next
local select = select
local unpack = unpack

local abs = math.abs
local floor = math.floor
local max = math.max

local hooksecurefunc = hooksecurefunc
local InCombatLockdown = InCombatLockdown

local _G = _G

local E = unpack(ElvUI)
local S = E:GetModule('Skins')

local function HandleItemButton(button)
	if not button.IsSkinned then
		button:SetNormalTexture(E.ClearTexture)
		button:SetTemplate()
		button.Center:SetDrawLayer('BACKGROUND', -1)
		button:StyleButton()

		button.icon:SetInside()
		button.cooldown:SetInside()

		button.flatBorder:SetAlpha(0)

		if button.bisBorder then
			button.bisBorder:SetAlpha(0)
		end

		button.IsSkinned = true
	end

	-- The classic skin resets the crop
	button.icon:SetTexCoords()

	-- Gold border on a queued swap
	if button.queueBorder:IsShown() or (button.bisBorder and button.bisBorder:IsShown()) then
		button:SetBackdropBorderColor(1, 0.8, 0.1)
	else
		button:SetBackdropBorderColor(unpack(E.media.bordercolor))
	end
end

local function HandleBar(frame, buttons, hideBorder)
	if not frame.backdrop then
		frame:CreateBackdrop('Transparent', nil, nil, nil, nil, nil, nil, true)
	end

	frame:SetBackdrop()
	frame.backdrop:SetShown(not hideBorder)

	for _, button in next, buttons do
		HandleItemButton(button)
	end
end

local function Axis_Layout(shown, axis, size)
	local inset, step
	for _, button in next, shown do
		local offset = abs((select(axis, button:GetPoint())))
		if not inset or offset < inset then
			inset = offset
		end
	end

	for _, button in next, shown do
		local distance = abs((select(axis, button:GetPoint()))) - inset
		if distance > 0.5 and (not step or distance < step) then
			step = distance
		end
	end

	if not step then return end

	local offsets, count = {}, 0
	for _, button in next, shown do
		local offset = select(axis, button:GetPoint())
		local index = floor((abs(offset) - inset) / step + 0.5)

		offsets[button] = (offset < 0 and -1 or 1) * (inset + index * size)
		count = max(count, index + 1)
	end

	return offsets, count * size - 2 + inset * 2
end

local function Bar_Layout(frame, buttons)
	local shown = {}
	for _, button in next, buttons do
		if button:IsShown() and button:GetPoint() then
			shown[#shown + 1] = button
		end
	end

	local first = shown[1]
	if not first then return end

	local size = first:GetWidth() + 2
	local xOffsets, width = Axis_Layout(shown, 4, size)
	local yOffsets, height = Axis_Layout(shown, 5, size)

	for _, button in next, shown do
		local point, relativeTo, relativePoint, x, y = button:GetPoint()
		button:ClearAllPoints()
		button:SetPoint(point, relativeTo, relativePoint, xOffsets and xOffsets[button] or x, yOffsets and yOffsets[button] or y)
	end

	if width then
		frame:SetWidth(width)
	end

	if height then
		frame:SetHeight(height)
	end
end

local function Update(addon)
	local window = addon.window
	if not window then return end

	local db = _G.TrinketMenuDB
	HandleBar(window, addon.slotButtons, db.hideFrameBorder)

	local gearFrame = addon.gearFrame
	if gearFrame then
		HandleBar(gearFrame, gearFrame.buttons, db.hideFrameBorder)
	end

	local menu = addon.itemMenu
	if menu then
		HandleBar(menu, menu.buttons, db.hideMenuBorder)

		if menu:IsShown() then
			Bar_Layout(menu, menu.buttons)

			if db.hideMenuBorder then
				local point, anchor, relativePoint, x, y = menu:GetPoint()
				menu:ClearAllPoints()
				menu:Point(point, anchor, relativePoint, x > 0.5 and 2 or x < -0.5 and -2 or 0, y > 0.5 and 2 or y < -0.5 and -2 or 0)
			end
		end
	end

	local pinned = addon.pinned
	if pinned then
		HandleBar(pinned, pinned.buttons, db.hideMenuBorder)

		if pinned:IsShown() then
			Bar_Layout(pinned, pinned.buttons)
		end
	end

	-- Pinned gear list, one row per gear slot
	local pinnedGear = addon.pinnedGear
	if pinnedGear then
		HandleBar(pinnedGear, pinnedGear.buttons, db.hideMenuBorder)

		if pinnedGear:IsShown() then
			Bar_Layout(pinnedGear, pinnedGear.buttons)
		end
	end
end

-- Secure weapon lists for combat
local function PrepareCombatLists(addon)
	local lists = addon.combatLists
	if not lists or InCombatLockdown() then return end

	for _, list in next, lists do
		HandleBar(list, list.buttons)
		Bar_Layout(list, list.buttons)
	end
end

local function UpdateLockAppearance(addon)
	Update(addon)

	local window = addon.window
	if not window or InCombatLockdown() then return end

	Bar_Layout(window, addon.slotButtons)

	local gearFrame = addon.gearFrame
	if gearFrame then
		Bar_Layout(gearFrame, gearFrame.buttons)
	end
end

local function Button_UpdateBorder(button)
	button:SetBackdropBorderColor(unpack(button:IsHighlightLocked() and E.media.rgbvaluecolor or E.media.bordercolor))
end

local function HandleButton(button)
	S:HandleButton(button)

	hooksecurefunc(button, 'LockHighlight', Button_UpdateBorder)
	hooksecurefunc(button, 'UnlockHighlight', Button_UpdateBorder)
	button:HookScript('OnLeave', Button_UpdateBorder)
	Button_UpdateBorder(button)
end

local function RefreshQueuePanel(addon)
	local options = addon.options
	local rows = options and options.queueContent.rows
	if not rows then return end

	for _, row in next, rows do
		if not row.IsSkinned then
			S:HandleIcon(row.icon, true)
			S:HandleButton(row.btn)
			S:HandleButton(row.hideBtn)
			HandleButton(row.optBtn)
			S:HandleNextPrevButton(row.up, 'up')
			S:HandleNextPrevButton(row.down, 'down')

			row.IsSkinned = true
		end
	end
end

-- Per item settings next to the options
local function ShowItemOptions(addon)
	local window = addon.options.itemOptions
	if window.IsSkinned then return end

	window:SetTemplate('Transparent')
	S:HandleCloseButton((window:GetChildren()))

	for _, check in next, { window.priority, window.keep, window.idle } do
		S:HandleCheckBox(check)
		check:Size(26)
	end

	S:HandleEditBox(window.delay)

	window.IsSkinned = true
end

-- Saved queues next to the options
local function ToggleProfiles(addon)
	local window = addon.options.profiles
	if window.IsSkinned then return end

	window:SetTemplate('Transparent')
	S:HandleCloseButton((window:GetChildren()))

	S:HandleEditBox(window.name)
	S:HandleButton(window.save)

	for _, row in next, window.rows do
		S:HandleButton(row.load)
		S:HandleButton(row.delete)
	end

	window.IsSkinned = true
end

-- Settings profiles next to the options
local function ToggleSettingsProfiles(addon)
	local window = addon.options.settingsProfiles
	if window.IsSkinned then return end

	window:SetTemplate('Transparent')
	S:HandleCloseButton((window:GetChildren()))

	S:HandleEditBox(window.name)
	S:HandleButton(window.new)

	for _, row in next, window.rows do
		S:HandleButton(row.use)
		S:HandleButton(row.copy)
		S:HandleButton(row.delete)
	end

	window.IsSkinned = true
end

-- Item keys next to the options
local function ToggleItemKeys(addon)
	local window = addon.options.itemKeys
	if window.IsSkinned then return end

	window:SetTemplate('Transparent')
	S:HandleCloseButton((window:GetChildren()))

	for _, row in next, window.rows do
		local icon = row.icon
		icon:SetTemplate()
		icon.back:Hide()
		icon.texture:SetInside()
		icon.texture:SetTexCoords()

		S:HandleButton(row.slot)
		S:HandleButton(row.key)
	end

	window.IsSkinned = true
end

-- Options search results, built on the first search
local function ShowSearchResults(addon)
	local results = addon.options.searchResults
	if not results or results.IsSkinned then return end

	results:SetTemplate('Transparent')

	for _, row in next, results.rows do
		row:GetHighlightTexture():SetColorTexture(1, 1, 1, 0.25)
	end

	results.IsSkinned = true
end

-- Link box for the author's other addons
local function TryOmniCC(addon)
	local box = addon.omniccBox
	if not box or box.IsSkinned then return end

	box:SetTemplate('Transparent')
	S:HandleEditBox(box.edit)
	S:HandleButton(box.close)

	box.IsSkinned = true
end

-- Gear bar slots next to the options
local function ToggleGearSlotPicker(addon)
	local window = addon.gearPicker
	if window.IsSkinned then return end

	window:SetTemplate('Transparent')
	S:HandleCloseButton((window:GetChildren()))

	for _, check in next, window.checks do
		S:HandleCheckBox(check)
	end

	for _, check in next, window.always do
		S:HandleCheckBox(check)
	end

	window.IsSkinned = true
end

local function Skin_Options(addon)
	local frame = addon.options
	if frame.IsSkinned then return end

	-- The close button
	S:HandleCloseButton((frame:GetChildren()))

	-- Main Frame
	frame:SetTemplate('Transparent')

	-- Tabs
	for _, tab in next, frame.tabs do
		HandleButton(tab)
	end

	-- Search box on the title row
	S:HandleEditBox(frame.search)

	for _, button in next, { frame.pulseSplash, frame.omniccSplash, frame.mogitSplash, frame.fnwbSplash, frame.omniccFold } do
		S:HandleButton(button, nil, nil, nil, true)
	end

	for _, panel in next, frame.panels do
		for _, child in next, { panel:GetChildren() } do
			if child:IsObjectType('CheckButton') then
				S:HandleCheckBox(child)

				-- The rows are 24 apart
				child:Size(26)
			elseif child == frame.langDropdown then
				S:HandleDropDownBox(child, child:GetWidth())
			elseif child:IsObjectType('Button') then
				HandleButton(child)
			elseif child:IsObjectType('EditBox') then
				S:HandleEditBox(child)
			end
		end
	end

	S:HandleScrollBar(_G.ForeverTrinketMenuQueueScroll.ScrollBar)

	frame.IsSkinned = true
end

local function Skin_ForeverTrinketMenu()
	if not Private.Addon.db.profile.skins.ForeverTrinketMenu then return end

	local addon = _G.ForeverTrinketMenuEventFrame

	-- Bars, item list, pinned lists and combat lists
	hooksecurefunc(addon, 'CreateGearBar', Update)
	hooksecurefunc(addon, 'PrepareCombatLists', PrepareCombatLists)
	hooksecurefunc(addon, 'RefreshPinned', Update)
	hooksecurefunc(addon, 'RefreshPinnedGear', Update)
	hooksecurefunc(addon, 'ShowItemMenu', Update)
	hooksecurefunc(addon, 'UpdateLockAppearance', UpdateLockAppearance)
	hooksecurefunc(addon, 'UpdateQueueIndicators', Update)

	-- Options
	hooksecurefunc(addon, 'RefreshQueuePanel', RefreshQueuePanel)
	hooksecurefunc(addon, 'ShowItemOptions', ShowItemOptions)
	hooksecurefunc(addon, 'ShowSearchResults', ShowSearchResults)
	hooksecurefunc(addon, 'ToggleGearSlotPicker', ToggleGearSlotPicker)
	hooksecurefunc(addon, 'ToggleItemKeys', ToggleItemKeys)
	hooksecurefunc(addon, 'ToggleOptions', Skin_Options)
	hooksecurefunc(addon, 'ToggleProfiles', ToggleProfiles)
	hooksecurefunc(addon, 'ToggleSettingsProfiles', ToggleSettingsProfiles)
	hooksecurefunc(addon, 'TryOmniCC', TryOmniCC)

	UpdateLockAppearance(addon)
end

S:AddCallbackForAddon('ForeverTrinketMenu', 'LuckyoneUI_ForeverTrinketMenu', Skin_ForeverTrinketMenu)
