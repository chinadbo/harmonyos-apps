# HarmonyRent 租房管家

基于 HarmonyOS ArkTS（Stage 模型，API 12 / 5.0.0）的本地化租房管理应用。全部数据仅存储于设备本地沙箱 RDB 数据库，不上传服务器、无第三方 SDK、不申请任何特殊权限。

## 功能特性

- **概览**：本月应收/已收/逾期统计、近 6 月应收/已收双柱图（Canvas）、租约到期提醒、本月待抄表与待处理维修工单、逾期提醒 Top3
- **房源**：房源与房间管理（新增/编辑/删除），展示房间面积、月租、状态与当前租客
- **租约**：租约管理与自动生成账单（月付/季付/年付），支持续租、退租与结算单（押金 - 未收账单 - 未付水电 - 手动扣款）
- **账单**：按全部/未收/已收/逾期筛选，标记已收、催缴文案复制、月度汇总
- **抄表**：水/电/燃气抄表记录、用量趋势折线图（Canvas）、维修工单管理
- **我的**：水电燃气单价配置、数据统计、隐私声明、清空数据

## 架构说明

- Stage 模型，单 HAP 模块 `entry`，入口页面 `pages/Index`（6 个 Tab：概览/房源/租约/账单/抄表/我的）
- 视图层 `views/`、通用组件 `components/`、数据模型 `model/`、数据访问 `db/`（RDB 六表：property / room / lease / bill / meter / repair）、设置 `service/Settings.ets`（Preferences）、工具 `util/`
- 装饰器统一使用 V1 体系（@Component / @State / @Prop / @Link / @Watch），API 统一使用 `@ohos.*` 风格
- 权限最小化：`module.json5` 不申请任何权限

## 目录结构

```
HarmonyRent/
├── AppScope/
│   ├── app.json5
│   └── resources/base/{element/string.json, media/app_icon.png}
├── entry/
│   ├── src/main/
│   │   ├── module.json5
│   │   ├── ets/
│   │   │   ├── entryability/EntryAbility.ets
│   │   │   ├── entrybackupability/EntryBackupAbility.ets
│   │   │   ├── pages/Index.ets
│   │   │   ├── views/ components/ model/ db/ service/ util/
│   │   └── resources/
│   │       ├── base/{element/{string.json,color.json,float.json},media/,profile/main_pages.json}
│   │       └── rawfile/privacy_statement.json
│   ├── build-profile.json5
│   ├── hvigorfile.ts
│   └── oh-package.json5
├── build-profile.json5
├── hvigorfile.ts
├── oh-package.json5
└── README.md
```

## 构建方式

1. 使用 DevEco Studio 打开项目根目录（要求 DevEco Studio 5.0+，HarmonyOS SDK API 12 / 5.0.0(12)）
2. 等待 Hvigor 同步完成（`ohpm install` 安装 `@ohos/hypium`、`@ohos/hamock` 等开发依赖）
3. 连接真机或启动模拟器，点击 Run 运行 `entry` 模块；或命令行执行 `hvigorw assembleHap`
4. 签名：在 `build-profile.json5` 的 `signingConfigs` 中配置调试/发布证书后构建
