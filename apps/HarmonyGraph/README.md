# HarmonyGraph

HarmonyGraph 是一款使用 **纯 ArkTS / ArkUI（V1 装饰器体系）** 实现的离线函数绘图与图形计算器，对标 Desmos / GeoGebra Graphing 的核心体验。

- 输入数学表达式，实时绘制平面曲线
- 多函数叠加、双指缩放、单指平移、自适应网格
- 极坐标 `r(θ)` 与参数方程 `x(t) / y(t)`
- 求值、二分法求根、采样极值、复合梯形定积分
- RDB 持久化函数列表，Preferences 保存个性化设置
- **零系统权限**：不联网、不收集任何数据

---

## 功能一览

### 1. 绘图 Tab

- ArkUI Canvas + `CanvasRenderingContext2D` 渲染
- 多条直角坐标曲线叠加，按函数独立着色
- `PinchGesture` 以双指中心为锚点缩放
- `PanGesture` 单指平移
- 网格主刻度按 `1 / 2 / 5 × 10ⁿ` 自适应，次刻度为主刻度的 1/5
- 曲线在 `NaN`、`∞` 与奇点跳变处自动断笔
- 顶部工具栏：缩小 / 复位 / 放大
- 底部图例：当前启用函数的名称与颜色
- 视图中心与缩放比例自动保存，下次启动恢复

### 2. 函数管理 Tab

- 函数列表：新增、删除、编辑、启用/禁用
- 每条函数独立颜色，颜色选择器提供 9 种预设色
- 编辑弹窗实时校验表达式语法，错误时禁用保存
- 内置 12 个直角坐标预设模板：正弦、余弦、抛物线、三次曲线、指数、对数、平方根、绝对值、双曲线、`sin(x)/x`、高斯、正切
- 开关即时生效，图例与绘图同步刷新

### 3. 分析 Tab

| 能力 | 算法 |
| --- | --- |
| 求值 | 编译 AST 后代入 x 求值 |
| 求根 | 区间 400 等分扫描变号，二分法 80 次迭代精化 |
| 极值 | 三点窗口探测局部极值，黄金分割法 70 次迭代精化 |
| 定积分 | 复合梯形法，默认 1000 等分 |

- 支持选择任意已创建的直角坐标函数
- 角度 / 弧度模式会作用于三角函数
- 结果为 `NaN / ∞` 时给出明确提示

### 4. 更多模式 Tab

- 极坐标 `r(θ)`：θ ∈ `[0, 2π]`（角度模式 `[0°, 360°]`）
- 参数方程 `x(t)` / `y(t)`：t ∈ `[-2π, 2π]`（角度模式 `[-360°, 360°]`）
- 内置玫瑰线、心形线、阿基米德螺线、李萨如图形、摆线等预设
- 独立预览画布，同样支持缩放与平移
- 与直角坐标函数共享同一套增删改 / 启停 / 配色管理

### 5. 设置 Tab

- 角度单位：弧度 rad / 角度 deg
- 网格密度滑块：0.6× – 1.8×
- 曲线粗细滑块：1 – 6 vp
- 显示网格 / 坐标轴 / 刻度标签开关
- 深色 / 浅色主题（全应用即时切换）
- 数据管理：清空全部函数、恢复默认设置
- 关于卡片：版本、隐私声明摘要

---

## 表达式语法

```
expression := term (('+' | '-') term)*
term       := unary (('*' | '/') unary)*
unary      := ('-' | '+') unary | power
power      := atom ('^' unary)?            // 右结合
atom       := NUMBER | CONSTANT | VARIABLE
            | IDENT '(' expression ')'
            | '(' expression ')'
```

- 运算符：`+ - * / ^`，支持 `**` 作为幂运算别名
- 内置函数：`sin cos tan asin acos atan ln log sqrt abs exp`
  - `ln` 为自然对数，`log` 以 10 为底
- 常量：`pi` / `π`、`e`、`tau`
- 变量：直角坐标 `x`、极坐标 `θ`（或 `theta`）、参数方程 `t`
- 隐式乘法：`2x`、`2(x+1)`、`(x+1)(x-1)`、`3sin(x)`、`2π`
- 角度模式下，`sin/cos/tan` 入参按角度解释，`asin/acos/atan` 返回值按角度输出

示例：

```
sin(x)/x
2x^2 - 3x + 1
e^(-x^2)
sqrt(abs(x))
2*cos(3*theta)          // 极坐标三叶玫瑰
x=3cos(t), y=3sin(t)    // 参数方程
```

---

## 项目结构

