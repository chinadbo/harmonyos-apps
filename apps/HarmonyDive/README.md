# HarmonyDive

水肺潜水日志应用（HarmonyOS ArkTS Stage 模型 / API 12）。全离线本地存储，零权限申请。

## 功能特性

- **潜水日志**：记录日期、潜点、入水方式、潜水类型、最大/平均深度、时长、水温、能见度、气瓶压力、气体类型、湿衣、配重、潜伴、评分（1-5 星）与备注；支持按年份、类型筛选与关键词搜索。
- **潜点库**：管理潜点名称、地区、类型、最大深度、难度、最佳季节、风险提示、交通说明与备注；展示每个潜点已潜水次数。
- **统计**：总潜数、总时长、最深深度；近 6 月潜水次数、深度分布、潜点 TOP5 柱状图；平均 SAC / 平均深度 / 平均时长。
- **装备管理**：记录面镜、调节器、BCD、湿衣、潜水电脑等装备的购入日期与保养周期，自动计算保养状态（正常 / 即将到期 / 已超期）。
- **潜水计算**：ATA、用气量、SAC（RMV）及效率评级、NDL 免减压极限查询与超限判断、安全停留建议、湿衣厚度建议。
- **深度剖面图**：Canvas 2D 绘制单次潜水深度剖面与 5m/3min 安全停留平台。

## 架构说明

- **技术栈**：ArkTS Stage 模型，API 12（compatibleSdkVersion 5.0.0(12)），runtimeOS HarmonyOS。
- **装饰器**：统一 V1 体系（`@Component` + `@State/@Prop/@Link/@StorageLink/@Watch/@BuilderParam`）。
- **Import 风格**：统一 `@ohos.*`（`@ohos.data.relationalStore`、`@ohos.router`、`@ohos.data.preferences` 等）。
- **持久化**：
  - relationalStore RDB：`dive.db`（SecurityLevel.S1），含 `dive` / `site` / `gear` 三张表及索引；
  - Preferences：设置与轻量偏好；
  - AppStorage：跨页刷新信号 `dive_refresh`。
- **分层**：`model`（数据实体）→ `data`（枚举与 NDL 表）→ `db`（Dao）→ `service`（业务聚合）→ `views` / `components` / `pages`（UI）。
- **领域计算**：`util/DiveCalc.ets` 全静态纯函数（ATA、SAC、NDL、安全停留、保养状态、湿衣建议）。
- **跨页路由**：`pages/Index`（4 Tab：日志 / 潜点 / 统计 / 装备）、`DiveEdit`、`DiveDetail`、`SiteEdit`、`GearEdit`、`NdlPage`。

## 目录结构

```
HarmonyDive/
├── AppScope/
│   ├── app.json5
│   └── resources/base/{element,media}/
├── entry/src/main/
│   ├── module.json5
│   ├── ets/
│   │   ├── entryability/EntryAbility.ets
│   │   ├── model/        Dive / Site / Gear
│   │   ├── util/         DateUtil / IdGen / DiveCalc
│   │   ├── data/         Options / NdlTable
│   │   ├── db/           DbUtil / DiveDao / SiteDao / GearDao
│   │   ├── service/      DiveService / StatsService
│   │   ├── components/   EmptyView / SectionCard / DiveCard / SiteCard
│   │   │                 GearRow / ProfileChart / StatBar
│   │   ├── views/        LogView / SitesView / StatsView / GearView
│   │   └── pages/        Index / DiveEdit / DiveDetail / SiteEdit / GearEdit / NdlPage
│   └── resources/
│       ├── base/{element,media,profile}/
│       └── rawfile/privacy_statement.json
├── hvigor/hvigor-config.json5
├── build-profile.json5
├── oh-package.json5
└── hvigorfile.ts
```

## 构建方式

前置：安装 DevEco Studio（HarmonyOS SDK API 12）。

1. 使用 DevEco Studio 打开项目根目录 `HarmonyDive/`。
2. 等待 Hvigor 同步依赖完成（`oh-package.json5` 无第三方依赖）。
3. 选择 `entry` 模块，连接真机或启动模拟器。
4. 执行 Build → Build Hap(s)/APP(s) → Build Hap(s)，或使用菜单 Run 运行到设备。

命令行（需配置 hvigorw 与 HarmonyOS SDK 环境变量）：

```bash
hvigorw assembleHap --mode module -p product=default -p module=entry@default --no-daemon
```

## 隐私说明

- 本项目**不申请任何权限**：无网络、无位置、无媒体访问、无传感器读取。
- 全部数据（潜水日志、潜点、装备）仅保存于本机应用沙箱的 `dive.db`（RDB）与 Preferences 中。
- 不联网、不上传、无账号体系、无第三方 SDK。
- 所有日期、深度、温度、能见度等数据均由用户手工填写，不自动采集。
- 卸载应用即清除全部本地数据。
- 完整声明见 `entry/src/main/resources/rawfile/privacy_statement.json`。
- NDL 数值为休闲潜水表近似参考值，请以实际潜水电脑为准。
