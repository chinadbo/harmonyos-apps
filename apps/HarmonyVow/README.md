# HarmonyVow 婚礼筹备管家

HarmonyVow 是一款面向 HarmonyOS 的婚礼筹备管家应用。全部功能离线运行，数据只保存在本机，不联网、不上传、不收集隐私，安装即用，卸载即清除。

- 包名：`com.chinadbo.harmonyvow`
- 版本：`1.0.0`
- 开发语言：ArkTS（声明式 UI，V1 装饰器体系）
- 运行形态：单 `@Entry` + `Tabs` 五页签，弹窗统一使用 `@CustomDialog`

## 功能列表（5 个模块）

### 1. 概览 Overview
- 婚礼倒计时（D-Day 天数、日期、星期），婚期与总预算可随时设置
- 筹备完成度环形进度（Canvas 绘制）
- 宾客 RSVP 统计（已确认 / 待定 / 缺席 / 总数 / 份子钱）
- 预算总览（预算、已花、剩余、使用比例与进度条）
- 下一步待办（取前 3 项未完成任务）与快捷入口跳转

### 2. 宾客 Guest
- 宾客增删改查（姓名、所属方、关系、RSVP、同行人数、份子钱、电话、备注）
- 按所属方（男方 / 女方 / 双方）与 RSVP 状态多条件筛选
- 按姓名 / 关系 / 电话 / 备注关键词搜索
- 顶部汇总总人数、已确认、待定、份子钱合计

### 3. 预算 Budget
- 设置总预算，并按预设比例自动回填空白计划项
- 分项管理计划金额、实际金额、付款状态与供应商
- 分类占比环形图（Canvas 多段占比）
- 计划 / 实际 / 差额展示，超支高亮并触发本地超支提醒
- 分类进度条与付款状态切换

### 4. 任务 Task
- 首次启动自动写入 D-180 / D-90 / D-30 / D-7 / D-Day 五阶段任务模板
- 分阶段折叠展示，勾选完成、总进度条
- 支持新增自定义任务（标题、阶段、截止日期、备注）与删除

### 5. 座位 Seat
- 桌位增删查：桌名、座位数、桌位类型（主桌 / 亲友 / 同事 / 同学）
- 桌位卡片显示已入座 / 容量与迷你进度条，满员高亮
- 未入座宾客拖动入座（PanGesture，拖动到桌位即安排）
- 长按宾客弹出「选择桌位」菜单作为拖拽的降级方案
- 桌位详情弹窗可查看成员、移出成员或删除桌位

## 技术栈

| 能力 | 使用方式 |
| --- | --- |
| 开发语言 / UI | ArkTS 声明式 UI，V1 装饰器（`@Component` / `@State` / `@Prop` / `@Link` / `@StorageLink` / `@Builder` / `@CustomDialog`） |
| 本地数据库 | `@ohos.data.relationalStore`（RDB），建表与 CRUD 封装在 `db/` |
| 本地偏好 | `@ohos.data.preferences`（婚期、总预算、姓名、初始化标记） |
| 图形绘制 | Canvas（环形完成度、分类占比环形图） |
| 手势拖拽 | `PanGesture` + `LongPressGesture`（座位拖拽与降级选择） |
| 本地通知 | `@ohos.notificationManager`（预算超支提醒，无需权限） |
| 提示反馈 | `@ohos.promptAction` + `AlertDialog` |

所有系统能力统一使用 `@ohos.*` 导入风格，未使用 `@kit.*`，全工程仅 V1 装饰器，无 V1 / V2 混用。

## 工程结构

