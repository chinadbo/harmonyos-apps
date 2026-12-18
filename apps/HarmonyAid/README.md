# HarmonyAid 急救指南

HarmonyAid 是一款面向 HarmonyOS NEXT 的急救知识参考与 CPR 节拍辅助应用。内置 20 类常见急救场景的分步操作指南，并提供可跟随振动的 CPR 按压节拍器。所有数据仅保存在设备本地，不联网、不上传。

> 平台：HarmonyOS NEXT / API 12（compatibleSdkVersion 5.0.0(12)）
> 技术栈：ArkTS（V1 装饰器）+ `@ohos.*` API + relationalStore + preferences + vibrator + pasteboard + Canvas 2D

## 功能特性

- **首页**：今日日期、症状/场景搜索、120/119/110/122 一键复制号码、CPR 快捷入口、12 类高发场景宫格、最近查看、家庭急救卡速览。
- **急救场景**：20 个内置场景（CPR、气道梗阻、溺水、触电、大出血、骨折、烧烫伤、鼻出血、切割伤、食物中毒、一氧化碳中毒、药物过量、脑卒中、急性心梗、哮喘、中暑、低血糖、毒蛇咬伤、动物咬伤、异物入眼），支持分类筛选、关键词搜索、收藏与全屏分步详情（识别信号 / 分步操作 / 禁忌 / 千万别做 / 何时呼救）。
- **CPR 节拍器**：成人 / 儿童 / 婴儿三种对象，100-120 次/分可调 BPM，Canvas 脉冲动画 + 振动节拍，30:2 状态机提示，演练记录自动落库。
- **急救箱**：物品清单增删改、有效期临期/过期提醒、补齐勾选、一键生成补货清单到剪贴板、演练记录与近 7 日柱状图。
- **我的**：家庭急救卡、紧急联系人（第一联系人）、偏好设置（默认 BPM / 振动 / 深度提示）、数据导出为 Markdown、隐私声明、清空数据。

## 架构说明

采用标准 **Stage 模型**，单 entry 模块。分层职责严格：

- `views`：只调用 DAO / Service / Util，不写 SQL；通过 `@Link refreshTick` + `@Watch` 触发刷新。
- `db`：`DbHelper` 统一建库建表，DAO 仅操作 relationalStore，字段 snake_case ↔ 模型 camelCase 映射。
- `service`：`Settings` 封装 preferences，`VibratorService` 封装振动。
- `util`：`DateUtil` / `TextUtil` / `CprUtil` 纯函数。
- `data`：`SceneData` 内置 20 个场景常量，不落库。
- `model`：`Scene` / `KitItem` / `DrillLog` / `Contact` / `Favorite` / `Enums`。

本地存储：

- 关系型数据库 `aid.db`（SecurityLevel.S1）：`favorite` / `kit_item` / `drill_log` / `contact` 四表。
- 偏好设置 `aid_settings`（preferences）：默认 BPM、振动开关、最近查看、家庭急救卡等。

装饰器统一使用 **V1 体系**（`@Component` + `@State/@Prop/@Link/@StorageProp/@StorageLink`），不使用 V2。Import 统一使用 `@ohos.*` 风格。

## 目录结构

```
HarmonyAid/
├── AppScope/
│   ├── app.json5                       # 应用级配置（bundleName / 版本 / 图标 / 名称）
│   └── resources/base/
│       ├── element/string.json         # app_name
│       └── media/app_icon.png          # 应用图标
├── entry/
│   ├── build-profile.json5
│   ├── oh-package.json5
│   ├── hvigorfile.ts
│   ├── obfuscation-rules.txt
│   └── src/main/
│       ├── module.json5                # 模块配置（入口 Ability / 备份 Ability / VIBRATE 权限）
│       ├── ets/
│       │   ├── entryability/EntryAbility.ets
│       │   ├── entrybackupability/EntryBackupAbility.ets
│       │   ├── model/                  # 枚举与数据模型
│       │   ├── data/                   # 内置急救场景数据
│       │   ├── util/                   # 日期 / 文本 / CPR 工具
│       │   ├── service/                # Settings / VibratorService
│       │   ├── db/                      # DbHelper 与各 DAO
│       │   ├── components/             # StatCard / EmptyState / TagChip / PulseCanvas / DrillChart
│       │   ├── views/                  # Home / Scene / Cpr / Kit / Profile
│       │   └── pages/Index.ets         # 5 Tab 容器入口
│       └── resources/
│           ├── base/
│           │   ├── element/            # string / color / float
│           │   ├── profile/            # main_pages / backup_config
│           │   └── media/              # 图标资源
│           └── rawfile/
│               └── privacy_statement.json   # 隐私声明与免责声明
├── hvigor/hvigor-config.json5
├── build-profile.json5                 # 应用级构建配置（产品 / 模块 / compatibleSdkVersion）
├── oh-package.json5
├── hvigorfile.ts
└── README.md
```

## 构建方式

1. 安装 **DevEco Studio 5.0** 及以上版本，并配置 HarmonyOS NEXT（API 12）SDK。
2. 使用 DevEco Studio 打开本项目根目录（`HarmonyAid`），等待工程同步（Sync）完成。
3. 在 **File > Project Structure > Signing Configs** 中配置签名（真机运行需要）。
4. 选择 `entry` 模块与 `default` 产品，点击 **Run**（▶）部署到模拟器或真机。

命令行构建（需已配置 hvigor 与 SDK 环境）：

```bash
hvigorw assembleHap --mode module -p product=default -p buildMode=debug
```

构建产物输出于 `entry/build/default/outputs/default/` 目录。

## 免责声明

HarmonyAid 仅提供通用急救知识参考，**不能替代专业医疗救治**。应用内的操作步骤、禁忌说明与节拍辅助仅供学习与复习之用，实际急救请以专业医护人员指导和正规培训为准。遇到紧急情况，请第一时间拨打 **120**。

本应用不联网、不上传任何数据，所有信息仅保存在设备本地沙箱内，卸载应用即全部清除。详见应用内「我的 - 隐私声明」。
