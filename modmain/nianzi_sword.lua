-- ════════════════════════════════════════════════════════
-- 拈子剑：右键落子 / 左键起子动作
-- 链路：
--   1. 手持剑右键任意位置（除已打开容器）→ 优先生成 WANG_LUOZI
--      → 服务端权威结算：不可通行地块直接被动引爆；可通行地块在目标格或附近 10 格内找最近空格部署
--   2. 手持剑左键已部署棋子 → 生成 WANG_QIZI（起子），复用落子远程挥剑动作，冒烟并掉落普通黑子
-- 动作状态：普通剑走 wang_luozi（Frame 7 执行 / Frame 15 回 idle）；三技能走 wang_luozi_skill3（第 0 帧瞬发 / Frame 4 回 idle）
-- ════════════════════════════════════════════════════════
local Grid = require "wang_piecegrid"
local PieceResource = require "wang_piece_resource"
local GetEliteBonusDamage = require "wang_piece_damage"
local Skill3Deploy = require "wang_skill3_deploy"

local WANG_SKILL3_EXTRA_DIST = 40

local function IsSkill3Active(inst)
  return inst ~= nil and inst._wang_skill3_active ~= nil and inst._wang_skill3_active:value()
end

-- 落子 action：fn 从 act:GetActionPoint() 读取目标地面点，消耗黑子并部署或引爆棋子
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
    local gx, gz = Grid:WorldToSpanAnchor(pos.x, pos.z, 3)
    local sx, sz = Grid:SpanCenter(gx, gz, 3)
    local levelParams = skill:GetLevelParams()
    Skill3Deploy.DeployLargePiece(doer, gx, gz, {
      damageMultiplier = levelParams.damageMultiplier,
      explodeRangeMultiplier = levelParams.explodeRangeMultiplier,
      silent = true,
    })
    doer:PushEvent("wang_skill3_manual_deploy", { gx = gx, gz = gz, x = sx, y = pos.y, z = sz })
    return true
  end

  local map = TheWorld.Map
  if map == nil then
    return false
  end
  -- 无黑子则失败（不消耗，返回失败原因）
  if not PieceResource.HasAny(doer) then
    return false, "NO_PIECES"
  end

  local gx, gz = Grid:WorldToCell(pos.x, pos.z)
  local sx, sz = Grid:SnapWorldPos(pos.x, pos.z)
  if not map:IsPassableAtPoint(sx, 0, sz) then
    local piece = SpawnPrefab("piece")
    if piece == nil then
      return false
    end
    piece._baseDamage = TUNING.WANG.PIECE_BASE_DAMAGE
    piece._eliteBonusDamage = GetEliteBonusDamage(doer)
    piece._deployer = doer
    piece.ark_targeting_owner_userid = doer.userid
    piece.Transform:SetPosition(sx, 0, sz)
    if not PieceResource.TryConsume(doer, 1) then
      piece:Remove()
      return false, "NO_PIECES"
    end
    piece:InstantPassiveExplode(gx, gz)
    return true
  end

  -- 普通落子不绕开普通树木/矿石/建筑；若目标格已占或被地形阻挡，则按原始点击位置偏移方向寻找最近合法空格。
  local deployX, deployZ = Grid:FindNearestDeployCell(map, gx, gz, sx, sz, nil, pos.x, pos.z)
  if deployX == nil then
    return false, "CELL_OCCUPIED"
  end

  local piece = SpawnPrefab("piece")
  if piece == nil then
    return false
  end
  piece._baseDamage = TUNING.WANG.PIECE_BASE_DAMAGE
  piece._eliteBonusDamage = GetEliteBonusDamage(doer)
  piece._deployer = doer
  piece.ark_targeting_owner_userid = doer.userid
  piece.Transform:SetPosition(deployX, 0, deployZ)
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

-- 起子 action：手持拈子剑左键点击已部署棋子，远程回收并掉落普通黑子
AddAction("WANG_QIZI", STRINGS.ACTIONS.WANG_QIZI, function(act)
  local target = act.target
  if target == nil or not target:IsValid() or target.ReclaimPiece == nil then
    return false
  end
  return target:ReclaimPiece()
end)
ACTIONS.WANG_QIZI.distance = 20
ACTIONS.WANG_QIZI.extra_arrive_dist = function(doer)
  return IsSkill3Active(doer) and WANG_SKILL3_EXTRA_DIST or 0
end

