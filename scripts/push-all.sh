#!/usr/bin/env bash
# 推送到 Gitee（origin）和 GitHub（gh）；默认只在用户明确要求推送时手动执行。
set -u
cd "$(dirname "$0")/.." || exit 1
echo "仓库：$(basename "$PWD")"

if git ls-files --error-unmatch .env >/dev/null 2>&1; then
  echo "✗ .env 被 Git 跟踪，先 git rm --cached .env 再推"
  exit 1
fi
echo "密钥检查：.env 未被跟踪"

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
