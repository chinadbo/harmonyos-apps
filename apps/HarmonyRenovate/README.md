# HarmonyRenovate · 装修进度管家

一款面向家庭装修场景的 HarmonyOS 本地化进度管理应用。围绕「项目 → 阶段 → 预算 → 材料 → 验收 → 照片」全链路，帮助用户把装修过程看得清、管得住。所有数据仅保存在设备本地沙箱，不联网、不上传。

## 功能特性

- **项目概览**：甘特轴展示 11 个标准施工阶段的时间排布，今日基准线、阶段完成度、逾期预警、待验收提醒一览无余。
- **阶段管理**：拆改 / 水电 / 防水 / 瓦工 / 木工 / 油漆 / 橱柜 / 地板 / 门 / 灯具 / 保洁，支持进度推进与验收门控（前置阶段验收通过方可进入下一阶段）。
- **预算管理**：分空间（客厅 / 主卧 / 次卧 / 厨房 / 卫生间 / 阳台 / 全屋）× 分品类（主材 / 辅材 / 人工 / 家电 / 软装）记账，预算环图与分空间堆叠条直观呈现超支情况。
- **材料清单**：待采购 / 已下单 / 已到货 / 已安装全流程跟踪，含品牌规格、数量单价、到货日期与状态快捷推进。
- **验收清单**：按阶段导入标准验收条目（60+ 条），逐项勾选合格 / 不合格、填写整改备注、关联现场照片，全部通过方可标记阶段已验收。
- **现场照片**：通过系统选择器选取照片并拷贝到应用沙箱，形成照片墙，支持大图预览，便于对照验收。
- **提醒与隐私**：阶段完成 / 材料到货本地通知提醒；内置隐私声明，数据不出设备，卸载即清除。

## 架构说明

- **技术栈**：HarmonyOS Stage 模型，ArkTS + ArkUI 声明式 UI，统一采用 V1 状态管理（`@Component / @State / @Prop / @Link / @Provide / @Consume / @Builder / @Styles`）。
- **界面结构**：`Index.ets` 作为唯一 `@Entry` 页面，采用 `Tabs` 承载「概览 / 阶段 / 预算 / 材料 / 验收 / 我的」六大视图，各视图以子组件形式嵌入。
- **数据层**：基于 `@ohos.relationalStore` 的关系型数据库（`renovate.db`），包含 `project / stage / budget_item / material / inspection / photo` 六张表；全局设置使用 `@ohos.data.preferences`。
- **业务层**：`data/` 提供 11 阶段模板、60+ 验收条目模板与分空间分品类预算预设；`service/` 封装通知、沙箱照片存取与设置读写。
- **可视化**：`components/` 中使用 `Canvas` 绘制阶段甘特轴、预算占比环、分空间堆叠条；`LazyForEach` + 自定义 `IDataSource` 承载照片墙。
- **权限最小化**：仅声明 `ohos.permission.READ_IMAGEVIDEO`（使用时 / inuse），用于读取用户主动选择的现场照片；通知走运行时 `requestEnableNotification`，不申请静态权限。

### 目录结构

```
HarmonyRenovate/
├── AppScope/
│   ├── app.json5
│   └── resources/base/element/string.json
├── entry/
│   ├── src/main/
│   │   ├── module.json5
│   │   ├── ets/
│   │   │   ├── entryability/EntryAbility.ets
│   │   │   ├── entrybackupability/EntryBackupAbility.ets
│   │   │   ├── pages/Index.ets              // 唯一 @Entry 页面
│   │   │   ├── views/                       // 六大视图
│   │   │   ├── components/                  // 甘特轴 / 预算环 / 堆叠条 / 照片墙等
│   │   │   ├── model/                       // 数据模型
│   │   │   ├── db/                          // RDB 帮助类与各表 DAO
│   │   │   ├── data/                        // 阶段 / 验收 / 预算模板
│   │   │   ├── service/                     // 通知 / 照片 / 设置
│   │   │   └── util/                        // 日期 / 金额 / IDataSource
│   │   └── resources/
│   │       ├── base/{element,media,profile}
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

1. **环境准备**：安装 DevEco Studio（HarmonyOS NEXT / API 12 及以上）及对应 SDK。
2. **打开工程**：DevEco Studio → `File > Open`，选择本项目根目录。
3. **同步依赖**：等待 `hvigor` 自动 Sync；如需手动，执行 `hvigorw --sync`。
4. **签名配置**：`build-profile.json5` 中的 `signingConfigs` 默认为空。首次运行前请在 `File > Project Structure > Signing Configs` 中勾选自动签名（需登录华为开发者账号）。
5. **构建 / 运行**：
   - 命令行构建 HAP：`hvigorw assembleHap --mode module -p product=default`
   - 或在 DevEco Studio 中选择 `entry` 模块，点击 Run 部署到真机 / 模拟器（`deviceTypes` 支持 phone、tablet）。

> 说明：应用不含网络权限，无任何第三方 SDK；所有照片为沙箱内副本，卸载应用即一并清除。
