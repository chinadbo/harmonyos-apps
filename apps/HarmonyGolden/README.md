# HarmonyGolden（黄金时刻摄影助手）

面向摄影师与摄影爱好者的**纯离线光照时段规划工具**。基于所选位置计算日出日落、黄金时刻、蓝调时刻、正午与太阳方位角/高度角，帮助你卡准光线、预判构图。

- **品类**：摄影辅助 / 黄金时刻 / 日出日落 / 自然光照规划
- **技术栈**：ArkTS + ArkUI V1（`@Component` / `@State` / `@Prop` / `@Link` / `@StorageProp` / `@StorageLink`）
- **系统能力**：`@ohos.geoLocationManager` 定位、`@ohos.reminderAgentManager` 本地提醒、`@ohos.data.preferences` 持久化、Canvas 2D 轨迹绘制
- **网络**：不申请 `INTERNET`，完全离线

---

## 一、核心功能

1. **今日光照时刻表**：定位或从内置城市库选择地点，展示日出/日落、民用晨昏蒙影、黄金时刻、蓝调时刻、正午，并给出实时倒计时。
2. **7 日光照预报**：未来一周每天的关键时刻，点击展开该日完整事件表。
3. **太阳轨迹罗盘**：Canvas 绘制太阳全天轨迹弧线、日出/日落方向标记、当前太阳位置，并配有方位角罗盘。
4. **多地点收藏**：内置 82 座城市（含全国主要城市、摄影目的地与世界城市），支持自定义经纬度，收藏与切换当前地点。
5. **拍摄提醒**：为黄金时刻/日出/日落设置提前 15/30/45/60 分钟的本地提醒。
6. **光照知识卡片**：黄金时刻、蓝调时刻、晨昏蒙影、方位角构图、极昼极夜等科普内容。

> 首页倒计时、当前太阳方位/高度每 30 秒自动刷新；跨天会自动重算时刻表。

---

## 二、页面与导航

| Tab | 页面文件 | 说明 |
| --- | --- | --- |
| 今日 | `pages/Index.ets` | Tabs 主容器 + 今日时刻表（倒计时卡、日出日落摘要、时间轴） |
| 预报 | `pages/ForecastPage.ets` | 7 日预报列表，按日展开 |
| 轨迹 | `pages/SunPathPage.ets` | 太阳轨迹 Canvas + 罗盘 + 光照窗口 |
| 地点 | `pages/LocationsPage.ets` | 收藏管理、内置城市搜索、自定义坐标 |
| 更多 | `pages/Index.ets`（More 内容） | 时间制/主题设置；入口跳转 `RemindPage`、`KnowledgePage` |

独立页面（`@Entry`，由“更多”进入）：

- `pages/RemindPage.ets`：提醒开关、提前分钟、目标事件、下次提醒预览
- `pages/KnowledgePage.ets`：可展开的光照知识卡片列表

所有页面均登记在 `entry/src/main/resources/base/profile/main_pages.json`。

---

## 三、目录结构

```
HarmonyGolden/
├── AppScope/
│   ├── app.json5
│   └── resources/base/{element,media}
├── entry/
│   ├── build-profile.json5
│   ├── hvigorfile.ts
│   ├── oh-package.json5
│   ├── obfuscation-rules.txt
│   └── src/main/
│       ├── module.json5
│       ├── ets/
│       │   ├── entryability/EntryAbility.ets
│       │   ├── model/
│       │   │   ├── SolarTypes.ets        # GeoPoint / City / SolarDay / SolarEvent / ...
│       │   │   ├── Constants.ets         # 太阳角度阈值、默认城市、选项常量
│       │   │   └── UiTheme.ets           # 明暗主题与事件配色
│       │   ├── core/
│       │   │   ├── SolarCalculator.ets   # NOAA / SunCalc 纯算法（无 UI 依赖）
│       │   │   ├── SolarTimeEngine.ets   # 时区换算、时刻表组装、格式化、倒计时
│       │   │   └── CityLibrary.ets       # 82 座内置城市 + 最近城市反查
│       │   ├── store/AppStore.ets        # Preferences：地点/收藏/提醒/时间制/主题
│       │   ├── service/
│       │   │   ├── LocationService.ets   # 动态权限 + 定位 + 失败降级
│       │   │   └── ReminderService.ets   # reminderAgentManager 发布/取消提醒
│       │   ├── components/
│       │   │   ├── EventCard.ets         # 单个光照时刻卡片
│       │   │   ├── DayTimeline.ets       # 一天时刻表时间轴
│       │   │   ├── SunPathCanvas.ets     # 太阳轨迹 Canvas
│       │   │   ├── CityPicker.ets        # 城市搜索底部弹层
│       │   │   ├── CompassDial.ets       # 方位角罗盘
│       │   │   └── KnowledgeCard.ets     # 可展开知识卡片
│       │   └── pages/
│       │       ├── Index.ets
│       │       ├── ForecastPage.ets
│       │       ├── SunPathPage.ets
│       │       ├── LocationsPage.ets
│       │       ├── RemindPage.ets
│       │       └── KnowledgePage.ets
│       └── resources/base/{element,media,profile}
├── hvigor/hvigor-config.json5
├── build-profile.json5
├── oh-package.json5
├── privacy_statement.json
└── README.md
```

