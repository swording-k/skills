#!/bin/bash
# NotionNext 博客一键部署脚本
# 用法: bash deploy.sh [项目路径]
# 项目路径默认为当前目录

set -e

PROJECT_DIR="${1:-$(pwd)}"
VERCEL_CLI="/Users/baojian/.workbuddy/binaries/node/workspace/node_modules/.bin/vercel"
NODE_BIN="/Users/baojian/.workbuddy/binaries/node/versions/22.22.2/bin/node"
NODE_PATH="/Users/baojian/.workbuddy/binaries/node/workspace/node_modules"

echo "=== NotionNext 博客部署 ==="
echo "项目目录: $PROJECT_DIR"
echo ""

# 检查 Vercel CLI 认证
echo "[1/3] 检查 Vercel 认证..."
if [ ! -f ~/.vercel/auth.json ]; then
    echo "  未认证，启动登录流程..."
    NODE_PATH=$NODE_PATH $NODE_BIN $VERCEL_CLI login --github
else
    WHOAMI=$(NODE_PATH=$NODE_PATH $NODE_BIN $VERCEL_CLI whoami 2>&1 | grep -v Warning | tail -1)
    echo "  已认证: $WHOAMI"
fi
echo ""

# 部署
echo "[2/3] 部署到 Vercel 生产环境..."
cd "$PROJECT_DIR"
NODE_PATH=$NODE_PATH $NODE_BIN $VERCEL_CLI --prod --yes 2>&1 | while IFS= read -r line; do
    echo "  $line"
done
echo ""

# 验证
echo "[3/3] 验证部署..."
sleep 3
BLOG_URL=$(grep -o 'https://[a-z0-9-]*\.vercel\.app' .vercel/project.json 2>/dev/null | head -1)
if [ -z "$BLOG_URL" ]; then
    BLOG_URL="https://baojian-notionnext-blog.vercel.app"
fi
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" --max-time 15 "$BLOG_URL" 2>/dev/null || echo "000")
if [ "$HTTP_CODE" = "200" ]; then
    echo "  博客首页: $BLOG_URL [HTTP $HTTP_CODE] ✅"
else
    echo "  博客首页: $BLOG_URL [HTTP $HTTP_CODE] ⚠️ (可能需要等待 CDN 刷新)"
fi
echo ""
echo "=== 部署完成 ==="
