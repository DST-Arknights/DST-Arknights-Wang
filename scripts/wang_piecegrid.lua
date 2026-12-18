-- ════════════════════════════════════════════════════════
-- 望棋子网格缓存（服务端权威）
-- 对外 API 一律使用网格坐标 (gx, gz)；CellKey 仅是内部 table 索引实现。
-- 棋子先确定 Transform，再在服务端登记占格；落子/手投/连星/三技能统一只查此表。
-- 棋子移除后的邻子加成残留独立记录，不属于占格。
-- ════════════════════════════════════════════════════════

local GRID_SIZE = (TUNING.WANG and TUNING.WANG.PIECE_GRID_SIZE) or 2
local NEIGHBOR_LINGER = TUNING.WANG.PIECE_NEIGHBOR_LINGER

local Grid = {
  cells = {},          -- key -> 当前占格的 piece 实体
  pieceCells = {},     -- piece -> { gx, gz, span, keys }
  removedUntil = {},   -- key -> { expires, token }
  nextLingerToken = 0, -- 残留邻子加成去重令牌
}

local function CellKey(gx, gz)
  return gx * 1048576 + gz
end

local function NextLingerToken(self)
  self.nextLingerToken = self.nextLingerToken + 1
  return self.nextLingerToken
end

local function GetValidPiece(self, key)
  local piece = self.cells[key]
  if piece ~= nil and not piece:IsValid() then
    self.cells[key] = nil
    self.pieceCells[piece] = nil
    piece = nil
  end
  return piece
end

local function HasRemovedNeighbor(self, key, now)
  local entry = self.removedUntil[key]
  if entry == nil then
    return nil
  end
  if now >= entry.expires then
    self.removedUntil[key] = nil
    return nil
  end
  return entry.token
end

-- 世界坐标 -> 网格坐标。
function Grid:WorldToCell(x, z)
  return math.floor(x / GRID_SIZE), math.floor(z / GRID_SIZE)
end

-- 网格坐标 -> 格中心世界坐标。
function Grid:CellCenter(gx, gz)
  return (gx + 0.5) * GRID_SIZE, (gz + 0.5) * GRID_SIZE
end

-- 世界坐标 -> span×span 区域左下锚点格坐标（span=3 时按 6×6 粗网格对齐，中心与 1×1 小格心重合）。
function Grid:WorldToSpanAnchor(x, z, span)
  span = span or 1
  if span <= 1 then
    return self:WorldToCell(x, z)
  end
  local step = GRID_SIZE * span
  return math.floor(x / step) * span, math.floor(z / step) * span
end

-- span×span 区域锚点 -> 区域中心世界坐标。
function Grid:SpanCenter(gx, gz, span)
  span = span or 1
  return (gx + span * 0.5) * GRID_SIZE, (gz + span * 0.5) * GRID_SIZE
end

-- 由实体中心世界坐标反推 span×span 锚点，避免浮点微偏移跨格。
function Grid:CenterToSpanAnchor(cx, cz, span)
  span = span or 1
  if span <= 1 then
    return self:WorldToCell(cx, cz)
  end
  return math.floor(cx / GRID_SIZE + 0.5 - span * 0.5), math.floor(cz / GRID_SIZE + 0.5 - span * 0.5)
end

-- 世界坐标吸附；仅此接口同时接收/返回世界坐标。
function Grid:SnapWorldPos(x, z)
  if not (TUNING.WANG and TUNING.WANG.PIECE_GRID_SNAP) then
    return x, z
  end
  local gx, gz = self:WorldToCell(x, z)
  return self:CellCenter(gx, gz)
end

function Grid:GetPiece(gx, gz)
  return GetValidPiece(self, CellKey(gx, gz))
end

function Grid:IsOccupied(gx, gz)
  return self:GetPiece(gx, gz) ~= nil
end

local DEFAULT_DEPLOY_SEARCH_RADIUS = 10

local function CanDeployNormalCell(self, map, gx, gz, x, z)
  if self:IsOccupied(gx, gz) then
    return false
  end
  if not map:IsPassableAtPoint(x, 0, z) then
    return false
  end
  return not map:IsGroundTargetBlocked(Vector3(x, 0, z))
end

-- 普通部署自动外扩：跳过已占格、IsGroundTargetBlocked 和不可通行地块，不绕开普通树木/矿石/建筑。
-- 优先比较候选格中心到原始落点 (refX, refZ) 的距离，避免格心吸附后总是偏向固定角落。
function Grid:FindNearestDeployCell(map, startGx, startGz, startX, startZ, maxRadius, refX, refZ)
  if CanDeployNormalCell(self, map, startGx, startGz, startX, startZ) then
    return startX, startZ, startGx, startGz
  end

  local radius = maxRadius or DEFAULT_DEPLOY_SEARCH_RADIUS
  local anchorX = refX or startX
  local anchorZ = refZ or startZ
  local bestDistSq = math.huge
  local bestX, bestZ, bestGx, bestGz = nil, nil, nil, nil
  for r = 1, radius do
    local minRingDist = math.max(0, (r - 0.5) * GRID_SIZE)
    if minRingDist * minRingDist >= bestDistSq then
      break
    end
    for dx = -r, r do
      for dz = -r, r do
        if math.abs(dx) == r or math.abs(dz) == r then
          local gx, gz = startGx + dx, startGz + dz
          local sx, sz = self:CellCenter(gx, gz)
          local distX = sx - anchorX
          local distZ = sz - anchorZ
          local distSq = distX * distX + distZ * distZ
          if distSq < bestDistSq and CanDeployNormalCell(self, map, gx, gz, sx, sz) then
            bestDistSq = distSq
            bestX, bestZ, bestGx, bestGz = sx, sz, gx, gz
          end
        end
      end
    end
  end
  return bestX, bestZ, bestGx, bestGz
