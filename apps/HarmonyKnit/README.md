# HarmonyKnit

HarmonyKnit 是一款面向编织爱好者的 HarmonyOS 本地项目管理应用，支持毛衣、围巾、帽子、袜子、玩偶、毯子、披肩等手工作品的进度跟踪、行数计数、图解设计与毛线库存管理。

## 功能特性

- **项目管理**：记录作品名称、类型（毛衣/围巾/帽子/袜子/玩偶/毯子/披肩/其他）、状态（计划/进行中/已完成/搁置）、针号、密度（10cm 针数/行数）、起针数、目标行数等信息；按状态分组展示，支持搜索与进度条。
- **行数计数器**：超大按钮计数，支持 1/2/5/10 步长切换、减针、单步撤销；按花样段长提示「花样 X/Y · 本段第 N 行」，统计今日累计；计数点击提供振动触感反馈。
- **密度换算**：依据起针数与密度估算成品宽度，依据剩余行数与密度估算剩余长度，粗估耗线克重。
- **图解网格**：20×20 网格 Canvas 编辑器，内置针法符号表（下针/上针/空针/加针/减针/麻花），支持缩略图预览与 10 步撤销。
- **毛线库存**：记录品牌、色号、颜色名、材质（羊毛/棉/腈纶/混纺/马海毛/真丝/其他）、克重、米数、剩余克数、建议针号、单价、购入日期与色块颜色；支持材质筛选与汇总统计。
- **统计中心**：项目数、完成数、线材总克重、状态分布环图、近 6 个月月度新增柱状图、材质分布环图与计数总量。
- **针法库速查**：内置 32+ 常见针法的中文名称、缩写与织法说明。

## 架构说明

采用 HarmonyOS **Stage 模型 + ArkTS + API 12（compatibleSdkVersion 5.0.0(12)）**，装饰器统一使用 **V1 体系**（`@Component` + `@State/@Prop/@Link/@StorageProp/@StorageLink`），导入统一采用 `@ohos.*` 风格。

- **UI 层**：`pages/` 为入口页面（Index 为 5 Tab 容器：项目 / 计数 / 图解 / 线材 / 统计，另有 ProjectEdit、ProjectDetail、YarnEdit、ChartEdit、StitchTermsPage）；`views/` 为各 Tab 视图；`components/` 为可复用组件（进度环、柱状图、环形图、色块、项目卡等）。
- **业务层**：`service/` 包含 `CounterService`（计数落账/撤销/花样分段）、`GaugeService`（密度换算与耗线估算，纯静态函数）、`ChartCodec`（20×20 图解网格编解码与符号表）。
- **数据层**：`db/` 基于 `relationalStore` 封装单库 `knit.db` 的初始化与 CRUD（`DbUtil` + `ProjectDao` / `YarnDao` / `CounterDao`）；图解网格与设置项存于 Preferences。
- **模型与工具**：`model/` 定义 Project、Yarn、CounterLog、StitchTerm；`data/StitchTerms` 内置针法数据；`util/` 提供日期与 ID 生成工具。
- **数据一致性**：`project.current_rows` 与 `counter_log` 在同一事务内由 `CounterService` 唯一入口同步更新，避免双写漂移；删除线材时关联项目的 `yarn_id` 置 0。

## 目录结构

```
HarmonyKnit/
├── AppScope/
│   ├── app.json5                          # 应用配置（bundleName / 版本 / 图标 / 名称）
│   └── resources/base/
│       ├── element/string.json            # app_name
│       └── media/app_icon.png             # 512×512 应用图标
├── entry/
│   ├── build-profile.json5
│   ├── oh-package.json5
│   ├── hvigorfile.ts
│   └── src/main/
│       ├── module.json5                   # EntryAbility + VIBRATE 权限
│       ├── ets/
│       │   ├── entryability/EntryAbility.ets
│       │   ├── pages/                     # Index 及编辑/详情/针法库页面
│       │   ├── views/                     # 5 个 Tab 视图
│       │   ├── components/                # 通用组件
│       │   ├── service/                   # CounterService / GaugeService / ChartCodec
│       │   ├── db/                        # DbUtil 与 DAO
│       │   ├── model/                     # 数据模型
│       │   ├── data/                      # StitchTerms 针法库
│       │   └── util/                      # DateUtil / IdGen
│       └── resources/
│           ├── base/
│           │   ├── element/               # string / color / float
│           │   ├── media/app_icon.png
│           │   └── profile/main_pages.json
│           └── rawfile/privacy_statement.json
├── hvigor/hvigor-config.json5
├── build-profile.json5
├── oh-package.json5
├── hvigorfile.ts
├── privacy_statement.json
└── README.md
```

## 构建方式

1. 安装 **DevEco Studio 5.0** 及以上版本（HarmonyOS SDK API 12）。
2. 使用 DevEco Studio 打开项目根目录 `HarmonyKnit`，等待依赖同步完成。
3. 配置签名：`File > Project Structure > Signing Configs`，勾选自动生成调试签名（或手动配置正式签名）。
4. 连接真机或启动模拟器，点击 Run 即可安装运行；也可在终端使用 Hvigor 构建：

```bash
# 调试构建 HAP
hvigorw assembleHap --mode module -p product=default -p buildMode=debug

# 清理构建产物
hvigorw clean
```

构建产物位于 `entry/build/default/outputs/default/` 目录。

## 隐私说明

- 应用中的项目、线材、计数日志、图解与设置数据**仅存储在本机应用沙箱**内的 RDB 数据库（`knit.db`）与 preferences 中，不联网、不上传任何服务器。
- 不集成任何第三方 SDK，无账号体系，无需注册登录。
- 仅申请 `ohos.permission.VIBRATE`（振动）权限，用于计数点击时的触感反馈，不申请网络、存储、位置等其他权限。
- 卸载应用即清除本机沙箱内的全部数据。**数据完全本地存储，请自行妥善保管。**
- 完整隐私声明见 `entry/src/main/resources/rawfile/privacy_statement.json` 与根目录 `privacy_statement.json`。
