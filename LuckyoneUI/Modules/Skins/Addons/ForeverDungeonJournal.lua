local _, Private = ...

if not Private.ElvUI then
	return
end

local abs = abs
local next = next
local unpack = unpack

local CreateFrame = CreateFrame
local hooksecurefunc = hooksecurefunc
local RunNextFrame = RunNextFrame

local E = unpack(ElvUI)
local S = E:GetModule('Skins')

local FDJ

local function SkinPanel(panel)
	panel:SetBackdrop()
	panel:CreateBackdrop()
end

local function SkinBackdropButton(button)
	button:SetBackdrop()
	S:HandleButton(button, nil, nil, nil, true)
end

local function SkinRowBackdrop(row)
	row:SetBackdrop()
	row:CreateBackdrop('Transparent', nil, nil, nil, nil, nil, nil, true)

	local highlight = row:CreateTexture(nil, 'HIGHLIGHT')
	highlight:SetColorTexture(1, 1, 1, 0.25)
	highlight:SetInside(row.backdrop)
end

-- The selected row is painted in the theme color of the dungeon
local function IsSelectedColor(r, g, b)
	for _, theme in next, FDJ.THEMES do
		local color = theme.rowSelected
		if abs(r - color[1]) < 0.001 and abs(g - color[2]) < 0.001 and abs(b - color[3]) < 0.001 then
			return true
		end
	end

	return false
end

local function Row_SetBackdropColor(row, r, g, b)
	row.selectedTexture:SetShown(IsSelectedColor(r, g, b))
end

local function SkinListRow(row)
	row.IsSkinned = true

	local r, g, b = row:GetBackdropColor()
	SkinRowBackdrop(row)

	local selected = row:CreateTexture(nil, 'BACKGROUND')
	local vr, vg, vb = unpack(E.media.rgbvaluecolor)
	selected:SetColorTexture(vr, vg, vb, 0.25)
	selected:SetInside(row.backdrop)
	row.selectedTexture = selected

	Row_SetBackdropColor(row, r, g, b)
	hooksecurefunc(row, 'SetBackdropColor', Row_SetBackdropColor)
end

local function SkinGlow(glow, r, g, b)
	glow:SetTemplate(nil, nil, true, true)
	glow:SetBackdropColor(0, 0, 0, 0)
	glow:SetBackdropBorderColor(r, g, b)
	glow:SetAllPoints()
end

local function SkinPopupMenu(menu)
	for _, item in next, { menu:GetChildren() } do
		item:GetHighlightTexture():SetColorTexture(1, 1, 1, 0.25)
	end

	menu:SetTemplate('Transparent')
	menu.IsSkinned = true
end

local function SkinQuestRow(row)
	SkinListRow(row)
	SkinGlow(row.completeGlow, 0.12, 1, 0.25)

	row.chainPanel:SetTemplate('Transparent')
end

local function SkinItemButton(button)
	button.IsSkinned = true

	SkinRowBackdrop(button)

	local holder = CreateFrame('Frame', nil, button)
	holder:SetAllPoints()

	local icon = button.icon
	icon:SetTexCoords()
	icon:SetParent(holder)
	icon:CreateBackdrop()
end

local function Tab_UpdateBorder(tab)
	tab:SetBackdropBorderColor(unpack(tab:IsEnabled() and E.media.bordercolor or E.media.rgbvaluecolor))
end

local function Toggle_UpdateBorder(button)
	button:SetBackdropBorderColor(unpack(button:IsHighlightLocked() and E.media.rgbvaluecolor or E.media.bordercolor))
end

local function HandleToggle(button)
	hooksecurefunc(button, 'LockHighlight', Toggle_UpdateBorder)
	hooksecurefunc(button, 'UnlockHighlight', Toggle_UpdateBorder)
	button:HookScript('OnLeave', Toggle_UpdateBorder)
	Toggle_UpdateBorder(button)
end

-- DungeonJournal disables the active tab
local function SkinTab(tab)
	S:HandleButton(tab)

	tab:HookScript('OnEnable', Tab_UpdateBorder)
	tab:HookScript('OnDisable', Tab_UpdateBorder)
	Tab_UpdateBorder(tab)
end

local function BossRow_SetSize(row, width)
	row:Width(width - 9)
end

local function BossContent_SetHeight(content)
	for _, row in next, { content:GetChildren() } do
		if not row.IsSkinned then
			SkinListRow(row)
			row:Width(row:GetWidth() - 9)
			hooksecurefunc(row, 'SetSize', BossRow_SetSize)
		end
	end
end

local function SkinDivider(line)
	line:GetHighlightTexture():SetColorTexture(1, 1, 1, 0.25)
	line.IsSkinned = true
end

local function QuestContent_SetHeight(content)
	local frame = ForeverDungeonJournalFrame
	for _, row in next, { content:GetChildren() } do
		if not row.IsSkinned then
			if row == frame.questRepeatLine or row == frame.questCrumbLine then
				SkinDivider(row)
			else
				SkinQuestRow(row)
			end
		end
	end
