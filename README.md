# 雾港档案 · Wugang Archive

> 鸿蒙高级应用开发工程师认证 · 期末大作业 · 主题一「迷雾档案——校园线索推理与多结局探索 App」

一个基于 **HarmonyOS 5.0.5（API 17）/ Stage 模型** 的校园悬疑推理应用。玩家在旧图书馆、地下实验室和钟楼三幕场景中调查“第十三声钟”，通过 12 个事件节点收集 6 条线索，依据选择与证据链走向 **晨雾散尽** 或 **雾锁钟楼** 两种结局。

- **GitHub 账号**：`zyy696`
- **仓库地址**：<https://github.com/zyy696/wugang-archive>
- **完成方式**：个人独立完成（需求、设计、编码、资源、测试、文档、录屏）
- **工程名 / Bundle**：`WuGangArchive` / `com.zyy696.wugangarchive`
- **运行平台**：DevEco Studio 5.0.13.230，HarmonyOS 5.0.5（API 17），Phone 模拟器

## 功能一览

| 要求 | 实现 |
| --- | --- |
| 3 个可探索场景 | 旧图书馆、实验楼地下档案室、钟楼 |
| 12 个有意义的事件节点 | 三幕各 4 个节点，均有剧情与分支选择 |
| 6 条线索 | 借阅卡背面、折角便签、门禁登记、旧照片、实验记录、钟楼钥匙 |
| 2 个条件触发结局 | 真结局 `ending_dawn` 晨雾散尽；雾结局 `ending_fog` 雾锁钟楼 |
| 线索板 | 6 条线索的收集状态、证据链进度、来源与详情 |
| 关键状态提示 | 线索 0/6、场景 0/3、调查节点、证据状态、场景锁定/完成状态、自动保存提示 |
| 阶段进度 | 三幕进度与场景节点进度；进度条使用 `animation` 过渡 |
| 存档与重新开始 | Preferences 自动保存、手动保存、读取存档、二次确认后重置 |
| 进程结束恢复 | 强制结束应用并重启后恢复当前节点、线索、flag、日志与结局 |
| 单元测试 | `@ohos/hypium` 本地测试 9 条：正常、边界、异常场景与分支组合均有覆盖 |

### 两种结局的实际判定

真结局条件（`StoryEngine.isTrueEndingReady`）：

```ts
clues.length >= 5
  && clues.includes('lab_record')
  && clues.includes('tower_key')
  && flags.includes('card_back')
  && flags.includes('zhou_statement')
```

任一条件不满足时走到雾锁钟楼；真结局与雾结局都已在模拟器上实际走通并截图。

## 截图

| 探索首页 | 剧情节点 | 线索板 |
| --- | --- | --- |
| ![home](docs/screenshots/01_home.jpg) | ![story](docs/screenshots/02_story_library.jpg) | ![clue board](docs/screenshots/07_clue_board.jpg) |

| 真结局 | 雾结局 | 档案室 |
| --- | --- | --- |
| ![true ending](docs/screenshots/09_ending_true.jpg) | ![fog ending](docs/screenshots/10_ending_fog.jpg) | ![archive](docs/screenshots/11_archive.jpg) |

完整截图（含强制结束进程前后、重启后结局）在 [docs/screenshots](docs/screenshots)。

## 演示录屏

- 文件：[docs/demo.mp4](docs/demo.mp4)（约 56 秒，真实模拟器窗口捕获，720×1488）
- 内容：从 0/6 初始状态开始，连续走完三幕 12 个事件节点并到达真结局“晨雾散尽”，随后查看档案室（6/6 线索、3/3 场景、13 条笔记）和线索板（6/6）。
- 录屏中的鼠标指针与点击波纹用于指示真实鼠标操作的位置；界面点击、页面跳转和状态变化均为实际运行结果。
- GitHub 可能不在页面内直接播放，可下载后播放。

## 个人报告

- [期末大作业个人报告（Word）](<docs/report/鸿蒙高级应用开发工程师认证-20230313128-张云扬-期末大作业报告.docx>)
- [期末大作业个人报告（PDF）](<docs/report/鸿蒙高级应用开发工程师认证-20230313128-张云扬-期末大作业报告.pdf>)
- [软件需求说明书](docs/软件需求说明书.md)

## 快速开始

### 环境

- DevEco Studio 5.0.13.230
- HarmonyOS SDK 5.0.5（API 17）
- Node.js 与 DevEco Studio 内置的 hvigor
- 本地 Phone 模拟器 `Huawei_Phone`（1260×2720）或 API 17 真机
- 首次打开工程后同步 ohpm 依赖

### 在 DevEco Studio 中运行

