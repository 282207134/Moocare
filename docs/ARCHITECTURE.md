# Moocare 项目架构

## 页面、绘制和运行状态

```text
main.dart → MoocareApp → DesignBook → FrameDesign → DesignPage
                            ↓                         ↓
                       画板与图片资产          画布绘制、触控和原生输入
Session ← 应用动作分发 ← flows.dart ← 用户操作
```

- `DesignBook` 使用 `catalog.json` 将 100 个路由键映射到 Lightmode 和 Darkmode 中的成对画板。图层和图片在打开页面时读取并缓存。
- `DesignPainter` 根据 Pixso 图层的相对位置、填充、蒙版、路径和字体度量绘制界面。`DesignPage` 叠加 Flutter 输入、焦点、语义及触控组件，按可用宽度缩放版面，长页面可以垂直滚动。
- `flows.dart` 绑定画板中的按钮、图标和文字与页面动作。布局保持在画板资产中，路由、控件和业务演示行为可以独立维护。
- `Session` 管理导航历史、表单草稿、运动计时、饮食和饮水记录、示例预约及消息。应用退出后这些演示记录重置，浅色和深色选择保存在 SharedPreferences 中。
- `app.dart` 使用 Flutter Material 完成设置、日期选择、确认对话框等操作。新增线上服务可从动作分发接入，将本地演示状态替换为服务结果。

## Pixso 素材与画板映射

通过本机 Pixso MCP 从「Moocare - Healthcare App」读取两页设计。Flutter 导出抽查用于确认尺寸和结构，应用使用共享绘制与交互组件配合结构化图层数据。

- 浅色和深色各 100 个画板。两组同名 Homepage 按画板高度配对，短版是首页，长版从首页进入。Darkmode 中的训练菜单沿用 `37- Calendar` 的画板名，按其中的训练及健康入口配对为 38。
- 源设计的编号从 58 跳至 60，22 和 69 各有两种同编号状态，截图目录保留这些状态。
- 保留可读取的 Pixso 图片。设计中不可读取的照片由 `assets/images/wellness-atlas.webp` 提供，共享瑜伽、运动、营养、医生、场馆等 16 张图块。该图集由内置 ImageGen 生成，提示词要求「无边框无文字的 4×4 写实健康摄影图集，各图块主题居中，柔和自然光及淡紫色点缀」。
- 饮食首页另用同一工具生成 `assets/images/food-atlas.webp`，提示词要求「白底、无文字的 3×2 写实食物图集，依次为松饼、苹果、牛奶、沙拉、牛油果和鸡蛋」。
- 原稿的 F37MoonTest 字体未随画板提供，使用 Flutter 的 Roboto 字体与读取到的字号、字距和行高。部分合成效果、布尔运算路径和素材裁切存在渲染差异。应用可使用系统默认字体回退显示设备缺少的字符。

<details>
<summary>ImageGen 原始提示词</summary>

**健康主题图集 `assets/images/wellness-atlas.webp`**

> Photorealistic natural editorial stock photography for a compact healthcare app image atlas. Create an EXACT 4 columns by 4 rows contact sheet of sixteen independent equal-size square photographs, touching, with NO borders, gutters, frames, lettering, numerals, watermarks, UI or text. The sheet will be cut at exact 25%, 50% and 75% coordinates; keep subjects centered inside each tile. Distinct photo per tile, in row-major order. Row 1: woman practicing yoga beside a window in a modern studio with dark lavender shadows (hero); woman with medium brown hair in a lavender shirt smiling portrait (Emily); diverse runners in a green park; woman doing yoga stretch on a pink mat. Row 2: green grain bowl with avocado and greens from overhead; oatmeal breakfast with banana and berries; cooked salmon and roasted vegetables; iced coffee and fruit on a table. Row 3: male doctor smiling in a white coat with blue scrubs; Black female doctor smiling in a bright clinic; Asian female clinician smiling in a white coat; male physiotherapist in a navy shirt portrait. Row 4: modern fitness gym with daylight; a group yoga studio class stretching; runners on a city race course; vivid editorial close-up of vegetables and fruit in a market. Authentic low-contrast light and subtle lilac accents. Highest available native square resolution. No text anywhere.

**饮食图集 `assets/images/food-atlas.webp`**

> Create one compact photographic asset atlas for six small food-tracking app thumbnails. Exact grid: 3 columns and 2 rows, six independent equal square photography tiles with no gaps, dividers, text, lettering, graphics or watermarks. Overall canvas aspect 3:2. Each subject is individually centered with generous space on a uniformly bright warm-white background, photographed realistically with soft studio lighting. First row left-to-right: a short stack of pancakes with berries on a white plate; one glossy red apple; one small clear glass of milk. Second row left-to-right: a bowl of garden salad with leafy greens, cucumber and tomatoes; one halved avocado with seed; two brown eggs and one white egg. App-sized recognizable silhouettes, crisp, simple, no extra objects. The image will be divided at exact equal grid cuts.

</details>

## Android 构建

项目使用本机已有的 Gradle 8.14、Android Gradle Plugin 8.11.1、Kotlin 2.2.20 和 Android SDK 36。Flutter 3.47.7 的默认 Gradle 模板在本机的插件脚本编译失败，项目固定到上述可通过构建的版本。截图和运行验证使用同一个现有 BlueStacks 5 Android 11 x86_64 实例。

## 截图方式

`tool/capture.dart` 在现有 Android 设备中渲染同一个 `MoocareApp`，固定应用内容截图视口为 375 × 812 逻辑像素，输出 469 × 1015 PNG。长画板截图记录首屏，后续内容可在应用内滚动查看。脚本沿用模拟器现有的分辨率和密度，提取后清理本次设备端截图。

[浅色、深色截图与画板索引](SCREENS.md)
