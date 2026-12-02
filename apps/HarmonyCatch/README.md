# HarmonyCatch — 钓鱼渔获记录

HarmonyCatch 是一款面向钓鱼爱好者的**全本地**鸿蒙应用：记录每一次出钓钓到了什么鱼、多大、在哪、什么天气，沉淀个人渔获档案与钓点库，并用 Canvas 自绘图表复盘渔获趋势。

- 无网络依赖，零权限（不申请任何 `requestPermissions`）
- 所有数据保存在设备本地 SQLite / Preferences，卸载即清除
- 全栈 V1 装饰器体系（`@Component` + `@State / @Prop / @Link / @StorageProp / @StorageLink`）
- 统一 `@ohos.*` import 风格

## 功能

| 页面 | 文件 | 功能 |
| --- | --- | --- |
| 首页 | `Index` | 今日渔获概览（尾数 / 总重 / 累计记录）、最近渔获、宫格导航，以及默认钓法与单位制偏好设置 |
| 渔获列表 | `CatchListPage` | 全部渔获按日期倒序列出，支持鱼种关键字搜索、钓法筛选与「全部 / 今天 / 本月」日期过滤，汇总尾数与总重，可编辑 / 删除 |
| 渔获新增编辑 | `CatchEditPage` | 录入鱼种、体长、单尾重量、数量、钓法、天气、日期、钓点关联与备注；编辑模式回填原记录 |
| 钓点管理 | `SpotPage` | 钓点增删改查：名称、水域类型、位置备注、1–5 星收藏评分 |
| 鱼种图鉴 | `SpeciesPage` | 内置 45 种淡水 / 海水常见鱼种的学名别名、习性、适钓鱼法、推荐饵料、最佳季节与常见体型，支持搜索与分类筛选，可一键「记录此鱼」 |
| 数据统计 | `StatsPage` | Canvas 月度渔获趋势折线图、鱼种分布环形图、钓点排行条形图，以及总尾数 / 总重量 / 鱼种数 / 出钓次数汇总 |
| 出钓日志 | `TripPage` | 按日期记录出钓：钓点、天气、心情与渔获总数，支持增删改 |

## 技术栈

- ArkTS + Stage 模型
- **V1 装饰器体系**：`@Component` + `@State / @Prop / @Link / @Watch`（未使用任何 V2 装饰器）
- **`@ohos.*` import 风格**（未使用 `@kit.*`）
- `@ohos.data.relationalStore` 关系型数据库（三表 + SQL 聚合查询）
- `@ohos.data.preferences` 用户偏好（默认钓法 / 单位制）
- `@ohos.router` 页面路由（7 个 `@Entry` 页面）
- `@ohos.promptAction` 轻提示
- Canvas（`CanvasRenderingContext2D`）自绘折线图 / 环形图 / 排行条形图
- 日期格式化手写实现（不依赖 `@ohos.i18n`，避免 API 兼容坑）

## 目录结构

```
HarmonyCatch/
├── AppScope/
│   ├── app.json5
│   └── resources/base/{element,media}
├── build-profile.json5
├── oh-package.json5
├── hvigorfile.ts
├── hvigor/hvigor-config.json5
├── privacy_statement.json
├── README.md
└── entry/
    ├── build-profile.json5
    ├── oh-package.json5
    ├── hvigorfile.ts
    └── src/main/
        ├── module.json5
        ├── ets/
        │   ├── entryability/EntryAbility.ets      # 初始化 RDB + Preferences，加载首页
        │   ├── pages/
        │   │   ├── Index.ets                      # 首页：今日概览 + 宫格导航 + 偏好
        │   │   ├── CatchListPage.ets              # 渔获列表 + 筛选
        │   │   ├── CatchEditPage.ets              # 渔获新增 / 编辑
        │   │   ├── SpotPage.ets                   # 钓点管理
        │   │   ├── SpeciesPage.ets                # 鱼种图鉴
        │   │   ├── StatsPage.ets                  # 统计图表
        │   │   └── TripPage.ets                   # 出钓日志
        │   ├── components/
        │   │   ├── CatchCard.ets                  # 渔获卡片
        │   │   ├── SpotCard.ets                   # 钓点卡片（含星级）
        │   │   ├── SpeciesCard.ets                # 鱼种卡片（可展开）
        │   │   ├── LineChart.ets                  # Canvas 折线图
        │   │   ├── PieChart.ets                   # Canvas 环形饼图
        │   │   ├── BarRank.ets                    # Canvas 排行条形图
        │   │   ├── StatHeader.ets                 # 统计头部汇总
        │   │   └── EmptyState.ets                 # 通用空状态
        │   ├── model/
        │   │   ├── CatchRecord.ets
        │   │   ├── FishingSpot.ets
        │   │   ├── FishSpecies.ets
        │   │   └── TripLog.ets
        │   ├── database/DbHelper.ets              # RDB 建表 / CRUD / 聚合
        │   ├── data/SpeciesData.ets               # 内置 45 种鱼种数据
        │   └── utils/
        │       ├── FormatUtils.ets                # 日期 / 重量 / 长度格式化
        │       └── PreferenceHelper.ets           # Preferences 封装
        └── resources/base/
            ├── element/{string,color}.json
            ├── media/{app_icon,startIcon}.png
            └── profile/main_pages.json
```

