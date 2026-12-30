# 2026 從 Vue 轉進 iOS 開發的學習重點

[[iOS 接手開發 Roadmap|接手路線]] · [[Vue 與 iOS 開發觀念對照|觀念對照]] · [[iOS 學習進度|回到目前進度]]

整理至 2026-12-30。選讀今年發表的 10 篇文章，另列 3 場 WWDC26 講座與技術文件。以下優先順序依「有 Vue／JavaScript 經驗、先維護 UIKit、再寫 SwiftUI」安排，並非產業使用率排名。

> [!important] 第一個值得突破的能力
> 點了「取消收藏」後，能沿著同一筆 ID，說出改到了哪份資料、誰收到變更、返回時誰刷新列表，以及哪個請求還可能覆蓋結果。這條路能追完，就有能力定位第一個跨頁 bug。

## 用一個 bug 測出前端直覺的邊界

假設清單裡只有 A 是收藏。詳情頁取消後，星號已經熄滅，返回「只看收藏」卻還看到 A。

在 JavaScript，若 `notes` 是普通物件陣列，`const detail = notes[0]` 讓兩處指向同一個物件。修改 `detail.isFavorite` 會反映到 `notes[0]`。換成下面的 Swift 程式，試著先預測最後兩行。

```swift
struct Note {
    let id: String
    var isFavorite: Bool
}

var notes = [Note(id: "A", isFavorite: true)]
var detail = notes[0]
detail.isFavorite = false

print(detail.isFavorite)
print(notes.filter { $0.isFavorite }.count)
```

> [!example]- 為什麼詳情頁和列表都「顯示正確」，使用者卻看到錯誤？
> 預期依序印出 `false`、`1`。兩頁各自忠實呈現手上的值。這裡的 `Note` 是 struct，改到的是詳情副本。若規格是按下儲存才生效，可以保留這個草稿，成功後把 ID 和新狀態交給列表的資料來源。若規格是立刻連動，就讓詳情透過 binding 或回呼更新同一份來源。兩種設計都要定義儲存失敗時的行為。
>
> 假設由列表負責寫回，新的收藏值為 `detail.isFavorite`，可以這樣更新記憶體中的原始陣列。
> ```swift
> if let index = notes.firstIndex(where: { $0.id == detail.id }) {
>     notes[index].isFavorite = detail.isFavorite
> }
> ```
> 再算一次收藏數應為 `0`。若找不到 ID，可能原資料已被移除，需依產品規格處理。這段尚未寫入磁碟或伺服器。

