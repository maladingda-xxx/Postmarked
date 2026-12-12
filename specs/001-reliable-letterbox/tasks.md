# 任务 · 写给未来的自己

## 写信与提醒

- [x] T001 [US1] 校验并保存 Letter.title、Letter.textContent 和 Letter.unlockAt，失败保留表单。见 `Postmarked/Views/ComposeView.swift`。
- [x] T002 [US1] 使用 Reminder.identifier 安排通用到期提醒，授权从封存流程触发。见 `Postmarked/Services/NotificationService.swift`、`Postmarked/PostmarkedApp.swift`。

## 开封与回看

- [x] T003 [US2] 根据信件的 Letter.unlockAt 与 Letter.isOpened 显示区段，按到期时刻刷新，提供首次写信与删除确认。见 `Postmarked/Views/HomeView.swift`。
- [x] T004 [US2] 支持减少动态效果，保存 Letter.isOpened，回看跳过拆信。见 `Postmarked/Views/EnvelopeOpeningView.swift`、`Postmarked/Views/LetterDetailView.swift`。

## 录音与验证

- [x] T005 [US3] 处理音频授权、录音与播放失败，确保 Letter.audioPath 可以解析旧路径并清理废弃文件。见 `Postmarked/Services/AudioService.swift`、`Postmarked/Views/AudioRecorderView.swift`。
- [x] T006 完成 Xcode 构建与可在当前环境执行的边界验证。见 `specs/001-reliable-letterbox/quickstart.md`。
- [x] T007 [US1] [US2] 在运行中的 App 验收写信、封存、前后台到期、拆信和重启回看。见 `specs/001-reliable-letterbox/quickstart.md`。
- [x] T008 在 iPhone 上验收真实通知、麦克风、音频路由、辅助功能和保留原版数据的升级。用户确认真机验收通过，见 `specs/001-reliable-letterbox/quickstart.md`。
