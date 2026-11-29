# HarmonyPulse

HarmonyPulse 是一款面向高血压、糖尿病等慢病人群及家庭健康管理者的**血压 / 血糖 / 体重**日常测量记录应用。应用完全离线运行，数据仅保存在本机，零三方依赖，清单零权限。

## 功能特性

1. **首页仪表盘**
   - 最近一次血压读数卡片，按 AHA 标准自动分级着色（正常 / 升高 / 1 期 / 2 期 / 危机）
   - 今日血压 / 血糖 / 体重记录条数统计
   - 连续记录天数（streak）与近 7 天血压分级分布
2. **记录录入**
   - 血压：收缩压、舒张压、心率，录入时实时预览分级
   - 血糖：数值 + 7 类测量时点（空腹 / 早餐后 / 午餐前 / 午餐后 / 晚餐前 / 晚餐后 / 睡前），显示参考范围判断
   - 体重：支持 kg / lb 单位，保存时统一换算为 kg 存储
   - 三类记录均支持自定义测量日期、时间与备注
3. **趋势图表**
   - Canvas 2D 折线图（网格、坐标轴、渐变填充、数据点），血压为双序列（收缩压 / 舒张压）
   - 周期切换：近 7 天 / 近 30 天
   - 均值 / 最高 / 最低 / 达标率（血压、血糖）或记录数（体重）
4. **历史列表**
   - 按类型筛选，按日期分组（今天 / 昨天 / 具体日期）
   - 左滑删除，删除前二次确认
5. **提醒与设置**
   - 每日固定时间测量提醒（LastNotifyDate 去重，同一自然日仅提醒一次）
   - 通知权限运行时引导，清单不声明任何权限
   - 体重单位切换、复制就诊汇总到剪贴板、清空全部数据（二次确认）
   - 隐私声明展示

## 技术栈

- HarmonyOS 5.0（API 12）、ArkTS、Stage 模型
- **V1 装饰器体系**：`@Component` / `@State` / `@Prop` / `@Link` / `@StorageProp` / `@Watch`
- 系统模块统一 `@ohos.*` 导入，**零三方依赖**
- 存储：`@ohos.data.relationalStore`（RDB，三表）+ `@ohos.data.preferences`（设置项）
- 通知：`@ohos.notificationManager`（运行时授权，无清单权限）
- 剪贴板：`@ohos.pasteboard`

## 目录结构

```
HarmonyPulse/
├── AppScope/
│   ├── app.json5
│   └── resources/base/{element/string.json, media/app_icon.png}
├── entry/
│   ├── src/main/
│   │   ├── module.json5
│   │   ├── ets/
│   │   │   ├── entryability/EntryAbility.ets   # 启动初始化 RDB + onForeground 提醒检查
│   │   │   ├── common/{Theme.ets, DateUtil.ets}
│   │   │   ├── model/{Database.ets, BpRecord.ets, SugarRecord.ets, WeightRecord.ets}
│   │   │   ├── service/{BpService, SugarService, WeightService, BpGrader,
│   │   │   │            TrendService, RemindService, ExportService}.ets
│   │   │   ├── components/{ReadingCard, LineChart, RecordInput,
│   │   │   │               SegmentBar, StatTile, EmptyHint}.ets
│   │   │   └── pages/{Index, BpRecordPage, SugarRecordPage, WeightRecordPage, SettingsPage}.ets
│   │   └── resources/base/{element, media, profile/main_pages.json}
│   ├── build-profile.json5
│   ├── hvigorfile.ts
│   └── oh-package.json5
├── build-profile.json5
├── hvigorfile.ts
├── oh-package.json5
├── privacy_statement.json
└── README.md
```

## 数据模型（RDB：`harmony_pulse.db`）

```sql
CREATE TABLE IF NOT EXISTS bp_records (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  systolic INTEGER NOT NULL, diastolic INTEGER NOT NULL, heart_rate INTEGER,
  measure_time INTEGER NOT NULL, note TEXT, created_at INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS sugar_records (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  value REAL NOT NULL, phase INTEGER NOT NULL DEFAULT 0,
  measure_time INTEGER NOT NULL, note TEXT, created_at INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS weight_records (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  value REAL NOT NULL, measure_time INTEGER NOT NULL, note TEXT, created_at INTEGER NOT NULL
);
```

- `Database` 为 RDB 单例，`initPromise` 防并发初始化，初始化失败会复位以允许重试
- **全部动态 SQL 使用 `?` 占位 + args 数组**，禁止拼接用户数据；DDL 使用静态常量
- Preferences 键：`reminderEnabled` / `reminderTime`（"HH:mm"）/ `lastNotifyDate` / `weightUnit`

## AHA 血压分级

| 分级 | 判据 | 颜色 |
| --- | --- | --- |
| 正常 | 收缩压 < 120 且 舒张压 < 80 | #4CAF50 |
| 升高 | 120–129 且 < 80 | #8BC34A |
| 1 期 | 130–139 或 80–89 | #FF9800 |
| 2 期 | ≥ 140 或 ≥ 90 | #F44336 |
| 危机 | > 180 或 > 120 | #B71C1C |

血糖参考（非诊断）：空腹 3.9–6.1 mmol/L，餐后 2 小时 < 7.8 mmol/L。

## 构建与运行

1. 使用 **DevEco Studio 5.0** 打开项目根目录（`HarmonyPulse/`）
2. 在 `File > Project Structure > Signing Configs` 中配置签名（或使用自动签名）
3. 选择 `entry` 模块与 API 12 设备/模拟器，点击 Run

命令行构建（需已安装 HarmonyOS SDK 与 hvigor）：

```bash
hvigorw clean assembleHap
```

关键构建配置：`compatibleSdkVersion = "5.0.0(12)"`，`bundleName = com.chinadbo.harmonypulse`。

## 权限与隐私

- `module.json5` 的 `requestPermissions` 为空数组，**零清单权限**
- 通知权限仅在用户开启每日提醒时通过 `notificationManager.requestEnableNotification` 运行时请求
- 不申请网络、定位、存储读取等任何权限；应用不联网，数据不出本机
- 详见根目录 `privacy_statement.json` 与设置页隐私声明

## 免责声明

本应用中的分级、参考范围与统计信息仅供健康管理与就医参考，**不作为医疗诊断依据**。如有异常请及时咨询专业医生。
