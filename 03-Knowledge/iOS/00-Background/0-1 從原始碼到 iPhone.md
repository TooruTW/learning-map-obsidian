# 0-1 從原始碼到 iPhone

[[iOS 接手開發 Roadmap|課程進度]] · [[0-2 從 Vue 到原生 App|下一堂 →]]

今天不用安裝工具。假設你接到第一張工單：「舊列表點進去後，新增一個 SwiftUI 詳情頁。」一小時後，試著向同事說明你會先看哪個檔案，以及如何讓測試人員試用。

## 0–10 分｜先猜再讀

同事說「這個專案早就用 Swift 了，但還在用 UIKit」。這句話矛盾嗎？先寫下你的直覺。

我的猜測：
不矛盾，可能是指已經不是 OBJECT-C 了 但還沒到最新的開發方式

## 10–25 分｜認出專案裡的角色

| 看到什麼 | 負責什麼 | 用 Vue 經驗理解 |
| --- | --- | --- |
| Swift、Objective-C | 寫邏輯與呼叫系統功能的程式語言 | 跟 JavaScript 一樣屬於語言這一層 |
| UIKit、SwiftUI | 建立畫面、接收操作 | SwiftUI 依狀態描述畫面，這點很像 Vue |
| iOS SDK | 建置時提供 iOS 平台的 API 定義與相關資源 | 讓編譯工具知道平台提供什麼 |
| Xcode | 編輯、建置、執行、除錯、封裝 | 涵蓋編輯器、建置工具和除錯工具的工作 |
| Simulator | 在 Mac 上執行模擬裝置的版本 | 可測流程，但硬體行為還得用真機驗證 |

早期 iPhone 專案常用 Objective-C 搭配 UIKit。Swift 在 2014 年推出，SwiftUI 到 2019 年才登場。團隊可以先換語言，之後逐頁導入新 UI。於是你會在同一個專案看到幾代寫法。

**為什麼等 Mac？** Windows 也能練 Swift 的資料模型和篩選邏輯。等 Mac 是為了使用 Xcode、iOS SDK 和 Simulator 跑公司 App。今天先練辨識程式碼。

## 25–40 分｜從程式碼找證據

以下是教學片段，省略畫面細節。先圈出兩個類別或型別名稱，再看答案。

```swift
import UIKit
import SwiftUI

final class NotesViewController: UIViewController {
    func showDetail() {
        let page = UIHostingController(rootView: NoteDetailView())
        present(page, animated: true)
    }
}

struct NoteDetailView: View {
    var body: some View { Text("筆記詳情") }
}
```

> [!question]- 哪裡看得出來是舊畫面開新畫面？
> NotesViewController 繼承 UIKit 的 UIViewController。NoteDetailView 遵循 SwiftUI 的 View。UIHostingController 把 SwiftUI 畫面包成 UIKit 可以顯示的控制器，present 再把它呈現出來。兩邊都用 Swift。

> [!question]- 如果點列表完全沒反應，第一個檢查點在哪？
> 先確認點擊事件有沒有呼叫 showDetail。這段只定義了方法，看不到誰呼叫它。若已經進入方法，再看畫面是否順利呈現。

## 40–50 分｜從按 Run 到交給同事

1. **選目標**。在 Xcode 選 Scheme（怎麼建置與執行）和目的地（模擬器或真機）。
2. **建置**。編譯器把原始碼轉成目標平台能執行的程式，連結所需程式庫，並把圖片等資源組成 App。模擬器版本不能直接拿去裝在 iPhone。
3. **自己驗證**。用模擬器試點擊與返回。要裝上自己的測試機，還需符合開發簽署與裝置授權條件。簽署讓系統驗證來源與內容完整性，描述檔則約束允許的 App、能力和適用裝置等條件。
4. **交給測試人員**。若團隊使用 TestFlight，通常會封存發行版本、上傳 App Store Connect，再指派測試群組。這條路跟自己按 Run 不同。
5. **正式上架**。若要在 App Store 公開發布，還要選擇建置版本、準備商店資料、提交審查並安排發行。

## 50–60 分｜用自己的話交接

- [ ] 我能解釋為什麼 .swift 副檔名不足以辨認 UI 框架。
- [ ] 我能指出上面片段缺少哪段點擊流程。
- [ ] 我能說明「模擬器能跑，但真機安裝失敗」時，為什麼要先看目的地和簽署錯誤。

我的三句交接紀錄：

1. 列表用的是……
2. 要接入詳情頁，我會……
3. 要交給測試人員，我會先確認……

延伸閱讀：[Swift Windows 環境](https://www.swift.org/install/windows/) · [Apple 混合畫面](https://developer.apple.com/documentation/SwiftUI/UIHostingController) · [執行到裝置](https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices) · [測試及發行](https://developer.apple.com/documentation/xcode/distributing-your-app-for-beta-testing-and-releases)