end

local function ItemContent_SetHeight(content)
	for _, button in next, { content:GetChildren() } do
		if button.icon and button.name and not button.IsSkinned then
			SkinItemButton(button)
		end
	end
end

local function LootContent_SetHeight(content)
	ItemContent_SetHeight(content)

	local frame = ForeverDungeonJournalFrame
	for _, line in next, { frame.lootRecipeLine, frame.lootSharedLine, frame.lootProbableLine } do
		if not line.IsSkinned then
			SkinDivider(line)
		end
	end
end

local function LootTitle_Show()
	local button = ForeverDungeonJournalFrame.lootCompactButton
	if button and not button.IsSkinned then
		SkinBackdropButton(button)
	end
end

local function FavouritesContent_SetHeight(content)
	for _, row in next, { content:GetChildren() } do
		if row.icon and not row.IsSkinned then
			row:SetHighlightTexture(E.ClearTexture)
			SkinItemButton(row)
			SkinGlow(row.completeGlow, 0.12, 1, 0.25)
		end
	end
end

local function SkinCard(card)
	card.IsSkinned = true

	SkinPanel(card)
	card.backdrop:SetInside(card, 3, 3)
	card.innerGlow:Hide()

	card:HookScript('OnEnter', S.SetModifiedBackdrop)
	card:HookScript('OnLeave', S.SetOriginalBackdrop)
end

local function HomeContent_SetHeight(content)
	for _, card in next, { content:GetChildren() } do
		if card.dungeonName and not card.IsSkinned then
			SkinCard(card)
		end
	end
end

local function HomeTool_OnClick()
	for _, menu in next, { ForeverDungeonJournalOrderMenu, ForeverDungeonJournalViewMenu } do
		if not menu.IsSkinned then
			SkinPopupMenu(menu)
		end
	end
end

local function HomeEdit_ApplyChrome()
	for _, button in next, { ForeverDungeonJournalFrame.homePanel:GetChildren() } do
		if button.fdjKey and not button.IsSkinned then
			SkinBackdropButton(button)
			button:HookScript('OnClick', HomeTool_OnClick)
		end
	end
end

local function PvPPage_Layout()
	local panel = ForeverDungeonJournalPvPPanel
	if not panel then return end

	for _, card in next, { panel.cards:GetChildren() } do
		if not card.IsSkinned then
			SkinCard(card)
		end
	end
end

local function PvPRewards_Open()
	local page = ForeverDungeonJournalPvPRewardsPage
	if not page or page.IsSkinned then return end
	page.IsSkinned = true

	for _, button in next, { page.compact, page.quests, page.questLink } do
		SkinBackdropButton(button)
	end

	local classes = page.classMenu
	S:HandleButton(classes)
	SkinPopupMenu(classes.menu)

	local bar = page.repBar
	bar:SetStatusBarTexture(E.media.normTex)
	bar:CreateBackdrop()

	S:HandleScrollBar(page.scroll.ScrollBar)

	hooksecurefunc(page.content, 'SetHeight', ItemContent_SetHeight)
	ItemContent_SetHeight(page.content)
end

local function RouteContent_SetHeight(content)
	for _, row in next, { content:GetChildren() } do
		S:HandleButton(row.mapButton)
	end
end

local function Results_SetHeight(results)
	for _, row in next, { results:GetChildren() } do
		-- Skip the template borders without thin borders
		if not row.IsSkinned and row:IsObjectType('Button') then
			row:GetHighlightTexture():SetColorTexture(1, 1, 1, 0.25)
			row.IsSkinned = true
		end
	end
end

local function SkinMapPath()
	local path = FDJ.MapPath
	local button = path.button
	if not button or button.IsSkinned then return end

	S:HandleButton(button)

	for _, alt in next, path.altButtons do
		S:HandleButton(alt)
	end

	for _, control in next, { path.controls:GetChildren() } do
		S:HandleButton(control)
	end

	-- Rewind shows its state with LockHighlight
	HandleToggle(path.backButton)
end

local function SkinSmallMap()
	local small = ForeverDungeonJournalSmallMap
	if not small or small.IsSkinned then return end

	small:SetTemplate('Transparent')
	small.bar.bg:Hide()
	S:HandleCloseButton((small.bar:GetChildren()))

	small.IsSkinned = true
end

