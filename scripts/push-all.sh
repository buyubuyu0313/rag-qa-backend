#!/usr/bin/env bash
# 推送到 Gitee（origin）和 GitHub（gh）；默认只在用户明确要求推送时手动执行。
set -u
cd "$(dirname "$0")/.." || exit 1
echo "仓库：$(basename "$PWD")"

check_env_guard() {
  local bad
  bad="$(git ls-files | grep -E '(^|/)\.env(\.|$)' | grep -v '\.env\.example$' || true)"
  if [ -n "$bad" ]; then
    echo "✗ 有 .env 类文件被 Git 跟踪，禁止推送："
    echo "$bad" | sed 's/^/   /'
    echo "  处理：git rm --cached <文件>"
    exit 1
  fi
  bad="$(git diff --cached --name-only | grep -E '(^|/)\.env(\.|$)' | grep -v '\.env\.example$' || true)"
  if [ -n "$bad" ]; then
    echo "✗ 暂存区里有 .env 类文件，禁止推送："
    echo "$bad" | sed 's/^/   /'
    echo "  处理：git restore --staged <文件>"
    exit 1
  fi
  if [ -e .env ] && ! git check-ignore -q .env; then
    echo "✗ .env 没有被 .gitignore 忽略，禁止推送"
    exit 1
  fi
}

check_env_guard
echo "密钥检查：.env 未进 Git ✓"

# rag_daily.md 是个人计划：永不上远端。若被 Git 跟踪，只把它从索引拿掉（本地文件保留），
# 不中断其它内容的推送。
if git ls-files --error-unmatch rag_daily.md >/dev/null 2>&1; then
  echo "! rag_daily.md 被 Git 跟踪 → 不推它：git rm --cached rag_daily.md（本地文件保留，其它照推）"
  git rm --cached --quiet rag_daily.md
  git commit -q -m "chore: 不再跟踪 rag_daily.md（个人计划，本地保留）" || true
fi

echo "→ 推 Gitee ..."
if ! git push origin HEAD; then
  echo "✗ Gitee 推送失败：检查网络或 Gitee 权限"
  exit 1
fi
echo "✓ Gitee 已同步"

if ssh -o ConnectTimeout=5 -o BatchMode=yes -T git@github.com 2>&1 | grep -q "successfully authenticated"; then
  echo "→ 推 GitHub ..."
  if git push gh HEAD; then
    echo "✓ GitHub 已同步"
  else
    echo "! GitHub 推送被拒，检查仓库地址或权限"
  fi
else
  echo "– GitHub 当前不可达，已跳过；网络恢复后再跑一次"
fi
