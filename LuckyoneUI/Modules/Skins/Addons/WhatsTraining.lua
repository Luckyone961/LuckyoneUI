local _, Private = ...

if not Private.ElvUI then
	return
end

local next = next
local strfind = strfind
local type = type
local unpack = unpack

local CreateFrame = CreateFrame
local hooksecurefunc = hooksecurefunc
local RunNextFrame = RunNextFrame

local _G = _G

local E = unpack(ElvUI)
local S = E:GetModule('Skins')
local TT = E:GetModule('Tooltip')

-- Waypoint provider radios
local function GroupingPopup_OnShow(popup)
	for _, radio in next, popup.providerRadios do
		S:HandleRadioButton(radio)
	end
end

-- Options popup
local function SkinOptionsPopup(popup)
	if popup.isSkinned then return end

	local name = popup:GetName()
	popup:SetTemplate('Transparent')

	for _, radio in next, popup.radios do
		S:HandleRadioButton(radio)
	end

	popup:HookScript('OnShow', GroupingPopup_OnShow)

	if popup:IsShown() then
		GroupingPopup_OnShow(popup)
	end

	S:HandleButton(_G[name..'Done'])
	S:HandleCheckBox(_G[name..'ShowKnown'])

	-- Vanilla and TBC only
	if popup.hideMinimap then
		S:HandleCheckBox(popup.hideMinimap)
		S:HandleCheckBox(popup.enableProfessions)
	end

	popup.isSkinned = true
end

-- Compact list, shared by the Vanilla/TBC Spellbook page and the /wt window
local function SkinCompactFrame(frame)
	local name = frame:GetName()

	-- Scroll Bar
	S:HandleScrollBar(_G[name..'ScrollBarScrollBar'])

	-- Edit Box
	local searchBox = _G[name..'SearchBox']
	S:HandleEditBox(searchBox)
	searchBox:Height(24)

	-- Weapon Skill Toggle and Grouping Buttons
	local toggleButton, groupingButton = frame.weaponSkillToggleButton, frame.groupingButton
	for _, button in next, { toggleButton, groupingButton } do
		S:HandleButton(button)
		button:Size(24)
	end

	toggleButton.Icon:SetTexCoords()
	toggleButton:ClearAllPoints()
	toggleButton:Point('LEFT', searchBox.backdrop, 'RIGHT', 3, 0)
	groupingButton:ClearAllPoints()
	groupingButton:Point('LEFT', toggleButton, 'RIGHT', 3, 0)

	SkinOptionsPopup(frame.groupingPopup)
end

-- Vanilla and TBC: own page inside the SpellBookFrame
local function Skin_Legacy()
	local frame = WhatsTrainingFrame
	if not frame or frame.isSkinned then return end

	-- The SpellBookFrame holds secure spell buttons, retried on the next open
	if InCombatLockdown() then return end

	-- Main Frame
	S:HandleFrame(frame, true, 'Default', 11, -50, -32, 76)

	SkinCompactFrame(frame)
	WhatsTrainingFrameSearchBox:Point('TOPLEFT', frame, 'TOPLEFT', 15, -50)

	-- Frame Positioning
	frame:Point('TOPLEFT', SpellBookFrame, 'TOPLEFT', 0, 38)

	-- Close Button
	SpellBookCloseButton:SetFrameStrata('HIGH')

	frame.isSkinned = true
end

local function LayoutTabIcon(tab)
	local scale = tab.inverted and 0.8 or 1
	local icon = tab.icon
	icon:Size(36 * scale, 35 * scale)
	icon:ClearAllPoints()
	icon:Point(tab.inverted and 'TOP' or 'BOTTOM')
end

local function TabActive_SetShown(active, shown)
	local tab = active:GetParent()
	LayoutTabIcon(tab)

	if shown then
		tab.backdrop:SetBackdropBorderColor(1, 0.8, 0.1)
	else
		tab.backdrop:SetBackdropBorderColor(unpack(E.media.bordercolor))
	end
end

-- Same look as ElvUI's square Spellbook category tabs
local function SkinTab(tab)
	tab.normal:SetAlpha(0)
	tab.active:SetAlpha(0)
	tab.glow:SetAlpha(0)

	local icon = tab.icon
	icon:SetTexCoords()

	tab:CreateBackdrop()
	tab.backdrop:SetOutside(icon)

	tab:SetHighlightTexture(E.media.blankTex)

	local highlight = tab:GetHighlightTexture()
	highlight:SetVertexColor(1, 1, 1, 0.25)
	highlight:SetAllPoints(icon)

	hooksecurefunc(tab.active, 'SetShown', TabActive_SetShown)
	TabActive_SetShown(tab.active, tab.active:IsShown())