local function Map_Render()
	local frame = ForeverDungeonJournalFrame
	local mapPanel = frame.dungeonMapPanel

	local sizer = mapPanel.fdjBossSizer
	if sizer and not sizer.IsSkinned then
		sizer:SetTemplate('Transparent')
		S:HandleButton(sizer.minus)
		S:HandleButton(sizer.plus)

		sizer.IsSkinned = true
	end

	for _, toggle in next, { mapPanel.fdjQuestToggle, mapPanel.fdjKillToggle, mapPanel.fdjLiveToggle } do
		if not toggle.IsSkinned then
			toggle:SetTemplate('Transparent')
			S:HandleCheckBox(toggle.check)

			toggle.IsSkinned = true
		end
	end

	SkinMapPath()
	SkinSmallMap()

	local groups = frame.dungeonMapGroups
	if groups then
		for _, group in next, groups do
			local list = group.list
			if not list.IsSkinned then
				list:SetTemplate('Transparent')
				list.IsSkinned = true
			end

			for _, row in next, group.rows do
				row.hl:SetColorTexture(1, 1, 1, 0.25)
			end
		end
	end

	local buttons = frame.dungeonMapFloorButtons
	if not buttons then return end

	for _, button in next, buttons do
		if not button.IsSkinned then
			SkinTab(button)
		end
	end
end

local function SkipRun_OnClick()
	for _, popup in next, { ForeverDungeonJournalFrame:GetChildren() } do
		if popup.videoLabel and not popup.IsSkinned then
			popup:SetTemplate()
			S:HandleEditBox(popup.link)
			S:HandleButton(popup.close)

			popup.IsSkinned = true
		end
	end
end

-- Unnamed button on the Upper Blackrock Spire map, the only one Map_Render leaves unskinned
local function SkipRun_Render()
	for _, button in next, { ForeverDungeonJournalFrame.dungeonMapPanel:GetChildren() } do
		if button:IsObjectType('Button') and not button.IsSkinned then
			S:HandleButton(button)
			button:HookScript('OnClick', SkipRun_OnClick)
		end
	end
end

local function SkinMenuOption(option)
	option:GetHighlightTexture():SetColorTexture(1, 1, 1, 0.25)
	option.box:SetTexture()

	local box = CreateFrame('Frame', nil, option)
	box:Size(12)
	box:SetPoint('CENTER', option.box)
	box:SetTemplate()

	-- DungeonJournal shows the check texture on the ticked types
	local check = option.check
	check:SetParent(box)
	check:SetTexture(E.media.normTex)
	check:SetVertexColor(unpack(E.media.rgbvaluecolor))
	check:SetInside(box)
end

-- The hook runs after DungeonJournal's OnEnter
local function LootFilterCheck_OnEnter(check)
	local tip = check:GetParent().fdjTip
	if tip and not tip.IsSkinned then
		tip:SetTemplate('Transparent')
		tip.IsSkinned = true
	end
end

local function Skin_LootFilterWindow(frame)
	local window = frame.lootFilterWindow
	if window.IsSkinned then return end
	window.IsSkinned = true

	window:SetTemplate()
	S:HandleCloseButton((window:GetChildren()))

	-- The filter starts disabled, ElvUI only clears its disabled texture when the state changes
	for _, check in next, window.checks do
		S:HandleCheckBox(check)
		check:HookScript('OnEnter', LootFilterCheck_OnEnter)

		if not check:IsEnabled() and not check:GetChecked() then
			check:SetDisabledTexture('')
		end
	end

	S:HandleEditBox(window.minBox)
	S:HandleEditBox(window.maxBox)

	for _, dropdown in next, { window.armor, window.weapon, window.resist } do
		S:HandleButton(dropdown)
		dropdown.menu:SetTemplate('Transparent')

		for _, option in next, dropdown.options do
			SkinMenuOption(option)
		end
	end

	window.armor.slotMenu:SetTemplate('Transparent')

	for _, arrow in next, { window.schoolArrow, window.wskillArrow } do
		S:HandleNextPrevButton(arrow, 'down', nil, true, nil, nil, 18)
		arrow.menu:SetTemplate('Transparent')

		for _, option in next, arrow.options do
			SkinMenuOption(option)
		end
	end

	for _, button in next, { window.toggle, window.clear, window.ok, window.show } do
		S:HandleButton(button)
	end
end

local function Skin_LootFilterResults(frame)
	local panel = frame.lootFilterResults
	if panel.IsSkinned then return end
	panel.IsSkinned = true

	panel:SetTemplate()
	S:HandleButton(panel.back)
	S:HandleButton(panel.filter)
	S:HandleScrollBar(panel.scroll.ScrollBar)

	hooksecurefunc(panel.content, 'SetHeight', Results_SetHeight)
	Results_SetHeight(panel.content)
end

local function Skin_LootFilterLoading(frame)
	local box = frame.lootFilterLoading
	if not box or box.IsSkinned then return end

	box:SetTemplate('Transparent')
	box.bar:SetStatusBarTexture(E.media.normTex)
	box.bar:CreateBackdrop()

	box.IsSkinned = true
end

local function Skin_TierPanel()
	local panel = ForeverDungeonJournalTierPanel
	if not panel then return end

	for _, button in next, { panel.fdjT05, panel.fdjT1Q } do
		if not button.IsSkinned then
			SkinBackdropButton(button)
		end
	end

	if panel.IsSkinned then return end
	panel.IsSkinned = true

	SkinBackdropButton(panel.compact)
	S:HandleButton(panel.classes)
	panel.classes.menu:SetTemplate('Transparent')

	for _, option in next, panel.classes.menu.options do
		SkinMenuOption(option)
	end

	S:HandleScrollBar(panel.scroll.ScrollBar)
