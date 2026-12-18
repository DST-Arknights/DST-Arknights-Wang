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
version = "1.1.11"

-- 版本更新说明（由发布脚本自动维护，请勿手动编辑）
local UPDATE_EN = [[
v1.1.11 (2026-12-19)
- Improved auto-expanding cell selection for Nianzi Sword placement and thrown Black Stones: candidates are now ranked by distance from the raw click position to avoid fixed-corner bias with grid center snapping, and fixed the outer-ring early-stop bound.
---
v1.1.10 (2026-12-19)
- Raised right-click placement priority whenever the Nianzi Sword is equipped (not only during World Endgame); regular placement automatically searches up to 10 cells outward for the nearest valid open cell when occupied or blocked (skipping impassable terrain without avoiding regular trees/rocks/structures), and directly clicking impassable terrain triggers an immediate passive explosion.
- Removed the Nianzi Sword's hammer tool function and replaced it with a ranged left-click "Lift" action on deployed Black Stones (reusing the placement animation with a smoke puff and dropping a regular Black Stone); regular hammers and bosses can still dismantle stones.
- Thrown Black Stones now share the same server-side auto-expanding cell search and impassable-terrain passive explosion so flight trajectories always match the final landing cell, and removed the redundant client-side grid occupancy network sync.
- Enabled grid center snapping so placed and thrown Black Stones align neatly to cell centers.
]]

local UPDATE_ZH = [[
v1.1.11 (2026-12-19)
- 优化拈子剑落子与手投黑子的自动外扩选格：优先按原始点击位置偏移方向选取最近合法空格，避免开启格心吸附后偏向固定角落，并修正外环早停判定。
---
v1.1.10 (2026-12-19)
- 提高手持拈子剑时的右键落子优先级（不再限于「天下劫」期间）；普通落子在目标格被占用或被阻挡时会在附近 10 格内自动寻找最近合法空格（跳过不可通行地块，不绕开普通树木/矿石/建筑），直点不可通行地块时立即被动引爆。
- 移除拈子剑的锤子功能，改为左键指向已部署黑子时执行远程「起子」回收（复用落子动作并冒烟掉落普通黑子）；普通锤子与 Boss 仍可正常拆除黑子。
- 手投黑子同步改为服务端自动外扩寻址与不可通行地块落地被动引爆，确保飞行轨迹与最终落点一致，并精简移除客户端棋格占用网络同步。
- 开启棋格中心吸附，使落子与投掷部署统一对齐格心。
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
