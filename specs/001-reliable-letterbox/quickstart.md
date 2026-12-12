# 首版验收

使用 Xcode 打开 `Postmarked.xcodeproj`，选择 Postmarked scheme，在 iOS 26.5 或更新版本运行。构建检查可执行：

```sh
xcodebuild -project Postmarked.xcodeproj -scheme Postmarked -destination 'generic/platform=iOS' -derivedDataPath /tmp/postmarked-build CODE_SIGNING_ALLOWED=NO build
```

## iOS 模拟器验收

使用独立模拟器，避免测试数据和通知设置混入日常开发。通过 Xcode 的 Postmarked scheme 按 `⌘U`，或在已启动的模拟器上执行：

```sh
xcodebuild -project Postmarked.xcodeproj -scheme Postmarked -destination 'platform=iOS Simulator,id=<模拟器 UDID>' -parallel-testing-enabled NO test
```

界面测试填写文字信并封存，检查空标题、空正文提示，确认重启后信仍封存。前台场景保持信箱打开直到到期，拆信进入正文，返回和再次重启均直接回看。后台场景在封存后切到系统设置，跨过开封时间再激活 App，检查信件可打开。测试只在 Debug 预设日期，按设备时钟等待实际开封时间。

模拟器也可手动检查日期选择器的过去时间校验、减少动态效果和字体布局。可用测试数据模拟存储失败和音频缺失，检查提示和阅读是否正常。

## 必须用 iPhone 真机验收

1. **锁屏和后台通知** — 分别在允许、拒绝通知时封存。验证锁屏提醒在到期时出现，仅显示通用文案，删除未到期的信后不再提醒。拒绝授权后仍能到期开封。
2. **实际录音、播放和中断** — 拒绝麦克风后用文字封存，再去系统设置允许。录制、试听、移除、重录，封存语音信，到期播放。检查扬声器或耳机切换，以及锁屏、后台和来电中断。确认丢弃草稿后录音被清理。
3. **保留原版数据升级** — 在装有原版且已有文字信、已读信和真实录音的测试 iPhone 上覆盖安装。检查标题、正文、时间、已读状态和录音仍可访问。
4. **实际 VoiceOver 操作** — 用 iPhone 的触摸手势和语音反馈检查写信、权限提示、拆信和删除确认；布局可先在模拟器筛查。

## 验证记录 · 2026-12-11

- 通过 Xcode 27.2 的通用 iOS Debug 和 Release 构建，关闭代码签名。
- 通过 Swift 定向检查，覆盖持久化重新读取、删除回滚、旧录音路径解析和 UTC 提醒时间。
- 追加验收在 iPhone 17 Pro（iOS 27.2）模拟器完成两次前台流程。允许和拒绝通知时均可封存、重启、在前台到期开封，并在返回信箱和再次重启后直接回看。
- 后台流程通过。确认系统设置进入前台、Postmarked 进入后台后等待信到期，再回到 Postmarked 并成功拆开读取。
- Release 构建通过，确认验收日期的预设入口仅在 Debug 构建中编译。
- 用户确认 iPhone 真机验收均无问题，T008 已完成。