## 数据模型

### catch_record（渔获记录）

`id, species（鱼种）, length_cm（体长 cm）, weight_g（单尾重量 g）, count（数量）, method（钓法）, spot_id（关联钓点）, date（YYYY-MM-DD）, weather（天气）, note（备注）`

### fishing_spot（钓点档案）

`id, name（钓点名）, water_type（水域类型）, location（位置备注）, rating（1–5 星）`

### trip_log（出钓日志）

`id, date（出钓日期）, spot_name（钓点）, weather（天气）, mood（心情）, fish_count（渔获总数）`

> 总重量按 `weight_g × count` 计算。删除钓点不会删除历史渔获，关联记录会显示为「未知钓点」。

## 统计实现

- **月度趋势折线图**：`SELECT substr(date,1,7) ym, SUM(count), SUM(weight_g*count) FROM catch_record GROUP BY ym`，补齐最近 6 个自然月后交由 `LineChart` 绘制。
- **鱼种分布环形图**：`GROUP BY species ORDER BY count DESC`，取前 5 名 + 「其他」交由 `PieChart` 绘制。
- **钓点排行条形图**：`catch_record INNER JOIN fishing_spot GROUP BY s.id ORDER BY count DESC`，交由 `BarRank` 绘制 Top 5。

三个 Canvas 组件均在 `onReady` 首绘，并通过 `@Prop @Watch('redraw')` + `ready` 标志处理数据更新后的重绘，规避 attach 前绘制问题。

## 权限与隐私

- **零权限**：`module.json5` 不声明 `requestPermissions`，不申请网络、定位、媒体、存储、振动等任何权限。
- 不联网、不采集、不上传、不共享任何个人信息。
- 数据仅存于应用沙箱内 SQLite 与 Preferences，卸载即清除，详见 `privacy_statement.json`。

## 构建方式

**环境要求**

- DevEco Studio 5.0.0 Release 及以上
- HarmonyOS SDK API 12（`5.0.0(12)`）
- Stage 模型

**DevEco Studio 构建**

1. 打开 DevEco Studio → `File > Open`，选择本项目根目录。
2. 等待 `Sync Now` 完成（首次会自动拉取 hvigor 依赖）。
3. 配置自动签名：`File > Project Structure > Signing Configs > Automatically generate signature`。
4. 运行：连接真机或启动手机模拟器，点击 `Run 'entry'`。
5. 命令行构建（可选）：`hvigorw assembleHap --mode module -p product=default`。

**运行提示**

- 首次进入可在「钓点管理」添加常去的钓点，录入渔获时即可关联。
- 「鱼种图鉴」内置数据，点卡片上的「记录此鱼」可直接带出鱼种进入新增渔获。
- 首页可设置「默认钓法」与「单位制」，新增渔获时自动套用默认钓法。

## 设计说明

- **页面路由**：首页宫格导航，7 个页面全部注册于 `main_pages.json`，通过 `router.pushUrl / router.back()` 跳转；使用 `onPageShow` 在返回时刷新数据。
- **V1 装饰器体系**：全局仅使用 V1 能力，未混用 V2；预定义 `@Prop` 加回调函数向子组件传递只读数据与事件。
- **自定义 IDataSource**：列表数据量小，统一使用 `ForEach`（均提供 keyGenerator），未使用 `LazyForEach`，不涉及 `IDataSource` 实现。
- 所有业务上下文均以 `getContext(this) as common.Context` 获取，符合「不将 `Context` 强转为 `Ability`」的约束。

## License

Apache-2.0
