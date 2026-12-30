#!/bin/sh
set -eu
die() { echo "$*" >&2; exit 1; }
check_notes() {
  pattern='BEGIN .*PRIVATE KEY|github_pat_|gh[pousr]_[[:alnum:]]{20}|AKIA[A-Z0-9]{16}|sk-[[:alnum:]_-]{24}|https?://[^/ ]+@|bearer[[:space:]]+[[:alnum:]._~-]{10}|(password|密碼|token|secret|api[_-]?key)[[:space:]]*[:=][[:space:]]*[^[:space:]?),]{8}'
  if git grep -ilE "$pattern" "$@"; then
    die "疑似含有機密，停止公開同步。請檢查以上檔案。"
  else
    test "$?" = 1 || die "機密檢查失敗。"
  fi
}
cd "$(dirname "$0")/.."
test -d .git || die "請先初始化 Vault 的 Git。"
test "$(git branch --show-current)" = main || die "僅同步 main。"
approved=$(git config --local --get vault.remote || :)
test -n "$approved" || die "尚未設定同步位置，僅保存本機資料。"
test "$(git remote get-url --all origin)" = "$approved" &&
  test "$(git remote get-url --push --all origin)" = "$approved" ||
  die "origin 與已確認的位置不同。"
for state in MERGE_HEAD REBASE_HEAD rebase-merge rebase-apply CHERRY_PICK_HEAD REVERT_HEAD; do
  test ! -e ".git/$state" || die "請先處理未完成的 Git 操作。"
done
case "${1:-}" in
  start)
    changes=$(git status --porcelain)
    test -z "$changes" || die "有本機變更，請先確認來源。"
    git fetch --no-tags origin refs/heads/main
    git merge-base --is-ancestor HEAD FETCH_HEAD || die "本機有未推送提交或歷史分歧。"
    git merge --ff-only FETCH_HEAD
    ;;
  finish)
    course=${2:-iOS}
    case "$course" in ''|.*|*/*|*\\*|*:*|*\**|*\?*|*\[*) die "科目名稱無效。" ;; esac
    prefix="03-Knowledge/$course/$course 學習"
    set -- "${prefix}進度.md" "${prefix}紀錄.md" "${prefix}評量.md"
    git diff --cached --quiet || die "已有暫存變更，停止提交。"
    for file do
      test -f "$file" && test ! -L "$file" || die "缺少一般檔案 $file"
      git ls-files --error-unmatch -- "$file" >/dev/null
    done
    if ! git diff --quiet -- "$@"; then
      check_notes -- "$@"
      git commit --only -m "更新 $course 學習紀錄" -- "$@"
    fi
    git fetch --no-tags origin refs/heads/main
    git merge-base --is-ancestor FETCH_HEAD HEAD || die "遠端已有新進度，本機提交已保留。"
    test "$(git rev-parse HEAD)" != "$(git rev-parse FETCH_HEAD)" || exit 0
    extra=$(git rev-list --count FETCH_HEAD..HEAD)
    test "$extra" = 1 && test "$(git log -1 --format=%s)" = "更新 $course 學習紀錄" ||
      die "有其他本機提交，請先檢查。"
    git diff --quiet FETCH_HEAD HEAD -- . ":(exclude)$1" ":(exclude)$2" ":(exclude)$3" ||
      die "包含其他檔案，停止推送。"
    check_notes HEAD -- "$@"
    git push origin HEAD:refs/heads/main
    ;;
  *) die "用法：sh .ai/sync.sh start 或 finish [科目]" ;;
esac
