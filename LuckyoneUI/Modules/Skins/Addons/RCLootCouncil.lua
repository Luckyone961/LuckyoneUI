local _, Private = ...

if not Private.ElvUI then
	return
end

local ipairs = ipairs
local next = next
local strfind = strfind
local type = type
local unpack = unpack

local hooksecurefunc = hooksecurefunc

local LibStub = LibStub

local _G = _G

local E = unpack(ElvUI)
local S = E:GetModule('Skins')

-- The addon reapplies its own backdrop on every update and reset
local function SkinTransparent(frame)
	frame:SetTemplate('Transparent')
end

local function SkinTitle(title)
	title:SetTemplate()
end

local function SkinFrame(frame)
	SkinTransparent(frame.content)
	hooksecurefunc(frame.content, 'Update', SkinTransparent)

	SkinTitle(frame.title)
	hooksecurefunc(frame.title, 'Update', SkinTitle)
end

local function SkinIconBordered(button)
	button:SetTemplate()

	-- The addon draws the icon in the backdrop layer, keep the backdrop below it
	button.Center:SetDrawLayer('BACKGROUND', -1)

	local normal = button:GetNormalTexture()
	S:HandleIcon(normal)
	normal:SetInside()

	local highlight = button:GetHighlightTexture()
	highlight:SetColorTexture(1, 1, 1, 0.3)
	highlight:SetInside()
end

local function SkinIconBorderedInit(button)
	SkinIconBordered(button)
	hooksecurefunc(button, 'Init', SkinIconBordered)
end

local function SkinButton(button)
	S:HandleButton(button)
end

local function ScrollTable_SetBackdrop(st)
	SkinTransparent(st.frame)
end

local function SkinScrollTable(st)
	ScrollTable_SetBackdrop(st)
	hooksecurefunc(st, 'SetBackdrop', ScrollTable_SetBackdrop)

	local name = st.frame:GetName()
	S:HandleScrollBar(_G[name .. 'ScrollFrameScrollBar'])
	_G[name .. 'ScrollTrough']:Hide()
end

local Elements = {
	RCFrame = SkinFrame,
	RCButton = SkinButton,
	IconBordered = SkinIconBorderedInit,
	LibST = SkinScrollTable,
}

