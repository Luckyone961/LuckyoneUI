local _, Private = ...

if not Private.ElvUI then
	return
end

local format = string.format
local ipairs = ipairs
local next = next
local select = select
local unpack = unpack

local GetBuildInfo = GetBuildInfo
local GetCurrentKeyBoardFocus = GetCurrentKeyBoardFocus
local hooksecurefunc = hooksecurefunc

local _G = _G

local E = unpack(ElvUI)
local S = E:GetModule('Skins')

local skinned, sendPopupSkinned, versionLabel

-- Hide it while there is no page count (Options tab, empty sack)
local function CountLabel_SetText(_, text)
	versionLabel:SetShown(text and text ~= '')
end

-- Options tab
local function SkinOptions(options)
	for _, child in next, { options:GetChildren() } do
		if child:IsObjectType('CheckButton') then
			S:HandleCheckBox(child)
		else
			for _, dropdown in next, { child:GetChildren() } do
				if dropdown.SetupMenu then
					S:HandleDropDownBox(dropdown, dropdown:GetWidth())
				end
			end
		end
	end
end

-- Send popup, built on the first Send click
local function SendButton_OnClick()
	if sendPopupSkinned or _G.BugSackFrame:IsShown() then return end

	local editBox = GetCurrentKeyBoardFocus()
	local popup = editBox and editBox:GetParent()
	if not popup or popup:GetParent() ~= _G.UIParent then return end

	S:HandleFrame(popup)
	S:HandleEditBox(editBox)

	for _, child in next, { popup:GetChildren() } do
		if child:IsObjectType('Button') then
			S:HandleButton(child, nil, nil, nil, true)
		elseif child ~= editBox and not Private.isModern then
			-- Classic clients draw the border as a child frame
			child:Hide()
		end
	end

	sendPopupSkinned = true
end

local function SkinBugSackFrame()
	if skinned then return end

	local frame = _G.BugSackFrame
	if not frame then return end

	-- Main Frame
	S:HandleFrame(frame)

	-- Scroll Bar (the scroll frame is unnamed, reach it through the text area)
	local scrollArea = _G.BugSackScrollText:GetParent()
	if Private.isModern then
		S:HandleTrimScrollBar(scrollArea.ScrollBar)
	else
		S:HandleScrollBar(scrollArea.ScrollBar)
	end

	-- Buttons
	local prevButton = _G.BugSackPrevButton
	local nextButton = _G.BugSackNextButton
	local highlightButton = _G.BugSackHighlightButton
	local wipeButton = _G.BugSackWipeButton

	-- Three-slice buttons (SharedButtonTemplate) need the child backdrop
	for _, button in next, { prevButton, nextButton, highlightButton, wipeButton } do
		S:HandleButton(button, nil, nil, nil, true)
		button:Height(24)
	end

	-- Move the paging buttons into the bottom corners
	prevButton:ClearAllPoints()
	prevButton:Point('BOTTOMLEFT', frame, 'BOTTOMLEFT', 12, 6)
	nextButton:ClearAllPoints()
	nextButton:Point('BOTTOMRIGHT', frame, 'BOTTOMRIGHT', -12, 6)

	-- Highlight (bug tabs) and Wipe (Options tab) fill the space between them with a 1px gap on each side
	for _, button in next, { highlightButton, wipeButton } do
		button:ClearAllPoints()
		button:Point('LEFT', prevButton, 'RIGHT', 1, 0)
		button:Point('RIGHT', nextButton, 'LEFT', -1, 0)
	end

	-- Tabs under the bottom left corner with a 1px gap, ElvUI insets the tab backdrop by 3px on modern clients and 10px on classic
	local inset = Private.isModern and 3 or 10
	local lastTab

	for _, tab in next, { _G.BugSackTabAll, _G.BugSackTabSession, _G.BugSackTabLast, _G.BugSackTabOptions } do
		S:HandleTab(tab)
		tab:ClearAllPoints()

		if lastTab then
			tab:Point('TOPLEFT', lastTab, 'TOPRIGHT', 1 - inset * 2, 0)
		else
			tab:Point('TOPLEFT', frame, 'BOTTOMLEFT', -inset, 0)
		end

		lastTab = tab
	end

	-- Close Button (classic, modern already has it from HandleFrame) and the Options tab
	local BugSack = _G.BugSack
	local closeButton

	for _, child in ipairs({ frame:GetChildren() }) do
		if child:IsObjectType('Button') and child:GetScript('OnClick') == BugSack.CloseSack then
			S:HandleCloseButton(child)
			closeButton = child
		elseif select(2, child:GetPoint()) == scrollArea then
			SkinOptions(child)
		end
	end

	-- Send sits left of the close button
	closeButton = closeButton or frame.CloseButton
	local sendButton = _G.BugSackSendButton
	S:HandleNextPrevButton(sendButton, 'up', nil, true)
	sendButton:SetHitRectInsets(0, 0, 0, 0)
	sendButton:ClearAllPoints()
	sendButton:Point('RIGHT', closeButton.Texture, 'LEFT', -4, 0)
	sendButton:HookScript('OnClick', SendButton_OnClick)

	-- Modern clients keep the search box and the labels in the title container
	local labelParent = frame.TitleContainer or frame

	for _, child in ipairs({ labelParent:GetChildren() }) do
		if child:IsObjectType('EditBox') then
			S:HandleEditBox(child)
		end
	end

	local countLabel, sessionLabel

	for _, region in ipairs({ labelParent:GetRegions() }) do
		if region:IsObjectType('FontString') then
			local justify = region:GetJustifyH()
			if justify == 'RIGHT' then
				countLabel = region
			elseif justify == 'LEFT' then
				sessionLabel = region
			end
		end
	end

	-- Addon and game versions left of the page count (top right)
	if countLabel then
		local _, elvVersion = E:ParseVersionString('ElvUI')
		local gameVersion = GetBuildInfo()
		local hex = '|c' .. E:ClassColor(Private.myClass).colorStr

		versionLabel = labelParent:CreateFontString(nil, 'ARTWORK')
		versionLabel:SetFontObject(countLabel:GetFontObject())
		versionLabel:SetTextColor(countLabel:GetTextColor())
		versionLabel:SetText(format('%sElvUI:|r %s %sLuckyoneUI:|r %s %sPatch:|r %s %sPage:|r', hex, elvVersion, hex, Private.VersionString, hex, gameVersion, hex))
		versionLabel:SetPoint('RIGHT', countLabel, 'LEFT', -6, 0)

		-- The session label runs up to the count label, end it before ours
		if sessionLabel then
			sessionLabel:SetPoint('RIGHT', versionLabel, 'LEFT', -8, 0)
		end

		hooksecurefunc(countLabel, 'SetText', CountLabel_SetText)
		hooksecurefunc(countLabel, 'ClearText', CountLabel_SetText)
		CountLabel_SetText(countLabel, countLabel:GetText())
	end

	skinned = true
end

local function Skin_BugSack()
	if not Private.Addon.db.profile.skins.BugSack then return end

	local BugSack = _G.BugSack
	if BugSack then
		hooksecurefunc(BugSack, 'OpenSack', SkinBugSackFrame)

		-- Minimap/broker right-click opens the Options tab directly, BugSack 12.1.6+
		if BugSack.OpenConfig then
			hooksecurefunc(BugSack, 'OpenConfig', SkinBugSackFrame)
		end
	end

	-- With auto popup on, errors during login open the sack ahead of this skin
	SkinBugSackFrame()
end

S:AddCallbackForAddon('BugSack', 'LuckyoneUI_BugSack', Skin_BugSack)