end

-- Similar to ElvUI menu skin
local function Menu_Rebuild(menu)
	local r, g, b = unpack(E.media.rgbvaluecolor)

	for _, item in next, menu.items do
		local control = item.control
		if control then
			local box = item.box
			if not box then
				box = CreateFrame('Frame', nil, item)
				box:Size(12)
				box:SetTemplate()
				box:Point('CENTER', control)

				local mark = box:CreateTexture(nil, 'ARTWORK')
				mark:SetTexture(E.media.normTex)
				mark:SetVertexColor(r, g, b)
				mark:SetInside()
				box.mark = mark

				control:SetAlpha(0)
				item.check:SetAlpha(0)
				item.box = box
			end

			box:SetShown(control:IsShown())
			box.mark:SetShown(item.check:IsShown())
		end

		local arrow = item.submenuArrow
		if arrow and arrow:IsShown() then
			arrow:SetTexture(E.Media.Textures.ArrowUp)
			arrow:SetRotation(S.ArrowRotation.right)
			arrow:SetVertexColor(r, g, b)
			arrow:Size(12)
		end
	end
end

local SkinMenu

local function Menu_OpenSubmenu(menu)
	if menu.submenu then
		SkinMenu(menu.submenu)
	end
end

-- WhatsTraining custom menus since 11.0.0-beta29
function SkinMenu(menu)
	if menu.isSkinned then return end

	menu.backing:SetAlpha(0)
	menu:CreateBackdrop('Transparent')

	menu.backdrop:Point('TOPLEFT')
	menu.backdrop:Point('BOTTOMRIGHT', 0, 7)

	hooksecurefunc(menu, 'Rebuild', Menu_Rebuild)
	hooksecurefunc(menu, 'OpenSubmenu', Menu_OpenSubmenu)
	Menu_Rebuild(menu)

	menu.isSkinned = true
end

local function Dropdown_OpenMenu(dropdown)
	if dropdown.popup then
		SkinMenu(dropdown.popup)
	end
end

local Skin_RecipeSources

local contextWatcher, contextMenuSkinned
local specialFrames = 0
local function FindSpecialFrames()
	for i = specialFrames + 1, #UISpecialFrames do
		local name = UISpecialFrames[i]
		if name == 'WhatsTrainingRecipeSources' then
			Skin_RecipeSources(_G[name])
		elseif type(name) == 'string' and strfind(name, '^WhatsTrainingMenu') then
			local menu = _G[name]
			if menu and menu.contextMenu then
				SkinMenu(menu)
				contextMenuSkinned = true
			end
		end
	end

	specialFrames = #UISpecialFrames

	-- Vanilla and TBC use the game's context menu
	if WhatsTrainingRecipeSources and (contextMenuSkinned or not Private.isForever) then
		contextWatcher:UnregisterAllEvents()
	end
end

local function ContextWatcher_OnEvent()
	RunNextFrame(FindSpecialFrames)
end

-- Forever: overlay on the PlayerSpellsFrame, the page keeps the WhatsTraining parchment like the Spellbook
local function Skin_Forever()
	local frame = WhatsTrainingFrame
	if not frame or frame.isSkinned then return end

	-- Tabs
	SkinTab(WhatsTrainingLauncher)
	SkinTab(WhatsTrainingOverlay.returnTab)

	-- Dropdown
	local dropdown = frame.displayDropdown
	S:HandleNextPrevButton(dropdown, 'down', nil, true)
	dropdown:SetTemplate()

	-- Edit Box
	S:HandleEditBox(frame.searchBox)

	-- Scroll Bars
	S:HandleTrimScrollBar(frame.scrollFrame.ScrollBar)
	S:HandleTrimScrollBar(frame.weaponPage.scrollFrame.ScrollBar)

	-- Price Dropdown
	local priceDropdown = frame.priceDropdown
	S:HandleNextPrevButton(priceDropdown, 'down', nil, true, nil, nil, 16)
	priceDropdown:SetTemplate()

	-- WhatsTraining raised the total 4px for its half height arrow, center the arrow on the total instead
	priceDropdown:ClearAllPoints()
	priceDropdown:Point('TOPRIGHT', frame.header.Border, 'TOPRIGHT', 0, 19)
	frame.total:ClearAllPoints()
	frame.total:Point('RIGHT', priceDropdown, 'LEFT', -2, 0)

	-- Page Buttons
	local paging = frame.pagingControls
	S:HandleNextPrevButton(paging.PrevPageButton, 'left', nil, true)
	S:HandleNextPrevButton(paging.NextPageButton, 'right', nil, true)

	-- Center the now smaller buttons on the page label row
	paging.PrevPageButton.align = 'center'
	paging.NextPageButton.align = 'center'

	-- Menus
	hooksecurefunc(dropdown, 'OpenMenu', Dropdown_OpenMenu)
	hooksecurefunc(priceDropdown, 'OpenMenu', Dropdown_OpenMenu)

	frame.isSkinned = true
