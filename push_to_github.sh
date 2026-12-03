#!/usr/bin/env bash
# ============================================================
#  机器人控制工作空间 —— 一键推送到 GitHub 脚本
# ------------------------------------------------------------
#  使用方法:
#    1. 用编辑器打开本文件，把 GITHUB_TOKEN 的值替换成你的
#       Personal Access Token（或运行时通过环境变量传入）。
#    2. 执行:  bash push_to_github.sh
#
#  通过环境变量传入 token（推荐，不落地到磁盘）:
#     export GITHUB_TOKEN="ghp_xxxxxxxx"
#     bash push_to_github.sh
# ============================================================
set -euo pipefail

# ---------------- 配置区（按需修改） ----------------
GITHUB_USER="tbj6666"                          # GitHub 用户名
REPO_NAME="wheeled_ws"                      # 仓库名
REPO_DESC="轮式机器人工作空间：app端/主控端/底盘控制/驱动/导航/路径规划"   # 仓库描述
REPO_VISIBILITY="public"                    # public 公开 / private 私有
DEFAULT_BRANCH="main"                       # 默认分支
# --------------------------------------------------------

# 优先读取环境变量，其次读取本文件顶部的占位值
TOKEN="${GITHUB_TOKEN:-}"

if [ -z "$TOKEN" ]; then
    echo "❌ 未检测到 GITHUB_TOKEN。"
    echo "   请先设置 token（二选一）："
    echo "     方式1: export GITHUB_TOKEN=\"ghp_xxxx\" && bash push_to_github.sh"
    echo "     方式2: 编辑本脚本，把 TOKEN 赋值处填上你的 token"
    exit 1
fi

API="https://api.github.com"
REPO_URL="https://${GITHUB_USER}:${TOKEN}@github.com/${GITHUB_USER}/${REPO_NAME}.git"

echo "==> 1/5 初始化 git 仓库（如尚未初始化）"
if [ ! -d ".git" ]; then
    git init -b "$DEFAULT_BRANCH"
else
    echo "    已存在 .git，跳过初始化"
fi

echo "==> 2/5 配置远程仓库"
if git remote | grep -q origin; then
    git remote set-url origin "$REPO_URL"
else
    git remote add origin "$REPO_URL"
fi

echo "==> 3/5 在 GitHub 上创建仓库（如已存在则跳过）"
HTTP_CODE=$(curl -s -o /tmp/gh_repo_resp.json -w "%{http_code}" \
    -H "Authorization: token ${TOKEN}" \
    -H "Accept: application/vnd.github+json" \
    "$API/repos/${GITHUB_USER}/${REPO_NAME}")

if [ "$HTTP_CODE" = "200" ]; then
    echo "    仓库已存在，跳过创建"
elif [ "$HTTP_CODE" = "404" ]; then
    CREATE_CODE=$(curl -s -o /tmp/gh_repo_create.json -w "%{http_code}" \
        -X POST \
        -H "Authorization: token ${TOKEN}" \
        -H "Accept: application/vnd.github+json" \
        "$API/user/repos" \
        -d "{\"name\":\"${REPO_NAME}\",\"description\":\"${REPO_DESC}\",\"private\":$([ "$REPO_VISIBILITY" = "private" ] && echo true || echo false)}")
    if [ "$CREATE_CODE" = "201" ]; then
        echo "    ✅ 仓库创建成功"
    else
        echo "    ❌ 仓库创建失败，响应如下："
        cat /tmp/gh_repo_create.json
        exit 1
    fi
else
    echo "    ⚠️  查询仓库返回 HTTP $HTTP_CODE，响应如下："
    cat /tmp/gh_repo_resp.json
fi

echo "==> 4/5 添加文件并提交"
git add -A
if git diff --cached --quiet; then
    echo "    没有需要提交的变更"
else
    git -c user.name="${GITHUB_USER}" -c user.email="${GITHUB_USER}@users.noreply.github.com" \
        commit -m "初始化机器人控制工作空间：app端/主控端/底盘控制/驱动/导航/路径规划"
fi

echo "==> 5/5 推送到 GitHub"
# 绕过本机代理直连（避免代理 502 导致推送失败）
git -c http.proxy= -c https.proxy= push -u origin "$DEFAULT_BRANCH"

# 推送后清理 URL 中的 token，避免长期留在 git 配置里
git remote set-url origin "https://github.com/${GITHUB_USER}/${REPO_NAME}.git"

echo ""
echo "✅ 全部完成！仓库地址: https://github.com/${GITHUB_USER}/${REPO_NAME}"
