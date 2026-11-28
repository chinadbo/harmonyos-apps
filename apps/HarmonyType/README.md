# HarmonyType

HarmonyType 是一个基于 HarmonyOS（API 12，ArkTS / Stage 模型）的本地打字速度训练 App。提供分级英文词库与中文拼音短句测试、8 节键位盲打课程、错键分析、历史成绩趋势与每日目标提醒。

应用完全离线运行：不申请网络、位置、媒体权限，所有数据仅保存在设备本地。

## 功能

### 1. 打字测试（TypingTestPage）
- 模式：英文（5 级词库 + 名著段落）与中文（拼音对照短句，使用系统拼音输入法）。
- 难度：1~5 级（中文对应 1~3 句）。
- 时限：60 秒 / 120 秒 / 不限时。
- 宽容模式：开启后打错的字符自动前进，关闭时错误字符标红且不前进。
- 实时逐字着色、虚拟键盘联动高亮、实时 WPM / 准确率 / 倒计时。
- 结束后展示 WPM、KPM、准确率、用时与正确字符数，并写入历史。

### 2. 键位课程（LessonPage）
8 节渐进式课程：基准键位 → 上排 → 下排 → 数字 → 标点 → 字母综合 → 数字符号 → 全键位挑战。课程练习时虚拟键盘高亮目标键，并展示手指分区指引；完成后记录最佳 WPM / 准确率。

### 3. 错键分析
每次测试累计每个目标键的命中与错误次数，统计页输出错误率最高的键位 Top 10，用于针对性补强。

### 4. 统计历史（StatsPage）
- Canvas 自绘双折线趋势图（WPM / 准确率），无第三方图表依赖。
- 总体汇总：总记录、最高 / 平均 WPM、平均准确率、累计字符。
- 最近 50 次测试记录列表。

### 5. 每日目标（Index / SettingsPage）
可设置每日练习次数与时长目标，首页展示完成进度、连续练习天数与今日数据。开启每日提醒后，到点打开 App 会收到本地通知（notificationManager，运行时引导授权）。

## 数据模型（RDB 三表）

| 表 | 字段 | 说明 |
|----|------|------|
| `test_record` | id, ts, mode, difficulty, wpm, kpm, accuracy, duration_ms, char_total, char_correct | 每次测试记录 |
| `key_stat` | key_char (PK), hit_count, err_count, last_ts | 每键累计命中 / 错误 |
| `lesson_progress` | lesson_id (PK), completed, best_wpm, best_accuracy, updated_at | 课程最佳成绩 |

Preferences（`harmony_type_pref`）保存每日目标、提醒开关与时间、声音开关、连续练习天数、最近通知日期。

## 页面与组件

页面（5）：`Index`、`TypingTestPage`、`LessonPage`、`StatsPage`、`SettingsPage`，登记于 `entry/src/main/resources/base/profile/main_pages.json`。

组件（6）：
- `VirtualKeyboard`：65 键虚拟键盘，5 行布局，目标键高亮，8 色手指分区。
- `TypingArea`：逐字着色文本区，支持拼音行与光标下划线。
- `ResultCard`：测试结果卡片。
- `TrendChart`：Canvas 双折线趋势图。
- `WeakKeysCard`：弱点键位 Top 10 卡片。
- `KeyFingerGuide`：八指分区指引。

## 架构

```
entry/src/main/ets/
├── entryability/EntryAbility.ets     # 启动、窗口、每日提醒检查
├── model/
│   ├── TestRecord.ets                # 测试记录实体与格式化
│   ├── KeyStat.ets                   # 键位统计 / 弱点键实体
│   └── Database.ets                  # RDB 单例与三表 CRUD
├── data/
│   ├── EnglishWords.ets              # 英文 5 级词库 + 名著段落
│   └── ChineseSentences.ets          # 中文拼音对照短句
├── service/
│   ├── TestEngine.ets                # 逐字判定 / 计时 / WPM / KPM
│   ├── StatsService.ets              # 错键统计与历史聚合
│   ├── GoalService.ets               # Preferences 偏好与连续天数
│   └── NotifyService.ets             # 本地通知
├── components/                       # 6 个自定义组件
└── pages/                            # 5 个页面
```

技术要点：
- 全量 V1 装饰器（`@Component` + `@State/@Prop/@StorageProp/@Watch/@Builder`），不使用 V2。
- 全部使用 `@ohos.*` 风格 import（`@ohos.data.relationalStore`、`@ohos.data.preferences`、`@ohos.notificationManager`、`@ohos.promptAction`、`@ohos.router`）。
- 输入双通道：`TextInput`（系统 / 外接键盘，含中文输入法）+ 可点击虚拟键盘，两者共用 `TestEngine` 判定。
- WPM =（正确字符数 / 5）/ 用时分钟；KPM = 正确键数 / 分钟。
- 词库以 ETS 常量导出，无运行时 JSON 解析。

## 权限

- manifest 未声明任何权限（无网络、无位置、无媒体）。
- 每日提醒使用 `notificationManager` 本地通知，仅在用户主动开启时通过 `requestEnableNotification` 运行时引导授权。

## 构建

环境：DevEco Studio 5.0+，HarmonyOS SDK API 12（compatibleSdkVersion `5.0.0(12)`）。

推荐直接用 DevEco Studio 打开工程根目录，等待 ohpm 同步后点击 Run。命令行环境若已安装 hvigor，可执行：

```bash
hvigorw assembleHap --mode module -p product=default -p buildMode=debug
```

首次运行建议在设置页配置每日目标，并在需要提醒时开启系统通知。

## 隐私

见根目录 `privacy_statement.json`：应用不采集、不上传任何个人数据，本地数据可在设置页一键清除。
