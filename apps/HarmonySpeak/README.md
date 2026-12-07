# HarmonySpeak · 演讲提词与口播练习

HarmonySpeak 是一款完全离线的演讲提词 / 口播练习工具：粘贴讲稿自动分句，逐句高亮滚动提词；边看边录，结束后回放自评；用时长、字数与语速数据，帮你把每一次表达练得更稳。

- **平台**：HarmonyOS（Stage 模型，ArkTS + ArkUI V1 装饰器）
- **版本**：1.0.0
- **包名**：com.harmony.speak
- **网络**：不申请任何网络权限，全部数据留在本机

## 功能

1. **稿件库**
   - 新建 / 编辑 / 删除演讲稿，支持标题、正文、备注
   - 粘贴长文自动按 `。！？；! ? ;` 与换行分句，保留标点与引号
2. **全屏提词器**
   - 逐句显示、当前句琥珀高亮，`Scroller.scrollTo` 平滑定位到视口前 1/3
   - 自动 / 手动两种模式；自动模式按句子字数 × 速度倍率推进
   - 字号 18–48 可调，滚动速度 0.5×–2.0× 档位，设置自动持久化
3. **练习录音**
   - 基于 AVRecorder 录制 m4a，文件写入应用沙箱 `filesDir/audio/`
   - 开始 / 暂停 / 继续 / 结束，计时自动扣除暂停时长
   - 结束后自动生成本场练习记录并进入详情页
4. **练习详情**
   - AVPlayer（fdSrc）回放录音，拖动进度条 seek
   - 语速仪表盘、时长、有效字数、评级与改进提示
   - 练习备注编辑、录音与记录删除
5. **统计**
   - 近 30 天练习时长 / 次数 / 平均单次 / 活跃天数 / 平均语速
   - 今日 10 分钟目标进度
   - Canvas 绘制 30 天每日时长折线图，语速环形仪表盘

## 页面

| 页面 | 文件 | 说明 |
| --- | --- | --- |
| 稿件库 | `pages/Index.ets` | Tabs：稿件库 / 练习记录 / 统计概览，新建入口 |
| 稿件编辑 | `pages/ScriptEdit.ets` | 标题 + 正文 + 备注，实时分句预览 |
| 提词器 | `pages/Teleprompter.ets` | 全屏提词、字号/速度控制、录音与计时 |
| 练习详情 | `pages/PracticeDetail.ets` | 回放、语速数据、备注编辑、删除 |
| 练习统计 | `pages/StatsPage.ets` | 近 30 天汇总 + Canvas 折线 |

五个页面均已在 `entry/src/main/resources/base/profile/main_pages.json` 登记。

## 目录结构

```
HarmonySpeak/
├── AppScope/
│   ├── app.json5                    # bundleName / 版本 / 图标与名称
│   └── resources/base/…             # 应用级 string、icon
├── entry/
│   ├── build-profile.json5
│   └── src/main/
│       ├── module.json5             # 仅声明 MICROPHONE（reason + usedScene）
│       ├── ets/
│       │   ├── entryability/EntryAbility.ets
│       │   ├── core/
│       │   │   ├── ScriptSplitter.ets     # 分句（保留标点/引号）
│       │   │   ├── SpeedAnalyzer.ets      # 有效字数、字/分、评级
│       │   │   └── FormatUtils.ets        # 时长/日期/相对时间
│       │   ├── model/
│       │   │   ├── ScriptModel.ets
│       │   │   ├── PracticeModel.ets
│       │   │   └── Constants.ets          # PrefKeys / StorageKeys / 档位
│       │   ├── store/AppStore.ets         # Preferences + AppStorage 双写
│       │   ├── service/
│       │   │   ├── AudioService.ets       # AVRecorder 录音
│       │   │   ├── PlayerService.ets      # AVPlayer fdSrc 回放
│       │   │   └── TeleprompterController.ets
│       │   ├── components/                # 6 个可复用组件
│       │   └── pages/                     # 5 个页面
│       └── resources/                     # string / color / media / profile
├── hvigorfile.ts / hvigor/                # 构建脚手架
├── build-profile.json5
├── oh-package.json5
└── privacy_statement.json
```

## 架构说明

**分层**