-- Every window, button and item icon goes through the addon's element factory
local function UI_New(ui, elementType)
	local skin = Elements[elementType]
	if not skin then return end

	local frames = ui:GetCreatedFramesOfType(elementType)
	local frame = frames[#frames]
	if frame and not frame.isSkinned then
		skin(frame)
		frame.isSkinned = true
	end
end

local function SkinDialogs(lib)
	for _, dialog in next, lib.active_dialogs do
		if not dialog.isSkinned then
			SkinTransparent(dialog)
			hooksecurefunc(dialog, 'Reset', SkinTransparent)
			S:HandleCloseButton(dialog.close_button)

			dialog.isSkinned = true
		end

		for _, button in next, dialog.buttons or {} do
			S:HandleButton(button)
		end

		for _, editBox in next, dialog.editboxes or {} do
			S:HandleEditBox(editBox)
		end

		for _, checkBox in next, dialog.checkboxes or {} do
			S:HandleCheckBox(checkBox)
		end
	end

	local dropdown = _G.RCLOOTCOUNCIL_USAGE_DROPDOWN_MENU
	if dropdown and not dropdown.isSkinned then
		S:HandleDropDownBox(dropdown, dropdown:GetWidth())

		dropdown.isSkinned = true
	end
end

local function SkinDropDownLists()
	for level = 1, _G.MSA_DROPDOWNMENU_MAXLEVELS do
		local name = 'MSA_DropDownList' .. level
		local list = _G[name]

		if list and not list.isSkinned then
			for _, backdrop in next, { _G[name .. 'Backdrop'], _G[name .. 'MenuBackdrop'] } do
				backdrop:SetTemplate('Transparent')
			end

			list.isSkinned = true
		end
	end
end

local function PageButton_SetTexture(button, texture)
	if type(texture) ~= 'string' or texture == E.Media.Textures.ArrowUp then return end

	local rotation = S.ArrowRotation[strfind(texture, 'PrevPage') and 'left' or 'right']

	button:SetNormalTexture(E.Media.Textures.ArrowUp)
	button:SetPushedTexture(E.Media.Textures.ArrowUp)

	for _, arrow in next, { button:GetNormalTexture(), button:GetPushedTexture() } do
		arrow:SetTexCoord(0, 1, 0, 1)
		arrow:SetRotation(rotation)
		arrow:SetInside(button, 5, 5)
	end
end

local function SkinPageButton(button, direction)
	if button.isSkinned then return end

	S:HandleButton(button)
	PageButton_SetTexture(button, direction == 'left' and 'PrevPage' or 'NextPage')

	hooksecurefunc(button, 'SetNormalTexture', PageButton_SetTexture)
	hooksecurefunc(button, 'SetPushedTexture', PageButton_SetTexture)

	button.isSkinned = true
end

local function SkinStatusBar(bar)
	if bar.backdrop then return end

	bar:SetStatusBarTexture(E.media.normTex)
	bar:CreateBackdrop('Transparent')
	E:RegisterStatusBar(bar)
end

local function VotingFrame_GetFrame()
	local frame = _G.DefaultRCLootCouncilFrame
	if not frame then return end

	local db = _G.RCLootCouncil:Getdb().modules.RCVotingFrame
	SkinPageButton(frame.moreInfoBtn, db and db.moreInfo and 'left' or 'right')
end

local function LootHistory_GetFrame()
	local frame = _G.DefaultRCLootHistoryFrame
	if not frame then return end

	SkinPageButton(frame.moreInfoBtn, 'left')
	S:HandleButton(frame.filter, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, true, 'right')
end

local function SessionData_GetFrame(sessionData)
	local frame = sessionData.frame
	if not frame or frame.isSkinned then return end

	frame.NineSlice:SetAlpha(0)

	frame:SetTemplate('Transparent')

	frame.isSkinned = true
end

local function SessionFrame_GetFrame()
	for _, toggle in next, { _G.DefaultRCSessionSetupFrameToggle, _G.DefaultRCSessionSetupFrameToggleMlToPlayer } do
		S:HandleCheckBox(toggle)
	end
end

local function Sync_Spawn()
	local frame = _G.DefaultRCLootCouncilSyncFrame
	if frame then
		SkinStatusBar(frame.statusBar)
	end
end

local function LootEntry_Update(entry)
	if entry.frame:GetBackdrop() then
		entry.frame:SetBackdrop({ edgeFile = E.media.blankTex, edgeSize = E.mult })
		entry.frame:SetBackdropBorderColor(0, 1, 1)
	end
end

local function SkinLootEntry(entry)
	entry.timeoutBar:SetStatusBarTexture(E.media.normTex)
	E:RegisterStatusBar(entry.timeoutBar)

	entry.noteEditbox:SetBackdrop(nil)
	S:HandleEditBox(entry.noteEditbox)

	LootEntry_Update(entry)
	hooksecurefunc(entry, 'Update', LootEntry_Update)
end

local function EntryManager_GetEntry(manager)
	for _, entry in ipairs(manager.entries) do
		if not entry.isSkinned then
			SkinLootEntry(entry)

			entry.isSkinned = true
		end
	end
end

local function HookModule(addon, name, method, func)
	local module = addon:GetModule(name, true)
	if module and module[method] then
		hooksecurefunc(module, method, func)
	end
end

local function Skin_RCLootCouncil()
	if not Private.Addon.db.profile.skins.RCLootCouncil then return end

	local addon = _G.RCLootCouncil
	if not addon then return end

	hooksecurefunc(addon.UI, 'New', UI_New)
	hooksecurefunc(addon.UI, 'NewNamed', UI_New)

	local LibDialog = LibStub('LibDialog-1.0', true)
	if LibDialog then
		hooksecurefunc(LibDialog, 'Spawn', SkinDialogs)
	end

	HookModule(addon, 'RCVotingFrame', 'GetFrame', VotingFrame_GetFrame)
	HookModule(addon, 'RCLootHistory', 'GetFrame', LootHistory_GetFrame)
	HookModule(addon, 'RCSessionFrame', 'GetFrame', SessionFrame_GetFrame)
	HookModule(addon, 'Sync', 'Spawn', Sync_Spawn)

	local lootHistory = addon:GetModule('RCLootHistory', true)
	if lootHistory and lootHistory.SessionData then
		hooksecurefunc(lootHistory.SessionData, 'GetSessionResponsesFrame', SessionData_GetFrame)
	end

	local lootFrame = addon:GetModule('RCLootFrame', true)
	if lootFrame and lootFrame.EntryManager then
		hooksecurefunc(lootFrame.EntryManager, 'GetEntry', EntryManager_GetEntry)
	end

	if _G.MSA_DropDownMenu_CreateFrames then
		SkinDropDownLists()
		hooksecurefunc('MSA_DropDownMenu_CreateFrames', SkinDropDownLists)
	end
end

S:AddCallbackForAddon('RCLootCouncil', 'LuckyoneUI_RCLootCouncil', Skin_RCLootCouncil)
