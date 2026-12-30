#!/bin/sh
set -eu
die() { echo "$*" >&2; exit 1; }
check_notes() {
  pattern='BEGIN .*PRIVATE KEY|github_pat_|gh[pousr]_[[:alnum:]]{20}|AKIA[A-Z0-9]{16}|sk-[[:alnum:]_-]{24}|https?://[^/ ]+@|bearer[[:space:]]+[[:alnum:]._~-]{10}|(password|密碼|token|secret|api[_-]?key)[[:space:]]*[:=][[:space:]]*[^[:space:]?),]{8}'
  if git grep -ilE -e "$pattern" "$@"; then
    die "疑似含有機密，停止公開同步。請檢查以上檔案。"
  else
    test "$?" = 1 || die "機密檢查失敗。"
  fi
}
cd "$(dirname "$0")/.."
check_scope() {
  count=$#
  for path do
    set -- "$@" ":(exclude,literal)$path"
  done
  shift "$count"
  git diff --quiet FETCH_HEAD HEAD -- . "$@" || die "包含其他檔案，停止推送。"
}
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
    untracked=$(git ls-files --others --exclude-standard)
    test -z "$untracked" && git diff --cached --quiet && git diff --quiet ||
      die "有本機變更，請先確認來源。"
    git fetch --no-tags origin refs/heads/main
    git merge-base --is-ancestor HEAD FETCH_HEAD || die "本機有未推送提交或歷史分歧。"
    git merge --ff-only FETCH_HEAD
    ;;
  finish|publish-lesson)
    mode=$1
    course=${2:-iOS}
    case "$course" in ''|.*|*/*|*\\*|*:*|*\**|*\?*|*\[*) die "科目名稱無效。" ;; esac
    prefix="03-Knowledge/$course/$course 學習"
    git diff --cached --quiet || die "已有暫存變更，停止提交。"
    shift
    if test "$#" -gt 0; then shift; fi
    message="更新 $course 學習紀錄"
    if test "$mode" = publish-lesson; then
      test "$#" -gt 0 || die "請逐一指定可公開的教材或字卡。"
      message="發布 $course 教材與學習紀錄"
      for file do
        case "$file" in
          03-Knowledge/"$course"/*.md) ;;
          *) die "僅接受當科 Markdown 路徑。" ;;
        esac
        case "$file" in
          */.*|*//*|*\\*|*:*|*\**|*\?*|*\[*|*.private.*|*.local.*|*/secrets/*)
            die "不允許此路徑。" ;;
        esac
        test -f "$file" && test ! -L "$file" || die "請指定一般檔案。"
        git check-ignore --no-index -q -- "$file" && die "檔案已排除。"
      done
    else
      test "$#" = 0 || die "finish 不接受額外檔案。"
    fi
    for file in "${prefix}進度.md" "${prefix}紀錄.md" "${prefix}評量.md"; do
      test -f "$file" && test ! -L "$file" || die "缺少一般檔案 $file"
      git ls-files --error-unmatch -- "$file" >/dev/null
    done
    set -- "${prefix}進度.md" "${prefix}紀錄.md" "${prefix}評量.md" "$@"
    check_notes --untracked -- "$@"
    if test "$mode" = publish-lesson; then
      git add --intent-to-add -- "$@"
    fi
    if ! git diff --quiet -- "$@"; then
      git commit --only -m "$message" -- "$@"
    fi
    git fetch --no-tags origin refs/heads/main
    git merge-base --is-ancestor FETCH_HEAD HEAD || die "遠端已有新進度，本機提交已保留。"
    test "$(git rev-parse HEAD)" != "$(git rev-parse FETCH_HEAD)" || exit 0
    extra=$(git rev-list --count FETCH_HEAD..HEAD)
    test "$extra" = 1 && test "$(git log -1 --format=%s)" = "$message" ||
      die "有其他本機提交，請先檢查。"
    check_scope "$@"
    check_notes HEAD -- "$@"
    git push origin HEAD:refs/heads/main
    ;;
  *) die "用法：sh .ai/sync.sh start | finish [科目] | publish-lesson 科目 教材路徑..." ;;
esac
