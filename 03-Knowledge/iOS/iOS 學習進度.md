---
type: progress
course: iOS
day: 1
stage: review
topic: Swift 型別與 Optional
last_result: "型別複測 6/6，已寫過 guard let 登入驗證，尚未執行"
next_action: "不看範例重寫登入驗證，先等學員作答"
next_topic: "Day 2 · Array 與值語意"
minutes_per_session: 60
---
# iOS 學習進度

[[Home|首頁]] · [[iOS 接手開發 Roadmap|Roadmap]] · [[Day 1 Swift 自測字卡|開始自測]]

[[iOS 學習評量|掌握程度與複習安排]] · [[iOS 學習紀錄|歷次紀錄]] · [[iOS 學習紀錄#Day 0 回顧（已複習字卡）|Day 0 回顧與待複習題]]

## 接續授課

**開場題**：用 Swift 寫出 `login(username: String?, password: String?)`。依序檢查帳號、密碼，遇到 nil 或空字串就提示缺少哪一項並結束。都有效才印出「開始登入」。

**批改**：先讓學員預測結果，再用 [[Day 1 Swift 型別與 Optional#登入驗證回顧|四組輸入]] 核對。能獨立解釋 nil、空字串與正常輸入的差異即可結束複習。上次要求先停在 Day 1，等學員表示要繼續再進下一課。

**後續實作**　依 [[iOS 接手開發 Roadmap#實作專案｜人生支線任務 SideQuest|《人生支線任務》83 小時課程]] 接續。保留這次登入驗證複習，後續新例題、實作與驗收都用同一個 App，從抽任務、收藏一路做到上架與更新。

**Day 2 備課**　已答對一次陣列複製預測題，尚未完成 Day 2。複製今日任務 ID 清單，只在副本新增一項，先請學員預測兩份清單，再對照 JS 的 `push` 與 Swift 的 `append`，最後談 Copy-on-Write。

## 教學偏好

- 使用繁體中文，從 Vue、JavaScript 經驗切入。一次一個觀念，先解釋新語法，出題後等回答。
- 10 分鐘複習、20 分鐘講解、25 分鐘練習、5 分鐘整理。已完成的複習可跳過。
- 先接手 UIKit 舊案，之後以 SwiftUI 開發。尚未確認 Mac 到手，先安排不用 Xcode 的練習。

## 更新方式

記錄進度時，依實際作答同步更新頁首和「接續授課」，替換過期的開場題與備課提示。區分已講解、能獨立作答、已執行驗證。完整題解放課程筆記。

## Day 1 複習

- [ ] [[Day 1 Swift 自測字卡#易錯題|重做五題]]
- [ ] [[Day 1 Swift 自測字卡#值與型別|分開回答值和型別]]
- [ ] [[Day 1 Swift 自測字卡#解包與驗證|複習解包]]，再遮住範例重寫登入驗證。

尚未驗證：Windows Swift 練習環境、Xcode 建置、模擬器與真機操作。先保留 [[iOS App 開發學習目標]] 中的實作勾選框。
