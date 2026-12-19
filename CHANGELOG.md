# 版本更新记录
## v1.1.13 (2026-12-19)

- 优化普通模式下手持拈子剑的右键判定：排除走向（WALKTO）及与左键重复的动作（如打开箱子、拾取掉落物），实现左键原操作与右键落子同时显示。
- 调整落子后摇与按住连发：普通落子改为第 7 帧执行、第 11 帧解锁或无缝连发；「天下劫」保持第 0 帧瞬发、第 4 帧解锁、按住右键至第 6 帧连发。
- 修复开启延迟补偿时按住右键落子并移动导致角色抢跑后闪回的问题。
---
- Improved Nianzi Sword right-click detection in normal mode: excluded WALKTO and actions duplicating the left-click action (such as opening containers or picking up items) so the original left-click action and right-click placement display together.
- Adjusted placement recovery and hold-to-repeat: normal placement now executes on frame 7 and unlocks or repeats on frame 11; World Endgame remains frame-0 instant, unlocking on frame 4 or repeating on frame 6 while held.
- Fixed rubber-banding/snap-back when holding right-click to place stones while moving with lag compensation enabled.

## v1.1.12 (2026-12-19)

- 调整手持拈子剑的右键优先级：普通模式下让位给容器、门、骑牛、配方交流等真实右键交互，仅在无动作或仅有检查时兜底落子；「天下劫」期间仍强制优先落子。
- 普通持剑落子与起子改为第 0 帧立即执行，与挥剑动画同步。
- 移除「天下劫」大棋子对普通实体（草丛、树苗等）的碰撞阻挡瞬爆，保留覆盖旧棋子引爆及不可通行/地面阻挡瞬爆。
- 棋子出现动画速度调整为 1 倍速；「天下劫」大棋子改为 1.7 倍外观并占 3×3 棋格（中心与小格格心对齐，四方追加步长同步扩大为 ±3，跟子间隔保持 0.20 秒）。
---
- Adjusted Nianzi Sword right-click priority: in normal mode it yields to real right-click interactions (containers, doors, mounting, recipe exchange, etc.) and falls back to placing only when there is no action or only Inspect; World Endgame still forces placement priority.
- Normal Nianzi Sword placement and Lift now execute on frame 0 in sync with the swing animation.
- Removed entity-collision blocking explosions for World Endgame large stones on regular entities (grass, saplings, etc.), keeping overwrite explosions for existing stones and impassable/ground-blocked instant explosions.
- Set Black Stone appear animation speed back to 1x; World Endgame large stones now render at 1.7x size and occupy 3x3 cells (centered on a small cell, with follow-up spacing expanded to ±3 and interval kept at 0.20s).

## v1.1.11 (2026-12-19)

- 优化拈子剑落子与手投黑子的自动外扩选格：优先按原始点击位置偏移方向选取最近合法空格，避免开启格心吸附后偏向固定角落，并修正外环早停判定。
---
- Improved auto-expanding cell selection for Nianzi Sword placement and thrown Black Stones: candidates are now ranked by distance from the raw click position to avoid fixed-corner bias with grid center snapping, and fixed the outer-ring early-stop bound.

## v1.1.10 (2026-12-19)

- 提高手持拈子剑时的右键落子优先级（不再限于「天下劫」期间）；普通落子在目标格被占用或被阻挡时会在附近 10 格内自动寻找最近合法空格（跳过不可通行地块，不绕开普通树木/矿石/建筑），直点不可通行地块时立即被动引爆。
- 移除拈子剑的锤子功能，改为左键指向已部署黑子时执行远程「起子」回收（复用落子动作并冒烟掉落普通黑子）；普通锤子与 Boss 仍可正常拆除黑子。
- 手投黑子同步改为服务端自动外扩寻址与不可通行地块落地被动引爆，确保飞行轨迹与最终落点一致，并精简移除客户端棋格占用网络同步。
- 开启棋格中心吸附，使落子与投掷部署统一对齐格心。
---
- Raised right-click placement priority whenever the Nianzi Sword is equipped (not only during World Endgame); regular placement automatically searches up to 10 cells outward for the nearest valid open cell when occupied or blocked (skipping impassable terrain without avoiding regular trees/rocks/structures), and directly clicking impassable terrain triggers an immediate passive explosion.
- Removed the Nianzi Sword's hammer tool function and replaced it with a ranged left-click "Lift" action on deployed Black Stones (reusing the placement animation with a smoke puff and dropping a regular Black Stone); regular hammers and bosses can still dismantle stones.
- Thrown Black Stones now share the same server-side auto-expanding cell search and impassable-terrain passive explosion so flight trajectories always match the final landing cell, and removed the redundant client-side grid occupancy network sync.
- Enabled grid center snapping so placed and thrown Black Stones align neatly to cell centers.


## v1.1.9 (2026-12-19)

- 「天下劫」期间落下的黑子（含四方追加）外观动画大小由 2 倍调整为 1.5 倍，2×2 占格与其他效果不变。
---
- Black Stones placed during World Endgame (including four-direction follow-ups) now render at 1.5x size instead of 2x; their 2x2 cell occupancy and other effects are unchanged.

## v1.1.8 (2026-12-17)

