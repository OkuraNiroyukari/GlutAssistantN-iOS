# GlutAssistantN / 桂工助手N · iOS 版

<img src="images/Frame%201000002879-4.png" width="96" alt="桂工助手N" />

桂林理工大学空港校区（分校）专属的教务工具：课表查询、成绩查询、考试列表、空教室查询、教学计划，一次登录即保持状态。

这个仓库是 [GlutAssistantN](https://github.com/nano71/GlutAssistantN) 的 **iOS 移植版**。业务逻辑没有重写，而是在上游 Flutter 工程上补齐 iOS 平台工程与平台适配，并加了两个 iOS 版自己的特色功能：**自定义背景** 与 **深色模式**。

| 项目 | 说明 |
| --- | --- |
| 原作（上游） | **梁白**（GitHub [@nano71](https://github.com/nano71)），2021/11/02 立项 |
| 上游仓库 | <https://github.com/nano71/GlutAssistantN> |
| iOS 版 | **OkuraNiroyukari_北原李依ON** |
| 当前版本 | `1.8.261129`（Build `100`） |
| 平台 | iOS 15.0+（同时保留 Android 工程） |
| 许可证 | MIT，遵循上游，见 [LICENSE](LICENSE) |

---

## 关于这个版本

- **代码来源**：绝大部分 Dart 业务代码来自上游 [nano71/GlutAssistantN](https://github.com/nano71/GlutAssistantN)，包括登录与验证码、课表解析与本地存储、成绩/考试/教室/教学计划查询、桌面组件数据组装等，目录结构、类名、配置项均沿用上游，方便日后同步上游改动。
- **iOS 版做了什么**：新增 `ios/` 原生工程（Xcode + Swift + WidgetKit），把原本只面向 Android 的部分（设备信息、后台刷新、更新检查、分享面板、页面转场）按平台分支处理，并在 Dart 层加了自定义背景与深色模式。
- **上游优先**：若上游更新了业务逻辑，合入即可；iOS 侧改动尽量集中在「平台判断 + 新增文件」，少动上游原有逻辑。

### 致谢

感谢 **梁白（nano71）** 写出 GlutAssistantN 并长期维护，也感谢他选择 MIT 许可证，让这个 iOS 移植版得以存在。原项目的版权声明保留在 [LICENSE](LICENSE) 中，本仓库不覆盖、不替换原作署名。

如果原作作者对分发这个 iOS 版有异议，请通过 Issue 联系，我会立即处理。

---

## 功能

上游能力（两端都有）：

- 课表查询、自动导入、当前周自动计算
- 成绩查询（含全部学期）、考试列表、空教室查询、教学计划
- 桌面课表组件（Android AppWidget / iOS WidgetKit）
- 主题色切换、登录状态与 Cookie 本地持久化
- 后台刷新课表组件
- Sentry 崩溃上报（可选，默认不启用）

iOS 版新增：

- **自定义背景**：从相册选图、实时预览、不透明度调节、一键移除
- **深色模式**：浅色 / 深色 / 跟随系统，系统切换时自动响应

---

## iOS 版特色

### 一、自定义背景

<img src="images/ios-custom-background.jpg" width="260" alt="自定义背景" />

「我的」→「自定义背景」进入设置页，从上到下依次是：

1. **预览卡片** —— 直接在页面里模拟首页效果（"今天的课表 / 还有 3 节~" + 两条课程行），选图、拖动滑块都能立刻看到结果，不用来回切页面。
2. **更换背景图片** —— 调起系统相册（`image_picker`），选完立刻生效；未设置时文案是「选择背景图片」。
3. **移除背景** —— 只有设置过图片时才出现，点击后删除图片文件、把路径清空，恢复默认渐变。
4. **不透明度** —— 0%–100%，20 档滑块，默认 **35%**。页面下方给了一句提示：*不透明度越低，文字越清晰；建议 30%–60%*。

细节处理：

- 图片会被**复制**到 `Application Support/custom_background/`，不依赖相册原图，也避免系统清理缓存后背景丢失；换图时先清空旧目录，不会越攒越多。
- 只支持 `jpg/jpeg/png/heic/webp`，其他后缀落盘为 `.jpg`；选图时按 `maxWidth: 2400`、`imageQuality: 90` 压缩，兼顾观感与包体。
- 背景层挂在 `MaterialApp.builder` 上，位于 Navigator **之下**，所以所有页面共用一张背景；页面 Scaffold 在设置了背景时自动变透明（`readPageBackgroundColor()`），卡片、导航栏保持不透明，顶部导航条用 86% 的半透明底，保证压字也看得清。
- 删除操作只允许删除 App 沙盒内的文件（校验路径前缀），不会误删相册原图。

### 二、深色模式

<img src="images/ios-dark-mode.jpg" width="260" alt="深色模式" />

「我的」→「深色模式」会从底部弹出选择面板（设置页也保留了同一个入口）：

| 选项 | 行为 |
| --- | --- |
| 跟随系统 | 随 iPhone / iPad 的深色模式自动切换 |
| 浅色 | 始终浅色 |
| 深色 | 始终深色 |

- 选「跟随系统」时，App 监听 `didChangePlatformBrightness`，在系统切换外观的瞬间重算配色，**不需要重启 App**。
- 面板右侧用单选圆点标出当前选项，「我的」页那一行直接显示「跟随系统 / 浅色 / 深色」。
- 切换后会重建整个 Navigator（让每个页面都拿到新的文字色和卡片色），然后自动回到「我的」，避免停留在半旧的配色上。
- 选项写入 `config.json` 的 `themeMode`，老配置文件没有这个键时，按原来的 `theme == "dark"` 反推，升级不会丢设置。

---

## iOS 平台适配

iOS 端不是另写一套业务逻辑，而是在原有 Flutter 代码上补齐平台工程与分支：

| 部分 | 实现 |
| --- | --- |
| Xcode 工程 | `ios/Runner.xcodeproj`，Bundle ID `com.nano71.glutassistantn` |
| 启动配置 | `AppDelegate.swift` + `SceneDelegate.swift` + `Main.storyboard` |
| 启动屏 | `LaunchScreen.storyboard`，浅色 `#FAFAFA` / 深色 `#101014` |
| App 图标 | `Assets.xcassets/AppIcon.appiconset`（由原图标生成全尺寸） |
| 桌面组件 | `ios/GlutWidget`，SwiftUI + WidgetKit，支持小 / 中尺寸 |
| 组件数据 | App Group `group.com.nano71.glutassistantn` + `home_widget` |
| 后台刷新 | `workmanager` + `BGAppRefreshTask` |
| 网络 | 教务系统为 HTTP，`Info.plist` 已配置 ATS 例外 |
| 更新检查 | iOS 跳过 GitHub 上的 APK 版本比较，避免误报「测试版本」 |
| 分享 | iPad 分享日志时提供 `sharePositionOrigin`，避免 UIKit 崩溃 |
| 背景 | 相册选图后复制到 Application Support，沙盒内路径 |
| 深色模式 | 浅色 / 深色 / 跟随系统，系统切换时自动响应 |
| 重启 | `restart_app` 的 iOS 引擎重启配置已接入 |

## iOS 端加工代码

相对上游 1.8 源码，iOS 版的改动分两类：**新增文件**、**在原文件上按平台分支**。

### 新增文件

| 文件 | 作用 |
| --- | --- |
| `lib/common/platform.dart` | 平台判断集中封装：`isAndroid` / `isIOS` / `isMobile`，其他文件不再散落 `Platform.isXxx` |
| `lib/common/background.dart` | 背景图的落盘与删除：复制到 Application Support、清空旧图、按沙盒前缀保护删除 |
| `lib/widget/appBackground.dart` | 根背景层，挂在 `MaterialApp.builder`，位于 Navigator 之下 |
| `lib/widget/themeModeSheet.dart` | 深色模式底部面板，含选项、持久化、切换后重建导航栈 |
| `lib/pages/background.dart` | 自定义背景设置页：预览卡片 + 换图 / 移除 / 不透明度 |

### 在原文件上的改动

| 文件 | 改动 |
| --- | --- |
| `lib/config.dart` | 新增 `readPageBackgroundColor()`（有背景时透明）、`readBarBackgroundColor()`（半透明导航条）；补 `appGroupId`、`widgetKind`、`widgetRefreshTaskId` 三个 iOS 常量 |
| `lib/data.dart` | 新增 `themeMode` / `backgroundImagePath` / `backgroundOpacity` / `applyThemeMode()` / `themeModeLabel`；设备信息按平台分支，iOS 用 `IosDeviceInfo`，不再在 iOS 上误调 `androidInfo` |
| `lib/main.dart` | `MaterialApp.builder` 包一层 `AppBackground`；iOS 用 `CupertinoPageTransitionsBuilder`；`didChangePlatformBrightness` 跟随系统深浅色；启动时初始化 App Group；Sentry DSN 改为 `--dart-define=SENTRY_DSN` 读取 |
| `lib/common/io.dart` | `config.json` 增加 `themeMode`、`backgroundImagePath`、`backgroundOpacity` 的读写、默认值与合法性校验（含图片文件丢失时自动清空路径） |
| `lib/common/homeWidget.dart` | iOS 侧 `HomeWidget.setAppGroupId(...)`；写组件时带 `iOSName: GlutWidget`；App Group 不可用（如免费证书）时降级为「无桌面组件」而不是崩溃 |
| `lib/pages/layout.dart` | iOS 注册 30 分钟间隔的 `BGAppRefresh` 刷新任务，Android 保持原有逻辑 |
| `lib/pages/mine.dart` | 新增「自定义背景」「深色模式」两行入口，右侧显示「已设置 / 未设置」和当前深色模式 |
| `lib/pages/setting.dart` | 深色模式入口改为调起底部面板（与「我的」共用同一个组件） |
| `lib/pages/*.dart` | 各页面 `Scaffold` 背景色统一改为 `readPageBackgroundColor()`，背景图才能透出来 |
| `lib/pages/update.dart`、`lib/common/get.dart` | iOS 不再展示 APK 下载、不参与 APK 版本比较 |
| `lib/common/log.dart` | 分享日志时补 `sharePositionOrigin`，修 iPad 上分享面板崩溃 |
| `pubspec.yaml` | 新增 `image_picker`，版本号改为 `1.8.261129+100`，`requirements` 补 `ios: 15.0` |
| `ios/**` | 全新的 iOS 原生工程与 WidgetKit 扩展（见上一节） |

两段关键实现，方便快速理解思路：

```dart
// lib/widget/appBackground.dart —— 背景挂在 Navigator 之下，所有页面共用
class AppBackground extends StatelessWidget {
  final Widget child;
  const AppBackground({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!AppData.hasCustomBackground) return child;
    final opacity = AppData.backgroundOpacity.clamp(0.0, 1.0).toDouble();
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: readBackgroundColor()),
        Image.file(
          File(AppData.backgroundImagePath),
          fit: BoxFit.cover,
          opacity: AlwaysStoppedAnimation(opacity),
          gaplessPlayback: true,
        ),
        child,
      ],
    );
  }
}
```

```dart
// lib/data.dart —— 三种模式解析成 isDarkTheme
static void applyThemeMode([Brightness? systemBrightness]) {
  switch (themeMode) {
    case "light":
      isDarkTheme = false;
      break;
    case "dark":
      isDarkTheme = true;
      break;
    default:
      isDarkTheme = (systemBrightness ??
              ui.PlatformDispatcher.instance.platformBrightness) ==
          Brightness.dark;
  }
}
```

---

## 交付物

- **源码**：本仓库（Flutter 工程，含 Android + iOS），可直接 `flutter pub get` 后构建。
- **未签名 IPA**：`GlutAssistantN-1.8.261129-unsigned.ipa`（约 10 MB，iPhone arm64）。它**不随源码提交**（`.gitignore` 已排除 `*.ipa`），单独作为发布产物提供，建议上传到 GitHub 的 **Releases** 里作为附件。

> IPA 是未签名包，不能直接双击安装；请用 Xcode、TrollStore、AltStore 或你的签名工具处理。

## 下载

- 上游项目官网：<https://nano71.com/gan>
- 上游发布页面：<https://github.com/nano71/GlutAssistantN/releases>

## 开发环境

本仓库已在以下环境验证：

- Flutter 3.50.1（stable）
- Dart 3.14.0
- Xcode 27.2 / iOS 27.2 SDK
- iOS Deployment Target 15.0
- Android 工程仍保留上游 Gradle 配置（SDK 26–36、AGP 8.13.2、Gradle 8.13、JDK 17）

> iOS 依赖使用 **Swift Package Manager**（Flutter 3.50 默认），不需要 CocoaPods，也没有 `Podfile`。`ios/Flutter/ephemeral`、`Generated.xcconfig` 等文件由 `flutter pub get` 自动生成，未提交到仓库。

## 快速开始

```bash
flutter pub get

# Android
flutter run

# iOS（先按下一节配置签名与 App Group）
cd ios && open Runner.xcworkspace
# 或在命令行：
flutter run -d "iPhone"
```

### 调试时自动填充账号（可选）

发布模式不会读取任何本地账号。调试时如果不想每次登录，可以：

```bash
flutter run --dart-define=DEV_CONFIG='{"studentId":"你的学号","password":"你的密码","studentName":"x","year":2026,"semester":"春","theme":"purple","programBackendSurvivalThreshold":5,"showLessonTimeInList":true,"showDayByWeekDay":true,"showScheduleChange":true,"schedulePagePromptCount":0,"baseWeek":2,"baseWeekTime":"2026-3-17"}'
```

`DEV_CONFIG` 只存在于编译产物中，不会写进仓库；不要把真实值提交到 Git。

## iOS 签名与 App Group

1. 打开 `ios/Runner.xcworkspace`。
2. 选择 **Runner** target → **Signing & Capabilities**：
   - 选择你的 Team；
   - 如 Bundle ID 已被占用，改成自己的，例如 `com.yourname.glutassistantn`；
   - 确认 **App Groups** 中存在 `group.com.nano71.glutassistantn`（没有就点 `+` 添加）。
3. 选择 **GlutWidget** target → **Signing & Capabilities**：
   - 选择同一个 Team；
   - 添加同一个 App Group。
4. 如果改了 Bundle ID，需要同步修改：
   - `ios/Runner/Info.plist` 中的 `BGTaskSchedulerPermittedIdentifiers`
   - `ios/Runner/Runner.entitlements`
   - `ios/GlutWidget/GlutWidget.entitlements`
   - `lib/config.dart` 中的 `appGroupId`、`widgetKind`、`widgetRefreshTaskId`
   - `ios/Runner/AppDelegate.swift` 中的 `widgetChannelName`、`widgetKind`、BGTask 标识
   - `ios/GlutWidget/GlutWidget.swift` 中的 `appGroupId`

> 发布前请确认 `GlutWidget` target 的 Version / Build 与 Runner 一致（当前均为 `1.8.261129` / `100`），否则 App Store 校验会报扩展版本不一致。
>
> 如果使用免费 Apple ID 且无法开启 App Groups：可以删除 `GlutWidget` target 和两个 `.entitlements` 文件里的 App Groups 配置，App 主体仍可编译运行，只是没有桌面组件。删除后 `isWidgetAdded` 会返回 `false`，不会注册后台刷新。

### 命令行构建

```bash
# 模拟器（无需签名）
flutter build ios --simulator

# 真机 / 归档（需要 Team 与 App Group）
flutter build ipa --release

# 只验证编译、不签名
flutter build ios --no-codesign
```

### 后台刷新说明

- `Info.plist` 已声明 `BGTaskSchedulerPermittedIdentifiers`：`com.nano71.glutassistantn.updateHomeWidget`
- `AppDelegate` 在启动时调用 `WorkmanagerPlugin.registerPeriodicTask(...)`
- Dart 端只有在检测到桌面组件已添加时才注册周期任务
- iOS 的刷新时机由系统决定，30 分钟只是「最早建议时间」，不保证准时

## 目录结构

```text
.
├── android/                 Android 原生工程（上游原有）
├── ios/
│   ├── Runner.xcodeproj/    Xcode 工程
│   ├── Runner.xcworkspace/  Xcode workspace（Swift Package Manager）
│   ├── Runner/
│   │   ├── AppDelegate.swift        插件注册、Widget 状态通道、BGTask 注册
│   │   ├── SceneDelegate.swift      UIScene 生命周期
│   │   ├── Info.plist               ATS、后台模式、URL Scheme、本地化
│   │   ├── Runner.entitlements      App Group
│   │   ├── Assets.xcassets/         AppIcon、启动图、启动背景色
│   │   └── Base.lproj/              Main / LaunchScreen storyboard
│   └── GlutWidget/                  WidgetKit 桌面课表组件
│       ├── GlutWidget.swift
│       ├── Info.plist
│       └── GlutWidget.entitlements
├── lib/
│   ├── main.dart                    入口，挂载 AppBackground
│   ├── config.dart                  配置项与配色读取
│   ├── data.dart                    运行时数据、深浅色解析
│   ├── common/
│   │   ├── platform.dart            平台判断（iOS 新增）
│   │   ├── background.dart          背景图落盘（iOS 新增）
│   │   ├── homeWidget.dart          App Group / Widget 数据桥
│   │   ├── io.dart                  config.json 读写
│   │   └── ...                      登录、抓取、解析、日志等（上游）
│   ├── pages/
│   │   ├── background.dart          自定义背景设置页（iOS 新增）
│   │   └── ...                      首页、课表、成绩、设置等
│   └── widget/
│       ├── appBackground.dart       根背景层（iOS 新增）
│       ├── themeModeSheet.dart      深色模式面板（iOS 新增）
│       └── ...                      卡片、列表、对话框等
├── images/
├── pubspec.yaml
├── updateLogs.md
└── README.md
```

## 数据与隐私

- App 只请求学校教务系统、项目官网的日活/更新接口，以及 GitHub Releases。
- 账号、密码、Cookie、课表、配置均保存在 App 沙盒的 Application Support 目录；背景图同样只存在沙盒里。
- iOS 桌面组件通过 App Group 读取 `title`、`message`、`todaySchedule`、`tomorrowSchedule` 四个键，不含账号密码。
- 仓库不包含任何真实账号、签名证书、Provisioning Profile 或 Sentry Auth Token。

> **安全提醒**：如果你手动替换了 `flutter_assets/.env`，请注意里面可能有**明文学号与密码**。本仓库默认不包含该文件，也已在 `.gitignore` 中排除。开发调试请用上面的 `DEV_CONFIG` 方式。

## 已知限制

- iOS 桌面组件的数据来自 App 最近一次成功刷新；系统不保证后台刷新频率。
- 教务系统使用 HTTP，App Store 审核时需要在隐私/加密说明中解释 ATS 例外。
- 自定义背景是单张静态图，暂不支持毛玻璃、模糊或按页面单独设置。
- 深色模式切换会重建导航栈（回到「我的」），这是为了强制所有页面刷新配色。
- 未在真机上覆盖 iOS 27 的通知/后台行为；首次真机运行建议重点验证：登录、课表、分享日志、添加组件、后台刷新。
- 课表图片导出是旧版本遗留能力，当前 Dart 代码未实现；`NSPhotoLibraryAddUsageDescription` 仅为兼容旧配置保留。

## 更新日志

见 [updateLogs.md](updateLogs.md)。iOS 版的改动从 `1.8.261129` 开始记录。

## License

MIT，见 [LICENSE](LICENSE)。原项目版权归 **梁白（nano71）** 所有；iOS 移植与个性化部分同样以 MIT 发布。
