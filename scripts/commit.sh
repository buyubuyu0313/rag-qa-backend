#!/usr/bin/env bash
# 每天的提交入口：查 .env（不准进 Git）→ 跑测试 → git add -A → 复查暂存区 → commit。
# 用法：bash scripts/commit.sh "day01: Git 工作流 + 项目地图"
# 只 commit，不 push；要推送再跑 bash scripts/push-all.sh
set -euo pipefail
cd "$(dirname "$0")/.." || exit 1

MSG="${1:-}"
if [ -z "$MSG" ]; then
  echo "用法：bash scripts/commit.sh \"提交说明\""
  exit 1
fi

check_env_guard() {
  local bad
  bad="$(git ls-files | grep -E '(^|/)\.env(\.|$)' | grep -v '\.env\.example$' || true)"
  if [ -n "$bad" ]; then
    echo "✗ 有 .env 类文件被 Git 跟踪：禁止提交"
    echo "$bad" | sed 's/^/   /'
    echo "  处理：git rm --cached <文件>"
    exit 1
  fi
  bad="$(git diff --cached --name-only | grep -E '(^|/)\.env(\.|$)' | grep -v '\.env\.example$' || true)"
  if [ -n "$bad" ]; then
    echo "✗ 暂存区里出现 .env 类文件：禁止提交"
    echo "$bad" | sed 's/^/   /'
    echo "  处理：git restore --staged <文件>"
    exit 1
  fi
  if [ -e .env ] && ! git check-ignore -q .env; then
    echo "✗ .env 没有被 .gitignore 忽略：禁止提交（先把 .env 写进 .gitignore）"
    exit 1
  fi
}

check_env_guard
echo "密钥检查：.env 不会被提交 ✓"

bash scripts/test.sh
git add -A
check_env_guard

if git diff --cached --quiet; then
  echo "没有可提交的改动。"
  exit 0
fi

git diff --cached --stat | tail -n 15
git commit -m "$MSG"
echo "✓ 已提交：$(git log --oneline -1)"
echo "（没有推送；要推再跑 bash scripts/push-all.sh）"