end

local function TierBack_Update()
	local back = ForeverDungeonJournalFrame.fdjTierBack
	if back then
		S:HandleButton(back)
	end
end

local function LootScrollBar_SetShown()
	local box = ForeverDungeonJournalFrame.recipeProfBox
	if box and not box.IsSkinned then
		box:SetTemplate('Transparent')
		box.IsSkinned = true
	end
end

local function Skin_FavouritesWindow(frame)
	local window = frame.favouritesWindow
	if window.IsSkinned then return end
	window.IsSkinned = true

	S:HandlePortraitFrame(window)
	window.fdjStarBackground:Hide()
	S:HandleEditBox(window.fdjSearch)
	S:HandleScrollBar(window.fdjScroll.ScrollBar)

	hooksecurefunc(window.fdjContent, 'SetHeight', FavouritesContent_SetHeight)
	FavouritesContent_SetHeight(window.fdjContent)
end

local function RunLogList_SetHeight(list)
	local r, g, b = unpack(E.media.rgbvaluecolor)

	for _, row in next, { list:GetChildren() } do
		if row.del and not row.IsSkinned then
			row:GetHighlightTexture():SetColorTexture(1, 1, 1, 0.25)
			row.sel:SetColorTexture(r, g, b, 0.25)
			SkinBackdropButton(row.del)

			row.IsSkinned = true
		end
	end
end

local function RunLogDetail_SetHeight(detail)
	for _, child in next, { detail:GetChildren() } do
		if not child.IsSkinned then
			if child.icon and child.name then
				child:SetHighlightTexture(E.ClearTexture)
				SkinItemButton(child)
			elseif child.backdropInfo then
				-- Tiles are recolored on every refresh, the best run keeps its crown and glow
				child:SetBackdrop()
				child:CreateBackdrop('Transparent')
				child.IsSkinned = true
			end
		end
	end

	local party = ForeverDungeonJournalRunLog.partyButton
	if party and not party.IsSkinned then
		S:HandleButton(party)
		party.list:SetTemplate('Transparent')
	end
end

local function Skin_RunLogWindow()
	local window = ForeverDungeonJournalRunLog
	if window.IsSkinned then return end
	window.IsSkinned = true

	S:HandlePortraitFrame(window)
	S:HandleScrollBar(window.listScroll.ScrollBar)
	S:HandleScrollBar(window.detailScroll.ScrollBar)
	S:HandleButton(window.trackButton)

	for _, button in next, { window.bestButton, window.statsButton } do
		S:HandleButton(button)
		HandleToggle(button)
	end

	hooksecurefunc(window.list, 'SetHeight', RunLogList_SetHeight)
	hooksecurefunc(window.detail, 'SetHeight', RunLogDetail_SetHeight)
	RunLogList_SetHeight(window.list)
	RunLogDetail_SetHeight(window.detail)
end

local function Skin_FavouriteMenu()
	local menu = ForeverDungeonJournalFavouriteContextMenu
	if not menu or menu.IsSkinned then return end

	menu:SetTemplate('Transparent')
	menu.button:GetHighlightTexture():SetColorTexture(1, 1, 1, 0.25)

	menu.IsSkinned = true
end

local function Skin_LFGMenu()
	local menu = ForeverDungeonJournalLFGMenu
	if menu.IsSkinned then return end

	menu:SetTemplate('Transparent')
	menu.disable:GetHighlightTexture():SetColorTexture(1, 1, 1, 0.25)

	menu.IsSkinned = true
end

local function Skin_BrowseHint()
	local hint = FDJ.browseHint
	if not hint or hint.IsSkinned then return end

	hint:SetTemplate('Transparent')
	hint.IsSkinned = true
end

local function Skin_BugReportWindow(frame)
	local window = frame.bugReportWindow
	if window.IsSkinned then return end

	window:SetTemplate()
	S:HandleEditBox(window.link)
	S:HandleButton(window.close)

	window.IsSkinned = true
end

-- SetActive runs on every tab switch
local function SettingsTab_SetActive(tab, active)
	tab:SetBackdropBorderColor(unpack(active and E.media.rgbvaluecolor or E.media.bordercolor))
end

local function SkinSettingsBox(box, exportView)
	for _, view in next, { box:GetChildren() } do
		-- Category list divider, the Export view only has the pulse behind its code
		if view ~= exportView then
			for _, region in next, { view:GetRegions() } do
				if region:IsObjectType('Texture') then
					region:SetVertexColor(unpack(E.media.bordercolor))
				end
			end
		end

		for _, child in next, { view:GetChildren() } do
			if child:IsObjectType('EditBox') then
				if child.Left then
					S:HandleEditBox(child)
				end
			elseif child.scrollBar then
				S:HandleTrimScrollBar(child.scrollBar)
			elseif child.backdropInfo then
				child:SetTemplate()
			end
		end
	end

	box:SetTemplate()