end

-- /wt window, on Forever also opened by the Broker
local function Skin_FloatingFrame()
	local frame = WhatsTrainingFloatingFrame
	if not frame or frame.isSkinned then return end

	S:HandleFrame(frame)
	S:HandleCloseButton(WhatsTrainingFloatingFrameClose)

	SkinCompactFrame(frame.spellsPage)

	-- Professions toggle and page
	local toggle = WhatsTrainingFloatingFrameProfessionToggle
	S:HandleButton(toggle)
	toggle:Size(24)
	toggle.Icon:SetTexCoords()

	local list = frame.professionsPage.recipeList
	S:HandleEditBox(list.searchBox)
	S:HandleScrollBar(list.scroll.ScrollBar)

	local filterDropdown = list.filterDropdown
	S:HandleButton(filterDropdown, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, true, 'right')
	S:HandleCloseButton(filterDropdown.ResetButton)

	if Private.isForever then
		hooksecurefunc(filterDropdown, 'OpenMenu', Dropdown_OpenMenu)
	end

	frame.isSkinned = true
end

local function MinimapLauncher_OnClick(button)
	if Private.isForever then
		Skin_FloatingFrame()
	elseif button.optionsPopup then
		SkinOptionsPopup(button.optionsPopup)
	end
end

local function HookMinimapLauncher()
	local launcher = Private.Libs.LDB:GetDataObjectByName('WhatsTrainingMinimap')
	if launcher then
		hooksecurefunc(launcher, 'OnClick', MinimapLauncher_OnClick)
	end
end

-- Train All and confirmation frame
local function ClassTrainerFrame_OnShow()
	local confirmation = WhatsTrainingTrainAllConfirmation
	if confirmation.isSkinned then return end

	S:HandleButton(WhatsTrainingTrainAllButton)

	confirmation:StripTextures()
	confirmation:SetTemplate('Transparent')
	S:HandleButton(WhatsTrainingTrainAllAccept)
	S:HandleButton(WhatsTrainingTrainAllCancel)

	confirmation.isSkinned = true
end

local function Skin_Trainer()
	ClassTrainerFrame:HookScript('OnShow', ClassTrainerFrame_OnShow)
end

local function SkinCanvas(frame)
	local canvas = frame:GetChildren()
	local header = canvas:GetChildren()
	header:Hide()

	canvas:StripTextures()
	canvas:SetTemplate()
end

local function CraftingPage_OnShow()
	ProfessionsFrame.TitleContainer.TitleText:SetAlpha(0)
end

local function CraftingPage_OnHide()
	ProfessionsFrame.TitleContainer.TitleText:SetAlpha(1)
end

local function CraftingTab_SetPoint(tab, point, relativeTo)
	local bottom = point == 'TOPRIGHT'
	tab:Size(bottom and 30 or 36, bottom and 36 or 30)

	if bottom then
		tab:SetPointsOffset(E:Scale(-1), E:Scale(-3))
	elseif relativeTo == ProfessionsFrame.ProfessionsOverviewTab then
		tab:SetPointsOffset(0, E:Scale(3))
	else
		tab:SetPointsOffset(E:Scale(3), E:Scale(1))
	end
end

-- Profession headers like ElvUI's recipe list categories
local function SkinCraftingRow(row)
	if row.isSkinned then return end

	if row.CollapseButton then
		row:StripTextures()
		row:CreateBackdrop()
		row.backdrop:SetInside(row, 0, 1)
	elseif row.iconBorder then
		row.iconBorder:SetAlpha(0)
		S:HandleIcon(row.icon, true)
	end

	row.isSkinned = true
end

local function CraftingList_Update(scrollBox)
	scrollBox:ForEachFrame(SkinCraftingRow)
end

-- Map preview
local function SourcesMapButton_OnClick()
	for _, pane in next, { WhatsTrainingRecipeSources:GetChildren() } do
		if pane.view and pane.marks and not pane.isSkinned then
			pane:SetTemplate('Transparent')
			pane.isSkinned = true
		end
	end
end

local function SkinSourcesRow(row)
	if row.isSkinned then return end

	if row.mapButton then
		row.mapButton:HookScript('OnClick', SourcesMapButton_OnClick)
	end

	SkinCraftingRow(row)
end

