# HarmonyBrew · 手冲咖啡冲煮助手

HarmonyBrew 是一款面向手冲咖啡爱好者的冲煮伴侣。它把「豆子档案 → 冲煮参数向导 → 多段注水计时 → 风味轮打分 → 历史与统计」串成一条完整的冲煮闭环，帮助你为每一支豆子沉淀出稳定、可复现的最佳参数。

- **平台**：HarmonyOS（Stage 模型，ArkTS，V1 状态管理）
- **隐私**：完全离线，数据仅存本机，不联网、不含三方 SDK
- **权限**：仅 `ohos.permission.VIBRATE`

## 功能一览

| 模块 | 说明 |
| --- | --- |
| 豆子库 | 咖啡豆档案（产地 / 处理法 / 烘焙度 / 风味标签 / 烘焙日期 / 开封日期 / 库存 / 备注），支持搜索、新增、编辑、删除，并按烘焙天数提示养豆阶段 |
| 冲煮向导 | 内置 V60 / 法压壶 / 聪明杯 / 摩卡壶 四套器具参数模板（粉水比、水温、研磨度、分段注水方案），一键套用；可实时修改粉量、水量、水温，并自定义注水分段 |
| 冲煮计时器 | 全屏多段注水计时，进度环 + 当前段高亮 + 到点震动提醒 + 下一段注水量提示；支持开始 / 暂停 / 继续 / 跳段 / 重置 / 提前结束 |
| 风味笔记 | 冲煮完成后对酸度 / 甜感 / 苦感 / 醇厚度 / 余韵五维打分，选择风味轮标签并记录文字笔记后保存 |
| 冲煮历史 | 时间线列表，展开可查看风味轮雷达图、五维评分、注水步骤与笔记，支持删除记录 |
| 数据统计 | 评分趋势折线图、风味画像平均雷达图、器具分布、豆子维度平均评分对比 |
| 设置 | 震动提醒开关、默认器具模板、默认粉量 / 粉水比 / 水温、数据概览、隐私声明与关于 |

## 技术架构

```
entry/src/main/ets/
├── entryability/EntryAbility.ets   # 入口；初始化数据库与 Preferences 上下文
├── model/
│   ├── Bean.ets                    # 咖啡豆模型 + 处理法/烘焙度/风味标签常量与工具
│   ├── BrewSession.ets             # 冲煮会话模型 + 评分维度 + 比例计算
│   ├── BrewStep.ets                # 注水步骤（DB 行）+ 注水方案（模板/计时用）
│   └── Database.ets                # RDB 单例：建三表 + 全量 CRUD + 聚合
├── service/
│   ├── Prefs.ets                   # Preferences 封装（开关 / 默认参数）
│   ├── BrewTemplates.ets           # 四大器具参数模板
│   └── TimerEngine.ets             # 多段计时状态机 + 震动提醒
├── components/
│   ├── BeanCard.ets                # 豆子卡片
│   ├── ScoreSlider.ets             # 风味打分滑条
│   ├── FlavorWheel.ets             # Canvas 风味轮雷达图
│   ├── TrendChart.ets              # Canvas 评分趋势折线图
│   └── BrewStepEditor.ets          # 注水方案编辑器（增删/上下移）
├── utils/
│   ├── Format.ets                  # 日期/时长/数值格式化
│   └── AppKeys.ets                 # AppStorage 刷新信号 key
└── pages/
    ├── Index.ets                   # 5 Tab 主框架（豆子库/冲煮/历史/统计/设置）
    ├── BeansPage.ets               # 豆子库 Tab
    ├── BeanDetailPage.ets          # 豆子新增 / 编辑（@Entry）
    ├── BrewPage.ets                # 冲煮 Tab：选豆 + 器具 + 参数 + 方案
    ├── TimerPage.ets               # 全屏冲煮计时 + 风味打分（@Entry）
    ├── HistoryPage.ets             # 历史 Tab
    ├── StatsPage.ets               # 统计 Tab（Canvas 图表）
    └── SettingsPage.ets            # 设置 Tab
```

### 数据模型（关系型数据库 `harmony_brew.db`）

- **beans**：`id, name, origin, process, roast_level, flavor_tags(JSON), roast_date, open_date, stock, notes, created_at`
- **brew_sessions**：`id, bean_id, method, dose, water, temp, grind, ratio, score_overall, score_acid, score_sweet, score_bitter, score_body, score_aftertaste, flavor_tags(JSON), notes, brew_date`
- **brew_steps**：`id, session_id, seq, label, duration_sec, water_amount`

### 关键技术点

- **多段计时引擎**：`TimerEngine` 使用 `setInterval` 每秒推进状态机，按当前段 `durationSec` 自动切换下一段，段切换 / 完成时调用 `vibrator.startVibration` 震动；通过回调把快照同步到 `@State` 驱动 UI。
- **Canvas 图表**：`FlavorWheel` 绘制五维雷达图（网格 / 轴线 / 数据多边形 / 标签），`TrendChart` 绘制评分趋势折线（网格 / 面积 / 折线 / 数据点 / 轴标签），均基于 `CanvasRenderingContext2D`，在 `onReady` 与 `onAreaChange` 时重绘。
- **状态管理与刷新**：统一使用 V1 装饰器（`@Component/@State/@Prop/@Link/@StorageProp`）；主框架通过 `AppStorage` 的刷新信号，让各 Tab 在切页、从编辑页 / 计时页返回时自动重新加载数据。
- **Preferences**：保存震动开关与默认器具参数；默认粉量 / 比例 / 水温为 0 时自动跟随模板推荐值。

## 权限说明

| 权限 | 用途 |
| --- | --- |
| `ohos.permission.VIBRATE` | 多段注水计时到点与冲煮完成的震动提醒 |

应用不申请网络、位置、相机、麦克风、通讯录、相册等任何其他权限。

## 隐私声明

所有豆子档案、冲煮记录、注水步骤与评分偏好均仅保存在本机设备，应用完全离线运行，不收集、不上传任何个人信息。详见根目录与 `entry/src/main/resources/rawfile/` 下的 `privacy_statement.json`。

## 构建方式

1. 使用 DevEco Studio（HarmonyOS SDK API 12 / `5.0.0(12)`）打开本项目根目录。
2. 等待 `hvigor` 同步完成（无需任何第三方依赖）。
3. 连接 HarmonyOS 设备或启动模拟器，选择 `entry` 模块运行；或执行 Build → Build Hap(s) 生成安装包。

> 命令行构建需本地具备 HarmonyOS SDK 与 hvigor 环境；本项目不引入任何三方依赖，纯系统 API 实现。
