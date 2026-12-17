# HarmonyOffer 求职投递管家

基于 HarmonyOS NEXT（API 12，compatibleSdkVersion 5.0.0(12)）的求职投递全流程管理应用。岗位、面试、Offer、简历、准备任务一站式管理，数据全程本地存储，离线可用。

## 功能特性

- **投递漏斗概览**：8 阶段（收藏 → 已投递 → 笔试 → 初面 → 复面 → 终面 → Offer → 已关闭）投递漏斗可视化，阶段统计一目了然
- **岗位管理**：公司、职位、城市、薪资范围、来源、优先级、投递日期全维度记录，支持阶段流转与流转日志
- **面试管理**：面试轮次、时间、形式、面试官、评分与复盘，面试倒计时与当天通知提醒
- **Offer 对比**：年包折算（月薪 × 薪数 + 年终奖 + 股票年化）、生活成本系数折算实际购买力、成长/稳定评分、答复截止提醒
- **简历版本管理**：多版本简历要点记录与更新日期追踪
- **准备任务**：按岗位或通用任务管理待办清单与截止日
- **数据可视化**：Canvas 投递漏斗图、Offer 年包堆叠对比图
- **隐私优先**：无网络权限、无第三方 SDK、无数据上传，所有数据仅存设备本地沙箱，卸载即清除

## 架构说明

- **技术栈**：ArkTS V1 装饰器（@Component + @State/@Prop/@Link/@StorageProp/@StorageLink）+ `@ohos.*` 风格 import
- **模型**：Stage 模型，EntryAbility 承载主 UI，EntryBackupAbility 提供备份能力
- **页面结构**：单页面（pages/Index）5 Tab 容器 —— 概览 / 岗位 / 面试 / Offer / 我的，通过 `@Link @Watch('onRefresh') refreshTick` 实现跨 Tab 刷新
- **分层**：View → DAO → DbHelper.getStore()，View 不直接写 SQL
  - `model/`：数据模型与枚举
  - `util/`：纯函数工具（日期、金额、文本）
  - `service/`：Settings（preferences）、NotifyService（本地通知）
  - `db/`：DbHelper + 六个 DAO
  - `components/`：可复用 UI 组件与 Canvas 图表
  - `views/`：5 个 Tab 视图
- **存储**：关系型数据库 RDB（库名 `offer.db`，SecurityLevel.S1），六表：job / interview / offer / resume / stage_log / task
- **配置**：`preferences`（"offer_settings"）保存提醒时长、默认薪数、生活成本系数等设置
- **权限**：`requestPermissions` 为空数组，本应用仅本地存储 + 本地通知，通知无需声明权限

## 目录结构

```
HarmonyOffer/
├── AppScope/
│   ├── app.json5
│   └── resources/base/
│       ├── element/string.json
│       └── media/app_icon.png
├── build-profile.json5
├── oh-package.json5
├── hvigorfile.ts
├── hvigor/hvigor-config.json5
├── README.md
└── entry/
    ├── build-profile.json5
    ├── oh-package.json5
    ├── hvigorfile.ts
    └── src/main/
        ├── module.json5
        ├── ets/
        │   ├── entryability/EntryAbility.ets
        │   ├── entrybackupability/EntryBackupAbility.ets
        │   ├── model/          Enums / Job / Interview / Offer / Resume / StageLog / Task
        │   ├── util/           DateUtil / MoneyUtil / TextUtil
        │   ├── service/        Settings / NotifyService
        │   ├── db/             DbHelper + JobDao / InterviewDao / OfferDao / ResumeDao / StageLogDao / TaskDao
        │   ├── components/     StatCard / EmptyState / TagChip / ProgressBar / FunnelChart / OfferBarChart / JobCard
        │   ├── views/          OverviewView / JobView / InterviewView / OfferView / ProfileView
        │   └── pages/Index.ets (5 Tab 容器)
        └── resources/
            ├── base/element/{string,color,float}.json
            ├── base/media/app_icon.png
            ├── base/profile/main_pages.json
            └── rawfile/privacy_statement.json
```

## 构建方式

1. 安装 **DevEco Studio 5.0** 及以上版本，并配置 HarmonyOS NEXT API 12 SDK
2. 使用 DevEco Studio 打开项目根目录（File → Open），等待 hvigor 同步完成
3. 配置签名：File → Project Structure → Signing Configs → 勾选 Automatically generate signature
4. 构建 HAP：
   - 菜单 **Build → Build Hap(s)/APP(s) → Build Hap(s)**
   - 或命令行：`hvigorw assembleHap --mode module -p product=default -p buildMode=debug`
5. 运行：连接真机或启动模拟器，点击 **Run 'entry'** 安装启动

> 本应用无需任何系统权限，构建后可直接在手机 / 平板设备上离线运行。

## 隐私声明

详见 `entry/src/main/resources/rawfile/privacy_statement.json`：所有数据仅存储于设备本地沙箱 RDB，不上传服务器，无第三方 SDK，无网络请求，无权限采集，卸载即清除。
