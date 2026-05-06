#!/usr/bin/env bash
set -euo pipefail

# ============================================
# 国内新闻聚合 - 一键安装脚本
# ============================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

echo "============================================"
echo "  Horizon 国内新闻聚合 - 安装脚本"
echo "============================================"

# 1. 检查 Python >=3.11
echo ""
echo "[1/5] 检查 Python 版本..."
if command -v python3 &>/dev/null; then
    PY_VERSION=$(python3 -c "import sys; print(f'{sys.version_info.major}.{sys.version_info.minor}')")
    PY_MAJOR=$(python3 -c "import sys; print(sys.version_info.major)")
    PY_MINOR=$(python3 -c "import sys; print(sys.version_info.minor)")

    if [ "$PY_MAJOR" -lt 3 ] || ([ "$PY_MAJOR" -eq 3 ] && [ "$PY_MINOR" -lt 11 ]); then
        echo "  ✗ Python 版本 $PY_VERSION 低于 3.11，请升级 Python"
        exit 1
    fi
    echo "  ✓ Python $PY_VERSION"
else
    echo "  ✗ 未找到 python3，请先安装 Python >=3.11"
    exit 1
fi

# 2. 检查 uv 或 pip
echo ""
echo "[2/5] 检查包管理器..."
if command -v uv &>/dev/null; then
    PKG_MGR="uv"
    echo "  ✓ uv $(uv --version)"
elif command -v pip &>/dev/null; then
    PKG_MGR="pip"
    echo "  ✓ pip 可用"
else
    echo "  ✗ 未找到 uv 或 pip，请先安装其一"
    echo "    推荐: pip install uv"
    exit 1
fi

# 3. Horizon 已 clone（当前脚本在 Horizon 目录内）
echo ""
echo "[3/5] 检查 Horizon 项目..."
if [ -f "$PROJECT_DIR/pyproject.toml" ]; then
    echo "  ✓ Horizon 项目已就绪"
else
    echo "  ✗ 未找到 Horizon 项目 (pyproject.toml)"
    echo "    请确认脚本位于 Horizon/scripts/ 目录下"
    exit 1
fi

# 4. 安装依赖
echo ""
echo "[4/5] 安装 Horizon 依赖..."
cd "$PROJECT_DIR"
if [ "$PKG_MGR" = "uv" ]; then
    uv sync
else
    pip install -e .
fi
echo "  ✓ 依赖安装完成"

# 5. 检查 .env 配置
echo ""
echo "[5/5] 检查环境变量配置..."
ENV_FILE="$PROJECT_DIR/data/.env"
ENV_EXAMPLE="$PROJECT_DIR/data/.env.example"

if [ -f "$ENV_FILE" ]; then
    # 检查是否包含实际 API Key（不是 xxx 占位符）
    if grep -q "DEEPSEEK_API_KEY=sk-xxx" "$ENV_FILE" 2>/dev/null; then
        echo "  ⚠ data/.env 存在但 API Key 未配置"
        echo "    请编辑 data/.env 填入你的 DeepSeek API Key"
    else
        echo "  ✓ data/.env 已配置"
    fi
else
    if [ -f "$ENV_EXAMPLE" ]; then
        cp "$ENV_EXAMPLE" "$ENV_FILE"
        echo "  ⚠ 已从 .env.example 创建 data/.env"
        echo "    请编辑 data/.env 填入你的 DeepSeek API Key"
    else
        echo "  ⚠ 未找到 .env.example，请手动创建 data/.env"
    fi
fi

echo ""
echo "============================================"
echo "  安装完成！"
echo ""
echo "  下一步："
echo "  1. 编辑 data/.env 填入 API Key"
echo "  2. 运行 bash scripts/run-daily.sh 生成日报"
echo "============================================"
