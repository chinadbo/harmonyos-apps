# HarmonyScore 桌游计分板

HarmonyOS NEXT（API 12）原生桌游计分应用，基于 ArkTS Stage 模型开发，数据全部保存在本机。

## 功能特性

- **12 个内置桌游模板**：UNO、斗地主、麻将、政变、卡坦岛、璀璨宝石、七大奇迹、阿瓦隆、狼人杀、快可思、快艇骰子、通用计分，涵盖牌类 / 策略 / 聚会 / 骰子 / 其他五大分类，支持搜索与分类筛选。
- **两种计分模式**：回合累加（高分胜 / 低分胜，可设目标分）与单局胜负（按胜场计数）。
- **实时记分板**：玩家总分、本轮录入、名次徽章（同分同排名）、快捷步长（1/5/10）、撤销上一回合。
- **对局结算**：冠军展示、完整排名、一键复制结算文案到剪贴板。
- **战绩统计**：累计对局 / 回合 / 玩家数、近 7 日对局柱状图、玩家胜率排行榜、模板热度 Top5。
- **玩家与偏好管理**：常用玩家名管理、默认步长、振动反馈开关、排名徽章开关、Markdown 数据导出。
- **本地隐私优先**：无网络权限、无账号、无第三方 SDK。

## 架构说明

- 平台：HarmonyOS NEXT / API 12（compatibleSdkVersion 5.0.0(12)）
- 语言与框架：ArkTS，V1 装饰器体系（`@Component` / `@State` / `@Prop` / `@Link` / `@Watch` / `@Builder`）
- 模块风格：统一 `@ohos.*` 接口导入
- 数据层：`relationalStore` RDB（`score.db`，S1 安全级别，5 张表 `player` / `game_session` / `session_player` / `round_log` / `score_entry`）+ `preferences` 保存偏好设置
- 能力：`@ohos.vibrator` 触感反馈、`@ohos.pasteboard` 剪贴板导出、Canvas 2D 绘制统计图表
- 分层：`model`（模型与枚举）→ `data`（内置模板）→ `util`（日期 / 文本 / 排名工具）→ `service`（设置 / 振动）→ `db`（DbHelper 与 DAO）→ `components`（通用组件）→ `views`（五个 Tab 视图）→ `pages/Index`（5 Tab 容器）

## 目录结构

```
HarmonyScore/
├── AppScope/
│   ├── app.json5
│   └── resources/base/element/string.json
├── entry/
│   ├── build-profile.json5
│   ├── hvigorfile.ts
│   ├── oh-package.json5
│   └── src/main/
│       ├── module.json5
│       ├── ets/
│       │   ├── entryability/EntryAbility.ets
│       │   ├── entrybackupability/EntryBackupAbility.ets
│       │   ├── model/        Enums / Template / GameSession / SessionPlayer / RoundLog / ScoreEntry / Player / PlayerStat
│       │   ├── data/         TemplateData（12 个内置模板）
│       │   ├── util/         DateUtil / TextUtil / RankUtil
│       │   ├── service/      Settings / VibratorService
│       │   ├── db/           DbHelper / SessionDao / RoundDao / StatsDao / PlayerDao
│       │   ├── components/   StatCard / EmptyState / TagChip / WeekChart / RankRow
│       │   ├── views/        HallView / TemplateView / BoardView / StatsView / ProfileView
│       │   └── pages/Index.ets
│       └── resources/
│           ├── base/element/ string.json / color.json / float.json
│           ├── base/profile/ main_pages.json / backup_config.json
│           └── rawfile/      privacy_statement.json
├── hvigor/hvigor-config.json5
├── build-profile.json5
├── oh-package.json5
├── hvigorfile.ts
└── README.md
```

## 构建方式

1. 使用 DevEco Studio（5.0 及以上）打开项目根目录，等待 Sync 完成。
2. 在 `File > Project Structure > Signing Configs` 配置签名（或使用自动签名）。
3. 连接 HarmonyOS NEXT 真机或启动模拟器，点击 Run 运行。
4. 命令行构建（需配置 hvigorw 与签名）：

```bash
hvigorw assembleHap --mode module -p product=default -p buildMode=debug --no-daemon
```

产物位于 `entry/build/default/outputs/default/` 目录。

## 隐私说明

- 玩家名、对局、回合与得分数据仅保存在本机应用沙箱内的 RDB（`score.db`）与 preferences 中，**不联网、不上传**。
- 应用未集成任何第三方 SDK，无需注册或登录账号。
- 仅申请 `ohos.permission.VIBRATE`（记分与结算时提供触感反馈）一项权限，用于记分确认与结算的触感反馈。
- 全部数据随应用卸载自动清除；也可在「我的」页面随时手动清空。
- 本应用为记分工具，不提供任何游戏规则裁决或赌博功能。

完整声明见 `entry/src/main/resources/rawfile/privacy_statement.json`。
