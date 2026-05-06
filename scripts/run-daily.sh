#!/usr/bin/env bash
set -euo pipefail

# ============================================
# 国内新闻聚合 - 日报生成脚本
# ============================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
LOG_DIR="$PROJECT_DIR/logs"

# 确保日志目录存在
mkdir -p "$LOG_DIR"

TIMESTAMP=$(date +"%Y-%m-%d_%H%M%S")
LOG_FILE="$LOG_DIR/run-${TIMESTAMP}.log"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

log "============================================"
log "  Horizon 国内新闻日报 - 开始生成"
log "============================================"

# 检查 .env 是否存在
if [ ! -f "$PROJECT_DIR/data/.env" ]; then
    log "✗ 错误：未找到 data/.env 配置文件"
    log "  请先运行: cp data/.env.example data/.env 并填入 API Key"
    exit 1
fi

# 检查 API Key 是否已配置
if grep -qE "ZHIPU_API_KEY=xxx\.|DEEPSEEK_API_KEY=sk-xxx" "$PROJECT_DIR/data/.env" 2>/dev/null; then
    log "✗ 错误：API Key 未配置"
    log "  请编辑 data/.env 填入你的 API Key"
    exit 1
fi

# 进入项目目录运行
cd "$PROJECT_DIR"

log "正在抓取新闻并生成日报..."

# 运行 Horizon
# --hours 参数可覆盖默认 24 小时时间窗口
HOURS_ARG="${1:-}"
if [ -n "$HOURS_ARG" ]; then
    log "时间窗口: ${HOURS_ARG} 小时"
    .venv/bin/horizon --hours "$HOURS_ARG" 2>&1 | tee -a "$LOG_FILE"
else
    log "时间窗口: 24 小时（默认）"
    .venv/bin/horizon 2>&1 | tee -a "$LOG_FILE"
fi

EXIT_CODE=${PIPESTATUS[0]:-0}

if [ "$EXIT_CODE" -eq 0 ]; then
    log ""
    log "============================================"
    log "  ✓ 日报生成成功！"
    log ""

    # 列出生成的日报文件
    TODAY=$(date +"%Y-%m-%d")
    if [ -d "$PROJECT_DIR/data/summaries" ]; then
        log "  生成的日报文件："
        ls -la "$PROJECT_DIR/data/summaries/"*"$TODAY"* 2>/dev/null | while read -r line; do
            log "    $line"
        done || log "  (未找到当日文件，请检查日志)"
    fi

    log ""
    log "  日报存放在: data/summaries/"
    log "============================================"
else
    log ""
    log "============================================"
    log "  ✗ 日报生成失败（退出码: $EXIT_CODE）"
    log "  请检查日志: $LOG_FILE"
    log "============================================"
    exit "$EXIT_CODE"
fi
