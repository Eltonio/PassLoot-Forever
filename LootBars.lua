-- PassLoot Forever - LootBars: one bar per group loot roll. The item (tooltip on hover, Shift + click to link
-- it), the time left, the four choices with the number of players behind each (names on hover) and, once the
-- roll is over, the winner. While a bar shows a roll, the game's own roll window for it is hidden; it comes back
-- for a roll still to decide whose bar goes away.
local addonName, ns = ...
local L = ns.L

local LootBars = {}
ns.LootBars = LootBars

local BAR_W, BAR_H, LINE_H, GAP, BTN, ICON = 380, 34, 14, 3, 24, 28
LootBars.KEEP_DEFAULT, LootBars.KEEP_MAX = 8, 30

-- Seconds a finished roll stays on screen (option, 0 = it goes at once).
function LootBars.KeepTime()
  local v = tonumber(ns.db and ns.db.bars and ns.db.bars.keep) or LootBars.KEEP_DEFAULT
  return math.max(0, math.min(LootBars.KEEP_MAX, math.floor(v + 0.5)))
end
local MAX_BARS = 8
local ICONS = {
  need = "Interface\\Buttons\\UI-GroupLoot-Dice-Up",
  greed = "Interface\\Buttons\\UI-GroupLoot-Coin-Up",
  de = "Interface\\Buttons\\UI-GroupLoot-DE-Up",
  pass = "Interface\\Buttons\\UI-GroupLoot-Pass-Up",
}

local W          -- widgets of the main window (UI.W)
local anchor     -- invisible frame the bars hang from; shows a title bar while being moved
local bars = {}
local moving = false
LootBars._bars = bars -- for the off-game tests

local function Now() return GetTime and GetTime() or 0 end
local function Rolls() return ns.Rolls end

local function ActionLabel(a) return ns.Engine.ActionLabel(a) end

local function QualityColor(q)
  local c = q and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
  if c and c.r then return c.r, c.g, c.b end
  return 1, 1, 1
end

local function ClassColor(token)
  local c = token and ((CUSTOM_CLASS_COLORS and CUSTOM_CLASS_COLORS[token]) or (RAID_CLASS_COLORS and RAID_CLASS_COLORS[token]))
  if c and c.r then return c.r, c.g, c.b end
  return 0.9, 0.9, 0.9
end

local function Colored(text, r, g, b)
  return string.format("|cff%02x%02x%02x%s|r", math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5), text)
end

local function ShowIf(f, cond) if cond then f:Show() else f:Hide() end end

------------------------------------------------------------------------
-- State of a roll, as the bar shows it
------------------------------------------------------------------------
local function AutoBusy(r)
  return r.auto and (r.auto.state == "sent" or r.auto.state == "done")
end

local function TimeLeft(r)
  return r.started + r.duration - Now()
end

local function Clickable(r, action)
  if r.done or r.mine or r.myPending or AutoBusy(r) or not r.can[action] then return false end
  if r.cancelAt then return false end
  return TimeLeft(r) > 0
end

------------------------------------------------------------------------
-- The game's own roll window (GroupLootFrame1..4)
-- The game keeps its roll windows in GroupLootContainer, an invisible button above the action bars, 100 px high
-- per open window. A window only leaves the container when the game closes it while it is shown: a window
-- hidden by an addon stays in the container for ever, and the container grows with every roll (an invisible
-- button catching the mouse, the "camera problem" of 5.2.0 / 5.2.1). So the windows are never hidden: the ones
-- covered by a bar become "ghosts", fully transparent and letting the mouse through, and the game opens,
-- places and closes them as usual. The container lets the mouse through while there are ghosts.
------------------------------------------------------------------------
LootBars.hideGame = true -- the bars replace the game's roll window
local covered = {}       -- rollID -> true: shown on a bar (or about to be), the game's window stays a ghost
local ghosts = {}        -- frame -> rollID it was made a ghost for
local mouseWas = setmetatable({}, { __mode = "k" }) -- frame -> its mouse setting before it became a ghost
local hooked = {}
local containerMouse     -- GroupLootContainer's mouse setting before the first ghost

