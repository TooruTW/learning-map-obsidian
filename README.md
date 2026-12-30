# OBDB 學習筆記

在 Obsidian 開啟這個資料夾，從 Home.md 開始。在能讀取 AGENTS.md 或 CLAUDE.md 且能執行 Git 的 AI 中說「繼續教我 iOS」，下課時說「今天到這裡」。直接關閉視窗不會觸發存檔。

本儲存庫公開。請勿在筆記中加入真實帳密、個資或公司機密。忽略規則不會隱藏已追蹤的內容。

## 換電腦

安裝 Git 並登入同一帳號，在父資料夾執行下列指令。用 Obsidian 開啟複製下來的 OBDB 資料夾。每台電腦只需設定一次。

```sh
git clone https://github.com/TooruTW/learning-map-obsidian.git OBDB
cd OBDB
git config --local user.name "OBDB Learner"
git config --local user.email learner@localhost
git config --local vault.remote https://github.com/TooruTW/learning-map-obsidian.git
```

## 同步範圍

首次提交包含收件匣、知識筆記、範本、首頁及 AI 規則。日記、專案、解法、生活、附件與 Obsidian 設定預設留在本機。Git 不保存空資料夾。

私人資料請放在本機 `80-Private/` 的 Inbox、Work 或 Personal 子目錄。新電腦上按需建立，這些資料不會隨 Git 備份。公開的 00-Inbox 只放可公開的內容。

從 [學習總覽](Learning%20Map.md) 查看各科進度。Obsidian 啟用 Bases 後可直接顯示表格。共用教學方式見 [學習偏好](.ai/learner.md)。

一般課後由 finish 同步當科進度、紀錄和評量。另有確認可公開的當堂教材或字卡時，使用 publish-lesson 逐一指定，同時提交進度。換機前確認推送成功，避免兩台電腦同時上課。詳見 [課堂同步與衝突處理](.ai/git.md)。