-- 手持拈子剑时：
--   三技能期间：右键强制优先响应落子（悬停实体/已有棋子/海洋/虚空均生效）。
--   普通模式：让位给所有非 LOOKAT / WALKTO 且不同于左键首动作的真实右键交互（传授/请教、骑牛、开关门/机器、已打开容器等）；
--             空地/海面/虚空/仅有 LOOKAT / WALKTO 或与左键重复的动作（如打开箱子、拾取掉落物）则兜底返回落子，实现左键原操作 + 右键落子同时显示。
AddComponentPostInit("playeractionpicker", function(self)
  ArkHookFunction(self, "GetRightClickActions", function(next, picker, position, target, spellbook)
    local inst = picker.inst
    local canUseSwordRmb = not picker.disable_right_click
        and spellbook == nil
        and position ~= nil
        and not inst:HasTag("playerghost")
        and not (inst.components.playercontroller ~= nil and inst.components.playercontroller:IsAOETargeting())
        and (target == nil or not picker.containers[target])
    if canUseSwordRmb then
      local inventory = inst.replica ~= nil and inst.replica.inventory or nil
      if inventory ~= nil and inventory:GetActiveItem() == nil then
        local equipitem = inventory:GetEquippedItem(EQUIPSLOTS.HANDS)
        if equipitem ~= nil and equipitem:IsValid() and equipitem.prefab == "nianzi_sword"
            and PieceResource.HasAny(inst) then
          if IsSkill3Active(inst) then
            return picker:SortActionList({ ACTIONS.WANG_LUOZI }, position, equipitem)
          end
          local actions = next(picker, position, target, spellbook)
          local lmbAction = actions ~= nil and #actions > 0 and picker:GetLeftClickActions(position, target)[1] or nil
          if actions ~= nil then
            for _, act in ipairs(actions) do
              if act.action ~= ACTIONS.LOOKAT
                  and act.action ~= ACTIONS.WALKTO
                  and (lmbAction == nil or act.action ~= lmbAction.action) then
                return actions
              end
            end
          end
          return picker:SortActionList({ ACTIONS.WANG_LUOZI }, position, equipitem)
        end
      end
    end
    return next(picker, position, target, spellbook)
  end)
end)

-- POINT 采集器：装备拈子剑（含 nianzi_sword 组件）右键任意位置时生成落子动作；
-- 具体落点选择/不可通行直爆统一交给服务端结算。
AddComponentAction("POINT", "nianzi_sword", function(inst, doer, pos, actions, right, target)
  if not right
      or doer == nil or doer:HasTag("playerghost")
      or not PieceResource.HasAny(doer) then
    return
  end
  table.insert(actions, ACTIONS.WANG_LUOZI)
end)

-- EQUIPPED 采集器：手持拈子剑左键点击已部署棋子时生成起子动作。
AddComponentAction("EQUIPPED", "nianzi_sword", function(inst, doer, target, actions, right)
  if right
      or doer == nil or doer:HasTag("playerghost")
      or target == nil or not target:IsValid()
      or not target:HasTag("wang_piece_deployed") then
    return
  end
  table.insert(actions, ACTIONS.WANG_QIZI)
end)

local function FaceActionTarget(inst, action)
  if action == nil then
    return
  end
  if action.target ~= nil and action.target:IsValid() then
    inst:ForceFacePoint(action.target.Transform:GetWorldPosition())
  elseif action.pos ~= nil then
    inst:ForceFacePoint(action:GetActionPoint():Get())
  end
end

-- 落子 sg（wilson / wilson_client 共享）：
-- 播剑普通攻击挥一下（atk_pre → atk），第 0 帧立即执行落子/起子，与挥剑同步
-- 结束用 FrameEvent（不用 animover，避免 atk_pre 播完即退）
local wangLuoziState = State {
  name = "wang_luozi",
  tags = { "doing", "busy" },
  server_states = { "wang_luozi" },
  onenter = function(inst, data)
    local action = inst:GetBufferedAction()
    inst.components.locomotor:Stop()
    inst.AnimState:PlayAnimation("atk_pre")
    inst.AnimState:PushAnimation("atk", false)
    FaceActionTarget(inst, action)
    if action ~= nil then
      if TheWorld.ismastersim then
        inst:PerformBufferedAction()
      else
        inst:PerformPreviewBufferedAction()
      end
    end
  end,
  timeline = {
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
    FaceActionTarget(inst, action)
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
AddStategraphActionHandler("wilson", ActionHandler(ACTIONS.WANG_QIZI, WangLuoziActionHandler))
AddStategraphActionHandler("wilson_client", ActionHandler(ACTIONS.WANG_QIZI, WangLuoziActionHandler))