local function HideGameOn()
  local db = ns.db and ns.db.bars
  return LootBars.hideGame and db and db.enabled and true or false
end

local function GameFrames()
  local list = {}
  for i = 1, (tonumber(NUM_GROUP_LOOT_FRAMES) or 4) do
    local f = _G["GroupLootFrame" .. i]
    if f then list[#list + 1] = f end
  end
  return list
end

-- A roll you can still roll on yourself.
local function StillToDecide(r)
  return not r.done and not r.cancelAt and not r.mine and not r.myPending and not AutoBusy(r) and TimeLeft(r) > 0
end

local function IsShown(f) return f and f.IsShown and f:IsShown() and true or false end

-- Turns the mouse off (or back on) on a frame and everything inside it.
local function MouseTree(frame, off)
  if off then
    if mouseWas[frame] == nil and frame.IsMouseEnabled and frame.EnableMouse then
      local ok, on = pcall(frame.IsMouseEnabled, frame)
      mouseWas[frame] = (ok and on) and true or false
      if mouseWas[frame] then pcall(frame.EnableMouse, frame, false) end
    end
  else
    local was = mouseWas[frame]
    if was ~= nil then
      mouseWas[frame] = nil
      if was then pcall(frame.EnableMouse, frame, true) end
    end
  end
  if frame.GetChildren then
    for _, child in ipairs({ frame:GetChildren() }) do MouseTree(child, off) end
  end
end

local function ContainerMouse()
  local c = _G.GroupLootContainer
  if not (c and c.EnableMouse and c.IsMouseEnabled) then return end
  if next(ghosts) then
    if containerMouse == nil then
      local ok, on = pcall(c.IsMouseEnabled, c)
      containerMouse = (ok and on) and true or false
      if containerMouse then pcall(c.EnableMouse, c, false) end
    end
  elseif containerMouse ~= nil then
    if containerMouse then pcall(c.EnableMouse, c, true) end
    containerMouse = nil
  end
end

local function Ghost(f, id)
  if ghosts[f] == nil then
    pcall(f.SetAlpha, f, 0)
    MouseTree(f, true)
  end
  ghosts[f] = id
  ContainerMouse()
end

local function Unghost(f)
  if ghosts[f] == nil then return end
  ghosts[f] = nil
  pcall(f.SetAlpha, f, 1)
  MouseTree(f, false)
  ContainerMouse()
end

-- A window can always be given back: it never left the game's hands.
local function CanRestore(id) return true end

local function GhostIfCovered(f)
  local id = ns.Clean(f.rollID)
  if id and covered[id] and HideGameOn() and IsShown(f) then Ghost(f, id) end
end

local function SyncGameFrames()
  for _, f in ipairs(GameFrames()) do
    if not hooked[f] and f.HookScript then
      hooked[f] = true
      f:HookScript("OnShow", GhostIfCovered)
      -- the game closes its window at the end of the roll: it is back to normal for the next roll
      f:HookScript("OnHide", Unghost)
    end
    local id = ns.Clean(f.rollID)
    if ghosts[f] ~= nil then
      local R = Rolls()
      local r = R and id and R.Get(id)
      if not IsShown(f) or ghosts[f] ~= id then
        Unghost(f) -- closed, or now holding another roll
        GhostIfCovered(f)
      elseif not (covered[id] and HideGameOn()) and (not r or StillToDecide(r)) then
        -- no bar for a roll you still have to decide (bar hidden, bars turned off): give the game's window back
        Unghost(f)
      end
    elseif IsShown(f) then
      GhostIfCovered(f)
    end
  end
  ContainerMouse()
end

-- For the engine and the tests: the game's window of this roll is open but made invisible by the bars.
function LootBars.GameFrameHidden(rollID)
  if rollID == nil then return false end
  for f, id in pairs(ghosts) do if id == rollID and IsShown(f) then return true end end
  return false
end

local function ReasonText(r, action)
  local code = r.reasons and r.reasons[action]
  local text = code and _G["LOOT_ROLL_INELIGIBLE_REASON" .. tostring(code)]
  if type(text) == "string" and text ~= "" and not text:find("%", 1, true) and not ns.IsSecret(text) then return text end
  return L["Not offered by the game for this item."]
end

local function InfoText(r)
  local a = r.auto
  if a then
    local rule = a.rule or "?"
    local act = a.action and ("|c" .. (ns.Engine.ACTION_COLOR[a.action] or "ffffffff") .. ActionLabel(a.action) .. "|r") or ""
    if a.state == "sent" then return "PassLoot: " .. act .. " |cff9a9a9a(" .. rule .. ")...|r" end
    if a.state == "done" then return "PassLoot: " .. act .. " |cff9a9a9a(" .. rule .. ")|r" end
    if a.state == "failed" then return "|cffff7a5c" .. L["PassLoot: not confirmed by the game, roll it yourself"] .. "|r" end
    if a.state == "ignored" then return "|cff9a9a9a" .. string.format(L["Rule \"%s\": you decide"], rule) .. "|r" end
  end
  if r.mine then return "|cff9a9a9a" .. L["Your choice:"] .. "|r " .. ActionLabel(r.mine) end
  if r.myPending then return "|cff9a9a9a" .. L["Sending your choice..."] .. "|r" end
  return ""
end

local function ResultText(r)
  if not r.done then
    if TimeLeft(r) <= 0 then return "|cff9a9a9a" .. L["Waiting for the result..."] .. "|r" end
    return nil
  end
  if r.allPassed then return "|cff9a9a9a" .. L["Everyone passed."] .. "|r" end
  local w = r.winner
  if not w then
    local t = L["Winner unknown"]
    if (r.hidden or 0) > 0 then t = t .. " - " .. L["the game hid its messages from addons"] end
    return "|cff9a9a9a" .. t .. "|r"
  end
  local detail = {}
  if w.action then detail[#detail + 1] = ActionLabel(w.action) end
  if w.value then detail[#detail + 1] = tostring(w.value) end
  local d = #detail > 0 and (" |cff9a9a9a(" .. table.concat(detail, ", ") .. ")|r") or ""
  if w.me then return "|cffd4a85a" .. L["You won"] .. "|r" .. d end
  return "|cffd4a85a" .. L["Winner:"] .. "|r " .. Colored(w.name or "?", ClassColor(Rolls().ClassOf(r, w.name))) .. d
end

------------------------------------------------------------------------
-- Tooltips
------------------------------------------------------------------------
-- Beside the bar (on its right, or on its left near the right edge of the screen), never over the mouse.
LootBars.TIP_GAP = 8
local function PlaceTip(owner, bar)
  GameTooltip:SetOwner(owner, "ANCHOR_NONE")
  GameTooltip:ClearAllPoints()
  local right = bar.GetRight and bar:GetRight()
  local ok, room = pcall(function()
    return UIParent:GetWidth() - right * bar:GetEffectiveScale() / UIParent:GetEffectiveScale()
  end)
  if right and ok and type(room) == "number" and room < 280 then
    GameTooltip:SetPoint("TOPRIGHT", bar, "TOPLEFT", -LootBars.TIP_GAP, 0)
  else
    GameTooltip:SetPoint("TOPLEFT", bar, "TOPRIGHT", LootBars.TIP_GAP, 0)
  end
end

local function ItemTip(self)
  local r = self.bar.roll
  if not r or not GameTooltip then return end
  PlaceTip(self, self.bar)
  local shown = false
  if not r.done and not r.cancelAt and GameTooltip.SetLootRollItem then
    shown = pcall(GameTooltip.SetLootRollItem, GameTooltip, r.id)
  end
  if not shown and r.link then pcall(GameTooltip.SetHyperlink, GameTooltip, r.link) end
  GameTooltip:AddLine(L["Shift + click: link the item. Right-click: hide this bar."], 0.6, 0.6, 0.64, true)
  GameTooltip:Show()
end

local function ButtonTip(btn)
  local r = btn.bar.roll
  if not r or not GameTooltip then return end
  local action = btn.action
  local list = r.choices[action] or {}
  PlaceTip(btn, btn.bar)
  GameTooltip:SetText(ActionLabel(action) .. " (" .. #list .. ")", 1, 0.82, 0.3)
  for i, name in ipairs(list) do
    if i > 30 then GameTooltip:AddLine("...", 0.6, 0.6, 0.64) break end
    local cr, cg, cb = ClassColor(Rolls().ClassOf(r, name))
    local v = r.rolls[name] and r.rolls[name].value
    if v then
      GameTooltip:AddDoubleLine(name, tostring(v), cr, cg, cb, 1, 1, 1)
    else
      GameTooltip:AddLine(name, cr, cg, cb)
    end
  end
  if #list == 0 then GameTooltip:AddLine(L["Nobody yet"], 0.6, 0.6, 0.64) end
  if not r.can[action] then
    GameTooltip:AddLine(ReasonText(r, action), 1, 0.48, 0.36, true)
  elseif Clickable(r, action) then
    GameTooltip:AddLine(L["Click to roll this choice."], 0.35, 0.8, 0.45)
  end
  if (r.hidden or 0) > 0 then
    GameTooltip:AddLine(L["Some game messages were hidden from addons: the numbers may be incomplete."], 1, 0.48, 0.36, true)
  end
  GameTooltip:Show()
end

local function HideTip() if GameTooltip then GameTooltip:Hide() end end

local function Dismiss(bar)
  local r = bar.roll
  -- a roll still to decide whose game window is hidden can only go if that window can come back
  if r and LootBars.GameFrameHidden(r.id) and StillToDecide(r) and not CanRestore(r.id) then return end
  if r then r.removed = true end
  HideTip()
  LootBars.Refresh()
end

------------------------------------------------------------------------
-- Frames
------------------------------------------------------------------------
local function NewBar()
  local b = CreateFrame("Frame", nil, anchor)
  b:SetSize(BAR_W, BAR_H)
  b.bg = W.Rect(b, "BACKGROUND", W.COL.bg)
  b.bg:SetAllPoints()
  W.Border(b)
  -- the bar itself lets the mouse through: a click (or a right-click drag to turn the camera) on its empty
  -- parts goes to the game world; only the item area and the choice buttons take clicks
  b:EnableMouse(false)

  -- item: icon + name + info line. Only the icon takes the mouse (tooltip, Shift + click, right-click to hide):
  -- the rest of the bar lets clicks through to the game, so that the bars never stand in the way of the camera
  local item = CreateFrame("Frame", nil, b)
  item:SetPoint("TOPLEFT", 3, -3)
  item:SetSize(BAR_W - 8 - 4 * (BTN + 3), ICON)
  local hit = CreateFrame("Button", nil, item)
  hit.bar = b
  hit:SetSize(ICON, ICON)
  hit:SetPoint("LEFT")
  hit:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  hit:SetScript("OnEnter", ItemTip)
  hit:SetScript("OnLeave", HideTip)
  hit:SetScript("OnClick", function(self, button)
    if button == "RightButton" then Dismiss(b) return end
    local r = b.roll
    if r and r.link and IsModifiedClick and IsModifiedClick() and HandleModifiedItemClick then
      pcall(HandleModifiedItemClick, r.link)
    end
  end)
  b.item = hit

  local iconFrame = CreateFrame("Frame", nil, hit)
  iconFrame:SetSize(ICON, ICON)
  iconFrame:SetPoint("CENTER")
  W.Border(iconFrame)
  b.iconFrame = iconFrame
  b.icon = iconFrame:CreateTexture(nil, "ARTWORK")
  b.icon:SetPoint("TOPLEFT", 1, -1)
  b.icon:SetPoint("BOTTOMRIGHT", -1, 1)
  b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
  b.count = W.Label(iconFrame, "", "NumberFontNormalSmall", W.COL.text, "RIGHT")
  b.count:SetPoint("BOTTOMRIGHT", -1, 1)

  b.name = W.Label(item, "", "GameFontNormalSmall")
  b.name:SetPoint("TOPLEFT", iconFrame, "TOPRIGHT", 6, 0)
  b.name:SetPoint("RIGHT", item, "RIGHT", -14, 0)
  b.name:SetWordWrap(false)
  b.flag = W.Label(item, "(?)", "GameFontNormalSmall", W.COL.bad, "RIGHT")
  b.flag:SetPoint("TOPRIGHT", item, "TOPRIGHT", 0, -1)
  b.info = W.Label(item, "", "GameFontHighlightSmall", W.COL.muted)
  b.info:SetPoint("TOPLEFT", b.name, "BOTTOMLEFT", 0, -1)
  b.info:SetPoint("RIGHT", item, "RIGHT", 0, 0)
  b.info:SetWordWrap(false)

  local timer = CreateFrame("StatusBar", nil, item)
  timer:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
  timer:SetStatusBarColor(W.COL.gold[1], W.COL.gold[2], W.COL.gold[3], 1)
  timer:SetMinMaxValues(0, 1)
  timer:SetPoint("BOTTOMLEFT", iconFrame, "BOTTOMRIGHT", 6, 0)
  timer:SetPoint("RIGHT", item, "RIGHT", 0, 0)
  timer:SetHeight(3)
  local tbg = W.Rect(timer, "BACKGROUND", { 0.04, 0.04, 0.05, 1 })
  tbg:SetAllPoints()
  b.timer = timer

  b.buttons = {}
  for i, action in ipairs(Rolls().ACTIONS) do
    local btn = CreateFrame("Button", nil, b)
    btn.bar, btn.action = b, action
    btn:SetSize(BTN, BTN)
    btn:SetPoint("TOPRIGHT", b, "TOPRIGHT", -4 - (4 - i) * (BTN + 3), -(BAR_H - BTN) / 2)
    btn.icon = btn:CreateTexture(nil, "ARTWORK")
    btn.icon:SetTexture(ICONS[action])
    btn.icon:SetSize(BTN - 2, BTN - 2)
    btn.icon:SetPoint("CENTER")
    btn.num = W.Label(btn, "", "NumberFontNormalSmall", W.COL.text, "RIGHT")
    btn.num:SetPoint("BOTTOMRIGHT", 3, -2)
    btn.shade = 1
    btn:RegisterForClicks("LeftButtonUp")
    btn:SetScript("OnEnter", function(self)
      if self.clickable then self.icon:SetVertexColor(1, 0.9, 0.55) end
      ButtonTip(self)
    end)
    btn:SetScript("OnLeave", function(self)
      self.icon:SetVertexColor(self.shade, self.shade, self.shade)
      HideTip()
    end)
    btn:SetScript("OnClick", function(self)
      local r = b.roll
      if r and Rolls().Choose(r, action) then HideTip() end
    end)
    b.buttons[action] = btn
  end

  b.result = W.Label(b, "", "GameFontHighlightSmall")
  b.result:SetPoint("BOTTOMLEFT", 6, 3)
  b.result:SetPoint("RIGHT", b, "RIGHT", -22, 0)
  b.result:SetWordWrap(false)

  -- once the roll is over: a small cross closes the bar without waiting
  b.close = W.CrossButton(b, 12, function() Dismiss(b) end)
  b.close:SetPoint("BOTTOMRIGHT", -4, 2)
  W.AttachTip(b.close, L["Close"], nil)
  b.close:Hide()
  return b
end

local function Bind(b, r)
  b.roll = r
  b.icon:SetTexture(r.texture or "Interface\\Icons\\INV_Misc_QuestionMark")
  local qr, qg, qb = QualityColor(r.quality)
  b.iconFrame:SetBorderColor({ qr, qg, qb, 1 })
  b.name:SetText(r.name or r.link or "?")
  b.name:SetTextColor(qr, qg, qb)
  b.count:SetText((tonumber(r.count) or 1) > 1 and tostring(r.count) or "")
  ShowIf(b.flag, (r.hidden or 0) > 0)
  b.info:SetText(InfoText(r))

  for action, btn in pairs(b.buttons) do
    local n = #(r.choices[action] or {})
    btn.num:SetText(tostring(n))
    if n > 0 then btn.num:SetTextColor(1, 1, 1) else btn.num:SetTextColor(0.55, 0.55, 0.58) end
    -- lit: a choice that can be clicked, or the choice made (yours or PassLoot's);
    -- dark: everything else (not offered by the game, or the roll is decided for you)
    local chosen = r.mine == action
    local pending = (not r.mine) and (r.myPending == action or (AutoBusy(r) and r.auto.action == action))
    btn.clickable = Clickable(r, action)
    local lit = btn.clickable or chosen or pending
    if btn.icon.SetDesaturated then btn.icon:SetDesaturated(not lit) end
    if lit then
      btn.shade = 1
      btn.icon:SetAlpha(1)
    elseif r.can[action] then
      btn.shade = 0.5
      btn.icon:SetAlpha(0.5)
    else
      btn.shade = 0.35
      btn.icon:SetAlpha(0.3)
    end
    btn.icon:SetVertexColor(btn.shade, btn.shade, btn.shade)
  end

  local result = ResultText(r)
  ShowIf(b.result, result ~= nil)
  b.result:SetText(result or "")
  ShowIf(b.timer, not r.done)
  ShowIf(b.close, r.done)
  b:SetHeight(result and (BAR_H + LINE_H) or BAR_H)
end

local function UpdateTimers()
  for _, b in ipairs(bars) do
    local r = b.roll
    if b:IsShown() and r and not r.done then
      local left = TimeLeft(r)
      b.timer:SetValue(math.max(0, left) / math.max(1, r.duration))
      if left <= 0 and not b.result:IsShown() then Bind(b, r) end
    end
  end
end

------------------------------------------------------------------------
-- Anchor (position saved account-wide; "Move" shows a title bar to drag)
------------------------------------------------------------------------
local function SavePos()
  local point, _, rel, x, y = anchor:GetPoint(1)
  ns.db.bars.pos = { point = point, rel = rel, x = x, y = y }
end

local function Ensure()
  if anchor then return true end
  if not (CreateFrame and UIParent and ns.UI and ns.UI.W and ns.db) then return false end
  W = ns.UI.W
  anchor = CreateFrame("Frame", "PassLootForeverRollBars", UIParent)
  anchor:SetSize(BAR_W, 22)
  anchor:SetFrameStrata("MEDIUM")
  anchor:SetClampedToScreen(true)
  anchor:SetMovable(true)
  local p = ns.db.bars.pos
  if p and p.point then
    anchor:SetPoint(p.point, UIParent, p.rel or p.point, tonumber(p.x) or 0, tonumber(p.y) or 0)
  else
    anchor:SetPoint("TOP", UIParent, "TOP", 0, -150)
  end
  anchor:RegisterForDrag("LeftButton")
  anchor:SetScript("OnDragStart", function(self) if moving then self:StartMoving() end end)
  anchor:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); SavePos() end)

  local header = CreateFrame("Frame", nil, anchor)
  header:SetAllPoints()
  local hbg = W.Rect(header, "BACKGROUND", W.COL.select)
  hbg:SetAllPoints()
  W.Border(header, W.COL.gold)
  local htext = W.Label(header, L["PassLoot roll bars: drag to move"], "GameFontHighlightSmall", W.COL.text, "LEFT")
  htext:SetPoint("LEFT", 8, 0)
  local lock = CreateFrame("Button", nil, header)
  lock:SetSize(80, 18)
  lock:SetPoint("RIGHT", -2, 0)
  local lbg = W.Rect(lock, "BACKGROUND", W.COL.panel)
  lbg:SetAllPoints()
  W.Border(lock)
  local ltext = W.Label(lock, L["Lock"], "GameFontHighlightSmall", W.COL.text, "CENTER")
  ltext:SetPoint("CENTER")
  lock:SetScript("OnClick", function() LootBars.ToggleMove() end)
  header:Hide()
  anchor.header = header
  anchor:EnableMouse(false)

  local elapsed, slow = 0, 0
  anchor:SetScript("OnUpdate", function(_, dt)
    elapsed, slow = elapsed + (dt or 0), slow + (dt or 0)
    if elapsed >= 0.1 then elapsed = 0; UpdateTimers() end
    if slow >= 0.5 then slow = 0; LootBars.Refresh() end
  end)
  return true
end

local function Wanted(r)
  if r.removed then return false end
  if r.done and Now() - (r.doneAt or 0) >= LootBars.KeepTime() then return false end
  local db = ns.db and ns.db.bars
  if not db or not db.enabled then return false end
  if not db.showAuto then
    if AutoBusy(r) then return false end
    -- the engine decides a moment after the roll starts: wait for it before showing anything
    if not r.auto and not r.mine and not r.myPending and Now() - r.started < 0.8 then return false end
  end
  return true
end

function LootBars.Refresh()
  local R = Rolls()
  if not R then return end
  local list = {}
  for _, r in ipairs(R.order) do if Wanted(r) then list[#list + 1] = r end end
  for k in pairs(covered) do covered[k] = nil end
  if #list == 0 and not anchor then SyncGameFrames() return end
  if not Ensure() then return end
  -- too many: finished rolls go first, then the oldest
  while #list > MAX_BARS do
    local drop = 1
    for i, r in ipairs(list) do if r.done then drop = i break end end
    table.remove(list, drop)
  end
  local prev
  for i, r in ipairs(list) do
    local b = bars[i]
    if not b then
      b = NewBar()
      bars[i] = b
    end
    b:ClearAllPoints()
    if prev then
      b:SetPoint("TOP", prev, "BOTTOM", 0, -GAP)
    else
      b:SetPoint("TOP", anchor, "TOP", 0, moving and -26 or 0)
    end
    Bind(b, r)
    b:Show()
    covered[r.id] = true
    prev = b
  end
  -- automatic rolls not shown: the game's window stays hidden while the engine decides
  local db = ns.db and ns.db.bars
  if db and db.enabled and not db.showAuto then
    for _, r in ipairs(R.order) do
      if not r.removed and not r.done and not r.mine and not r.myPending
        and (AutoBusy(r) or (not r.auto and Now() - r.started < 0.8)) then
        covered[r.id] = true
      end
    end
  end
  for i = #list + 1, #bars do
    bars[i]:Hide()
    bars[i].roll = nil
  end
  UpdateTimers()
  SyncGameFrames()
end

function LootBars.ToggleMove()
  if not Ensure() then return false end
  moving = not moving
  ShowIf(anchor.header, moving)
  anchor:EnableMouse(moving)
  if moving then ns.Print(L["Drag the title bar to move the roll bars, then click Lock."]) end
  LootBars.Refresh()
  if ns.UI and ns.UI.RefreshOptions then ns.UI.RefreshOptions() end
  return moving
end

function LootBars.IsMoving() return moving end

function LootBars.SetEnabled(v)
  ns.db.bars.enabled = v and true or false
  LootBars.Refresh()
end

ns.RegisterCallback("ROLLS_CHANGED", function() LootBars.Refresh() end)
