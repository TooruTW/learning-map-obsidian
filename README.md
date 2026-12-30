# OBDB 學習筆記

在 Obsidian 開啟這個資料夾，從 Home.md 開始。在能讀取 AGENTS.md 或 CLAUDE.md 且能執行 Git 的 AI 中說「繼續教我 iOS」，下課時說「今天到這裡」。直接關閉視窗不會觸發存檔。

## 第一次連線

建立空白的 GitHub 私人儲存庫，確認已登入 Git，檢查首次提交的檔案及內容。以下 URL 請換成自己的私人庫網址，不要嵌入憑證。

```sh
git remote add origin https://github.com/OWNER/REPO.git
git push -u origin main
git config --local vault.remote https://github.com/OWNER/REPO.git
```

## 換電腦

安裝 Git 並登入同一帳號，在父資料夾執行下列指令。用 Obsidian 開啟複製下來的 OBDB 資料夾。每台電腦只需設定一次。

```sh
git clone https://github.com/OWNER/REPO.git OBDB
cd OBDB
git config --local user.name "OBDB Learner"
git config --local user.email learner@localhost
git config --local vault.remote https://github.com/OWNER/REPO.git
```

## 同步範圍

首次提交包含收件匣、知識筆記、範本、首頁及 AI 規則。日記、專案、解法、生活、附件與 Obsidian 設定預設留在本機。Git 不保存空資料夾。

課後只自動提交已追蹤的當科三份管理文件。新教材或其他變更需另行檢查提交。換機前確認推送成功，避免兩台電腦同時上課。詳見 [課堂同步與衝突處理](.ai/git.md)。