local function SourcesList_Update(scrollBox)
	scrollBox:ForEachFrame(SkinSourcesRow)
end

function Skin_RecipeSources(popup)
	if popup.isSkinned then return end

	local icon = popup.icon
	local iconTexture = icon:GetTexture()
	S:HandleFrame(popup)
	icon:SetTexture(iconTexture)
	S:HandleIcon(icon, true)

	S:HandleCloseButton(WhatsTrainingRecipeSourcesClose)
	S:HandleButton(popup.close)

	for _, child in next, { popup:GetChildren() } do
		if child.Track then
			S:HandleTrimScrollBar(child)
		end
	end

	hooksecurefunc(popup.scroll, 'Update', SourcesList_Update)
	SourcesList_Update(popup.scroll)

	popup.isSkinned = true
end

local function Skin_Crafting()
	local page = WhatsTrainingCraftingPage
	if not page or page.isSkinned then return end

	local canvas = page:GetChildren()
	for _, child in next, { page:GetChildren() } do
		if child ~= canvas and not child:GetName() then
			local _, border = child:GetPoint()
			child:SetOutside(border, 6, 6)

			SkinCanvas(child)
		end
	end

	SkinCanvas(page)

	-- Cover under the recipe list
	for _, child in next, { WhatsTrainingCraftingRecipeList:GetChildren() } do
		if not child:GetName() and child:DoesClipChildren() then
			SkinCanvas(child)
		end
	end

	page:HookScript('OnShow', CraftingPage_OnShow)
	page:HookScript('OnHide', CraftingPage_OnHide)

	-- Tabs
	local launcher = WhatsTrainingCraftingTab
	S:HandleLargeSideTab(launcher)
	S:HandleLargeSideTab(WhatsTrainingCraftingReturnTab)
	hooksecurefunc(launcher, 'SetPoint', CraftingTab_SetPoint)

	-- Edit Box
	S:HandleEditBox(WhatsTrainingCraftingSearchBox)

	-- Filter Dropdown
	local filterDropdown = WhatsTrainingCraftingFilterDropdown
	S:HandleButton(filterDropdown, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, true, 'right')
	S:HandleCloseButton(filterDropdown.ResetButton)
	hooksecurefunc(filterDropdown, 'OpenMenu', Dropdown_OpenMenu)

	-- Scroll Bar
	S:HandleTrimScrollBar(WhatsTrainingCraftingScrollBar)

	-- Rows
	hooksecurefunc(WhatsTrainingCraftingScrollBox, 'Update', CraftingList_Update)

	page.isSkinned = true
end

-- Skin on the first Spellbook open
local function Skin_WhatsTraining()
	if not Private.Addon.db.profile.skins.WhatsTraining then return end

	local blizzard = E.private.skins.blizzard
	if blizzard.enable and blizzard.tooltip then
		for _, tooltip in next, { WhatsTrainingTooltip, WhatsTrainingCompareTooltip, WhatsTrainingForeverTooltip, WhatsTrainingTrainerTooltip } do
			TT:SetStyle(tooltip)
		end
	end

	if Private.isForever then
		EventRegistry:RegisterCallback('PlayerSpellsFrame.SpellBookFrame.Show', Skin_Forever, 'LuckyoneUI_WhatsTraining')

		if blizzard.enable and blizzard.tradeskill then
			EventRegistry:RegisterCallback('ProfessionsFrame.Show', Skin_Crafting, 'LuckyoneUI_WhatsTraining')
		end

		if blizzard.enable and blizzard.trainer then
			S:AddCallbackForAddon('Blizzard_TrainerUI', 'LuckyoneUI_WhatsTrainingTrainer', Skin_Trainer)
		end

		local broker = Private.Libs.LDB:GetDataObjectByName('WhatsTraining')
		if broker then
			hooksecurefunc(broker, 'OnClick', Skin_FloatingFrame)
		end
	else
		SpellBookFrame:HookScript('OnShow', Skin_Legacy)
	end

	specialFrames = #UISpecialFrames
	contextWatcher = CreateFrame('Frame')
	contextWatcher:RegisterEvent('GLOBAL_MOUSE_UP')
	contextWatcher:SetScript('OnEvent', ContextWatcher_OnEvent)

	-- The window is created on its first open, Vanilla and TBC have it since WhatsTraining 11.0.0-beta26
	if SlashCmdList.WHATSTRAINING then
		hooksecurefunc(SlashCmdList, 'WHATSTRAINING', Skin_FloatingFrame)
	end

	RunNextFrame(HookMinimapLauncher)
end

S:AddCallbackForAddon('WhatsTraining', 'LuckyoneUI_WhatsTraining', Skin_WhatsTraining)