**容易漏掉的反例**：Swift 的 Array 本身是值型別，但如果元素是 class，複製陣列後，兩個陣列裡的元素仍可能指向同一個物件。分開問「新增元素會不會影響原陣列」與「改元素屬性會不會影響同一個物件」。先能推演結果，再讀 Copy-on-Write 如何節省複製成本。[Swift 語言手冊](https://docs.swift.org/latest/documentation/the-swift-programming-language/classesandstructures/)

## 接手舊案，先找第一個出錯的位置

拿到能跑的專案，先確認團隊使用的 Xcode、建置的 Scheme、最低支援 iOS 與測試帳號。重現一次，記下 A 的 ID。在下列位置逐一設中斷點，找到第一個跟預期不符的值。

| 觀察位置 | 成功取消後的預期 | 如果不符合，優先查什麼 |
| --- | --- | --- |
| 詳情頁送出的事件 | A、false，且確實送出 | 按鈕處理、儲存結果、delegate 或 closure 是否有接上 |
| 列表持有的原始資料 | A 還在，收藏值為 false | 是否只改了副本、寫錯 ID，或兩頁各建了一個資料模型 |
| 「只看收藏」的篩選結果 | 清單為空 | 是否讀到舊快取，或另外保存了一份過期的篩選陣列 |
| UIKit 列表實際使用的資料 | 顯示 0 列 | 查 data source、是否套用新 snapshot，或一般 table view 的刷新流程 |
| 稍後及重新啟動後 | A 仍未收藏 | 先看何時變回 true，再查舊回應、儲存失敗或啟動時載入的資料源 |

如果原始資料仍是 `true`，此時呼叫 `reloadData()` 只會把舊內容再畫一次。若原始資料與篩選都正確，才值得集中查畫面刷新。

## 五個要儘快適應的差異

### 1. 從「拿到物件」進一步問「拿到的是副本還是共用參考」

沿用 Vue 的 props 向下、事件向上。每讀到一次賦值或傳參，就確認型別是 struct 還是 class，誰有權寫回。Optional 已能讀懂後，下一個高回報練習是 Array、struct 和 class 的對照。不要為了讓兩頁同步，就把所有 model 改成 class。

### 2. 從元件掛載轉到 UIKit 的返回路徑與記憶體

沿著 `didSelectRowAt` 找出詳情頁如何建立、怎麼傳值，再逆向追 delegate、closure 或共用模型。列表留在導覽堆疊時，從詳情返回通常會再經過 [viewWillAppear](https://developer.apple.com/documentation/uikit/uiviewcontroller/viewwillappear%28_%3A%29)，不應預設它會重新載入整個 view。

再畫出誰持有誰。當畫面控制器保存一個 closure，closure 又強參考控制器時，就可能形成循環。先找出循環與預期存活時間，再決定在哪裡用 `[weak self]`。用中斷點觀察離開導覽堆疊後是否如預期執行 `deinit`。[Swift ARC 手冊](https://docs.swift.org/latest/documentation/the-swift-programming-language/automaticreferencecounting/)

### 3. 從 Vue 的 ref、computed、key 理解 SwiftUI 的狀態與身分

- `@State` 適合由此畫面擁有的暫時狀態，例如「只看收藏」。`@Binding` 讓子畫面讀寫外部提供的狀態。把傳入值複製進自己的 `@State` 時，要能說明為什麼需要一份獨立草稿。[Apple 的狀態管理說明](https://developer.apple.com/documentation/swiftui/managing-user-interface-state/)
- 收藏列表可以由原始資料和開關推導。像 Vue 的 computed 一樣思考相依資料，但 Swift 計算屬性本身沒有相同的快取保證。把 `body` 當作可反覆求值的畫面描述，讓網路請求留在有明確觸發條件的位置。
- 把 `v-for :key` 的經驗帶到 `ForEach`。會排序或刪除的資料要用穩定 ID。若每次讀取都重新產生 UUID，SwiftUI 可能視為另一列，遺失原有狀態。[Apple 的 ForEach 說明](https://developer.apple.com/documentation/swiftui/foreach/init%28_%3Acontent%3A%29)
- 先看支援版本。SwiftUI 從 iOS 17 起支援 Observation。舊案若仍支援 iOS 16，先讀懂現有的 `ObservableObject`、`@Published` 和 `@StateObject` 用法。[Apple 的模型資料說明](https://developer.apple.com/documentation/SwiftUI/Managing-model-data-in-your-app)

### 4. 從 await 走到取消、過期回應與主執行緒

搜尋先送出「s」，再送出「swift」。若「swift」先回來，慢到的「s」連錯誤訊息和 loading 都不該覆蓋新畫面。防抖能減少請求，仍要判斷誰有權更新畫面。

SwiftUI 的 [task(id:)](https://developer.apple.com/documentation/swiftui/view/task%28id%3Aname%3Apriority%3Afile%3Aline%3A_%3A%29) 會在 ID 改變時取消舊任務並重啟。Swift 採用[協作式取消](https://docs.swift.org/latest/documentation/the-swift-programming-language/concurrency/)，舊回呼仍可能回傳。寫入前檢查取消狀態與請求識別。用 `@MainActor` 保護 UI 狀態，仍要防止過期回應。`await` 代表可能暫停，也不保證耗時運算會移到背景。

### 5. 把畫面消失、工作完成、資料存妥分開驗證

搜尋字可以隨畫面重設，視窗可以恢復自己的選取項目，使用者已儲存的收藏則要能從產品指定的資料來源重新讀回。測試時分成「返回列表」「切到背景再回來」「結束後重新啟動」三次。若畫面從彈窗切換成雙欄，編輯工作可能還在繼續，別只因彈窗關閉就清空草稿。

## 2026 文章選讀

日期為原文發表日，依學習用途排序。**時間只夠三篇，先看第 1、3、5 篇。** 第 1 篇幫你預測程式結果，第 3 篇用來讀懂現有專案，第 5 篇可以直接沿用前端的搜尋經驗。

| 順序與日期 | 文章 | 帶著這個問題讀 |
| --- | --- | --- |
| 1 · 10/16 | Academia.sh [Structures and Classes](https://academia.sh/en/courses/swift/structures-and-classes) | 先讀 Assignment 與 Passing to a Function。複製後改一邊，另一邊會跟著變嗎？ |
| 2 · 08/30 | John Sundell [巢狀 closure 的 weak 捕獲警告](https://swiftbysundell.com/articles/warning-for-nested-weak-self-closure-captures/) | 內層已寫 weak，為什麼外層仍可能持有 self？ |
| 3 · 09/04 | Doximity [逐步把 iOS 動態牆從 UIKit 移到 SwiftUI](https://technology.doximity.com/articles/migrating-doximity-s-ios-newsfeed-to-swiftui-without-disrupting-users-or-development) | 哪一層負責捲動、重用和導覽？團隊如何逐段換掉 UI、驗證並保留回退能力？ |
| 4 · 06/17 | Nicholas Clooney [SwiftUI 狀態管理與 async/await 複習](https://blog.nicholas.clooney.io/posts/swiftui-state-async-and-patterns-refresher/) | 比較新舊狀態管理工具。哪個物件由畫面建立，哪個由外部提供？ |
| 5 · 09/14 | Natascha Fadeeva [打造反應快又可靠的 SwiftUI 搜尋](https://tanaschita.com/swiftui-responsive-race-free-debounce-search/) | 防抖、取消、結果驗證各自解決什麼問題？ |
| 6 · 11/30 | Natascha Fadeeva [用 SceneStorage 恢復畫面狀態](https://tanaschita.com/swiftui-scene-storage/) | 哪些狀態屬於單一視窗？哪些資料需要另外保存？ |
| 7 · 12/17 | 肘子 [從業務視角重新審視模態管理](https://fatbobman.com/zh/posts/rethinking-modal-management-from-a-business-perspective/)（中文） | 彈窗退場時，怎麼分辨使用者取消與版面切換？ |
| 8 · 04/06 | Majid Jabrayilov [替 SwiftUI List 做替代元件](https://swiftwithmajid.com/2026/04/06/building-list-replacement-in-swiftui/) | 自訂卡片樣式時，哪些原生導覽與視覺行為要自己補回？ |
| 9 · 07/01 | 肘子 [兩個 SwiftUI 動畫 Bug 排查小記](https://fatbobman.com/zh/posts/debugging-notes-on-two-swiftui-animation-bugs/)（中文） | 如何從父畫面重建和狀態更新時機找出動畫中斷的原因？ |
| 10 · 09/15 | Swift.org [Swift 6.4 Released](https://www.swift.org/blog/swift-6.4-released/) | 等讀懂專案的非同步流程，再看新版如何處理取消後的清理工作。 |

### WWDC26 講座與逐字稿

- [SwiftUI for Beginners Group Lab](https://developer.apple.com/videos/play/wwdc2026/8002/) 適合先看 View、State 和 Binding。試著解釋為什麼 View 值可以反覆建立，狀態仍能保留。
- [Use SwiftUI with AppKit and UIKit](https://developer.apple.com/videos/play/wwdc2026/272/) 講解逐步導入，示範主要用 AppKit。對照 Doximity 在 cell 中使用的 `UIHostingConfiguration`，若要從 UIKit 開啟整頁 SwiftUI，再看 [UIHostingController](https://developer.apple.com/documentation/swiftui/uihostingcontroller/)。
- [Profile, fix, and verify](https://developer.apple.com/videos/play/wwdc2026/268/) 用 Instruments 追查縮圖工作如何占用 Main Actor。學會先量測、再修正、用相同操作複測。

## 放回現有 Roadmap 的做法

| 階段 | 用一次練習取得的證據 |
| --- | --- |
| Day 1 複習完成後，Day 2–7 | 不用 Mac 也能先預測「複製陣列後 append」「改 struct 元素」「改 class 元素」的差異。能執行後再比對輸出。 |
| Day 8–10 | 用兩個假請求安排回傳順序。能指出哪一筆有權改資料、錯誤與載入狀態。 |
| Day 11–15 或先取得專案時 | 用真實 UIKit 列表畫出點擊、傳值、回傳、刷新路徑，記下檔名與方法名。環境尚未就緒就先紙上推演。 |
| Day 16–25 | 用同一功能比較「立刻生效」與「按儲存才生效」，各測取消最後一筆、儲存失敗與重新啟動。 |

第一個交付目標可以很小。能重現一個列表 bug，說清楚第一個錯值出現在哪裡，提出最小改動，並用回歸案例確認修正。自訂 Layout、完整架構選型與新版語法細節，都可等遇到相應需求再深入。