- `core`：纯函数工具，无 UI、无系统依赖，便于测试（分句、语速、格式化）
- `model`：`Script` / `Practice` 数据结构、JSON 解析容错与排序
- `store/AppStore`：唯一数据源。Preferences 持久化 JSON，同时同步到 AppStorage；页面用 `@StorageProp` 订阅，写操作先更新内存再落盘
- `service`：AudioService（录音）、PlayerService（回放）、TeleprompterController（滚动状态机），均与页面解耦
- `components` / `pages`：ArkUI V1 组件与页面，回调上抛，不直接操作存储文件

**数据流**

```
页面操作 → AppStore（AppStorage 更新 + Preferences 落盘）
        → @StorageProp / @Watch 触发页面刷新
```

**存储**

| 内容 | 位置 |
| --- | --- |
| 稿件 JSON | Preferences `harmonyspeak_store` → key `scripts` |
| 练习记录 JSON | 同上 → key `practices` |
| 提词器设置 | `tp_font_size` / `tp_speed` / `tp_auto_scroll` |
| 录音 | `<filesDir>/audio/<practiceId>.m4a` |

练习记录上限 500 条；删除稿件会级联删除对应练习记录，并清理录音文件。

**关键实现**

- 分句：逐字符扫描句末标点，吸收连续标点与收尾引号；英文句点不切分，避免误伤 `1.5`
- 语速：去除空白与中英文标点后的字符数 ÷ 练习时长（分钟），180–260 字/分评级为“舒适”
- 提词滚动：每个句子行按字号与估算行数给定固定高度，高度累加得到目标 `yOffset`，不使用 measure API
- 录音：`fs.openSync` 取 fd → AVRecorder `prepare({ audioSourceType, profile: { fileFormat: CFT_MPEG_4A }, url: 'fd://<fd>' })`；`stop/release` 后关闭 fd
- 回放：AVPlayer 监听 `stateChange`（initialized→prepare、prepared→可播放）、`timeUpdate` 更新进度；`stop` 后再次播放会 `reset` 回 idle 并重新挂载 fdSrc

## 权限与隐私

- 仅申请 **`ohos.permission.MICROPHONE`**（麦克风），用途为“录制口播练习音频，方便回放自评；录音仅保存在本机应用沙箱”
- `module.json5` 中带 `reason`（`$string:mic_reason`）与 `usedScene`（EntryAbility / inuse）
- 首次点击“开始录音”时运行时申请，用户拒绝不影响提词、稿件与统计功能
- 无网络权限、无定位、无相册/存储权限；应用沙箱内读写无需额外权限
- 隐私声明见根目录 `privacy_statement.json`：不上传、不收集、不共享；卸载应用即删除全部数据

## 构建与运行

环境要求：**DevEco Studio 5.0+**、HarmonyOS SDK **API 11**（`compatibleSdkVersion 5.0.0(11)`）。

1. 用 DevEco Studio 打开工程根目录（包含 `build-profile.json5` 的目录）
2. 等待工程 Sync 完成（工程无第三方依赖，无需额外 `ohpm install`）
3. 在 `File > Project Structure > Signing Configs` 配置自动签名
4. 选择 `entry` 模块，连接 API 11 及以上真机或模拟器，运行
5. 命令行构建（在 DevEco 提供 hvigor 环境下）：
   ```bash
   hvigorw assembleHap --mode module -p product=default -p buildMode=debug
   ```
   若根目录没有 `hvigorw` 脚本，直接使用 DevEco Studio 的 `Build > Build Hap(s)/APP(s)` 即可。

## 使用流程

1. 首页“＋ 新建”粘贴讲稿 → 保存（自动分句）
2. 点击稿件卡片进入提词器 → 调整字号/速度 → 播放开始逐句提词
3. 点击“开始录音”，边看边讲；结束录音后自动进入练习详情
4. 在详情页回放、查看语速、写备注；在统计页观察近 30 天趋势

## 开发约束

- 统一 ArkTS **V1** 装饰器（`@Component/@State/@Prop/@StorageProp/@Watch`），不使用 V2
- 系统能力统一 `@ohos.*` 命名空间导入
- 所有媒体资源在页面 `aboutToDisappear` 释放；录音器与播放器均为单例并保证幂等 release

## 发布前需替换

- `privacy_statement.json` 中的 `contact` 与 `privacyUrl` 为占位内容，上架前请替换为真实邮箱与隐私政策地址
- 如需上架，请确认签名证书与隐私声明内容与应用实际行为一致
