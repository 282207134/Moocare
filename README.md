# Moocare · Flutter 健康与运动 App

根据 Pixso「Moocare - Healthcare App」实现的本地 UI 演示。设计文件有 Lightmode 和 Darkmode 两页，各含 100 个画板。应用使用同一套页面流程，在「Account → Settings」中可切换外观并保存选择。从欢迎页或首页点击 Moocare 标志也能打开设置。

## 主要界面

以下图片来自 BlueStacks 上运行的 Flutter 应用。完整目录提供 100 个页面在浅色和深色外观下的截图，并附 Pixso 节点 ID。[全部界面截图](docs/SCREENS.md)

| 欢迎页 | 健康首页 | 训练菜单 |
| --- | --- | --- |
| ![欢迎页](docs/screenshots/light/01.png) | ![健康首页](docs/screenshots/light/20.png) | ![训练菜单](docs/screenshots/light/38.png) |

| 跑步记录 | 饮食日记 | 医生预约 |
| --- | --- | --- |
| ![跑步记录](docs/screenshots/light/40.png) | ![饮食日记](docs/screenshots/light/42.png) | ![医生预约](docs/screenshots/light/55.png) |

| 挑战活动 | 社区 | 深色个人中心 |
| --- | --- | --- |
| ![挑战活动](docs/screenshots/light/69.png) | ![社区](docs/screenshots/light/84.png) | ![深色个人中心](docs/screenshots/dark/97.png) |

## 功能范围

| 模块 | 本地演示操作 |
| --- | --- |
| 入门与账号 | 注册表单、模拟验证码、健康偏好、登录、重置密码流程和退出 |
| 首页与课程 | 浏览活动、课程和工作室，选择教练与时段，确认预约和提交评价 |
| 运动与日历 | 选择日期，模拟跑步计时、暂停、继续和结束，浏览统计 |
| 饮食与饮水 | 填写偏好，搜索并记录食物，查看餐食和营养面板，累计饮水量 |
| 就医预约 | 浏览医生、专科与时段，填写示例问卷，查看演示预约 |
| 资讯与活动 | 浏览资讯、加入挑战、体验选票和模拟确认 |
| 社区与个人中心 | 浏览动态、好友和通知，发送本地消息，切换浅色和深色外观 |

应用内使用示例账号、健康数值、预约和票务数据。认证、邮件、支付、定位、运动传感器、健康设备和聊天服务均为本地演示，外观写入本机偏好，表单及会话状态在退出应用后重置。

## 本地运行

```powershell
flutter pub get
flutter devices
flutter run -d 127.0.0.1:5555
```

上面的设备地址对应本次使用的 BlueStacks。其他设备可以使用 `flutter devices` 列出的 ID，也可运行 `flutter run -d chrome`。已使用 Flutter 3.47.7、Dart 3.13.5 和已有 BlueStacks 5 Android 11 x86_64 实例验证。

- 登录可用 `demo@moocare.app` 和任意至少 6 个字符的演示密码。注册时使用 `1234` 验证。
- 「Settings → Screen index」按功能分类打开任一画板，便于核对各个设计状态。
- 运行 `flutter analyze` 和 `flutter test` 检查项目。用 `powershell -ExecutionPolicy Bypass -File tool/capture.ps1 -Device 127.0.0.1:5555` 在已有 x86_64 Android 设备上重新截图。

## 项目结构

```text
lib/
  main.dart                  启动、首次路由和本地外观偏好
  app.dart                   应用外壳、操作分发和设置
  design/
    design_book.dart         页面清单、图层数据和图片缓存
    design_page.dart         滚动页面、触控与输入组件
    design_painter.dart      Flutter 绘制矢量、排版和素材
  features/
    flows.dart               页面动作、控件和功能路由
    session.dart             本地会话、计时、选择和导航历史
assets/
  design/                    200 个画板的图层数据与映射
  images/                    Pixso 原素材及缺图补充素材
android/                     Android 工程
web/                         Flutter Web 启动文件
test/                        页面清单、动作和会话测试
tool/                        Android 逐页截图入口和提取脚本
docs/                        架构、截图索引与实际运行截图
```

[架构与设计说明](docs/ARCHITECTURE.md)