end

local function SkinSettingsRows(panel)
	for _, check in next, panel.checks do
		S:HandleCheckBox(check)
	end

	for _, slider in next, panel.sliders do
		if not slider.backdrop then
			S:HandleSliderFrame(slider)
		end
	end

	for _, button in next, panel.keybinds do
		if not button.IsSkinned then
			SkinBackdropButton(button)
		end
	end

	for _, entry in next, panel.texts do
		local button = entry[1]
		if button:IsObjectType('Button') then
			S:HandleButton(button)
		end
	end
end

local function SettingsSearch_OnTextChanged(search)
	SkinSettingsRows(search:GetParent())
end

local function SkinSettingsSearch(search)
	local clear = search:GetChildren()
	clear:SetNormalTexture(E.Media.Textures.Close)

	search:SetBackdrop()
	S:HandleEditBox(search)
	search.backdrop:SetAllPoints()

	search:HookScript('OnTextChanged', SettingsSearch_OnTextChanged)
end

local function Skin_SettingsPanel()
	local panel = ForeverDungeonJournalSettings
	if panel.IsSkinned then return end
	panel.IsSkinned = true

	if panel.fdjNine then
		panel.fdjNine:Hide()
	end

	panel:StripTextures()

	for _, child in next, { panel:GetChildren() } do
		if child:IsObjectType('Button') then
			local normal = child:GetNormalTexture()
			if normal and normal:GetAtlas() == 'RedButton-Exit' then
				S:HandleCloseButton(child)
			end
		elseif child == panel.searchBox then
			SkinSettingsSearch(child)
		elseif child.backdropInfo then
			SkinSettingsBox(child, panel.exportView)
		end
	end

	panel:SetTemplate()

	for index, tab in next, panel.tabs do
		tab:StripTextures(nil, true)
		tab:SetTemplate()

		if tab.SetActive then
			hooksecurefunc(tab, 'SetActive', SettingsTab_SetActive)
		end

		SettingsTab_SetActive(tab, panel.selectedTab == index)
	end

	SkinSettingsRows(panel)
end

-- Scarlet Monastery adds wing buttons, the current wing is disabled
local function Skin_WorldMapButtons()
	local toggle = ForeverDungeonJournalWorldMapToggle
	if not toggle then return end

	S:HandleButton(toggle)

	local small = ForeverDungeonJournalSmallMapButton
	if small and not small.IsSkinned then
		SkinBackdropButton(small)
	end

	for _, button in next, { WorldMapFrame:GetChildren() } do
		if button.fdjWing and not button.IsSkinned then
			SkinTab(button)
		end
	end
end

local function Text_SetTextColor(text, r, g, b)
	if r ~= 1 or g ~= 1 or b ~= 1 then
		text:SetTextColor(1, 1, 1)
	end
end

local function QuestDetail_SetHeight()
	local frame = ForeverDungeonJournalFrame
	for _, text in next, { frame.questAlsoReceiveHeader, frame.questStartRequiresText, frame.questObjectiveMoreText, frame.questAltSpawnText, frame.questRewardSpellLabel } do
		text:SetTextColor(1, 1, 1)
	end

	local image = frame.questNoteImage
	if image then
		image.caption:SetTextColor(1, 1, 1)

		if image.tail then
			image.tail:SetTextColor(1, 1, 1)
		end
	end
end

local function QuestDetail_Buttons()
	local frame = ForeverDungeonJournalFrame
	for _, button in next, { frame.questObjectiveMapButton, frame.questObjectiveMoreButton, frame.questGuideButton, frame.questSummonButton, frame.questAltMapButton, frame.questRewardLeadsButton } do
		S:HandleButton(button)
	end

	if frame.questStepHaveIt then
		S:HandleButton(frame.questStepHaveIt.button)
	end
end

local function QuestDetail_Extras()
	local frame = ForeverDungeonJournalFrame

	local hint = frame.questItemLocationHint
	if hint and not hint.IsSkinned then
		hint:SetTemplate('Transparent')
		hint.IsSkinned = true
	end

	local card = frame.questSubWarningCard
	if card and not card.IsSkinned then
		SkinRowBackdrop(card)
		card.IsSkinned = true
	end

	if frame.fdjRepRows then
		for _, row in next, frame.fdjRepRows do
			local bar = row.bar
			if not bar.backdrop then
				bar:SetStatusBarTexture(E.media.normTex)
				bar:CreateBackdrop()
			end
		end
	end

	if frame.questStepItemButtons then
		for _, button in next, frame.questStepItemButtons do
			local glow = button.fdjHereGlow
			if glow and not glow.IsSkinned then
				SkinGlow(glow, 1, 0.82, 0.12)
				glow.IsSkinned = true
			end
		end
	end
end

