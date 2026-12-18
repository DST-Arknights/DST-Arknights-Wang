# 望三技能（天下劫）模组兼容性排查档案

## 1. 排查机制与常见冲突特征

望的三技能「天下劫」使用 `DST-Arknights-Nexus` 提供的 `MapTargetSelector`（`modmain/target_selector.lua`、`scripts/prefabs/map_target_selector.lua`）：

1. 触发流程：`PlayerController:PullUpMap(runtime, ACTIONS.ARK_TARGET_SELECT_MAP)` 或 `MapScreen:SetNewMapTarget(runtime, ACTIONS.ARK_TARGET_SELECT_MAP)`。
2. 选点校验：`PlayerController:GetMapActions(position, maptarget, actiondef)` → `RemapMapAction` → `ACTIONS.ARK_TARGET_SELECT_MAP.maponly_checkvalidpos_fn`（客户端从 `GlobalMapIconsDB.prefabs["wang_skill3_map_marker"]` 匹配聚合点，服务端从 `wang_skill3_mapmarkers` 校验）。
3. 确认提交：`MapScreen:OnControl` → `PlayerController:OnMapAction(actioncode, position, maptarget, mod_name)` → `SendRPCToServer(RPC.DoActionOnMap, actioncode, x, z, maptarget, mod_name)`（主/单机直接 `PushAction`）。

常见冲突原因：
- **未透传可变参数 `...`**：模组钩子覆写 `PlayerController:GetMapActions(self, position)` 或 `OnMapAction(self, actioncode, position)` 时漏掉 `maptarget`、`actiondef`、`mod_name`，导致地图点棋子无动作或动作被丢弃（典型案例：黍）。
- **拦截地图鼠标/控制事件**：覆写 `MapScreen:OnControl` / `OnMouseButton` 吞掉左键事件，或错误清空 `maptarget`。
- **阻断地图动作映射或 RPC**：覆盖 `RPC.DoActionOnMap`、`PlayerController:RemapMapAction`，或破坏 `GlobalMapIconsDB` / `MapScreen` 静态装饰生命周期。
- **破坏地图左键拖拽判定**：整段覆写 `MapWidget:OnUpdate(dt)` 且未保留原版鼠标位移检查与 `dragthreshold` 逻辑，在左键按下后下一帧即无条件调用 `self:Offset(0, 0)` 触发 `MapScreen:OnMinimapMoved()` → `SetHandleLmbUp(false)`，导致左键抬起时不触发任何地图选点动作（典型案例：`2998725086` 旧版全图定位搬运分支）。

### 排查原则

- 后续排查三技能冲突时，**优先跳过下方「已排查通过」列表中的模组**（除非该模组后续有涉及地图/控制器的大版本更新）。
- 除服务器模组外，还需注意排查**纯客户端模组（Client Mods）**：`MapScreen` 与 `PlayerController` 的地图选点确认逻辑在客户端同样会执行，纯客户端模组不会出现在房主的服务器模组列表截图中。

---

## 2. 已确认冲突模组

| 模组名称 | Workshop ID | 版本 | 冲突位置（模组内相对路径） | 冲突原因 | 排查日期 |
| --- | --- | --- | --- | --- | --- |
| `[arknights]明日方舟：SHU（黍）` | `3524519338` | `1.0.6` | `arkshu_main/arkshu_action.lua:337-391` | 钩子 `PlayerController:GetMapActions(self, position)` 与 `PlayerController:OnMapAction(self, actioncode, position)` 未透传 `...`，丢弃 `maptarget`、`actiondef` 与 `mod_name`，导致打开地图点击棋子无反应 | 2026-12-03 |
| `😶‍🌫️全图定位 Global Positions`（游戏内显示名 `全图定位`） | `2998725086` | `1.7.4.02` | `modmain.lua:718-738` | 整段覆写 `MapWidget:OnUpdate(dt)`（沿用旧版拷贝代码），缺少鼠标位移判断与 `dragthreshold`，按住左键选点后下一帧即无条件调用 `self:Offset(0, 0)` 触发 `MapScreen:OnMinimapMoved()` → `SetHandleLmbUp(false)`，静默吞掉所有地图左键选点动作（含原版沃比快递等）；改用原版 `Global Positions`（`378160973`）无此问题 | 2026-12-18 |

---

## 3. 已排查通过（后续优先跳过）

> 说明：标记为「静态源码排查」的项目均经过脚本源码检索与关键钩子人工核对，确认未破坏 `GetMapActions`、`OnMapAction`、`MapScreen:OnControl` 或 `RPC.DoActionOnMap`；静态排查不能替代禁用冲突模组后的游戏内主客机联机实测。

### 2026-12-03 批次

| 模组名称 | Workshop ID | 版本 | 验证方式 | 备注 | 排查日期 |
| --- | --- | --- | --- | --- | --- |
| `能力勋章 Functional Medal` | `1909182187` | `1.6.8.2` | 静态源码排查 + 游戏内自动测试 | `temp/autotest_medal_skill3` 三套场景客户端+服务端自动测试通过，无地图选点钩子 | 2026-12-03 |
| `Auto Stack and Pick Up` | `1803285852` | `0.3.1` | 静态源码排查 | 无地图或 `PlayerController` 钩子 | 2026-12-03 |
| `Sweet House` | `1951468597` | — | 静态源码排查 | 仅在进入屋内（`_inhuacamea`）时拦截 `ToggleMap` | 2026-12-03 |
| `Environment Pinger` | `2525858933` | `1.0.10` | 静态源码排查 | `MapScreen:OnControl` 与 `PlayerController:OnRightClick` 均完整透传原方法 | 2026-12-03 |
| `Auto Walking` | `2849308125` | `3.8.2` | 静态源码排查 | `scripts/postInits/mapscreenPostInit.lua` 显式通过 `IsMapTargetSelected` 避让 `mapscreen.maptarget ~= nil`（默认仅拦截右键，不拦截左键） | 2026-12-03 |
| `Rideable Grass Gator` | `3688913682` | `26.11.17` | 静态源码排查 | 无地图或 `PlayerController` 钩子 | 2026-12-03 |
| `Suigintou / 水银灯` | `3721602498` | `1.0.4.357` | 静态源码排查 | 仅注册自有 `map_only` 动作，未修改 `GetMapActions`/`OnMapAction` | 2026-12-03 |
| `言峰绮礼\|kirei\|麻婆` | `3803157056` | `V1` | 静态源码排查 | 无地图或 `PlayerController` 钩子 | 2026-12-03 |

