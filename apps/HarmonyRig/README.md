# HarmonyRig

鸿蒙（HarmonyOS）装机配置单与硬件兼容性体检工具，基于 ArkTS Stage 模型，数据全部保存在本机，不联网、无账号、无第三方 SDK。

## 功能特性

- **配置单管理**：创建 / 编辑 / 删除装机配置单，支持用途（游戏 / 办公 / 设计 / 剪辑 / 服务器 / NAS）、预算、状态（规划中 / 已下单 / 已装机）、备注；支持按名称 / 备注搜索与状态筛选。
- **部件管理**：按品类（CPU / 主板 / 内存 / 显卡 / 存储 / 电源 / 机箱 / 散热 / 显示器 / 其他）录入部件，记录品牌、单价、数量、TDP、插槽、内存代际、板型、电源额定功率等属性。
- **兼容性体检**：7 条规则检查（CPU 插槽匹配、内存代际匹配、板型不超机箱、电源功率充足、关键部件齐全、预算不超支、用途与显卡匹配），输出 0–100 体检分与「可下单 / 有隐患 / 不建议下单」结论。
- **统计视图**：配置单数、部件总数、总花费，分类花费 TOP6、用途分布、状态分布，平均预算、平均单套花费、最贵单套。
- **电源计算器**：输入 CPU TDP、显卡 TDP 与其他部件数，实时估算整机功耗并推荐电源瓦数。
- **配置模板**：内置 3 套预设配置单（入门游戏主机、办公生产力、视频剪辑主机），一键生成配置单与部件。

## 架构说明

- **技术栈**：ArkTS Stage 模型 / API 12（compatibleSdkVersion 5.0.0(12)，runtimeOS HarmonyOS）。
- **装饰器**：V1 体系（@Component + @State / @Prop / @Link / @StorageProp / @StorageLink / @Watch / @BuilderParam）。
- **Import 风格**：统一使用 `@ohos.*` 命名导入（`@ohos.data.relationalStore`、`@ohos.router`、`@ohos.promptAction`、`@ohos.app.ability.common`）。
- **持久化**：`relationalStore` 关系型数据库（`rig.db`，安全级别 S1），包含 `rig` 与 `part` 两张表；页面间刷新通过 `AppStorage`（`rig_refresh`）通知。
- **分层**：
  - `model/`：数据模型（Rig / Part / Issue）
  - `util/`：纯函数工具（日期、ID 生成、价格计算、兼容性规则）
  - `data/`：枚举选项、规则说明、预设模板
  - `db/`：数据库初始化与 DAO
  - `service/`：业务服务（配置单与统计）
  - `components/`：可复用组件（空态、卡片、进度条等）
  - `views/`：Tab 子视图（配置单 / 统计 / 计算）
  - `pages/`：页面与路由（Index / RigEdit / RigDetail / PartEdit / PresetPage）

## 目录结构

```
HarmonyRig/
├── AppScope/
│   ├── app.json5
│   └── resources/base/
│       ├── element/string.json
│       └── media/app_icon.png
├── entry/
│   ├── build-profile.json5
│   ├── oh-package.json5
│   ├── hvigorfile.ts
│   └── src/main/
│       ├── module.json5
│       ├── ets/
│       │   ├── entryability/EntryAbility.ets
│       │   ├── model/        Rig.ets  Part.ets  Issue.ets
│       │   ├── util/         DateUtil.ets  IdGen.ets  PriceUtil.ets  Compat.ets
│       │   ├── data/         Options.ets  Rules.ets  Presets.ets
│       │   ├── db/           DbUtil.ets  RigDao.ets  PartDao.ets
│       │   ├── service/      RigService.ets  StatsService.ets
│       │   ├── components/   EmptyView  SectionCard  RigCard  PartRow  StatBar  ScoreBar
│       │   ├── views/        RigsView  StatsView  CalcView
│       │   └── pages/        Index  RigEdit  RigDetail  PartEdit  PresetPage
│       └── resources/
│           ├── base/
│           │   ├── element/  string.json  color.json  float.json
│           │   ├── media/    app_icon.png
│           │   └── profile/  main_pages.json
│           └── rawfile/      privacy_statement.json
├── hvigor/hvigor-config.json5
├── build-profile.json5
├── oh-package.json5
├── hvigorfile.ts
└── README.md
```

## 构建方式

1. 使用 DevEco Studio 5.0（API 12 / HarmonyOS 5.0.0 Release）打开项目根目录。
2. 等待 hvigor 同步与依赖解析完成。
3. 选择 `entry` 模块与 `default` 产品，配置签名（自动签名或手动签名）。
4. 点击 **Build > Build Hap(s)/APP(s) > Build Hap(s)** 生成安装包，或连接真机 / 模拟器点击 **Run** 运行。

命令行构建（需已安装 HarmonyOS SDK 与 hvigorw 工具）：

```bash
./hvigorw assembleHap --mode module -p product=default -p module=entry@default
```

## 隐私说明

- 本应用**不申请任何权限**（`module.json5` 省略 `requestPermissions` 字段）。
- 装机配置单与部件数据仅保存在本机沙箱内的关系型数据库（`rig.db`）与运行内存 `AppStorage` 中。
- 不联网、不上传任何数据；无第三方 SDK；无账号体系；不采集任何设备信息。
- 卸载应用即清除全部本地数据。详见 `entry/src/main/resources/rawfile/privacy_statement.json`。
