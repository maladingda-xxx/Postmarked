# 信箱主题任务

## 准备与基础

- [x] T001 根据 `specs/002-mailbox-themes/spec.md` 确认样式范围、列表分组和辅助功能验收。
- [x] T002 为邮戳档案定义语义色和字体，沿用 `Postmarked/Models/ThemeManager.swift` 的 [AppearancePreference.theme](data-model.md#appearancepreferencetheme)。

## US1 邮戳档案

独立验收：选择邮戳档案，封存并到期开信，再回信箱验证直接回看。

- [x] T003 [US1] 在 `Postmarked/Views/HomeView.swift` 实现空信箱、重点可开封卡片和日期戳，保留其余列表和导航。
- [x] T004 [US1] 在 `Postmarked/Views/EnvelopeOpeningView.swift` 和 `Postmarked/Views/EnvelopeArtwork.swift` 接入档案信封和抽纸动画。

## US2 外观切换

独立验收：选择三套主题，检查选中态和预览，重启检查所选主题。

- [x] T005 [US2] 在 `Postmarked/Models/ThemeManager.swift` 补齐晨间信纸和深夜来信，接入 `Postmarked/PostmarkedApp.swift` 的全局外观。
- [x] T006 [US2] 在 `Postmarked/Views/SettingsView.swift` 和 `Postmarked/Localizable.xcstrings` 实现本地化的主题选择与即时信封预览。

## 验收

- [x] T007 在 `PostmarkedUITests/LetterLifecycleTests.swift` 回归前后台到期和回看，并验证三套主题切换与重启恢复。
- [x] T008 构建 Debug 和 Release，检查不同字号并将结果记入 `specs/002-mailbox-themes/quickstart.md`。

依赖顺序为基础、US1、US2、验收。T003 和 T004 可分别在各自界面验证，T004 的信封组件供 T006 复用。

## 信箱版式迭代

- [x] T009 [US1] 在 `Postmarked/Views/HomeView.swift` 将信箱改为统一的无框信件行，保留分组和行交互。
- [x] T010 在模拟器复查三套列表外观和辅助功能大字，并回归 `PostmarkedUITests/LetterLifecycleTests.swift` 中的开封、回看与主题切换。

## US3 拆封与阅读版式

独立验收：分别用三套主题开启样例信，检查标题位置、动画和直接回看。用长信、仅语音信与辅助功能选项检查换行、播放和操作可达性。

- [x] T011 [US3] 在 `Postmarked/Views/LetterPage.swift` 和 `Postmarked/Views/EnvelopeOpeningView.swift` 实现共享页首与平铺拆封页，保留翻盖抽纸和减少动态效果分支。
- [x] T012 [US3] 在 `Postmarked/Views/LetterDetailView.swift` 接入共享页首与语音行，完善 `Postmarked/Localizable.xcstrings` 中的阅读界面文案。
- [x] T013 [US3] 在 `PostmarkedUITests/LetterLifecycleTests.swift` 回归拆封页与读信页的日期、开封和回看。构建 Debug 和 Release，在模拟器核对三套主题与辅助功能，记录结果至 `specs/002-mailbox-themes/quickstart.md`。
