# Day 1 Swift 自測字卡

[[Day 1 Swift 型別與 Optional|回學習成果]] · [[iOS 自測字卡|其他主題]]

每次做五題。先說出答案，再點箭頭核對。

## 易錯題

> [!question]- 1. 100.0 預設是 Float 還是 Double？
> Double。要用 Float 可寫成 `let price: Float = 100.0`。

> [!question]- 2. Int("25") 和 Int("abc") 的型別相同嗎？
> 都是 Int?。前者有值 25，後者為 nil。轉換成功不會改變回傳型別。

> [!question]- 3. age 是 Int? 且為 nil，age ?? 18 的值與型別？
> 18，Int。右側提供非可選的預設值。

> [!question]- 4. guard let 失敗時只印訊息，然後繼續往下走，會怎樣？
> 編譯失敗。else 必須離開目前作用域，函式中可用 return。

> [!question]- 5. name 是 String? 且內容為 "Swift"，name?.count 的值與型別？
> 有值 5，Int?。count 回傳整數，可選鏈可能得到 nil。

## 值與型別

> [!question]- 6. Swift 的 let、var 對應 JS 的什麼？
> 就重新賦值而言，分別對應 const、let。兩者宣告後都不能任意換型別。

> [!question]- 7. var count = 10 後能指定 20.5 嗎？
> 不能，已推斷為 Int。可一開始寫 `var count: Double = 10`。

> [!question]- 8. a 是 Int，b 是 Double，如何保留小數相加？
> `Double(a) + b`，先統一型別再相加。

> [!question]- 9. 暱稱是空字串，nickname ?? "訪客" 顯示什麼？
> 空字串。只有 nil 會觸發預設值。

> [!question]- 10. count 是 Int? 且有值 0，if let value = count 會成功嗎？
> 會。value 是 Int，值為 0，原本的 count 仍是 Int?。

## 解包與驗證

> [!question]- 11. 如何選擇 ??、if let 和 guard let？
> 有預設值用 ??。有值才執行一段程式用 if let。缺資料就提前離開、後面還要用解包值，選 guard let。

> [!question]- 12. guard let username else { return } 成功後，username 還是 String? 嗎？
> 若參數原為 String?，後續同名常數是 String。這是同名遮蔽，等同於 `guard let username = username else { return }`。

> [!question]- 13. username! 和 !username.isEmpty 的驚嘆號意思相同嗎？
> 前者強制解包，nil 會造成執行時崩潰。後者將已解包字串的 isEmpty 布林值反相。

> [!question]- 14. 兩個 guard 依序檢查帳號和密碼，失敗就印訊息並 return。兩者都 nil 會印幾次？
> 一次。第一個 return 就離開整個函式。

> [!question]- 15. name 是 String? 且為 nil。分開執行 name!.count、name?.count、name?.count ?? 0 結果如何？
> 第一個在執行時崩潰。第二個得到 Int? 的 nil。第三個得到 Int 的 0。
