# HarmonyChore 家务管家

一款完全离线运行的 HarmonyOS 家庭家务分工应用：按成员轮值自动排班，支持打卡、跳过、换人、补卡、免值、预置家务一键导入、统计图表与历史时间线，并在设定时间推送本地家务提醒。

## 功能说明

| Tab | 页面 | 主要能力 |
| --- | --- | --- |
| 今日 | `TodayView` | 查看当天按轮值算法生成的家务待办；打卡（写入 `chore_log` 并触发震动反馈）、跳过（填写原因，可撤销）、换人（手动指定成员，覆盖轮值结果）；切换日期进入「补卡模式」补记过去日期的打卡；右上角铃铛可设置每日提醒开关与时间（默认 19:00）并发送测试提醒 |
| 排班 | `WeekView` | 成员 × 日期的一周排班矩阵预览，支持切换周次；点击格子查看当天分配的家务详情与状态，对待完成项可一键换人 |
| 家务 | `ChoreView` | 按分类分组展示家务库；一键导入 26 项预置家务；自定义新增/编辑/删除家务；启停开关；支持每天、每周 N 次、每月 N 次、自定义每 N 天等频率 |
| 成员 | `MemberView` | 家庭成员增删改（昵称、头像颜色）；免值/值班开关（免值成员不参与轮值指派）；累计完成次数与连续打卡天数展示；完成总榜排名 |
| 统计 | `StatsView` | 累计完成 / 近 7 天完成 / 家庭成员三张概览卡片；成员完成榜柱状图；家务类别分布环形图 + 图例；近 30 天完成趋势折线图；历史时间线（打卡与跳过记录），支持撤销最近一次打卡 |

## 轮值算法（运行时计算，不落库）

排班结果不会持久化到数据库，而是在每次展示时实时计算（`service/Scheduler.ets`）：

- **到期判断 `dueChores(dateStr)`**
  - 每天（`daily`）：每天生成 `times` 个时段；
  - 每周（`weekly`）：以周一为起点，步长 `ceil(7 / times)`，均匀分散到一周内；
  - 每月（`monthly`）/ 自定义（`custom`）：以家务创建日期 `created_at` 为周期起点，周期长度分别为 30 天 / `per_days` 天，周期内按 `ceil(周期 / times)` 均匀分散。
- **指派 `pickAssignee(choreId, dateStr, excludeIds)`**
  - 仅从在值（未免值）成员中选择；
  - 统计近 30 天该成员完成该家务的次数，优先选择次数最少者；
  - 排除当天已被指派同一家务的成员；
  - 次数相同时按 `(choreId + 日期序号) % 候选人数` 轮转，实现按 id 轮换的公平分配。
- **手动换人**：`Scheduler.setOverride` 将覆盖记录保存到 Preferences（`chore_settings`），计算排班时优先采用覆盖人，且覆盖人必须为在值成员；不修改数据库。
- **打卡**：只有打卡/跳过动作才会写入 `chore_log` 表；同一天同一家务的多个时段按已完成日志数依次标记完成，跳过日志会将其余时段标记为已跳过。

## 技术架构

- **开发框架**：HarmonyOS Stage 模型，ArkTS（API 12 / 5.0.0），V1 状态装饰器（`@Component` / `@State` / `@Prop` / `@Link` / `@Watch`）。
- **数据存储**：`@ohos.data.relationalStore`（RDB，数据库 `harmonychore.db`），全部 SQL 参数化。
  - `member`（id, name, color, active, created_at）
  - `chore`（id, title, icon, frequency, times, per_days, category, active, created_at）
  - `chore_log`（id, chore_id, member_id, done_at, date_str, skipped, reason）
  - 索引：`idx_log_date(date_str)`、`idx_log_member(member_id)`
- **首选项**：`@ohos.data.preferences`，存储提醒开关、提醒时间、最近提醒日期、换人覆盖表（`chore_settings`）。
- **通知**：`@ohos.notificationManager` 发布基础文本通知（固定提醒 id 1001）；应用启动与回到前台时检查是否到达提醒时间且当天未提醒。
- **震动**：`@ohos.vibrator` 预置振动 `haptic.clock.timer`。
- **图表**：`Canvas` + `CanvasRenderingContext2D` 手绘柱状图、环形图、折线图（`onReady` 后绘制，`clearRect` 清屏重绘）。
- **日期处理**：所有日期字符串统一由 `util/DateUtil.ets` 基于本地时间生成，不使用 UTC 日期方法。

## 目录结构

```
HarmonyChore/
├── AppScope/
│   ├── app.json5
│   └── resources/base/
│       ├── element/string.json
│       └── media/app_icon.png
├── entry/
│   ├── build-profile.json5
│   ├── hvigorfile.ts
│   ├── oh-package.json5
│   └── src/main/
│       ├── module.json5
│       ├── ets/
│       │   ├── entryability/EntryAbility.ets
│       │   ├── pages/Index.ets              # 5 Tab 容器
│       │   ├── model/                       # Member, Chore, ChoreLog, DutyTask
│       │   ├── db/                          # DbUtil, MemberDao, ChoreDao, ChoreLogDao
│       │   ├── service/                     # Scheduler, RemindService
│       │   ├── util/                        # DateUtil, IdGen
│       │   ├── data/PresetChores.ets        # 26 项预置家务
│       │   ├── components/                  # MemberAvatar, TaskCard, EmptyView, StatBar, StatRing, TrendLine
│       │   └── views/                       # TodayView, WeekView, ChoreView, MemberView, StatsView
│       └── resources/
│           ├── base/element/{string,color}.json
│           ├── base/media/app_icon.png
│           ├── base/profile/main_pages.json
│           └── rawfile/privacy_statement.json
├── build-profile.json5
├── hvigorfile.ts
├── oh-package.json5
├── privacy_statement.json
└── README.md
```

## 构建与运行

1. 使用 DevEco Studio 5.0+ 打开本目录（`compatibleSdkVersion` 为 `5.0.0(12)`）。
2. 等待依赖同步完成后，选择 `entry` 模块并点击 Run，或执行 `hvigorw assembleHap` 构建 HAP。
3. 首次启动时自动建表，并在家务库为空时自动导入 26 项预置家务；成员表默认为空，请先在「成员」页添加家庭成员后回到「今日」页开始打卡。

## 权限与隐私

- `module.json5` 仅申请 `ohos.permission.VIBRATE`（振动），用于打卡成功时的触觉反馈。
- 应用不申请联网权限，全部数据仅保存在设备本地 RDB 与 Preferences 中，不收集、不上传任何个人信息。
- 完整隐私声明见根目录 `privacy_statement.json`（`entry/src/main/resources/rawfile/` 中保留副本）。