```
HarmonyGraph/
├── AppScope/
│   ├── app.json5
│   └── resources/base/
│       ├── element/string.json
│       └── media/app_icon.png
├── entry/
│   ├── build-profile.json5
│   ├── hvigorfile.ts
│   ├── oh-package.json5
│   ├── obfuscation-rules.txt
│   └── src/main/
│       ├── module.json5                  # requestPermissions: [] 零权限
│       ├── ets/
│       │   ├── entryability/EntryAbility.ets
│       │   ├── pages/
│       │   │   ├── Index.ets             # 5 Tab 容器
│       │   │   ├── GraphTab.ets          # 绘图
│       │   │   ├── FunctionsTab.ets      # 函数管理
│       │   │   ├── AnalysisTab.ets       # 数值分析
│       │   │   ├── ModesTab.ets          # 极坐标 / 参数方程
│       │   │   └── SettingsTab.ets       # 设置
│       │   ├── core/
│       │   │   ├── tokenizer.ets         # 词法 + 隐式乘法
│       │   │   ├── parser.ets            # 递归下降 → AST + 编译缓存
│       │   │   ├── evaluator.ets         # AST 求值 + 内置函数
│       │   │   ├── coordinate.ets        # 坐标变换 + 刻度算法
│       │   │   ├── plotter.ets           # 曲线采样 + Canvas 渲染
│       │   │   └── numeric.ets           # 求根 / 极值 / 积分
│       │   ├── model/
│       │   │   ├── FunctionItem.ets
│       │   │   ├── ViewState.ets
│       │   │   ├── Presets.ets
│       │   │   └── UiTheme.ets
│       │   ├── store/
│       │   │   ├── Database.ets          # RDB 封装
│       │   │   ├── FunctionStore.ets     # AppStorage 全局函数列表
│       │   │   └── PrefsStore.ets        # Preferences 设置
│       │   └── components/
│       │       ├── FunctionEditDialog.ets
│       │       ├── ColorPicker.ets
│       │       └── GridCanvas.ets
│       └── resources/
│           └── base/
│               ├── element/string.json
│               ├── element/color.json
│               ├── media/app_icon.png
│               ├── media/startIcon.png
│               └── profile/main_pages.json
├── build-profile.json5
├── oh-package.json5
├── hvigorfile.ts
├── hvigor/hvigor-config.json5
├── privacy_statement.json
└── README.md
```

---

## 架构说明

### 数据流

```
用户输入
   │
   ▼
Tokenizer ──► Parser (AST) ──► ExpressionCompiler 缓存
                                  │
              ┌───────────────────┼────────────────────┐
              ▼                   ▼                    ▼
         CurveSampler       NumericAnalysis        AnalysisTab
              │                   │
              ▼                   ▼
        ChartRenderer       根 / 极值 / 积分
              │
              ▼
        Canvas 屏幕像素
```

### 状态管理

- 统一使用 **V1 装饰器**：`@Component` + `@State / @Prop / @StorageProp / @StorageLink`，未使用任何 V2 装饰器
- `AppStorage` 暴露 `functionList` 与全部设置项
- `FunctionStore` 是唯一写入口，任何写操作后重新查询 RDB 并整体替换数组，保证 5 个 Tab 同步
- `GridCanvas` 通过 `@Prop + @Watch` 接收绘图输入，任何变化都会触发重绘

### 持久化

- **RDB**（`@ohos.data.relationalStore`）：`harmonygraph.db` 中的 `functions` 表
  - 字段：`id, expr, name, color, enabled, type, param_expr, sort`
  - 在 `EntryAbility.onCreate` 中异步初始化，首次启动写入 2 条示例函数
- **Preferences**（`@ohos.data.preferences`）：`harmonygraph_settings`
  - 角度模式、网格密度、曲线粗细、显示开关、主题、视图中心/缩放、首次播种标记

### 关键算法

1. **隐式乘法**：Token 层在「值结束」与「值开始」的相邻 Token 间插入 `*`；函数名后紧跟 `(` 不插入
2. **曲线采样**：每个屏幕像素一个采样点；`|Δy| > 4×视口高` 或跨视口反向跳变时断笔
3. **自适应网格**：目标像素间距 68 vp，经 `niceStep` 收敛到 1/2/5×10ⁿ
4. **求根**：400 等分扫描变号区间 → 二分法 80 次迭代，容差 `1e-13`
5. **极值**：三点窗口初筛 → 黄金分割 70 次迭代
6. **定积分**：复合梯形法，1000 等分，遇到 `NaN/∞` 返回不可计算

---

## 构建与运行

### 环境要求

- DevEco Studio 5.0 及以上
- HarmonyOS SDK API 12（5.0.0）
- 目标设备：phone / tablet / 2in1

### 步骤

1. 使用 DevEco Studio 打开项目根目录 `HarmonyGraph/`
2. 等待 `hvigor` 同步完成
3. 选择 `entry` 模块与 `default` 产品
4. 连接真机或启动模拟器，点击 Run

命令行构建（需已配置 DevEco / hvigor 环境）：

```bash
hvigorw assembleHap --mode module -p product=default
```

> 项目没有任何三方依赖，无需额外安装 ohpm 包。

---

## 隐私与权限

- `module.json5` 中 `requestPermissions` 为空数组，**不申请任何系统权限**
- 不包含网络能力，不接入任何第三方 SDK
- 函数数据与偏好仅存储于应用沙箱内，卸载应用即删除
- 完整说明见 [`privacy_statement.json`](./privacy_statement.json)

---

## 设计约定

- 遵守 `.mc/CONTEXT.md`：仅 V1 装饰器、`@ohos.*` 导入风格、零权限、异步操作全部 `try/catch`
- 核心数学模块（`core/`）不依赖 UI，可单独复用与测试
- 所有颜色使用十六进制字符串，绘图主题与页面主题同步
- 不使用任何 TODO / 占位实现

---

## License

Apache-2.0
