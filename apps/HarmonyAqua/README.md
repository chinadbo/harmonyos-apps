# HarmonyAqua · 水族箱养护管家

HarmonyAqua 是一款完全离线的 HarmonyOS 水族箱养护记录工具，帮助水族爱好者管理多个鱼缸的水质、鱼只与日常维护。

## 功能特性

- **鱼缸管理**：新增/编辑/删除鱼缸（类型、容量、过滤、底砂、CO₂、照明、换水周期等），待办提醒。
- **水质档案**：录入温度、pH、氨氮、亚硝酸盐、硝酸盐、GH、KH、盐度；按缸类型阈值自动判定，给出健康分与处置建议。
- **趋势图表**：ArkUI Canvas 2D 自绘趋势图，查看关键参数变化。
- **水族图鉴**：60 条鱼/虾/螺/水草物种资料，支持搜索与分组筛选。
- **混养检查**：两两判定水质、温度、pH、攻击性、体型差距，给出混养结论与建议最小缸容。
- **换水计算器**：换水量、海水配盐量、温差提示、稀释比、混温计算。
- **维护日志**：记录换水、洗滤棉、清底沙、修剪水草等维护活动并统计。
- **全部离线**：零权限、不联网、无账号、无第三方 SDK，数据仅存本机沙箱。

## 架构说明

- **技术栈**：ArkTS · Stage 模型 · API 12（`compatibleSdkVersion 5.0.0(12)`，runtimeOS HarmonyOS）
- **装饰器**：统一 V1 体系（`@Component` + `@State/@Prop/@Link/@StorageLink/@Watch`）
- **Import 风格**：`@ohos.*`（relationalStore / router / promptAction / window 等）
- **持久化**：`relationalStore` 本地 RDB（`aqua.db`，`SecurityLevel.S1`），四张表 `tank` / `param_log` / `fish` / `maint_log`
- **跨页刷新**：写操作后 `AppStorage.setOrCreate("aqua_refresh", DateUtil.nowTs())`，Index 通过 `@StorageLink` 监听并递增刷新滴答
- **领域引擎**（纯函数）：
  - `util/WaterJudge.ets` 分缸类型阈值判定 + 健康分
  - `util/WaterCalc.ets` 换水量 / 配盐 / 温差 / 稀释比 / 混温
  - `util/Compat.ets` 混养两两兼容判定
- **图表**：`components/TrendChart.ets` 使用 `CanvasRenderingContext2D` 自绘，无三方库

## 目录结构

```
HarmonyAqua/
├── AppScope/
│   ├── app.json5
│   └── resources/base/{element,media}/
├── entry/
│   ├── build-profile.json5  oh-package.json5  hvigorfile.ts
│   └── src/main/
│       ├── module.json5
│       ├── ets/
│       │   ├── entryability/EntryAbility.ets
│       │   ├── model/       数据模型
│       │   ├── util/        日期/数值/判定/计算/兼容引擎
│       │   ├── data/        选项常量与物种图鉴
│       │   ├── db/          DbUtil 与各 DAO
│       │   ├── service/     业务服务层
│       │   ├── components/  通用组件（卡片/标签/图表等）
│       │   ├── views/       4 个 Tab 视图
│       │   └── pages/       9 个页面
│       └── resources/
│           ├── base/{element,media,profile}/
│           └── rawfile/privacy_statement.json
├── build-profile.json5  oh-package.json5  hvigorfile.ts
├── hvigor/hvigor-config.json5
└── README.md
```

## 构建方式

1. 使用 **DevEco Studio 5.0+** 打开本项目根目录，等待 Hvigor 同步完成。
2. 配置签名（`File > Project Structure > Signing Configs`，或使用自动签名）。
3. 选择 `entry` 模块，点击 Run 运行到 HarmonyOS 真机 / 模拟器（API 12）。

命令行构建（需本机已安装 HarmonyOS SDK 与 hvigor）：

```bash
hvigorw assembleHap --mode module -p product=default
```

## 隐私说明

- 本应用**不申请任何权限**（`module.json5` 不含 `requestPermissions`）。
- 所有鱼缸、水质、鱼只、维护记录仅存于本机应用沙箱 RDB（`aqua.db`）与内存。
- 不联网、不上传、无账号、无第三方 SDK、不采集设备信息与位置信息。
- 卸载应用即清除全部数据。
- 完整声明见 `entry/src/main/resources/rawfile/privacy_statement.json`。

## 免责声明

应用内的水质判定、健康评分、换水计算与混养建议均基于通用经验规则，**仅供参考，不构成专业意见**。实际水族养护请结合具体情况并咨询专业人士；因参考本应用内容而产生的任何后果，开发者不承担责任。