local function Skin_QuestRowMenu()
	local menu = FDJ.questRowMenu
	if menu and not menu.IsSkinned then
		SkinPopupMenu(menu)
	end
end

local function QuestRow_SetGuideButton(row)
	if row.guideToggle then
		S:HandleButton(row.guideToggle)
	end
end

local function RepPills_Layout()
	for _, pill in next, ForeverDungeonJournalFrame.questRepPills do
		if not pill.IsSkinned then
			pill:SetTemplate('Transparent')
			pill.IsSkinned = true
		end
	end
end

local function BossJump_OnClick()
	local _, menu = FDJ.BossJumpParts()
	if not menu then return end

	if not menu.IsSkinned then
		menu:SetTemplate('Transparent')
		menu.IsSkinned = true
	end

	for _, row in next, menu.rows do
		row:GetHighlightTexture():SetColorTexture(1, 1, 1, 0.25)
	end
end

local function BossJump_Update()
	local arrow = FDJ.BossJumpParts()
	if arrow and not arrow.IsSkinned then
		S:HandleNextPrevButton(arrow, 'down', nil, true, nil, nil, 18)
		arrow:HookScript('OnClick', BossJump_OnClick)
	end
end

local function BossSummon_Update(frame)
	for _, button in next, { frame.selectedBossName:GetParent():GetChildren() } do
		-- The unskinned summon link has a quest page too but no text
		if button.questPage and button.text and not button.IsSkinned then
			SkinBackdropButton(button)
		end
	end
end

local function Skin_RaidsPanel()
	local panel = ForeverDungeonJournalRaidsPanel
	if not panel then return end

	for _, card in next, { panel.cards:GetChildren() } do
		if not card.IsSkinned then
			SkinCard(card)
		end
	end

	local funny = panel.funny
	if funny and not funny.IsSkinned then
		S:HandleScrollBar(funny.scroll.ScrollBar)
		funny.IsSkinned = true
	end

	local legend = panel.legend
	if legend and not legend.IsSkinned then
		S:HandleButton(legend.back)
		legend.IsSkinned = true
	end
end

local function RepTab_OnClick()
	for _, panel in next, { ForeverDungeonJournalFrame.dungeonMapPanel:GetParent():GetChildren() } do
		if panel.host and not panel.IsSkinned then
			SkinPanel(panel)
			panel.IsSkinned = true
		end
	end
end

local function RaidTabs_Update()
	for _, button in next, { ForeverDungeonJournalFrame.bossesTab:GetParent():GetChildren() } do
		if button.fdjIconBorder and not button.IsSkinned then
			SkinTab(button)
			button:HookScript('OnClick', RepTab_OnClick)
		end
	end
end

local function RealsRow_OnClick()
	local popup = ForeverDungeonJournalCrateContents
	if not popup or popup.IsSkinned then return end

	popup:SetTemplate('Transparent')
	S:HandleCloseButton(popup.close)

	for _, line in next, popup.lines do
		line.hl:SetColorTexture(1, 1, 1, 0.25)
	end

	popup.IsSkinned = true
end

local function RealsContent_SetHeight(content)
	for _, row in next, { content:GetChildren() } do
		if not row.IsSkinned then
			SkinItemButton(row)
			row:HookScript('OnClick', RealsRow_OnClick)
		end
	end
end

local function Skin_RealsPanel()
	local panel = ForeverDungeonJournalRealsPanel
	if not panel or panel.IsSkinned then return end
	panel.IsSkinned = true

	SkinBackdropButton(panel.compact)
	SkinBackdropButton(panel.track)
	S:HandleCheckBox(panel.mine)
	S:HandleScrollBar(panel.scroll.ScrollBar)

	hooksecurefunc(panel.content, 'SetHeight', RealsContent_SetHeight)
	RealsContent_SetHeight(panel.content)
end

local function Skin_Window(frame)
	frame:SetBackdrop()
	frame:StripTextures()
	frame:CreateBackdrop('Transparent')

	S:HandleCloseButton(frame.closeButton)
	S:HandleButton(frame.backButton)

	S:HandleNextPrevButton(frame.prevDungeonButton, 'left', nil, nil, nil, nil, 24)
	S:HandleNextPrevButton(frame.nextDungeonButton, 'right', nil, nil, nil, nil, 24)

	for _, button in next, { frame.languageSelectorButton, frame.exportButton, frame.bugReportButton } do
		S:HandleButton(button)
	end

	hooksecurefunc(FDJ, 'ToggleBugReportWindow', Skin_BugReportWindow)
	SkinPopupMenu(frame.languageMenu)

	local searchBox = frame.searchEditBox
	searchBox:SetBackdrop()
	S:HandleEditBox(searchBox)
	searchBox.backdrop:SetAllPoints()
	frame.searchClearButton:SetNormalTexture(E.Media.Textures.Close)

	local searchResults = frame.searchResultsFrame
	searchResults:SetTemplate('Transparent')
	hooksecurefunc(searchResults, 'SetHeight', Results_SetHeight)