### 2026-12-16 批次

| 模组名称 | Workshop ID | 版本 | 验证方式 | 备注 | 排查日期 |
| --- | --- | --- | --- | --- | --- |
| `[DST] 棱镜` | `1392778117` | — | 静态源码排查 | 仅钩子 `GetLeftMouseAction` 与 `DoActionAutoEquip`，无地图选点/地图动作钩子 | 2026-12-16 |
| `缪尔赛思/Muelsyse` | `3007113503` | — | 静态源码排查 | 无地图或 `PlayerController` 钩子 | 2026-12-16 |
| `时崎狂三` | `2941989744` | — | 静态源码排查 | 无地图选点钩子 | 2026-12-16 |
| `泥岩-明日方舟` | `2968760008` | — | 静态源码排查 | 仅自有 SG 内开关 `EnableMapControls` | 2026-12-16 |
| `全图定位` / `Global Positions` | `2528036914` / `378160973` | `1.7.6` | 静态源码排查 | `MapScreen:OnControl` 仅处理手柄右摇杆并透传；原版 `MapScreen` 无 `OnMouseButton` 冲突 | 2026-12-16 |
| `[Arknights]明日方舟-迷迭香Rosmontis` | `3362461572` | `1.0.0` | 静态源码排查 | 无地图/PC 钩子；`playeractionpicker` 动作过滤仅在 `rosmontis_in_skill_3` 时生效 | 2026-12-16 |
| `冰冰羊的模组运行库 - 服务器版` | `3750536829` | `2026-12-09` | 静态源码排查 | 无地图或 `PlayerController` 钩子 | 2026-12-16 |
| `木牌传送（皮肤版）` | `3353852416` | `1.5.6` | 静态源码排查 | 无地图或 `PlayerController` 钩子 | 2026-12-16 |
| `初音未來 / Wiku Hatsune` | `3470314870` | `3.10.2` | 静态源码排查 | `scripts/main/wifi_map.lua` 仅扩展 `ProcessStaticDecorations_Internal` 与 `ProcessRMBDecorations` 并透传参数；`pointspecialactionsfn` 仅挂在 `wiku` 角色自身 | 2026-12-16 |
| `植物大战饥荒 Plants vs. DST` | `3513671528` | — | 静态源码排查 | 无地图选点钩子；`OnLeftClick`/`DoAction`/`playeractionpicker` 均正常透传 | 2026-12-16 |
| `植物大战僵尸PVZ` | `2006206518` | `1.2.0` | 静态源码排查 | 无地图或 `PlayerController` 钩子 | 2026-12-16 |
| `Limbus Company Characters 边狱巴士` | `3350705530` | `20260103` | 静态源码排查 | 仅钩子 `PlayerController:DoCameraControl` | 2026-12-16 |
| `复活按钮和传送按钮 A` | `2753774601` | `3.0.2` | 静态源码排查 | 已核对 `modinfo.lua` 名称一致，无地图或 `PlayerController` 钩子 | 2026-12-16 |
| `农场与养殖 · 原版扩展` | `3847808152` | `1.2.0` | 静态源码排查 | 无地图或 `PlayerController` 钩子 | 2026-12-16 |
| `馨食记R`（原版对照） | `3693223539` | `1.0.4.4` | 静态源码排查 | 原版无地图钩子；玩家列表中的「馨食记R + 智能锅修复版（合一）」另见待查列表 | 2026-12-16 |
| `Show Me (Origin)` / `Never Perish Icebox`（参考对照） | `3499170425` / `541537428` | — | 静态源码排查 | 本机已有副本无地图钩子；与「Show Me (中文)」「冰箱永久保鲜，返鲜」可能非同一工坊 ID，仅作参考 | 2026-12-16 |

---

## 4. 未获取源码 / 暂未排查（2026-12-16 列表待补）

以下模组在 2026-12-16 排查时未能取得可用源码（因 Steam API / 工坊网页本地 TLS 超时、工坊条目下架或未能定位精确 Workshop ID），**不得视作已排除冲突**：

### 高嫌疑角色模组（建议优先排查）

- `女妖之主，哀珐尼尔`（工坊页面疑似因违规已下架/移除，未能获取 ID 与源码）
- `爱莉希雅`（截图中带右下角 `(DST)` 圆标的版本，未能定位精确 ID）
- `羽毛笔`（截图中带右下角 `(DST)` 圆标的版本，未能定位精确 ID）
- `Ikaros DST`（图标含 `Icarus` 字样粉发角色模组，未能定位精确 ID）

### 中低优先级 / 其余未核验模组

- `工具-植物大战饥荒`
- `[阿林]更多存储空间`
- `馨食记R + 智能锅修复版（合一）`
- `大口吃糖`
- `Show Me (中文)`
- `Simple Health Bar DST`
- `Easy Farm`
- `Don't Drop Everything(灵魂...`
- `Infinite Tent (and Siesta) Uses`
- `冰箱永久保鲜，返鲜`
- `背包格子`
- `自动整理`
