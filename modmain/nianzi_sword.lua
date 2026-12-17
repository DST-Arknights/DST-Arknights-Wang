-- ════════════════════════════════════════════════════════
-- 拈子剑：右键落子动作
-- 链路：装备剑右键点击可通行地面 → POINT collector 生成 WANG_LUOZI
--       → sg:wang_luozi 播剑攻击动画(atk_pre/atk) → Frame 7 执行 fn
--       → fn 消耗背包一枚黑子，目标点生成部署态棋子（播 ChuXian 出现动画）
-- 施法距离：action.distance = 15（玩家会走近到 15 格内执行）
-- 网格：落点格已有占格棋子 → 不显示动作（客户端）/ 不消耗不部署（服务端 fn 权威）
-- ════════════════════════════════════════════════════════
local Grid = require "wang_piecegrid"
local PieceResource = require "wang_piece_resource"
local GetEliteBonusDamage = require "wang_piece_damage"
local Skill3Deploy = require "wang_skill3_deploy"

local WANG_SKILL3_EXTRA_DIST = 40

local function IsSkill3Active(inst)
  return inst ~= nil and inst._wang_skill3_active ~= nil and inst._wang_skill3_active:value()
end

-- 落子 action：fn 从 act:GetActionPoint() 读取目标地面点，消耗黑子并部署棋子
AddAction("WANG_LUOZI", STRINGS.ACTIONS.WANG_LUOZI, function(act)
  local doer = act.doer
  local pos = act:GetActionPoint()
  if doer == nil or pos == nil then
    return false
  end
  local skill = doer.components.ark_skill ~= nil
      and doer.components.ark_skill:GetSkill("wang_skill3") or nil
  local skill3Active = skill ~= nil and skill:IsActivating()
  if skill3Active then
    if not PieceResource.TryConsume(doer, 1) then
      return false, "NO_PIECES"
    end
    local gx, gz = Grid:WorldToSpanAnchor(pos.x, pos.z, 2)
    local sx, sz = Grid:SpanCenter(gx, gz, 2)
    local levelParams = skill:GetLevelParams()
    Skill3Deploy.DeployLargePiece(doer, gx, gz, {
      damageMultiplier = levelParams.damageMultiplier,
      explodeRangeMultiplier = levelParams.explodeRangeMultiplier,
      silent = true,
    })
    doer:PushEvent("wang_skill3_manual_deploy", { gx = gx, gz = gz, x = sx, y = pos.y, z = sz })
    return true
  end

  -- 无黑子则失败（不消耗，返回失败原因）
  if not PieceResource.HasAny(doer) then
    return false, "NO_PIECES"
  end
  -- 网格检查：业务层统一先把世界坐标转成网格坐标，再做 O(1) 查询。
  local gx, gz = Grid:WorldToCell(pos.x, pos.z)
  if Grid:IsOccupied(gx, gz) then
    return false, "CELL_OCCUPIED"
  end
  local sx, sz = Grid:SnapWorldPos(pos.x, pos.z) -- 吸附 ON → 格中心
  local deployPos = Vector3(sx, 0, sz)
  if not TheWorld.Map:IsPassableAtPoint(sx, 0, sz)
      or TheWorld.Map:IsGroundTargetBlocked(deployPos) then
    return false
  end
  local piece = SpawnPrefab("piece")
  piece._baseDamage = TUNING.WANG.PIECE_BASE_DAMAGE
  piece._eliteBonusDamage = GetEliteBonusDamage(doer)
  piece._deployer = doer
  piece.ark_targeting_owner_userid = doer.userid
  piece.Transform:SetPosition(sx, pos.y, sz)
  if not piece:ReserveDeployCell() then
    piece:Remove()
    return false, "CELL_OCCUPIED"
  end
  if not PieceResource.TryConsume(doer, 1) then
    piece:Remove()
    return false, "NO_PIECES"
  end
  if not piece:DeployPiece({ playappear = true }) then
    return false, "CELL_OCCUPIED"
  end
  return true
end)
ACTIONS.WANG_LUOZI.distance = 20 -- 施法 / 走近距离
ACTIONS.WANG_LUOZI.rmb = true
ACTIONS.WANG_LUOZI.extra_arrive_dist = function(doer)
  return IsSkill3Active(doer) and WANG_SKILL3_EXTRA_DIST or 0
end

