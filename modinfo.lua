-- [Wiki / 文档编排说明] 面向 Wiki 维护者与自动文档整理工具的官方编排指引见项目根目录 WIKI_GUIDE.md
-- 对不支持的语言兜底到英文（DST 原版 ChooseTranslationTable 只回退到 tbl[1]，
-- 但我们用字典键值而非数字索引，非 en/zh 语言会返回 nil 导致崩溃）
local function T(tbl)
    return ChooseTranslationTable(tbl) or tbl["en"]
end

name = T({
    en = "Wang",
    zh = "望"
})
version = "1.1.13"

-- 版本更新说明（由发布脚本自动维护，请勿手动编辑）
local UPDATE_EN = [[
v1.1.13 (2026-12-19)
- Improved Nianzi Sword right-click detection in normal mode: excluded WALKTO and actions duplicating the left-click action (such as opening containers or picking up items) so the original left-click action and right-click placement display together.
- Adjusted placement recovery and hold-to-repeat: normal placement now executes on frame 7 and unlocks or repeats on frame 11; World Endgame remains frame-0 instant, unlocking on frame 4 or repeating on frame 6 while held.
- Fixed rubber-banding/snap-back when holding right-click to place stones while moving with lag compensation enabled.
---
v1.1.12 (2026-12-19)
- Adjusted Nianzi Sword right-click priority: in normal mode it yields to real right-click interactions (containers, doors, mounting, recipe exchange, etc.) and falls back to placing only when there is no action or only Inspect; World Endgame still forces placement priority.
- Normal Nianzi Sword placement and Lift now execute on frame 0 in sync with the swing animation.
- Removed entity-collision blocking explosions for World Endgame large stones on regular entities (grass, saplings, etc.), keeping overwrite explosions for existing stones and impassable/ground-blocked instant explosions.
- Set Black Stone appear animation speed back to 1x; World Endgame large stones now render at 1.7x size and occupy 3x3 cells (centered on a small cell, with follow-up spacing expanded to ±3 and interval kept at 0.20s).
]]

local UPDATE_ZH = [[
v1.1.13 (2026-12-19)
- 优化普通模式下手持拈子剑的右键判定：排除走向（WALKTO）及与左键重复的动作（如打开箱子、拾取掉落物），实现左键原操作与右键落子同时显示。
- 调整落子后摇与按住连发：普通落子改为第 7 帧执行、第 11 帧解锁或无缝连发；「天下劫」保持第 0 帧瞬发、第 4 帧解锁、按住右键至第 6 帧连发。
- 修复开启延迟补偿时按住右键落子并移动导致角色抢跑后闪回的问题。
---
v1.1.12 (2026-12-19)
- 调整手持拈子剑的右键优先级：普通模式下让位给容器、门、骑牛、配方交流等真实右键交互，仅在无动作或仅有检查时兜底落子；「天下劫」期间仍强制优先落子。
- 普通持剑落子与起子改为第 0 帧立即执行，与挥剑动画同步。
- 移除「天下劫」大棋子对普通实体（草丛、树苗等）的碰撞阻挡瞬爆，保留覆盖旧棋子引爆及不可通行/地面阻挡瞬爆。
- 棋子出现动画速度调整为 1 倍速；「天下劫」大棋子改为 1.7 倍外观并占 3×3 棋格（中心与小格格心对齐，四方追加步长同步扩大为 ±3，跟子间隔保持 0.20 秒）。
]]

description = T({
    en = [[A DST character mod: Wang, the quiet chess player who builds his board one black stone at a time.

Current version: ]] .. version .. "\n" .. UPDATE_EN .. [[

Issues & Suggestions Feedback Channels:
Issues: https://github.com/DST-Arknights/DST-Arknights-Wang/issues
Email: tohsakakuro@outlook.com
QQ Group: 666511586
]],
    zh = [[饥荒联机版的明日方舟角色模组：望，沉默的弈者，以黑子为棋，以性命为盘。

当前版本: ]] .. version .. "\n" .. UPDATE_ZH .. [[

需求与建议反馈渠道:
Issues: https://github.com/DST-Arknights/DST-Arknights-Wang/issues
Email: tohsakakuro@outlook.com
QQ群: 666511586

欢迎大家积极参与!]]
})
author = "让 望月心灵"
forumthread = "https://steamcommunity.com/sharedfiles/filedetails/?id=3677284770"

api_version = 10

dont_starve_compatible = false
reign_of_giants_compatible = false

dst_compatible = true
all_clients_require_mod = true

icon_atlas = "modicon.xml"
icon = "modicon.tex"

server_filter_tags = {"character", "Wang", "arknights", "望", "明日方舟"}
configuration_options = { {
    name = "language",
    label = T({
        en = "Text Language",
        zh = "界面文本语言"
    }),
    hover = T({
        en = "Choose the language of the mod UI text (Auto follows game language)",
        zh = "选择模组界面文本的语言 (Auto 跟随游戏语言)"
    }),
    options = {{
        description = T({
            en = "Auto (follow game)",
            zh = "自动 (跟随游戏)"
        }),
        data = "auto"
    }, {
        description = T({
            en = "Simplified Chinese",
            zh = "简体中文"
        }),
        data = "zh"
    }, {
        description = T({
            en = "English",
            zh = "英文"
        }),
        data = "en"
    }},
    default = "auto"
}, {
    name = "voice_language",
    label = T({
        en = "Voice Language",
        zh = "配音语言"
    }),
    hover = T({
        en = "Choose Wang's voice language; Auto follows the game language",
        zh = "选择望的配音语言；自动跟随游戏语言"
    }),
    options = {{
        description = T({
            en = "Auto (follow game)",
            zh = "自动 (跟随游戏)"
        }),
        data = "auto"
    }, {
        description = T({
            en = "Mandarin Chinese",
            zh = "普通话"
        }),
        data = "zh"
    }, {
        description = T({
            en = "Japanese",
            zh = "日语"
        }),
        data = "jp"
    }, {
        description = T({
            en = "Hunan dialect",
            zh = "湖南话"
        }),
        data = "hunan"
    }},
    default = "auto"
}}
mod_dependencies = {
    {["DST-Arknights-Nexus"] = false},
}