end

function Grid:GetPiecesInArea(gx, gz, span)
  span = span or 1
  local result = {}
  local seen = {}
  for dx = 0, span - 1 do
    for dz = 0, span - 1 do
      local piece = GetValidPiece(self, CellKey(gx + dx, gz + dz))
      if piece ~= nil and not seen[piece] then
        seen[piece] = true
        table.insert(result, piece)
      end
    end
  end
  return result
end

local function CheckNeighborCell(self, gx, gz, now, seen, ignorePiece)
  local key = CellKey(gx, gz)
  local piece = GetValidPiece(self, key)
  if piece ~= nil and piece ~= ignorePiece and piece._isdeployed then
    if not seen[piece] then
      seen[piece] = true
      return 1
    end
    return 0
  end
  local token = HasRemovedNeighbor(self, key, now)
  if token ~= nil and not seen[token] then
    seen[token] = true
    return 1
  end
  return 0
end

function Grid:CountNeighbors(gx, gz, neighborMode, span, ignorePiece)
  span = span or 1
  local now = GetTime()
  local count = 0
  local seen = {}

  if neighborMode == "square" then
    for dx = -1, span do
      for dz = -1, span do
        if dx < 0 or dx >= span or dz < 0 or dz >= span then
          count = count + CheckNeighborCell(self, gx + dx, gz + dz, now, seen, ignorePiece)
        end
      end
    end
  else
    for i = 0, span - 1 do
      count = count + CheckNeighborCell(self, gx + i, gz - 1, now, seen, ignorePiece)
      count = count + CheckNeighborCell(self, gx + i, gz + span, now, seen, ignorePiece)
      count = count + CheckNeighborCell(self, gx - 1, gz + i, now, seen, ignorePiece)
      count = count + CheckNeighborCell(self, gx + span, gz + i, now, seen, ignorePiece)
    end
  end

  return count
end

-- 登记真实棋子实体；同一实体重复登记幂等，目标区域已有其它实体时仅在 overwrite=true 时覆盖。
function Grid:Register(piece, gx, gz, span, overwrite)
  if piece == nil or not piece:IsValid() then
    return false
  end

  span = span or 1
  local keys = {}
  for dx = 0, span - 1 do
    for dz = 0, span - 1 do
      local key = CellKey(gx + dx, gz + dz)
      local current = GetValidPiece(self, key)
      if current ~= nil and current ~= piece and not overwrite then
        return false
      end
      table.insert(keys, key)
    end
  end

  local oldEntry = self.pieceCells[piece]
  if oldEntry ~= nil then
    for _, oldKey in ipairs(oldEntry.keys) do
      if self.cells[oldKey] == piece then
        self.cells[oldKey] = nil
      end
    end
  end

  for _, key in ipairs(keys) do
    self.cells[key] = piece
  end
  self.pieceCells[piece] = {
    gx = gx,
    gz = gz,
    span = span,
    keys = keys,
  }
  return true
end

-- 在 span×span 区域内的空/过期格写入统一令牌的邻子残留，供未驻留即爆的棋子使用。
function Grid:MarkRemovedArea(gx, gz, span, token)
  span = span or 1
  local now = GetTime()
  local expires = now + NEIGHBOR_LINGER
  token = token or NextLingerToken(self)

  for dx = 0, span - 1 do
    for dz = 0, span - 1 do
      local key = CellKey(gx + dx, gz + dz)
      if GetValidPiece(self, key) == nil and HasRemovedNeighbor(self, key, now) == nil then
        self.removedUntil[key] = {
          expires = expires,
          token = token,
        }
      end
    end
  end
end

-- 通过反向表释放，不读取棋子当前位置；只有服务端已部署棋子移除时传 linger=true。
function Grid:Unregister(piece, linger)
  local entry = self.pieceCells[piece]
  if entry == nil then
    return false
  end

  for _, key in ipairs(entry.keys) do
    if self.cells[key] == piece then
      self.cells[key] = nil
    end
  end
  self.pieceCells[piece] = nil

  if linger then
    local expires = GetTime() + NEIGHBOR_LINGER
    local token = NextLingerToken(self)
    for _, key in ipairs(entry.keys) do
      self.removedUntil[key] = {
        expires = expires,
        token = token,
      }
    end
  end
  return true
end

return Grid
