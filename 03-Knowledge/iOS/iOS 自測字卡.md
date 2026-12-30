# iOS 自測字卡

[[Day 1 Swift 自測字卡|Day 1 型別與 Optional（15 張）]]

[[iOS 學習進度|回進度]] · [[iOS 接手開發 Roadmap|Roadmap]]

在閱讀模式先回答，再點箭頭核對。每天先做五題，其餘按主題挑選。最後一組留到學資料同步時再做。

## 先複習這五題

> [!question]- 1. Swift 的 let 和 var 對應到 JavaScript 的什麼？
> 就重新賦值而言，Swift 的 `let` 像 JS 的 `const`，`var` 像 JS 的 `let`。先用 `let`，需要重新賦值再改 `var`。

> [!question]- 2. 要支援 iOS 16，又要用 iOS 17 的 API，該把 Target 調高嗎？
> 保留 Deployment Target 16。用 `if #available(iOS 17, *)` 選新功能，else 提供舊版做法。調到 17 會讓 iOS 16 無法安裝新版。

> [!question]- 3. App 切到背景後還能保證 WebSocket 持續收訊嗎？
> 不能。背景可能短暫執行，進入 Suspended 後無法執行程式碼。即使沒開省電模式也會發生。

> [!question]- 4. 如果記憶體不足，iOS 只會清快取嗎？
> 也可能直接終止已暫停的 App，不保證事先通知。草稿應在編輯或離開畫面時適時保存。

> [!question]- 5. 外部不再持有學生時，老師仍需管理學生。兩邊都用 weak 可以嗎？
> 若沒有其他強參考，學生就會被釋放。讓老師強持有學生，學生用 `weak` 回指老師。先問「誰需要讓誰活著？」

## 開發環境與發行

> [!question]- 6. 看到 LoginViewController.swift 就知道用了 UIKit 嗎？
> 副檔名只告訴你語言是 Swift。看到 `class LoginViewController: UIViewController` 才能判斷這個控制器使用 UIKit。

> [!question]- 7. 舊 UIKit 頁面要開啟 SwiftUI 詳情，必須重寫嗎？
> 不用。用 `UIHostingController` 包住 SwiftUI 畫面。反方向可用 `UIViewRepresentable` 或 `UIViewControllerRepresentable`。

> [!question]- 8. 為什麼 Windows 能練 Swift，卻不能只靠 Swift 編譯器建置完整 iOS App？
> 純 Swift 邏輯可在 Windows 練習。一般 Windows 工具鏈沒有 iOS SDK 和 SwiftUI，可能在 import 時就編譯失敗。

> [!question]- 9. Xcode、編譯器、SDK 和 Simulator 分別做什麼？
> Xcode 整合開發流程；編譯器轉換原始碼；SDK 提供目標平台的開發資源；Simulator 讓你在 Mac 上執行模擬器版本。

> [!question]- 10. Build 成功，卻裝不到實體 iPhone，先查什麼？
> 讀安裝錯誤。確認建置目的地是真機、手機版本符合最低需求，再檢查簽署、裝置授權和開發者模式。

> [!question]- 11. App 已簽署也通過審核，為何還要問相機權限？
> 簽署驗證來源與完整性，審核檢查上架規範。使用者仍有權決定是否允許 App 存取相機。

## 資料保存與生命週期

> [!question]- 12. 同一團隊的兩個 App 能直接讀取對方的沙盒嗎？
> 不能。可配置 App Groups，在獲授權的共用容器交換特定資料，各自的私人沙盒仍分開。

> [!question]- 13. 離線影片、播放快取與轉檔暫存各放哪裡？
> 使用者管理的文件放 Documents，App 管理的離線影片可放 Application Support。可重新取得的快取放 Caches，短期暫存放 tmp。

> [!question]- 14. 切回 App 看到剛才輸入的文字，證明已經存檔了嗎？
> 沒有。程序可能只是暫停，記憶體還在。重新啟動後能否恢復，要看是否有保存與還原機制。

> [!question]- 15. 暫停十分鐘後，每秒一次的 Timer 會補跑 600 次嗎？
> 不會。倒數計時可保存截止時間，恢復時用截止時間減去現在時間。

> [!question]- 16. 監控 App 暫停後，如何提醒使用者並補齊事件？
> 用 APNs 發送通知，回前景時向伺服器補查並恢復即時訂閱。推播可能延遲或漏送，不能當完整事件紀錄。

## ARC 與參考

> [!question]- 17. 兩個物件互相參考，外界已無法存取，JS 與 Swift 有何差別？
> 現代 JS 的 GC 可回收無法從根抵達的物件。Swift 的兩個 class 實例若互相強持有，強參考計數無法歸零。

> [!question]- 18. Strong 和 weak 差在哪裡？
> Strong 會讓實例繼續存在。`weak` 可以在實例存在時存取它，但不延長生命週期。實例釋放後弱參考自動變成 `nil`。

> [!question]- 19. a、b、d 強持有同一物件，c 是 weak。清掉 a、b 後呢？
> 還有 d 拉著物件，c 仍可讀取。若 d 是最後一個強參考，清掉 d 後實例釋放，c 變成 `nil`。

> [!question]- 20. let 和 weak 是同一種限制嗎？
> `let` 限制重新賦值。`weak` 描述持有關係。用 `let` 指向 class 實例仍可修改其允許修改的屬性。

## 選讀｜同步進階題

> [!question]- 21. 先補 REST，再訂閱 WebSocket，可能漏掉哪筆？
> REST 查到 150，訂閱生效前產生 151，訂閱後從 152 開始就漏了 151。可先確認訂閱、暫存事件，再補查合併並按唯一 ID 去重。

> [!question]- 22. 已存到 100，收到 151～153，101～150 只在記憶體。同步進度是多少？
> 最高收到 153，安全檢查點仍是 100。等 101～153 都完整持久化後才能推進到 153。若只有 101～150 已完整寫入，則可推進到 150。

> [!question]- 23. 為什麼要把事件和 Checkpoint 放在同一筆交易？
> 讓兩者一起提交或一起回滾。若先保存進度再當機，下次可能跳過根本沒有存好的事件。
