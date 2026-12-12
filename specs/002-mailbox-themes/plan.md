# 信箱主题实施计划

## 概览

三套主题共用一套全宽信箱列表，使用系统大标题、分组标题和原生分隔线以便浏览。各主题用字体和色彩表现差异，独立的日期戳用于邮戳档案的拆封信封。

拆封与读信使用同一套顶部对齐的可滚动正文区，从信件标题、日期和一条分隔线开始。页首与文本保持左对齐，只有拆封信封和按钮在内容区居中。正文直接排在背景上，语音控件以独立行呈现。保留三套主题及已有的动画阶段。

## 技术背景

沿用 SwiftUI、SwiftData 和 XCTest，支持项目当前部署目标 iOS 26.5。主题继续由 `Postmarked/Models/ThemeManager.swift` 管理。信箱与拆封沿用原有入口和信件查询，SwiftData 数据模型、通知和录音流程无需迁移。

## 章程检查

1. 配色和偏好只在本地生效。
2. 沿用首版封存、到期和已读写入路径。
3. 状态提供文字，日期使用设备区域格式，保留原生列表、动态字体和减少动态效果。
4. 首版前后台流程、主题选择、拆封与阅读版式、语音附件状态都在模拟器验证，结果进入 quickstart。

## 项目结构

- `Postmarked/Models/ThemeManager.swift` 提供主题语义色、字体和默认值。
- `Postmarked/Views/HomeView.swift` 保留原生分组列表、滑动删除和导航。
- `Postmarked/Views/EnvelopeOpeningView.swift` 和 `Postmarked/Views/EnvelopeArtwork.swift` 负责拆封流程和可复用的信封画面。
- `Postmarked/Views/LetterPage.swift` 提供拆封与读信共用的滚动区、标题和日期排版。`Postmarked/Views/LetterDetailView.swift` 显示正文与平铺语音行，继续使用已有语音服务。
- `Postmarked/Views/SettingsView.swift` 提供主题选择及信封预览。
- `Postmarked/Localizable.xcstrings` 提供主题界面简中与英文文案。
- `PostmarkedUITests/LetterLifecycleTests.swift` 覆盖设置与生命周期回归。