end

local function Skin_HomePage(frame)
	local home = frame.homePanel
	home:SetBackdrop()
	home:StripTextures()

	SkinBackdropButton(frame.hideDungeonsButton)
	SkinBackdropButton(frame.homeShowAllButton)
	hooksecurefunc(FDJ, 'ApplyHomeEditChrome', HomeEdit_ApplyChrome)

	SkinBackdropButton(frame.lootFilterButton)
	SkinBackdropButton(frame.lootFilterPageButton)

	hooksecurefunc(FDJ, 'ToggleLootFilterWindow', Skin_LootFilterWindow)
	hooksecurefunc(FDJ, 'ShowLootFilterList', Skin_LootFilterResults)
	hooksecurefunc(FDJ, 'ShowLootFilterResults', Skin_LootFilterLoading)

	hooksecurefunc(FDJ, 'OpenTierPage', Skin_TierPanel)
	hooksecurefunc(FDJ, 'UpdateDungeonArrows', TierBack_Update)
	hooksecurefunc(FDJ, 'UpdateDungeonArrows', BossJump_Update)

	hooksecurefunc(FDJ, 'OpenPvPPage', PvPPage_Layout)
	hooksecurefunc(FDJ, 'SetPvPShowAll', PvPPage_Layout)
	hooksecurefunc(FDJ, 'OpenPvPRewards', PvPRewards_Open)
	hooksecurefunc(FDJ, 'OpenFactionRewards', PvPRewards_Open)

	hooksecurefunc(FDJ, 'OpenRaidsPage', Skin_RaidsPanel)
	hooksecurefunc(FDJ, 'OpenFunnyItems', Skin_RaidsPanel)
	hooksecurefunc(FDJ, 'OpenLegendaries', Skin_RaidsPanel)
	hooksecurefunc(FDJ, 'GreyRaidTabs', RaidTabs_Update)
	hooksecurefunc(FDJ, 'OpenRealsPage', Skin_RealsPanel)

	SkinBackdropButton(frame.favouritesButton)

	hooksecurefunc(FDJ, 'ToggleFavouritesWindow', Skin_FavouritesWindow)
	hooksecurefunc(FDJ, 'ShowItemFavouriteMenu', Skin_FavouriteMenu)

	SkinBackdropButton(frame.runLogButton)
	frame.runLogButton.icon:SetInside()
	hooksecurefunc(FDJ, 'ToggleRunLog', Skin_RunLogWindow)

	S:HandleScrollBar(frame.homeScroll.ScrollBar)

	hooksecurefunc(frame.homeCardsContent, 'SetHeight', HomeContent_SetHeight)
	HomeContent_SetHeight(frame.homeCardsContent)
end

local function Skin_DungeonPage(frame)
	frame.contentPanel:SetBackdrop()
	frame.contentParchment:Hide()
	frame.atmosphere:Hide()
	frame.dungeonBackgroundArt:Kill()

	SkinPanel(frame.headerPanel)
	frame.headerParchment:Hide()

	for _, tab in next, { frame.bossesTab, frame.questsTab, frame.mapTab, frame.dungeonRouteButton } do
		SkinTab(tab)
	end

	hooksecurefunc(FDJ, 'ShowLFGMenu', Skin_LFGMenu)
	hooksecurefunc(FDJ, 'ShowBrowseHint', Skin_BrowseHint)

	SkinPanel(frame.leftPanel)
	SkinPanel(frame.rightPanel)
	frame.leftParchment:Hide()
	frame.rightParchment:Hide()

	S:HandleScrollBar(frame.bossListScroll.ScrollBar)
	S:HandleScrollBar(frame.lootScroll.ScrollBar)
	hooksecurefunc(frame.lootScroll.ScrollBar, 'SetShown', LootScrollBar_SetShown)

	hooksecurefunc(frame.bossContent, 'SetHeight', BossContent_SetHeight)
	hooksecurefunc(frame.lootContent, 'SetHeight', LootContent_SetHeight)
	hooksecurefunc(frame.lootTitle, 'Show', LootTitle_Show)
	hooksecurefunc(FDJ, 'UpdateBossSummon', BossSummon_Update)
	BossContent_SetHeight(frame.bossContent)
	LootContent_SetHeight(frame.lootContent)
end

