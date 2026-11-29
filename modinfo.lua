-- 对不支持的语言兜底到英文（DST 原版 ChooseTranslationTable 只回退到 tbl[1]，
-- 但我们用字典键值而非数字索引，非 en/zh 语言会返回 nil 导致崩溃）
local function T(tbl)
    return ChooseTranslationTable(tbl) or tbl["en"]
end

name = T({
    en = "Wang",
    zh = "望"
})
version = "1.1.6"

-- 版本更新说明（由发布脚本自动维护，请勿手动编辑）
local UPDATE_EN = [[
v1.1.6 (2026-11-29)
- Fixed friendly fire from piece traps, throws, explosions, linked electric fields, and Nianzi Sword splash damage. Pieces retain their ownership when their deployer is offline.
- The active detonation now spares Lambda Command Centers from demolition.
---
v1.1.5 (2026-11-28)
- Fixed the Nianzi Sword spending Black Stones on invalid placements and improved multiplayer synchronization of occupied cells and ground effects.
- Corrected targeting for thrown Black Stones and Linked Stars, and restored the camera when leaving during World Endgame.
- Fixed Cloud Beasts remaining linked to their previous owners and corrected playmate selection and interactions.
- Building learnable structures can now trigger recipe mastery. Fixed recipe exchange, consecutive unlocks, and compatibility with other sanity effects.
- Black Stones now stop generating while Wang is dead or a ghost.
]]

local UPDATE_ZH = [[
v1.1.6 (2026-11-29)
- 修复棋子陷阱、投掷、爆炸、连星电网和拈子剑溅射误伤友军的问题。棋子在部署者离线时也能识别归属。
- 取势的拆除效果会避开 λ 指挥中心。
---
v1.1.5 (2026-11-28)
- 修复拈子剑在无效落点消耗黑子的问题，改善联机时棋格占用和黑子地面特效的同步。
- 修正投掷黑子与「连星」的目标判定，并在「天下劫」期间离场时恢复镜头。
- 修复云兽换主后仍关联原主人的问题，并修正玩伴选择和互动动作。
- 建造可领悟的建筑时也能触发配方领悟。修复配方交流、连续解锁和理智效果的兼容问题。
- 望死亡或化为幽灵时暂停自动生成黑子。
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