-- 三技能开启且手持拈子剑时，右键优先响应落子（悬停实体/已有棋子/海洋/虚空均生效）。
AddComponentPostInit("playeractionpicker", function(self)
  ArkHookFunction(self, "GetRightClickActions", function(next, picker, position, target, spellbook)
    local inst = picker.inst
    if not picker.disable_right_click
        and spellbook == nil
        and position ~= nil
        and IsSkill3Active(inst)
        and not inst:HasTag("playerghost")
        and not (inst.components.playercontroller ~= nil and inst.components.playercontroller:IsAOETargeting())
        and (target == nil or not picker.containers[target]) then
      local inventory = inst.replica ~= nil and inst.replica.inventory or nil
      if inventory ~= nil and inventory:GetActiveItem() == nil then
        local equipitem = inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
        if equipitem ~= nil and equipitem:IsValid() and equipitem.prefab == "nianzi_sword"
            and PieceResource.HasAny(inst) then
          return picker:SortActionList({ ACTIONS.WANG_LUOZI }, position, equipitem)
        end
      end
    end
    return next(picker, position, target, spellbook)
  end)
end)

-- POINT 采集器：装备拈子剑（含 nianzi_sword 组件）右键点击可通行地面时生成落子动作
-- 背包有黑子 + 落点格空闲才显示；主客机都只查询自己的本地网格缓存。
AddComponentAction("POINT", "nianzi_sword", function(inst, doer, pos, actions, right, target)
  if not right
      or doer == nil or doer:HasTag("playerghost")
      or not PieceResource.HasAny(doer) then
    return
  end
  if IsSkill3Active(doer) then
    table.insert(actions, ACTIONS.WANG_LUOZI)
    return
  end
  if TheWorld.Map == nil or not TheWorld.Map:IsPassableAtPoint(pos.x, 0, pos.z)
      or TheWorld.Map:IsGroundTargetBlocked(pos) then
    return
  end
  local gx, gz = Grid:WorldToCell(pos.x, pos.z)
  if not Grid:IsOccupied(gx, gz) then
    table.insert(actions, ACTIONS.WANG_LUOZI)
  end
end)

-- 落子 sg（wilson / wilson_client 共享）：
-- 播剑普通攻击挥一下（atk_pre → atk），Frame 7 执行落子
-- 结束用 FrameEvent（不用 animover，避免 atk_pre 播完即退）
-- TODO: 帧数待剑动画确定后微调
local wangLuoziState = State {
  name = "wang_luozi",
  tags = { "doing", "busy" },
  server_states = { "wang_luozi" },
  onenter = function(inst, data)
    local action = inst:GetBufferedAction()
    if action ~= nil and not TheWorld.ismastersim then
      inst:PerformPreviewBufferedAction()
    end
    inst.components.locomotor:Stop()
    inst.AnimState:PlayAnimation("atk_pre")
    inst.AnimState:PushAnimation("atk", false)
    if action ~= nil and action.pos ~= nil then
      inst:ForceFacePoint(action:GetActionPoint():Get())
    end
  end,
  timeline = {
    FrameEvent(7, function(inst)
      if not TheWorld.ismastersim then
        return
      end
      inst:PerformBufferedAction()
    end),
    FrameEvent(15, function(inst) inst.sg:GoToState("idle") end),
  },
}

-- 三技能落子 sg：第 0 帧立即落子，并缩短连点后摇。
local wangLuoziSkill3State = State {
  name = "wang_luozi_skill3",
  tags = { "doing", "busy" },
  server_states = { "wang_luozi_skill3" },
  onenter = function(inst, data)
    local action = inst:GetBufferedAction()
    inst.components.locomotor:Stop()
    inst.AnimState:PlayAnimation("atk_pre")
    inst.AnimState:PushAnimation("atk", false)
    if action ~= nil and action.pos ~= nil then
      inst:ForceFacePoint(action:GetActionPoint():Get())
    end
    if action ~= nil then
      if TheWorld.ismastersim then
        inst:PerformBufferedAction()
      else
        inst:PerformPreviewBufferedAction()
      end
    end
  end,
  timeline = {
    FrameEvent(4, function(inst) inst.sg:GoToState("idle") end),
  },
}

local function WangLuoziActionHandler(inst)
  return IsSkill3Active(inst) and "wang_luozi_skill3" or "wang_luozi"
end

AddStategraphState("wilson", wangLuoziState)
AddStategraphState("wilson_client", wangLuoziState)
AddStategraphState("wilson", wangLuoziSkill3State)
AddStategraphState("wilson_client", wangLuoziSkill3State)
AddStategraphActionHandler("wilson", ActionHandler(ACTIONS.WANG_LUOZI, WangLuoziActionHandler))
AddStategraphActionHandler("wilson_client", ActionHandler(ACTIONS.WANG_LUOZI, WangLuoziActionHandler))
