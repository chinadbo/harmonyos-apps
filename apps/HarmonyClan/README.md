# HarmonyClan 家谱

HarmonyOS（ArkTS Stage 模型）家谱管理应用，纯本地离线运行，帮助您记录家族成员、世系脉络、亲属称谓与家族大事记。

## 功能特性

- **世系树**：Canvas 绘制的世系树，支持缩放、平移、节点选中与详情卡，世代自动分层布局。
- **成员档案**：按世代分组的成员列表，支持搜索；记录姓名、性别、世代、字辈、生卒日期、籍贯、照片、备注及父母、配偶关系。
- **亲属称谓推算**：任选两位成员，基于 BFS 亲属路径与称谓映射引擎，双向计算「我如何称呼对方 / 对方如何称呼我」，并给出关系路径与亲等（步数）。
- **称谓速查表**：内置 30+ 条常用亲属称谓速查。
- **家族大事记**：按年份组织的时间线，支持婚嫁、生育、丧葬、迁徙、建房、参军、求学等类型筛选。
- **统计与提醒**：世代分布柱状图、男女比例环形图、长寿榜、总览数字；生日/忌日提醒设置（Preferences 持久化）。
- **隐私优先**：无网络权限、无账号、无第三方 SDK，数据仅存于本机沙箱。

## 架构说明

采用 HarmonyOS Stage 模型，模块划分如下：

- **EntryAbility**：应用入口，`onWindowStageCreate` 中加载 `pages/Index`。页面容器为 `Index.ets`，以 Tabs 承载 5 个 Tab（世系 / 成员 / 称谓 / 大事记 / 统计）。
- **数据层（`ets/db`）**：基于 `@ohos.data.relationalStore`（RDB，数据库文件 `clan.db`）封装 `DbUtil`，所有 SQL 均参数化；`PersonDao` / `EventDao` 负责成员与事件的增删改查。
- **业务层（`ets/service`）**：
  - `KinService`：亲属关系推算引擎，BFS 构建关系图，路径归一化为 F/M/S/D/W/H 序列，输出双向称谓、路径说明与亲等。
  - `TreeLayout`：世系树布局，按世代分层并按子树宽度递推 x 坐标。
  - `RemindService`：生日/忌日提醒与 Preferences 持久化。
- **数据模型（`ets/model`）**：`Person`、`FamilyEvent`、`KinResult`。
- **工具与数据（`ets/util`、`ets/data`）**：`DateUtil`（统一日期字符串生成）、`IdGen`、`KinTerms` 称谓速查表。
- **界面层（`ets/components`、`ets/views`、`ets/pages`）**：`TreeCanvas`、`PersonRow`、`StatBar`、`StatRing`、`EmptyView`、`SectionCard` 等组件与五个主视图、成员/事件编辑与详情页、称谓速查表页。
- 装饰器统一采用 ArkTS V1 体系（`@Component` / `@State` / `@Prop` / `@Link` 等），API 统一使用 `@ohos.*` 风格。

数据表：`person`（成员）与 `family_event`（家族事件），字段定义见架构文档；日期字符串统一由 `DateUtil.dateStr()` 生成，避免时区错位。

## 目录结构

```
HarmonyClan/
├── AppScope/
│   ├── app.json5                          # 应用配置（bundleName、版本、图标、名称）
│   └── resources/base/
│       ├── element/string.json            # app_name
│       └── media/app_icon.png             # 512x512 应用图标
├── entry/src/main/
│   ├── module.json5                       # 模块配置，仅申请 VIBRATE 权限
│   ├── resources/
│   │   ├── base/element/                  # string.json / color.json / float.json
│   │   ├── base/media/app_icon.png        # 512x512 应用图标
│   │   ├── base/profile/main_pages.json   # 页面路由配置
│   │   └── rawfile/privacy_statement.json # 隐私声明
│   └── ets/
│       ├── entryability/EntryAbility.ets  # 应用入口
│       ├── pages/Index.ets                # Tabs 容器（5 Tab）
│       ├── pages/                         # PersonEdit / PersonDetail / EventEdit / KinTermsPage
│       ├── model/                         # Person / FamilyEvent / KinResult
│       ├── db/                            # DbUtil / PersonDao / EventDao
│       ├── service/                       # KinService / TreeLayout / RemindService
│       ├── util/                          # DateUtil / IdGen
│       ├── data/                          # KinTerms
│       ├── components/                    # TreeCanvas / PersonRow / StatBar / StatRing / ...
│       └── views/                         # TreeView / PersonView / KinView / EventView / StatsView
├── build-profile.json5                    # 工程级构建配置（compatibleSdkVersion 5.0.0(12)）
├── oh-package.json5
├── hvigorfile.ts
├── hvigor/hvigor-config.json5
├── privacy_statement.json                 # 隐私声明（工程根目录）
└── README.md
```

## 构建方式

1. 安装 DevEco Studio 5.0 及以上版本，并配置 HarmonyOS SDK（API 12，5.0.0(12)）。
2. 使用 DevEco Studio 打开本工程根目录，等待依赖同步完成（`ohpm install`）。
3. 在 `File > Project Structure > Signing Configs` 中配置签名（真机调试需要），或直接使用模拟器。
4. 选择 `entry` 模块与设备，点击 Run 运行；或执行命令行构建：
   ```bash
   hvigorw assembleHap
   ```
   产物位于 `entry/build/default/outputs/default/entry-default-unsigned.hap`。

环境要求：HarmonyOS SDK API 12，compatibleSdkVersion 为 `5.0.0(12)`，支持 phone 与 tablet 设备类型。

## 隐私说明

- 本应用为**纯本地离线应用**：成员姓名、生卒日期、亲属关系、家族事件等全部数据仅保存在设备本机应用沙箱的 RDB 数据库（`clan.db`）与 Preferences 中。
- **不联网、不上传、无第三方 SDK、无账号**：不申请网络权限，不收集任何个人设备信息。
- 仅申请 `ohos.permission.VIBRATE` 权限，用于「保存与计算时提供触感反馈」。
- 卸载应用即清除全部本地数据；应用不保留任何副本。
- 完整声明见 `privacy_statement.json`。**家谱数据完全本地存储，请自行妥善保管。**
