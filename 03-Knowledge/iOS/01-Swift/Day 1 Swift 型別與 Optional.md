# Day 1 Swift 型別與 Optional

[[iOS 學習進度|回進度]] · [[Day 1 Swift 自測字卡|展開自測]]

**型別複測 6／6。** 初次判斷可選鏈時，能猜對結果，卻把字串長度的型別也寫成 String?。複測已能分辨 Int?、Bool?、String? 和解包後的型別。

## 已完成的練習

- [x] 分辨 let 與 var，能解釋為何 Int 不能直接接收小數，並提出先統一數值型別再相加。
- [x] 分辨 nil、空字串、0，能用 ?? 和 if let 分別實作暱稱預設值。這輪 4／4。
- [x] 用兩個 guard let 分開檢查帳號與密碼，失敗時提前返回。
- [x] 判斷強制解包與可選鏈遇到 nil 時的差異。

## 型別複測的解題方法

先看最後取得的屬性或方法回傳什麼，再看整個運算是否仍可能是 nil。

```swift
let name: String? = "Hello"
let a = name?.isEmpty       // Bool?
let b = name?.count         // Int?
let c = name?.uppercased()  // String?
let d = name?.count ?? 0    // Int
let e = name?.isEmpty ?? false // Bool
let f = name!.count         // Int，若 name 為 nil 就崩潰
```

## 登入驗證回顧

原本的答案能檢查 nil。以下改用同名解包，加上空字串檢查，方便對照。程式尚未執行驗證。

```swift
func login(username: String?, password: String?) {
    guard let username, !username.isEmpty else {
        print("請輸入帳號")
        return
    }
    guard let password, !password.isEmpty else {
        print("請輸入密碼")
        return
    }
    print("開始登入")
}
```

| 帳號 | 密碼 | 預期輸出 |
| --- | --- | --- |
| nil | nil | 請輸入帳號 |
| "Tooru" | nil | 請輸入密碼 |
| "" | "abc" | 請輸入帳號 |
| "Tooru" | "abc" | 開始登入 |

原本只驗證 nil 的版本會讓第三列通過。這裡只檢查有沒有輸入，尚未驗證帳密是否正確。
