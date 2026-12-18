-- 对不支持的语言兜底到英文（DST 原版 ChooseTranslationTable 只回退到 tbl[1]，
-- 但我们用字典键值而非数字索引，非 en/zh 语言会返回 nil 导致崩溃）
local function T(tbl)
    return ChooseTranslationTable(tbl) or tbl["en"]
end

name = T({
    en = "Wang",
    zh = "望"
})
version = "1.1.9"

-- 版本更新说明（由发布脚本自动维护，请勿手动编辑）
local UPDATE_EN = [[
v1.1.9 (2026-12-19)
- Black Stones placed during World Endgame (including four-direction follow-ups) now render at 1.5x size instead of 2x; their 2x2 cell occupancy and other effects are unchanged.
---
v1.1.8 (2026-12-17)
- Black Stones placed during World Endgame (including four-direction follow-ups) are now 2x in size and occupy 2x2 cells, with matching follow-up spacing.
- Increased Nianzi Sword right-click placement priority and range during World Endgame so stones can be placed even over entities or impassable terrain; the initial stone drops immediately without windup, detonates existing stones passively while keeping the new large stone, or triggers an immediate passive explosion when blocked by obstacles or impassable terrain.
- Increased the deploy appear animation speed of all Black Stones to 1.5x.
]]

local UPDATE_ZH = [[
v1.1.9 (2026-12-19)
- 「天下劫」期间落下的黑子（含四方追加）外观动画大小由 2 倍调整为 1.5 倍，2×2 占格与其他效果不变。
---
v1.1.8 (2026-12-17)
- 「天下劫」期间落下的黑子（含四方追加）改为 2 倍大小并占用 2×2 棋格，四方追加间距同步扩大。
- 提高「天下劫」期间拈子剑落子的右键优先级与施法距离，指向实体或不可通行区域也可直接落子；第一发黑子取消前摇立即落下，目标区域有已有黑子时被动引爆旧黑子并保留新大黑子，遇其他阻挡或不可通行地形时落下立即被动引爆。
- 所有黑子的部署出现动画播放速度提升至 1.5 倍。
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
