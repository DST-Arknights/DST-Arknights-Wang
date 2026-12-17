local Grid = require("wang_piecegrid")
local GetEliteBonusDamage = require("wang_piece_damage")

local LARGE_SPAN = 2
local LARGE_HALF_EXTENT = 1.5
local BLOCKER_SCAN_RADIUS = 4.5
local BLOCKER_EXCLUDE_TAGS = {
  "FX",
  "NOCLICK",
  "NOBLOCK",
  "INLIMBO",
  "DECOR",
  "CLASSIFIED",
  "isdead",
  "notarget",
  "player",
  "playerghost",
  "walkableplatform",
  "walkableperipheral",
  "_inventoryitem",
  "wang_piece_deployed",
}

local Skill3Deploy = {}

local function IsSmallFlyingEntity(ent)
  return ent:HasTag("flying") and not (ent:HasTag("largecreature") or ent:HasTag("epic"))
end

local function IsBlockingEntity(ent, sx, sz)
  if ent == nil or not ent:IsValid() then
    return false
  end
  if ent.entity ~= nil then
    if not ent.entity:IsVisible() then
      return false
    end
    if ent.entity:GetParent() ~= nil and not ent:HasTag("childdeployblocker") then
      return false
    end
  end
  if ent.components ~= nil and ent.components.placer ~= nil then
    return false
  end
  if ent.prefab == "piece" or ent.prefab == "piece_projectile" or ent.prefab == "piece_link_field" then
    return false
  end
  if IsSmallFlyingEntity(ent) then
    return false
  end

  local radius = LARGE_HALF_EXTENT + (ent.GetPhysicsRadius ~= nil and ent:GetPhysicsRadius(0) or 0)
  return ent:GetDistanceSqToPoint(sx, 0, sz) < radius * radius
end

function Skill3Deploy.IsLargePieceBlocked(sx, sz)
  local map = TheWorld ~= nil and TheWorld.Map or nil
  if map == nil or not map:IsPassableAtPoint(sx, 0, sz) then
    return true
  end

  local deployPos = Vector3(sx, 0, sz)
  if map.IsGroundTargetBlocked ~= nil and map:IsGroundTargetBlocked(deployPos, LARGE_HALF_EXTENT) then
    return true
  end

  if TheSim == nil then
    return false
  end
  local ents = TheSim:FindEntities(sx, 0, sz, BLOCKER_SCAN_RADIUS, nil, BLOCKER_EXCLUDE_TAGS)
  for _, ent in ipairs(ents) do
    if IsBlockingEntity(ent, sx, sz) then
      return true
    end
  end
  return false
end

function Skill3Deploy.DeployLargePiece(doer, gx, gz, opts)
  opts = opts or {}
  local sx, sz = Grid:SpanCenter(gx, gz, LARGE_SPAN)

  -- A 规则：先处理目标 2×2 内已有棋子（已部署棋子触发被动引爆，未完成占格的预部署实体直接清除）。
  local existing = Grid:GetPiecesInArea(gx, gz, LARGE_SPAN)
  for _, oldPiece in ipairs(existing) do
    if oldPiece ~= nil and oldPiece:IsValid() then
      if oldPiece._isdeployed and oldPiece.PassiveExplode ~= nil then
        oldPiece:PassiveExplode(nil, 1)
      else
        oldPiece:Remove()
      end
    end
  end

  -- B / C 规则：旧棋子结算后再判定实体阻挡或不可通行地形。
  local blocked = Skill3Deploy.IsLargePieceBlocked(sx, sz)

  local piece = SpawnPrefab("piece")
  if piece == nil then
    return nil, false
  end

  local validDoer = (doer ~= nil and (doer.IsValid == nil or doer:IsValid())) and doer or nil

  piece._baseDamage = TUNING.WANG.PIECE_BASE_DAMAGE
  piece._eliteBonusDamage = opts.eliteBonusDamage ~= nil
      and opts.eliteBonusDamage
      or (validDoer ~= nil and GetEliteBonusDamage(validDoer) or 0)
  piece._damageMultiplier = opts.damageMultiplier or 2
  piece._explodeRangeMultiplier = opts.explodeRangeMultiplier or 2
  piece._neighborMode = "square"
  piece._deployer = validDoer
  piece.ark_targeting_owner_userid = opts.userid or (validDoer ~= nil and validDoer.userid or nil)
  piece:SetLargePiece(true)
  piece.Transform:SetPosition(sx, 0, sz)

  if blocked then
    piece:InstantPassiveExplode(gx, gz)
    return piece, true
  end

  if not piece:ReserveDeployCell() and not piece:ReserveDeployCell(true) then
    piece:InstantPassiveExplode(gx, gz)
    return piece, true
  end
  if not piece:DeployPiece({ playappear = true, silent = opts.silent, overwrite = true }) then
    piece:InstantPassiveExplode(gx, gz)
    return piece, true
  end

  return piece, false
end

return Skill3Deploy
