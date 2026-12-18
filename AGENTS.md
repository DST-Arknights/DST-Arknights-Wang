# Wang（望）子项目工作指引

## 共享规范与依赖

- 通用 DST 开发规范与工作流按需遵循 `DST-Arknights-AICoding` 的对应 skill；本文件只记录 Wang 专属约定。
- 本项目依赖 `DST-Arknights-Nexus`（源枢）；保持 `modinfo.lua` 依赖键和源枢运行时 API 契约，不写入本机路径。

## 项目专属约定

- 入口是 `modmain.lua`；角色、精英化、技能和棋子玩法主要分布在 `modmain/`、`scripts/prefabs/`、`scripts/components/` 与 `scripts/stategraphs/`。
- 1 技能“取势”为定稿直接引爆实现，不要擅自改成陷阱流程；正式版已发布，注意保留存档与兼容性边界。
- 整理玩法介绍或工坊说明时，以当前代码实现为准；`temp/望设定.txt` 是历史设计稿，引用前必须核对已发生的玩法改动。
- 直接编辑手排 Steam BBCode `docs/workshop_description_zh-steam.txt` 与 `docs/workshop_description_en-steam.txt`；不再维护 Markdown 文案或通过转换覆盖 TXT。
- 运行时资源位于 `images/`、`anim/`、`sound/`，大肖像位于 `bigportraits/`（音频工程仍对应 `soundSource/`）；新动画与纹理直接编辑原生格式并输出 `anim/*.zip` / `images/`，临时工作放 `temp/`（不再维护额外的 `animSource/`、`imageSource/` 与 `SCML`）。
- 发布入口为 `tools/publish.ps1`（委托源枢统一发布流程，提交列表含 `modinfo.lua`、`CHANGELOG.md` 与两份 `*-steam.txt`）；Agent 执行发布时在 `temp/` 编写 UTF-8 双语摘要，通过 `-Bump <patch|minor|major> -ChangelogFile <路径>` 执行（先 `-DryRun`）。
- 排查望三技能（天下劫）与其他模组的地图选点冲突时，先查阅 `docs/skill3_mod_compat_archive.md`，优先跳过已排查通过的模组，排查结束后同步更新该档案。