---

## 四、太阳位置算法

`core/SolarCalculator.ets` 自包含实现 NOAA / SunCalc 经典低精度展开式，可完全离线运行：

1. 时间 → 儒略日 → 太阳平近点角 → 黄经；
2. 由黄赤交角求太阳赤纬 δ 与赤经，结合恒星时得到时角；
3. 以当日太阳过中天时刻（含时差方程修正）为基准，按高度角阈值求升/落时刻：
   `H = acos((sin h − sin φ·sin δ) / (cos φ·cos δ))`
4. 逐事件回代求太阳方位角与高度角。

### 事件阈值（本应用约定）

| 事件 | 太阳高度角 | 说明 |
| --- | --- | --- |
| 日出 / 日落 | **-0.833°** | 含大气折射与太阳视半径 |
| 民用晨昏蒙影 | **-6°** | 蓝调时刻的外边界 |
| 蓝调时刻 | **-6° ~ -4°** | 晨光蓝调、暮光蓝调 |
| 黄金时刻 | **-4° ~ +6°** | 晨光黄金、暮光黄金 |
| 航海 / 天文蒙影 | -12° / -18° | 知识页说明用 |

- `SolarDay` 中所有时间统一为**所选地点当地标准时**的“当天分钟数”（0–1439）；
- 高纬度极昼/极夜：事件返回 `null`，UI 显示“极昼/极夜”；
- 高纬冬季太阳进入黄金区间但达不到 +6° 时，以正午作为黄金窗口转折点；
- 每个内置城市带标准时区偏移（分钟），自定义坐标按经度估算时区。

**精度验证（2026-12-06，北京）**：日出 07:22、日落 16:51、太阳正午 12:07，与权威数据一致。

---

## 五、内置城市库

`core/CityLibrary.ets` 内置 **82 座城市**：

- 全国主要城市：北京、上海、广州、深圳、杭州、成都、重庆、武汉、西安、拉萨、乌鲁木齐、喀什、哈尔滨、香港、澳门、台北等；
- 摄影目的地：敦煌、张家界、黄山、青海湖、呼伦贝尔、稻城亚丁等；
- 世界城市：东京、首尔、新加坡、曼谷、迪拜、伦敦、巴黎、纽约、旧金山、悉尼、奥克兰、开普敦等；
- 极地城市：雷克雅未克、特罗姆瑟、朗伊尔城（可体验极昼/极夜）。

支持按城市名/地区搜索、按经纬度反查最近城市、由经度估算时区。

---

## 六、权限与隐私

`entry/src/main/module.json5` 仅声明以下三项权限：

| 权限 | 用途 |
| --- | --- |
| `ohos.permission.APPROXIMATELY_LOCATION` | 模糊定位（动态申请） |
| `ohos.permission.LOCATION` | 精确定位（动态申请，可拒绝） |
| `ohos.permission.PUBLISH_AGENT_REMINDER` | 发布本地拍摄提醒 |

- 不申请 `INTERNET`，应用完全离线；
- 拒绝定位或定位失败时自动降级为默认城市**北京**；
- 位置、收藏与设置仅保存在本机 Preferences，不上传；
- 详见 `privacy_statement.json`。

> 注：规范文档中写作 `APPROXIMATE_LOCATION`，系统实际权限名为
> `ohos.permission.APPROXIMATELY_LOCATION`，代码按真实权限名声明。

---

## 七、构建与运行

1. 使用 **DevEco Studio 5.0+**（HarmonyOS SDK API 12）打开项目根目录；
2. 等待 `ohpm` 同步（本项目无第三方依赖）；
3. 连接真机或模拟器，选择 `entry` 模块运行；
4. 命令行构建：

```bash
hvigorw assembleHap --mode module -p product=default
```

> 提醒功能依赖系统提醒代理，建议在真机上验证；模拟器的定位/提醒能力可能受限。

---

## 八、实现约定与限制

- **纯 V1 装饰器**，未使用 `@ComponentV2/@ObservedV2/@Param/@Local` 等 V2 能力；
- **统一 `@ohos.*` import 风格**；
- Canvas 采用 `CanvasRenderingContext2D` + `onReady` + `onAreaChange` 重绘；
- 时区按城市标准时区计算，**不含夏令时数据库**（少数欧美城市夏令时期间可能偏差 1 小时）；
- 仅做天文光照计算，**不含实时天气/云量**；
- 每次只维护最近一次提醒，重新保存会取消旧提醒。

---

## 九、统计

- 工程文件：**41 个**（不含 `.mc` 规范文档；含配置、资源图标、隐私声明与文档）
- ArkTS 源码：**22 个 `.ets` 文件，约 5000 行**
- 页面：6（Index 内含今日与“更多”，另有预报/轨迹/地点/提醒/知识 5 个页面文件）
- 组件：6（EventCard / DayTimeline / SunPathCanvas / CityPicker / CompassDial / KnowledgeCard）
- 核心算法：3 个模块（SolarCalculator / SolarTimeEngine / CityLibrary）
- 内置城市：**82**