local function Skin_QuestPage(frame)
	SkinPanel(frame.questLeftPanel)
	SkinPanel(frame.questRightPanel)
	frame.questLeftParchment:Hide()
	frame.questRightParchment:Hide()

	SkinListRow(frame.allianceQuestButton)
	SkinListRow(frame.hordeQuestButton)
	S:HandleButton(frame.questTrackButton)

	S:HandleScrollBar(frame.questListScroll.ScrollBar)
	S:HandleScrollBar(frame.questDetailScroll.ScrollBar)

	hooksecurefunc(frame.questContent, 'SetHeight', QuestContent_SetHeight)
	hooksecurefunc(FDJ, 'SetRowGuideButton', QuestRow_SetGuideButton)
	hooksecurefunc(FDJ, 'ShowQuestRowMenu', Skin_QuestRowMenu)
	QuestContent_SetHeight(frame.questContent)

	frame.questTextInset:SetBackdrop()
	frame.questHeaderSeparator:Hide()

	for _, edge in next, frame.questInsetEdges do
		edge:Hide()
	end

	if E.private.skins.parchmentRemoverEnable then
		frame.questParchment:Hide()

		for _, text in next, { frame.selectedQuestMeta, frame.questDetailText, frame.questStartsText, frame.questTurninText, frame.questNotesText, frame.questRewardSummary, frame.noQuestMessage } do
			text:SetTextColor(1, 1, 1)
			hooksecurefunc(text, 'SetTextColor', Text_SetTextColor)
		end

		hooksecurefunc(frame.questDetailContent, 'SetHeight', QuestDetail_SetHeight)
	else
		frame.questParchment:SetInside(frame.questRightPanel.backdrop)
	end

	SkinBackdropButton(frame.questShareButton)

	for _, button in next, { frame.questMapButton, frame.questTurninMapButton, frame.questChainButton, frame.questStartLinkButton, frame.questLeadsToButton } do
		S:HandleButton(button)
	end
	S:HandleNextPrevButton(frame.questPrevStepButton, 'left', nil, true)
	S:HandleNextPrevButton(frame.questNextStepButton, 'right', nil, true)

	frame.questXPReward:SetTemplate('Transparent')
	frame.questMoneyReward:SetTemplate('Transparent')
	hooksecurefunc(FDJ, 'LayoutRepPills', RepPills_Layout)

	hooksecurefunc(frame.questDetailContent, 'SetHeight', ItemContent_SetHeight)
	hooksecurefunc(frame.questDetailContent, 'SetHeight', QuestDetail_Buttons)
	hooksecurefunc(frame.questDetailContent, 'SetHeight', QuestDetail_Extras)
	ItemContent_SetHeight(frame.questDetailContent)
end

local function Skin_MapPage(frame)
	frame.dungeonMapPanel:SetTemplate()
	frame.dungeonMapCanvas:SetBackdrop()
	hooksecurefunc(FDJ, 'RenderCustomDungeonMap', Map_Render)
	hooksecurefunc(FDJ, 'RenderCustomDungeonMap', SkipRun_Render)
	hooksecurefunc(FDJ, 'RefreshWorldMapOverlay', Skin_WorldMapButtons)

	local routePanel = frame.routePanel
	routePanel:StripTextures()
	routePanel:SetTemplate()

	S:HandleButton(frame.routeMapButton)
	S:HandleScrollBar(frame.routeStepScroll.ScrollBar)
	hooksecurefunc(frame.routeStepContent, 'SetHeight', RouteContent_SetHeight)
end

local function Skin_Settings()
	hooksecurefunc(FDJ, 'ToggleSettingsPanel', Skin_SettingsPanel)
	hooksecurefunc(FDJ, 'OpenSettingsAt', Skin_SettingsPanel)
	hooksecurefunc(FDJ, 'OpenExportTab', Skin_SettingsPanel)

	local options = ForeverDungeonJournalOptionsPanel
	if options then
		for _, button in next, { options:GetChildren() } do
			S:HandleButton(button)
		end
	end
end

local function Skin_Tooltips()
	local blizzard = E.private.skins.blizzard
	if not (blizzard.enable and blizzard.tooltip) then return end

	ForeverDungeonJournalCompareTooltip1.fdjSolidBackground:Hide()
	ForeverDungeonJournalCompareTooltip2.fdjSolidBackground:Hide()

	for _, tooltip in next, { GameTooltip, ShoppingTooltip1, ShoppingTooltip2 } do
		local backing = tooltip:CreateTexture()
		backing:Hide()
		tooltip.fdjJournalBacking = backing
	end
end

local function Skin_Frame()
	local frame = ForeverDungeonJournalFrame
	if not frame then return end

	-- Every part runs on its own, a key missing after an update only breaks that part
	for _, skin in next, { Skin_Window, Skin_HomePage, Skin_DungeonPage, Skin_QuestPage, Skin_MapPage, Skin_Settings, Skin_Tooltips } do
		E:CallLoadFunc(skin, frame)
	end
end

local function Skin_ForeverDungeonJournal()
	if not Private.Addon.db.profile.skins.ForeverDungeonJournal then return end

	FDJ = ForeverDungeonJournal_NS

	-- DungeonJournal builds its window on PLAYER_LOGIN
	if ForeverDungeonJournalFrame then
		Skin_Frame()
	else
		RunNextFrame(Skin_Frame)
	end
end

S:AddCallbackForAddon('ForeverDungeonJournal', 'LuckyoneUI_ForeverDungeonJournal', Skin_ForeverDungeonJournal)
