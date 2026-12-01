-- PassLoot Forever - Rolls: follows every group loot roll (who chose what, roll values, winner) for the roll
-- bars. Sources: the game's chat lines ("X has selected Greed for: [item]", "X won: [item]"...) read with the
-- client's own localized strings, and the loot history when the client gives it to addons.
-- While debug mode is on (/plf debug), a diagnostic log is kept in the saved variables (PassLootForeverDB.rollLog).
local addonName, ns = ...
local L = ns.L
local API = ns.API

local Rolls = { active = {}, order = {} }
ns.Rolls = Rolls

Rolls.WINNER_WAIT = 8      -- seconds to wait for the result once the roll time is over
Rolls.PENDING_TIMEOUT = 6  -- a click on a bar button not confirmed by the game after this is forgotten
Rolls.KEEP = 30            -- finished rolls kept in memory
Rolls.ACTIONS = { "need", "greed", "de", "pass" }
Rolls.logging = false      -- forces the diagnostic log (off: only while debug mode is on)
local MAX_LOG, MAX_SUMMARY = 1500, 300

local function Now() return GetTime and GetTime() or 0 end
local Clean = ns.Clean

function Rolls.MyName()
  local n = UnitName and UnitName("player")
  return Clean(n) or "?"
end

-- The game may write the player with a surname ("Doel Chantebrise"): all forms count as the player.
Rolls.myNames = {}
function Rolls.IsMe(name)
  if type(name) ~= "string" then return false end
  local me = Rolls.MyName()
  if name == me or Rolls.myNames[name] then return true end
  return name:sub(1, #me + 1) == me .. " "
end
local function Canon(name)
  if Rolls.IsMe(name) then return Rolls.MyName() end
  return name
end

------------------------------------------------------------------------
-- Diagnostic log
------------------------------------------------------------------------
local function Visible(s)
  if s == nil then return "nil" end
  if ns.IsSecret(s) then return "<secret>" end
  return (tostring(s):gsub("|", "||"))
end

local function Push(list, line, max)
  list[#list + 1] = line
  while #list > max do table.remove(list, 1) end
end

function Rolls.Logging()
  return (Rolls.logging or (ns.db and ns.db.debug)) and true or false
end

function Rolls.Log(kind, ...)
  if not Rolls.Logging() then return end
  local log = ns.db and ns.db.rollLog
  if type(log) ~= "table" or type(log.entries) ~= "table" then return end
  local parts = {}
  for i = 1, select("#", ...) do parts[#parts + 1] = Visible((select(i, ...))) end
  local stamp = date and date("%m-%d %H:%M:%S") or ""
  Push(log.entries, string.format("%s [%.1f] %s %s", stamp, Now(), kind, table.concat(parts, " | ")), MAX_LOG)
end

local function AnyOpen()
  for _, r in ipairs(Rolls.order) do
    if not r.done or Now() - (r.doneAt or 0) < 20 then return true end
  end
  return false
end

------------------------------------------------------------------------
-- Chat lines. Each game string ("%s has selected Greed for: %s") becomes a pattern; the role of each
-- argument (name, item link, roll value) is given in the order of the format arguments, so that
-- positional strings ("%1$s won: %3$s (%2$d)") work too.
------------------------------------------------------------------------
local DEFS = {
  { g = "LOOT_ROLL_NEED", kind = "choice", action = "need", args = { "name", "link" } },
  { g = "LOOT_ROLL_GREED", kind = "choice", action = "greed", args = { "name", "link" } },
  { g = "LOOT_ROLL_DISENCHANT", kind = "choice", action = "de", args = { "name", "link" } },
  { g = "LOOT_ROLL_PASSED", kind = "choice", action = "pass", args = { "name", "link" } },
  { g = "LOOT_ROLL_PASSED_AUTO", kind = "choice", action = "pass", args = { "name", "link" } },
  { g = "LOOT_ROLL_PASSED_AUTO_FEMALE", kind = "choice", action = "pass", args = { "name", "link" } },
  { g = "LOOT_ROLL_NEED_SELF", kind = "choice", action = "need", self = true, args = { "link" } },
  { g = "LOOT_ROLL_GREED_SELF", kind = "choice", action = "greed", self = true, args = { "link" } },
  { g = "LOOT_ROLL_DISENCHANT_SELF", kind = "choice", action = "de", self = true, args = { "link" } },
  { g = "LOOT_ROLL_PASSED_SELF", kind = "choice", action = "pass", self = true, args = { "link" } },
  { g = "LOOT_ROLL_PASSED_SELF_AUTO", kind = "choice", action = "pass", self = true, args = { "link" } },
  { g = "LOOT_ROLL_ROLLED_NEED", kind = "rolled", action = "need", args = { "value", "link", "name" } },
  { g = "LOOT_ROLL_ROLLED_NEED_ROLE_BONUS", kind = "rolled", action = "need", args = { "value", "link", "name" } },
  { g = "LOOT_ROLL_ROLLED_GREED", kind = "rolled", action = "greed", args = { "value", "link", "name" } },
  { g = "LOOT_ROLL_ROLLED_DE", kind = "rolled", action = "de", args = { "value", "link", "name" } },
  { g = "LOOT_ROLL_WON", kind = "won", args = { "name", "link" } },
  { g = "LOOT_ROLL_YOU_WON", kind = "won", self = true, args = { "link" } },
  { g = "LOOT_ROLL_ALL_PASSED", kind = "allpassed", args = { "link" } },
  { g = "LOOT_ROLL_WON_NO_SPAM_NEED", kind = "won", action = "need", args = { "name", "value", "link" } },
  { g = "LOOT_ROLL_WON_NO_SPAM_GREED", kind = "won", action = "greed", args = { "name", "value", "link" } },
  { g = "LOOT_ROLL_WON_NO_SPAM_DE", kind = "won", action = "de", args = { "name", "value", "link" } },
  { g = "LOOT_ROLL_YOU_WON_NO_SPAM_NEED", kind = "won", action = "need", self = true, args = { "value", "link" } },
  { g = "LOOT_ROLL_YOU_WON_NO_SPAM_GREED", kind = "won", action = "greed", self = true, args = { "value", "link" } },
  { g = "LOOT_ROLL_YOU_WON_NO_SPAM_DE", kind = "won", action = "de", self = true, args = { "value", "link" } },
}
Rolls.DEFS = DEFS

-- French strings put a non-breaking space before ":" ("Cupidité\194\160: %s"): lines and patterns are
-- both read with plain spaces, so that one form or the other always matches.
local function Spaces(s)
  return (s:gsub("\194\160", " "):gsub("\226\128\175", " "))
end

-- "%s has selected Greed for: %s" -> pattern + the format position of each capture.
function Rolls.Compile(fmt)
  if type(fmt) ~= "string" or fmt == "" or ns.IsSecret(fmt) then return nil end
  fmt = Spaces(fmt)
  local order, n = {}, 0
  local p = fmt:gsub("%%%%", "\002")
  p = p:gsub("%%(%d*)%$?([sd])", function(pos, t)
    n = n + 1
    order[n] = tonumber(pos) or n
    return "\001" .. t
  end)
  if n == 0 then return nil end
  -- WoW Forever starts most roll lines with a link to the loot history: "|HlootHistory:%d|h[Loot]|h : ..."
  local history = fmt:find("^|HlootHistory:%%%d*%$?d") ~= nil
  local literal = #(p:gsub("\001[sd]", ""))
  p = p:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
  p = p:gsub("\001s", "(.+)"):gsub("\001d", "(%%-?%%d+)"):gsub("\002", "%%%%")
  return { pattern = "^" .. p .. "$", order = order, literal = literal, history = history }
end

local compiled
local function Compiled()
  if compiled then return compiled end
  compiled = {}
  for _, def in ipairs(DEFS) do
    local c = Rolls.Compile(_G[def.g])
    if c then
      c.def = def
      compiled[#compiled + 1] = c
    end
  end
  -- longest fixed text first: "X automatically passed on: [item] because..." before "X passed on: [item]"
  table.sort(compiled, function(a, b) return a.literal > b.literal end)
  return compiled
end
function Rolls.ResetPatterns() compiled = nil end

local function ItemLinkIn(s)
  if type(s) ~= "string" then return nil end
  return s:match("(|c[^|]*|Hitem:.-|h.-|h|r)") or s:match("(|Hitem:.-|h.-|h)")
end

-- "|HlootHistory:123|h[Loot]|h : [item]": the game announces a new roll and gives its loot history ID.
function Rolls.ParseAnnounce(msg)
  if type(msg) ~= "string" or ns.IsSecret(msg) then return nil end
  msg = Spaces(msg)
  local id, rest = msg:match("^|HlootHistory:(%d+)|h.-|h%s*:%s*(.+)$")
  if not id then return nil end
  local link = ItemLinkIn(rest)
  if not link or ns.Trim(rest) ~= link then return nil end
  return tonumber(id), link, tonumber(link:match("item:(%d+)"))
end

-- Returns { kind, action, self, name, link, itemID, value, history } for a roll line, or nil.
function Rolls.Parse(msg)
  if type(msg) ~= "string" or ns.IsSecret(msg) then return nil end
  msg = Spaces(msg)
  for _, c in ipairs(Compiled()) do
    local caps = { msg:match(c.pattern) }
    if caps[1] then
      local byPos = {}
      for i, pos in ipairs(c.order) do byPos[pos] = caps[i] end
      local def = c.def
      local r = { kind = def.kind, action = def.action, self = def.self, g = def.g }
      local shift = c.history and 1 or 0
      if c.history then r.history = tonumber(byPos[1]) end
      for i, role in ipairs(def.args) do r[role] = byPos[i + shift] end
      local link = ItemLinkIn(r.link)
      local nameOk = r.name == nil or (r.name ~= "" and not r.name:find("|H", 1, true))
      if link and nameOk then
        r.link = link
        r.itemID = tonumber(link:match("item:(%d+)"))
        r.value = tonumber(r.value)
        return r
      end
    end
  end
  return nil
end

------------------------------------------------------------------------
-- Rolls
------------------------------------------------------------------------
local function NewRoll(id)
  return {
    id = id, started = Now(), duration = 60,
    choices = { need = {}, greed = {}, de = {}, pass = {} },
    byPlayer = {}, rolls = {}, classes = {},
    can = { need = true, greed = true, de = false, pass = true }, reasons = {},
    hidden = 0,
  }
end
Rolls.New = NewRoll

function Rolls.Get(id)
  if Rolls.active[id] then return Rolls.active[id] end
  for _, r in ipairs(Rolls.order) do if r.id == id then return r end end
  return nil
end

function Rolls.Add(roll)
  Rolls.active[roll.id] = roll
  table.insert(Rolls.order, roll)
  local done = 0
  for i = #Rolls.order, 1, -1 do
    if Rolls.order[i].done then
      done = done + 1
      if done > Rolls.KEEP then table.remove(Rolls.order, i) end
    end
  end
  ns.Fire("ROLLS_CHANGED", roll)
end

local function Summary(roll)
  local parts = {}
  for _, a in ipairs(Rolls.ACTIONS) do
    local names = {}
    for _, n in ipairs(roll.choices[a]) do
      local v = roll.rolls[n] and roll.rolls[n].value
      names[#names + 1] = v and (n .. ":" .. v) or n
    end
    parts[#parts + 1] = a .. "=" .. table.concat(names, ",")
  end
  local w
  if roll.allPassed then w = "ALL PASSED"
  elseif roll.winner then w = tostring(roll.winner.name) .. " (" .. tostring(roll.winner.action) .. " " .. tostring(roll.winner.value) .. ")"
  else w = "unknown" end
  return string.format("#%s %s | %s | winner=%s | source=%s | hidden=%d | mine=%s | auto=%s | cancel=%s",
    tostring(roll.id), Visible(roll.link), table.concat(parts, " "), w, tostring(roll.source), roll.hidden or 0,
    tostring(roll.mine), roll.auto and (tostring(roll.auto.action) .. "/" .. tostring(roll.auto.state)) or "-",
    roll.cancelAt and string.format("+%.1fs", roll.cancelAt - roll.started) or "-")
end

function Rolls.Finish(roll, source)
  if roll.done then return end
  roll.done = true
  roll.doneAt = Now()
  roll.source = source
  Rolls.active[roll.id] = nil
  Rolls.Log("END", Summary(roll))
  local log = ns.db and ns.db.rollLog
  if Rolls.Logging() and type(log) == "table" and type(log.summaries) == "table" then
    Push(log.summaries, (date and date("%m-%d %H:%M ") or "") .. Summary(roll), MAX_SUMMARY)
  end
  ns.Fire("ROLLS_CHANGED", roll)
end

function Rolls.SetChoice(roll, name, action)
  if not name or not roll.choices[action] then return end
  local prev = roll.byPlayer[name]
  if prev == action then return end
  if prev then
    local list = roll.choices[prev]
    for i = #list, 1, -1 do if list[i] == name then table.remove(list, i) end end
  end
  roll.byPlayer[name] = action
  table.insert(roll.choices[action], name)
  if name == Rolls.MyName() then
    roll.mine = action
    roll.myPending = nil
  end
end

-- First unfinished roll of this item that the test accepts (oldest first: two identical items dropping
-- together are filled in order).
local function FindRoll(itemID, accept)
  for _, r in ipairs(Rolls.order) do
    if not r.done and r.itemID == itemID and (not accept or accept(r)) then return r end
  end
  return nil
end

-- Roll of a loot history ID. Unknown ID: the oldest roll of that item without one takes it.
local function RollOfHistory(historyID, itemID, accept)
  for _, r in ipairs(Rolls.order) do
    if r.lootListID == historyID then return r end
  end
  local r = itemID and FindRoll(itemID, function(x) return not x.lootListID and (not accept or accept(x)) end)
  if r then r.lootListID = historyID end
  return r
end

Rolls.announced = {}  -- announcements seen before their START_LOOT_ROLL: { id, itemID, at }

local function SetWinner(roll, name, isMe, action, value)
  local known = roll.rolls[name]
  roll.winner = {
    name = name, me = isMe or Rolls.IsMe(name),
    action = action or (known and known.action) or roll.byPlayer[name],
    value = value or (known and known.value),
  }
end

function Rolls.HandleMessage(msg)
  if ns.IsSecret(msg) then
    local any = false
    for _, r in ipairs(Rolls.order) do
      if not r.done then r.hidden = (r.hidden or 0) + 1; any = true end
    end
    if any then
      Rolls.Log("LOOT", "<secret: hidden from addons>")
      ns.Fire("ROLLS_CHANGED")
    end
    return
  end
  if type(msg) ~= "string" then return end
  local tag = "LOOT"
  local p = Rolls.Parse(msg)
  if not p then
    local hid, _, itemID = Rolls.ParseAnnounce(msg)
    if hid then
      -- the announcement comes right next to its own START_LOOT_ROLL (just before it in the logs): only a
      -- roll started a moment ago can take it, otherwise it waits for its START
      local r = RollOfHistory(hid, itemID, function(x) return Now() - x.started < 0.5 end)
      if not r then
        table.insert(Rolls.announced, { id = hid, itemID = itemID, at = Now() })
        while #Rolls.announced > 20 do table.remove(Rolls.announced, 1) end
      end
      Rolls.Log(tag, msg, "-> announce " .. hid .. " roll " .. tostring(r and r.id))
      return
    end
    if AnyOpen() and not simulated then Rolls.Log(tag, msg, "-> not a roll line") end
    return
  end
  local name = p.self and Rolls.MyName() or Canon(p.name)
  local accept
  if p.kind == "choice" then
    accept = function(r) return r.byPlayer[name] == nil end
  elseif p.kind == "rolled" then
    accept = function(r) return r.rolls[name] == nil end
  end
  local roll
  if p.history then
    roll = RollOfHistory(p.history, p.itemID, accept)
    if roll and roll.done then
      Rolls.Log(tag, msg, "-> roll " .. tostring(roll.id) .. " already finished")
      return
    end
  else
    roll = FindRoll(p.itemID, accept)
  end
  if not roll then
    Rolls.Log(tag, msg, "-> " .. p.kind .. ", no matching roll")
    return
  end
  Rolls.Log(tag, msg, string.format("-> roll %s %s %s %s %s", tostring(roll.id), p.kind, tostring(p.action), tostring(name), tostring(p.value)))
  if p.kind == "choice" then
    Rolls.SetChoice(roll, name, p.action)
  elseif p.kind == "rolled" then
    roll.rolls[name] = { action = p.action, value = p.value }
    if roll.byPlayer[name] == nil then Rolls.SetChoice(roll, name, p.action) end
  elseif p.kind == "won" then
    if p.action and roll.byPlayer[name] == nil then Rolls.SetChoice(roll, name, p.action) end
    SetWinner(roll, name, p.self, p.action, p.value)
    Rolls.Finish(roll, simulated and "simulation" or "chat")
  elseif p.kind == "allpassed" then
    roll.allPassed = true
    Rolls.Finish(roll, simulated and "simulation" or "chat")
  end
  ns.Fire("ROLLS_CHANGED", roll)
end

------------------------------------------------------------------------
-- Game events
------------------------------------------------------------------------
function Rolls.OnStart(_, rollID, rollTime)
  rollID = Clean(rollID)
  if not rollID or Rolls.active[rollID] then return end
  local roll = NewRoll(rollID, false)
  local ms = tonumber(Clean(rollTime))
  if ms and ms > 0 then roll.duration = ms / 1000 end
  local link = API.GetRollItemLink and Clean(API.GetRollItemLink(rollID))
  roll.link = ItemLinkIn(link) or link
  roll.itemID = type(link) == "string" and tonumber(link:match("item:(%d+)")) or nil
  if API.GetRollItemInfo then
    local ok, texture, name, count, quality, bop, canNeed, canGreed, canDE, rNeed, rGreed, rDE, deSkill =
      pcall(API.GetRollItemInfo, rollID)
    if ok then
      roll.texture, roll.name, roll.count = Clean(texture), Clean(name), Clean(count)
      roll.quality, roll.bop = Clean(quality), Clean(bop) == true
      roll.can = { need = Clean(canNeed) == true, greed = Clean(canGreed) == true, de = Clean(canDE) == true, pass = true }
      roll.reasons = { need = Clean(rNeed), greed = Clean(rGreed), de = Clean(rDE) }
      roll.deSkill = Clean(deSkill)
    end
  end
  for i, a in ipairs(Rolls.announced) do
    if a.itemID == roll.itemID and Now() - a.at < 10 then
      roll.lootListID = a.id
      table.remove(Rolls.announced, i)
      break
    end
  end
  Rolls.Log("START", rollID, rollTime, link, "history=" .. tostring(roll.lootListID), string.format("need=%s greed=%s de=%s reasons=%s/%s/%s bop=%s",
    tostring(roll.can.need), tostring(roll.can.greed), tostring(roll.can.de),
    tostring(roll.reasons.need), tostring(roll.reasons.greed), tostring(roll.reasons.de), tostring(roll.bop)))
  Rolls.Add(roll)
end

ns.RegisterEvent("START_LOOT_ROLL", Rolls.OnStart)

ns.RegisterEvent("CANCEL_LOOT_ROLL", function(_, rollID)
  rollID = Clean(rollID)
  local roll = rollID and Rolls.Get(rollID)
  Rolls.Log("CANCEL", rollID, roll and string.format("+%.1fs", Now() - roll.started) or "unknown roll")
  if roll and not roll.cancelAt then
    -- WoW Forever closes the roll window as soon as our own choice is taken (0.3 s after an automatic
    -- roll in the logs): a choice sent from a bar is then confirmed
    roll.cancelAt = Now()
    if not roll.mine and roll.myPending then
      roll.mine = roll.myPending
      roll.myPending = nil
    end
    ns.Fire("ROLLS_CHANGED", roll)
  end
end)

ns.RegisterEvent("CHAT_MSG_LOOT", function(_, msg) Rolls.HandleMessage(msg) end)

for _, ev in ipairs({ "CONFIRM_LOOT_ROLL", "CONFIRM_DISENCHANT_ROLL" }) do
  ns.RegisterEvent(ev, function(event, rollID, rollType) Rolls.Log(event, rollID, rollType) end)
end

-- Automatic rolls made by the engine: state = "sent", "done", "failed" or "ignored" (rule without action).
ns.RegisterCallback("AUTO_ROLL", function(rollID, action, ruleName, state)
  local roll = Rolls.Get(rollID)
  if not roll then return end
  roll.auto = { action = action, rule = ruleName, state = state }
  if state == "done" and action and not roll.mine then roll.mine = action end
  Rolls.Log("AUTO", rollID, action, ruleName, state)
  ns.Fire("ROLLS_CHANGED", roll)
end)

------------------------------------------------------------------------
-- Loot history (classic-style C_LootHistory, when the client gives it to addons)
------------------------------------------------------------------------
local ROLLTYPE_ACTION = {}
local function RollTypeAction(t)
  if not next(ROLLTYPE_ACTION) then
    for action, value in pairs(API.ROLLTYPE) do ROLLTYPE_ACTION[value] = action end
  end
  return ROLLTYPE_ACTION[t]
end

local function HistoryItem(itemIdx)
  local H = C_LootHistory
  if not (H and type(H.GetItem) == "function" and type(H.GetPlayerInfo) == "function") then return end
  local ok, rollID, link, numPlayers, isDone, winnerIdx = pcall(H.GetItem, itemIdx)
  if not ok then return end
  rollID, numPlayers, isDone, winnerIdx = Clean(rollID), tonumber(Clean(numPlayers)) or 0, Clean(isDone), Clean(winnerIdx)
  local roll = rollID and Rolls.Get(rollID)
  if not roll or roll.done then return end
  roll.history = true
  local winner
  for p = 1, numPlayers do
    local ok2, name, class, rollType, value, isWinner = pcall(H.GetPlayerInfo, itemIdx, p)
    name, class, rollType, value = Clean(name), Clean(class), Clean(rollType), Clean(value)
    if ok2 and name then
      if class then roll.classes[name] = class end
      local action = RollTypeAction(rollType)
      if action then Rolls.SetChoice(roll, name, action) end
      if action and action ~= "pass" and tonumber(value) then roll.rolls[name] = { action = action, value = tonumber(value) } end
      if Clean(isWinner) == true or (winnerIdx and winnerIdx == p) then winner = name end
    end
  end
  if isDone == true then
    if winner then SetWinner(roll, winner) else roll.allPassed = true end
    Rolls.Finish(roll, "history")
  end
  ns.Fire("ROLLS_CHANGED", roll)
end

local function HistoryAll()
  local H = C_LootHistory
  if not (H and type(H.GetNumItems) == "function") then return end
  local ok, n = pcall(H.GetNumItems)
  n = ok and tonumber(Clean(n)) or 0
  for i = 1, n do HistoryItem(i) end
end

ns.RegisterEvent("LOOT_HISTORY_ROLL_CHANGED", function(event, itemIdx, playerIdx)
  Rolls.Log(event, itemIdx, playerIdx)
  itemIdx = Clean(itemIdx)
  if itemIdx then HistoryItem(itemIdx) end
end)
for _, ev in ipairs({ "LOOT_HISTORY_ROLL_COMPLETE", "LOOT_HISTORY_FULL_UPDATE" }) do
  ns.RegisterEvent(ev, function(event, ...) Rolls.Log(event, ...); HistoryAll() end)
end
-- Newer clients (WoW Forever): loot history per drop. Each update gives every player's state (need,
-- greed, pass, not yet), roll value, class and, at the end, the winner. lootListID is the same number as
-- the "|HlootHistory:N|h" link of the chat lines.
local STATE_ACTION
local function StateAction(state)
  if not STATE_ACTION then
    STATE_ACTION = {}
    local E = Enum and Enum.EncounterLootDropRollState
    if type(E) == "table" then
      for k, v in pairs(E) do
        local key = tostring(k):lower()
        if key:find("need", 1, true) then STATE_ACTION[v] = "need"
        elseif key:find("greed", 1, true) then STATE_ACTION[v] = "greed"
        elseif key:find("disenchant", 1, true) then STATE_ACTION[v] = "de"
        elseif key:find("pass", 1, true) then STATE_ACTION[v] = "pass" end
      end
    end
    -- values seen in the WoW Forever logs: 3 = greed, 4 = not rolled yet, 5 = pass
    if not next(STATE_ACTION) then STATE_ACTION = { [0] = "need", [1] = "need", [3] = "greed", [5] = "pass" } end
  end
  return STATE_ACTION[state]
end
Rolls.StateAction = StateAction

function Rolls.DropUpdate(encounterID, lootListID)
  local H = C_LootHistory
  if not (H and type(H.GetSortedInfoForDrop) == "function") then return end
  local ok, info = pcall(H.GetSortedInfoForDrop, encounterID, lootListID)
  if not ok or type(info) ~= "table" then return end
  local listID = tonumber(Clean(info.lootListID)) or tonumber(Clean(lootListID))
  local link = Clean(info.itemHyperlink)
  local itemID = type(link) == "string" and tonumber(link:match("item:(%d+)")) or nil
  local roll = listID and RollOfHistory(listID, itemID)
  local parts = {}
  if type(info.rollInfos) == "table" then
    for _, ri in ipairs(info.rollInfos) do
      if type(ri) == "table" then
        parts[#parts + 1] = string.format("%s:%s:%s:%s%s%s", Visible(ri.playerName), Visible(ri.playerClass),
          Visible(ri.state), Visible(ri.roll), Clean(ri.isWinner) == true and "*" or "", Clean(ri.isSelf) == true and "(me)" or "")
      end
    end
  end
  Rolls.Log("LOOT_HISTORY_UPDATE_DROP", "item=" .. Visible(link), "rolls=" .. table.concat(parts, ","),
    "allPassed=" .. Visible(info.allPassed), encounterID, lootListID, "-> roll " .. tostring(roll and roll.id))
  if not roll or roll.done then return end
  roll.history = true
  local winner
  if type(info.rollInfos) == "table" then
    for _, ri in ipairs(info.rollInfos) do
      local name = type(ri) == "table" and Clean(ri.playerName)
      if type(name) == "string" and name ~= "" then
        if Clean(ri.isSelf) == true then Rolls.myNames[name] = true end
        name = Canon(name)
        local class = Clean(ri.playerClass)
        if type(class) == "string" and class ~= "" then roll.classes[name] = class end
        local action = StateAction(Clean(ri.state))
        if action then Rolls.SetChoice(roll, name, action) end
        local v = tonumber(Clean(ri.roll))
        if v and action and action ~= "pass" then roll.rolls[name] = { action = action, value = v } end
        if Clean(ri.isWinner) == true then winner = name end
      end
    end
  end
  if not winner and type(info.winner) == "table" then
    local w = Clean(info.winner.playerName)
    if type(w) == "string" and w ~= "" then winner = Canon(w) end
  end
  if winner then
    SetWinner(roll, winner)
    Rolls.Finish(roll, "history")
  elseif Clean(info.allPassed) == true then
    roll.allPassed = true
    Rolls.Finish(roll, "history")
  end
  ns.Fire("ROLLS_CHANGED", roll)
end

ns.RegisterEvent("LOOT_HISTORY_UPDATE_DROP", function(_, encounterID, lootListID)
  Rolls.DropUpdate(Clean(encounterID), Clean(lootListID))
end)
for _, ev in ipairs({ "LOOT_HISTORY_UPDATE_ENCOUNTER", "LOOT_HISTORY_CLEAR_HISTORY" }) do
  ns.RegisterEvent(ev, function(event, ...) Rolls.Log(event, ...) end)
end

------------------------------------------------------------------------
-- Rolling from a bar button
------------------------------------------------------------------------
function Rolls.Choose(roll, action)
  local why
  if not roll then why = "no roll"
  elseif roll.done then why = "finished"
  elseif roll.mine then why = "already chosen: " .. tostring(roll.mine)
  elseif roll.myPending then why = "waiting for " .. tostring(roll.myPending)
  elseif not roll.can[action] then why = "not offered"
  elseif roll.cancelAt then why = "roll window already closed" end
  if why then
    Rolls.Log("CLICK", roll and roll.id, action, "refused: " .. why)
    return false
  end
  roll.myPending = action
  roll.pendingAt = Now()
  if ns.Engine and ns.Engine.manual then ns.Engine.manual[roll.id] = true end
  local ok = API.RollOnLoot and pcall(API.RollOnLoot, roll.id, API.ROLLTYPE[action])
  Rolls.Log("CLICK", roll.id, action, ok and "sent" or "error")
  ns.Fire("ROLLS_CHANGED", roll)
  return true
end

------------------------------------------------------------------------
-- Time: rolls whose result never came are closed (winner unknown)
------------------------------------------------------------------------
function Rolls.Tick()
  local now = Now()
  local changed = false
  for _, r in ipairs(Rolls.order) do
    if not r.done then
      if r.myPending and not r.mine and now - (r.pendingAt or now) > Rolls.PENDING_TIMEOUT then
        r.myPending = nil
        changed = true
      end
      if now > r.started + r.duration + Rolls.WINNER_WAIT then
        Rolls.Finish(r, "timeout")
        changed = true
      end
    end
  end
  if changed then ns.Fire("ROLLS_CHANGED") end
end

if CreateFrame then
  local ticker, elapsed = CreateFrame("Frame"), 0
  ticker:SetScript("OnUpdate", function(_, dt)
    elapsed = elapsed + (dt or 0)
    if elapsed < 0.5 then return end
    elapsed = 0
    if #Rolls.order > 0 then Rolls.Tick() end
  end)
end

------------------------------------------------------------------------
-- Class of a player (for the colours): loot history, else the group roster
------------------------------------------------------------------------
function Rolls.ClassOf(roll, name)
  if roll and roll.classes[name] then return roll.classes[name] end
  if name == Rolls.MyName() and UnitClass then
    local _, token = UnitClass("player")
    return Clean(token)
  end
  if not (GetNumGroupMembers and UnitName and UnitClass) then return nil end
  local raid = IsInRaid and IsInRaid()
  local n = tonumber(Clean(GetNumGroupMembers())) or 0
  for i = 1, n do
    local unit = raid and ("raid" .. i) or ("party" .. i)
    local uname, realm = UnitName(unit)
    uname, realm = Clean(uname), Clean(realm)
    if uname and (uname == name or (realm and realm ~= "" and (uname .. "-" .. realm) == name)) then
      local _, token = UnitClass(unit)
      return Clean(token)
    end
  end
  return nil
end

------------------------------------------------------------------------
-- Saved log, snapshot of this client's strings and APIs (once per session)
------------------------------------------------------------------------
local function Snapshot()
  local db = ns.db
  if type(db.rollLog) ~= "table" then db.rollLog = {} end
  local log = db.rollLog
  if type(log.entries) ~= "table" then log.entries = {} end
  if type(log.summaries) ~= "table" then log.summaries = {} end
  local meta = { version = ns.VERSION, locale = GetLocale and GetLocale() or "?", strings = {}, apis = {} }
  if GetBuildInfo then
    local v, b, _, toc = GetBuildInfo()
    meta.client = string.format("%s build %s interface %s", tostring(v), tostring(b), tostring(toc))
  end
  for _, def in ipairs(DEFS) do meta.strings[def.g] = Visible(_G[def.g]) end
  for i = 1, 6 do
    local g = "LOOT_ROLL_INELIGIBLE_REASON" .. i
    meta.strings[g] = Visible(_G[g])
  end
  if type(C_LootHistory) == "table" then
    for k, v in pairs(C_LootHistory) do if type(v) == "function" then meta.apis[#meta.apis + 1] = "C_LootHistory." .. k end end
  else
    meta.apis[#meta.apis + 1] = "C_LootHistory: missing"
  end
  for _, f in ipairs({ "GetLootRollTimeLeft", "GetLootRollItemInfo", "GetLootRollItemLink", "RollOnLoot", "GetNumGroupMembers" }) do
    meta.apis[#meta.apis + 1] = f .. "=" .. type(_G[f])
  end
  local E = Enum and Enum.EncounterLootDropRollState
  if type(E) == "table" then
    local states = {}
    for k, v in pairs(E) do states[#states + 1] = tostring(k) .. "=" .. tostring(v) end
    table.sort(states)
    meta.rollStates = table.concat(states, ", ")
  end
  table.sort(meta.apis)
  log.meta = meta
  Rolls.Log("SESSION", meta.version, meta.client, meta.locale, "patterns=" .. #Compiled())
end

-- Started when debug mode is on (at login, or when "/plf debug" turns it on)
function Rolls.StartLog()
  if Rolls.Logging() then pcall(Snapshot) end
end
ns.RegisterCallback("DB_READY", Rolls.StartLog)

-- "/plf rolls": the last rolls in chat
function Rolls.PrintRecent(n)
  n = n or 8
  local shown = 0
  for i = #Rolls.order, 1, -1 do
    if shown >= n then break end
    ns.Print(Summary(Rolls.order[i]))
    shown = shown + 1
  end
  if shown == 0 then ns.Print(L["No group roll seen yet this session."]) end
end
