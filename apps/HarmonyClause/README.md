# HarmonyClause

HarmonyClause 是一款面向劳动权益维护场景的 HarmonyOS 应用：**劳动权益计算器 + 仲裁举证管理**。帮助用户估算经济补偿、加班费、未休年假工资，并用案件、诉求、证据、时间线四类清单系统整理仲裁材料。

> 计算结果与法条摘编仅供参考，不构成法律意见。

## 功能特性

- **三类计算器**
  - 经济补偿金：按真实日历分解工作年限，支持 N / 2N 系数、三倍社平封顶、12 年封顶、代通知金、个税免征判断
  - 加班费：工作日 ×1.5、休息日 ×2.0、法定节假日 ×3.0，按 21.75 月计薪天数折算
  - 未休年假：按累计工作年限确定 5/10/15 天应享额度，支持当年度折算与未休工资（300%）/ 额外 200% 拆分
- **案件管理**：案件（离职补偿 / 欠薪 / 加班费 / 工伤 / 其他）新增、编辑、状态流转、级联删除
- **诉求清单**：按类别记录主张金额与依据说明
- **举证清单**：证据模板一键添加，勾选取得状态，实时统计完成率
- **时间线**：按日期记录协商、通知、申请、开庭等关键事件
- **法条速查**：12 条常用劳动法条精简摘编（非法律意见）
- **计算历史**：每次计算自动留痕，可回看输入输出、可删除

## 架构说明

- **技术栈**：ArkTS Stage 模型，API 12（compatibleSdkVersion 5.0.0(12)），runtimeOS HarmonyOS
- **装饰器**：统一 V1 体系（@Component + @State / @Prop / @Link / @StorageProp / @StorageLink / @Watch / @BuilderParam）
- **持久化**：relationalStore RDB，数据库 `clause.db`（SecurityLevel.S1），5 张表：
  - `labor_case` 案件
  - `claim` 诉求
  - `evidence` 举证
  - `timeline` 时间线
  - `calc_record` 计算历史
- **跨页刷新**：写操作后 `AppStorage.setOrCreate("clause_refresh", DateUtil.nowTs())`，Index 通过 `@StorageLink("clause_refresh") @Watch(...)` 向各 Tab 视图分发 `refreshTick` 刷新
- **计算引擎**：`util/LaborCalc.ets` 纯函数实现，与界面解耦，可独立校验
- **权限**：零权限，`module.json5` 不声明任何 `requestPermissions`

## 目录结构

```
HarmonyClause/
├── AppScope/
│   ├── app.json5
│   └── resources/base/{element,media}
├── entry/
│   ├── build-profile.json5
│   ├── hvigorfile.ts
│   ├── oh-package.json5
│   └── src/main/
│       ├── module.json5
│       ├── ets/
│       │   ├── entryability/EntryAbility.ets
│       │   ├── model/       数据模型
│       │   ├── util/        DateUtil / NumUtil / LaborCalc
│       │   ├── data/        Options / Laws / EvidenceTpl
│       │   ├── db/          DbUtil 与各 DAO
│       │   ├── service/     CaseService
│       │   ├── components/  通用组件
│       │   ├── views/       三个 Tab 视图
│       │   └── pages/       Index 等 8 个页面
│       └── resources/
│           ├── base/{element,media,profile}
│           └── rawfile/privacy_statement.json
├── hvigor/hvigor-config.json5
├── build-profile.json5
├── oh-package.json5
├── hvigorfile.ts
└── README.md
```

## 构建方式

1. 使用 DevEco Studio（API 12 / HarmonyOS 5.0.0 SDK）打开项目根目录
2. 等待 ohpm 依赖同步完成
3. 连接真机或启动模拟器，选择 `entry` 模块点击 Run
4. 或命令行构建：`hvigorw assembleHap --mode module -p product=default`

## 隐私说明

- 所有案件、诉求、证据、时间线与计算记录**仅保存在本机沙箱 RDB（clause.db）与内存**
- **不联网、不上传、无账号、无第三方 SDK**，不采集设备信息与位置
- 不申请任何系统权限
- 应用内可随时删除案件（级联删除关联数据）；**卸载即清除**全部本地数据
- 完整隐私声明见 `entry/src/main/resources/rawfile/privacy_statement.json`

## 免责声明

本应用提供的计算结果与法条摘编仅供参考，不构成法律意见，也不承诺任何裁决结果。法条内容为要点摘编，可能存在简化或滞后；具体权利义务请以现行法律法规为准，并咨询专业法律人士。

法条摘编，非法律意见。