```text
HarmonyVow/
├── AppScope/
│   ├── app.json5
│   └── resources/base/element/string.json
├── entry/
│   ├── build-profile.json5
│   ├── hvigorfile.ts
│   ├── oh-package.json5
│   └── src/main/
│       ├── module.json5
│       ├── ets/
│       │   ├── entryability/
│       │   │   └── EntryAbility.ets
│       │   ├── pages/
│       │   │   └── Index.ets                 # 唯一 @Entry，Tabs 容器
│       │   ├── views/
│       │   │   ├── OverviewView.ets          # 概览
│       │   │   ├── GuestView.ets             # 宾客
│       │   │   ├── BudgetView.ets            # 预算
│       │   │   ├── TaskView.ets              # 任务
│       │   │   └── SeatView.ets              # 座位
│       │   ├── components/
│       │   │   ├── RingProgress.ets          # 环形完成度（Canvas）
│       │   │   ├── BudgetRing.ets            # 分类占比环（Canvas）
│       │   │   └── EmptyState.ets            # 空状态
│       │   ├── model/
│       │   │   ├── Guest.ets
│       │   │   ├── BudgetItem.ets
│       │   │   ├── PrepTask.ets
│       │   │   ├── SeatTable.ets
│       │   │   └── Enums.ets
│       │   ├── db/
│       │   │   ├── DbHelper.ets
│       │   │   ├── GuestDao.ets
│       │   │   ├── BudgetDao.ets
│       │   │   ├── TaskDao.ets
│       │   │   └── TableDao.ets
│       │   ├── util/
│       │   │   ├── DateUtil.ets
│       │   │   └── MoneyUtil.ets
│       │   ├── service/
│       │   │   ├── Store.ets                 # Preferences 封装
│       │   │   └── NotifyService.ets         # 本地通知封装
│       │   └── data/
│       │       ├── TaskTemplate.ets          # 任务模板
│       │       └── BudgetPreset.ets          # 预算预设
│       └── resources/
│           └── base/
│               ├── element/                  # string / color / float
│               ├── media/app_icon.png
│               └── profile/main_pages.json
├── build-profile.json5
├── hvigorfile.ts
├── oh-package.json5
├── privacy_statement.json
└── README.md
```

## 数据存储

- RDB（`harmonyvow.db`）：`guest` 宾客表、`budget_item` 预算表、`prep_task` 任务表、`seat_table` 桌位表、`app_setting` 设置表
- Preferences（`vow_store`）：婚礼日期、总预算、新郎 / 新娘姓名、场地、任务初始化标记
- 首次启动自动写入任务模板与预算预设；后续启动从本地读取
- 全部数据位于应用沙箱，无网络传输，卸载应用即被系统清除

## 构建步骤

1. 使用 DevEco Studio（支持 HarmonyOS 5.0.0 / API 12 及以上的版本）打开本项目根目录 `HarmonyVow/`
2. 等待自动 Sync（Hvigor 同步与依赖解析）完成；首次 Sync 会下载构建工具与依赖
3. 在 `File > Project Structure > Signing Configs` 中勾选自动签名，或配置已有签名
4. 连接真机或启动模拟器，选择 `entry` 模块，点击 Run 运行
5. Release 构建：`Build > Build Hap(s)/APP(s) > Build Hap(s)`，产物位于 `entry/build/default/outputs/` 下

> 环境要求：DevEco Studio + HarmonyOS SDK（API 12 / 5.0.0），工程使用 Stage 模型与 ArkTS 声明式 UI。

## 权限说明

- `module.json5` 中 `requestPermissions` 为空数组，**未申请任何敏感权限**
- 无定位、无相机、无麦克风、无通讯录、无存储读写、无网络权限
- 本地通知由系统 `notificationManager` 发布，属于本地提醒，无需声明额外权限
- 全部功能离线可用

## 隐私

本应用完全离线：数据仅本地存储（RDB + Preferences），不收集、不上传、不共享，无网络请求，无第三方 SDK，卸载即清除。详见根目录 `privacy_statement.json`。

## 版本与包名

- 包名：`com.chinadbo.harmonyvow`
- 版本：`1.0.0`（versionCode `1000000`）
- 厂商：`chinadbo`