- 「天下劫」期间落下的黑子（含四方追加）改为 2 倍大小并占用 2×2 棋格，四方追加间距同步扩大。
- 提高「天下劫」期间拈子剑落子的右键优先级与施法距离，指向实体或不可通行区域也可直接落子；第一发黑子取消前摇立即落下，目标区域有已有黑子时被动引爆旧黑子并保留新大黑子，遇其他阻挡或不可通行地形时落下立即被动引爆。
- 所有黑子的部署出现动画播放速度提升至 1.5 倍。
---
- Black Stones placed during World Endgame (including four-direction follow-ups) are now 2x in size and occupy 2x2 cells, with matching follow-up spacing.
- Increased Nianzi Sword right-click placement priority and range during World Endgame so stones can be placed even over entities or impassable terrain; the initial stone drops immediately without windup, detonates existing stones passively while keeping the new large stone, or triggers an immediate passive explosion when blocked by obstacles or impassable terrain.
- Increased the deploy appear animation speed of all Black Stones to 1.5x.

## v1.1.7 (2026-12-14)

- 修复望的角色语音与技能音效不受游戏“音效”音量滑块与暂停静音控制的问题。
---
- Fixed Wang's character voices and skill sound effects ignoring the in-game SFX volume slider and pause muting.

## v1.1.6 (2026-11-29)

- 修复棋子陷阱、投掷、爆炸、连星电网和拈子剑溅射误伤友军的问题。棋子在部署者离线时也能识别归属。
- 取势的拆除效果会避开 λ 指挥中心。
---
- Fixed friendly fire from piece traps, throws, explosions, linked electric fields, and Nianzi Sword splash damage. Pieces retain their ownership when their deployer is offline.
- The active detonation now spares Lambda Command Centers from demolition.

## v1.1.5 (2026-11-28)

- 修复拈子剑在无效落点消耗黑子的问题，改善联机时棋格占用和黑子地面特效的同步。
- 修正投掷黑子与「连星」的目标判定，并在「天下劫」期间离场时恢复镜头。
- 修复云兽换主后仍关联原主人的问题，并修正玩伴选择和互动动作。
- 建造可领悟的建筑时也能触发配方领悟。修复配方交流、连续解锁和理智效果的兼容问题。
- 望死亡或化为幽灵时暂停自动生成黑子。
---
- Fixed the Nianzi Sword spending Black Stones on invalid placements and improved multiplayer synchronization of occupied cells and ground effects.
- Corrected targeting for thrown Black Stones and Linked Stars, and restored the camera when leaving during World Endgame.
- Fixed Cloud Beasts remaining linked to their previous owners and corrected playmate selection and interactions.
- Building learnable structures can now trigger recipe mastery. Fixed recipe exchange, consecutive unlocks, and compatibility with other sanity effects.
- Black Stones now stop generating while Wang is dead or a ghost.

## v1.1.4 (2026-11-01)

- 部署的 Heizi 现在会被 Dragonfly 等巨型飞空 boss 引爆，小型飞空生物仍不会触发。
---
- Deployed Heizi can now be detonated by giant flying bosses such as Dragonfly, while small flying creatures still won't trigger it.

## v1.1.3 (2026-10-26)

- 修复 Yingjie 致命保护：Prism 等模组的无视减伤扣血现在也会触发保护，低血量 Wang 不再被直接击杀；致死扣血会消耗 Black Piece，仅放过 Kill/ForceKill，并保留 M3 Cocoon Armor 锁血下限的提前保护。
---
- Fixed Yingjie fatal protection so ignore-reduction HP loss from mods like Prism now triggers it, preventing low-health Wang from being instantly killed; lethal HP loss consumes Black Piece except for Kill/ForceKill, while M3 Cocoon Armor's early low-HP lock protection still applies.

## v1.1.2 (2026-10-12)

- 为 Wang 新增搬运体力：步行满体力可搬运 60 秒，放下后逐渐恢复；体力耗尽时会自动放下并强制休息 10 秒。
- 骑 Beefalo 时搬运不消耗体力且可恢复；剩余体力和休息时间会随角色存档保存。
- 更新了 Wang 的中英文选角简介、搬运台词和 Steam 文案。
---
- Added carrying stamina for Wang: at full stamina, walking can carry for 60 seconds, and stamina recovers gradually after dropping the load; when depleted, the load is dropped automatically and Wang is forced to rest for 10 seconds.
- While riding a Beefalo, carrying does not consume stamina and stamina can recover; remaining stamina and rest time are saved with the character.
- Updated Wang's Chinese and English character selection bio, carrying lines, and Steam copy.

## v1.1.1 (2026-10-07)

- 新增 Cloud Beast 制作配方。
---
- Added a crafting recipe for Cloud Beast.

## v1.1.0 (2026-10-06)

- 非 PvP 模式下，棋子爆炸与连星闪电不再伤害玩家，触电动作和 PvP 中的伤害行为保持不变。
- 更新版本号，并在描述中显示当前版本信息。
---
- In non-PvP mode, Chess Piece explosions and Linked Star Lightning no longer damage players; the shock animation and PvP damage behavior remain unchanged.
- Updated the version number and added the current version info to the description.

## v1.0.3 (2026-10-05)

- 修复精英化一解锁 Yingjie 后生命结算报错的问题；受伤、治疗和 HUD 生命值刷新恢复正常，解锁、锁定、移除及读档后也保持正常。
---
- Fixed a health calculation error after unlocking Yingjie at Elite 1; taking damage, healing, and HUD health refresh now work correctly, including after unlocking, locking, removing, and loading saves.

## v1.0.2 (2026-10-05)

- 调整技能使用经验值和击杀经验的来源。
- Piece 击杀现在通过共享奖励流程结算。
---
- Adjusted the sources of skill-use XP and kill XP.
- Piece kills are now credited through the shared reward pipeline.

本项目的所有重要变更。

## v1.0.1 (2026-10-01)

- follower component 新增 keepdeadleader 选项。
---
- Added keepdeadleader option to follower component.
