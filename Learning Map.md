# 學習總覽

在 Obsidian 點選進度頁名稱即可接續上課。下表直接讀取各科的進度屬性，新增進度頁後會自動列入。

```base
filters:
  and:
    - 'file.inFolder("03-Knowledge")'
    - 'note.type == "progress"'
properties:
  file.name:
    displayName: 進度頁
  note.course:
    displayName: 科目
  note.day:
    displayName: 第幾天
  note.stage:
    displayName: 階段
  note.topic:
    displayName: 目前主題
  note.next_action:
    displayName: 下一步
views:
  - type: table
    name: 各科進度
    order:
      - file.name
      - note.course
      - note.day
      - note.stage
      - note.topic
      - note.next_action
```

階段代碼依序為 learning（學習）、practice（練習）、review（複習）、completed（完成）。

## 課程入口

- [iOS 學習進度](03-Knowledge/iOS/iOS%20學習進度.md) · [[iOS 學習評量|評量]] · [[iOS 學習紀錄|紀錄]]
- AI、Backend、Frontend、Testing 尚未建立進度頁。開課時使用 [[90-Templates/學習進度|學習進度範本]]，填入科目並保留 `type: progress`。

GitHub 或未啟用 Obsidian 核心外掛 Bases 時，可直接從課程入口查看進度。