1. 打开仓库根目录 `WuGangArchive` 所在的工程（本仓库根目录即工程根目录）。
2. Sync Project，等待 ohpm 依赖与 hvigor 同步完成。
3. 选择 `entry` 模块与一个 API 17 的 Phone 模拟器/真机。
4. 点击 Run；首次启动为 0/6 线索的初始状态。

如果从仓库重新检出，`local.properties`、`oh_modules`、`build` 等按 `.gitignore` 不入库；在 DevEco Studio 中 Sync 会自动补齐 `oh_modules`，并在本机生成 `local.properties`。

### 命令行构建与测试

在 DevEco Studio 的终端中执行（或把 DevEco 的 `tools\node` 加入 `PATH` 并设置 `DEVECO_SDK_HOME`）：

```powershell
# 构建 HAP
hvigorw --mode module -p product=default assembleHap --no-daemon

# 本地单元测试
hvigorw test -p module=entry -p coverage=false --no-daemon
```

当前验证结果（本机实际运行）：

```text
Tests run: 9, Failure: 0, Error: 0, Pass: 9, Ignore: 0
```

原始测试结果见 [docs/test_result.txt](docs/test_result.txt)；测试代码在 [entry/src/test/LocalUnit.test.ets](entry/src/test/LocalUnit.test.ets)。

> 仓库不包含签名证书与签名后的 HAP；DevEco Studio 的自动签名或本地签名均可用于调试运行。

## 工程结构

```text
WuGangArchive/
├─ AppScope/                         # 应用级配置、应用名与图标
├─ entry/
│  ├─ src/main/ets/
│  │  ├─ entryability/EntryAbility.ets      # 生命周期、深色窗口
│  │  ├─ pages/Index.ets                    # 全部 ArkUI 页面与交互
│  │  ├─ model/StoryModels.ets              # 类型定义
│  │  ├─ data/StoryData.ets                 # 3 幕 / 12 节点 / 6 线索 / 2 结局
│  │  └─ service/
│  │     ├─ StoryEngine.ets                 # 纯业务规则、序列化
│  │     └─ ArchiveRepository.ets           # Preferences 持久化封装
│  ├─ src/main/resources/                  # 文案、颜色、场景图、图标
│  ├─ src/test/                            # @ohos/hypium 本地测试
│  └─ build-profile.json5
├─ docs/
│  ├─ demo.mp4
│  ├─ screenshots/
│  ├─ architecture.png
│  ├─ functional-flow.png
│  ├─ test_result.txt
│  └─ 软件需求说明书.md
├─ hvigorfile.ts
├─ oh-package.json5
└─ build-profile.json5
```

## 设计要点

- **分层**：`Index.ets` 只负责页面与交互，`StoryEngine` 内集中所有可测试的业务规则，`StoryData` 用声明式数据描述剧情，`ArchiveRepository` 封装 Preferences 读写。
- **状态**：`GameState` 保存当前节点、线索、flag、完成场景、访问节点、日志、结局与更新时间；UI 侧用 `@State` 驱动重绘，写操作通过替换整个 `GameState` 触发更新。
- **证据链**：`card_back`、`zhou_statement` 等 flag 与 `lab_record`、`tower_key` 等线索共同决定真结局，避免只看一个数值的“伪多结局”。
- **持久化**：Preferences 文件名 `wugang_archive`，key 为 `case_013_save`，value 为 `StoryEngine.serialize(state)` 的 JSON；每次选择后自动 `flush`，启动时 `load`，支持手动保存/读取与重置。
- **健壮性**：对无效节点、无效选项、线索缺失、坏 JSON、Preferences 读写失败都有明确返回或降级；详情和边界见[需求说明书](docs/软件需求说明书.md)。

## 已知边界

- 数据为本地单机数据，不做联网、云同步或多人协作；Preferences 官方文档明确其不适合多进程并发和大规模复杂查询，本作的数据规模远小于该边界。
- 当前只有简体中文；没有配音与背景音效。
- 游戏流程约 5–10 分钟，属于可完整走通的小体量叙事原型；扩展更多章节时，状态与日志需要考虑迁移到关系型数据库。

## 参考

- [通过用户首选项实现数据持久化（ArkTS）](https://developer.huawei.com/consumer/cn/doc/harmonyos-Guides/data-persistence-by-preferences)
- [@ohos.data.preferences（用户首选项）](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-data-preferences)
- [通过关系型数据库实现数据持久化（ArkTS）](https://developer.huawei.com/consumer/cn/doc/harmonyos-Guides/data-persistence-by-rdb-store)
- [状态管理概述（ArkUI）](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/arkts-state-management-overview)
