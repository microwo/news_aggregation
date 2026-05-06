# 国内新闻聚合 - 基于 Horizon + RSSHub

> AI 驱动的国内新闻聚合日报系统。每日自动抓取科技媒体与社交热榜，通过 AI 评分筛选，生成中文日报。

## 快速开始

### 1. 环境要求

- Python >= 3.11
- uv（推荐）或 pip
- 智谱 GLM API Key（或其他兼容 OpenAI 格式的国内大模型 Key）

### 2. 一键安装

```bash
cd Horizon
bash scripts/setup-cn.sh
```

### 3. 配置 API Key

```bash
cp data/.env.example data/.env
# 编辑 data/.env，填入你的智谱 GLM API Key
```

### 4. 生成日报

```bash
bash scripts/run-daily.sh
```

日报将保存在 `data/summaries/` 目录下。

## 配置说明

### 核心文件

| 文件 | 说明 |
|---|---|
| `data/config.json` | 主配置文件（RSS 源、AI 设置、过滤规则） |
| `data/.env` | API Key 等敏感信息（不提交到 Git） |
| `data/.env.example` | 环境变量模板 |

### AI 模型配置

默认使用 **智谱 GLM-4-Flash**，如需切换：

**切换到 DeepSeek：**
1. 编辑 `data/.env`，填入 `DEEPSEEK_API_KEY`
2. 编辑 `data/config.json`：
```json
"ai": {
  "model": "deepseek-chat",
  "base_url": "https://api.deepseek.com",
  "api_key_env": "DEEPSEEK_API_KEY"
}
```

**切换到通义千问：**
1. 编辑 `data/.env`，填入 `DASHSCOPE_API_KEY`
2. 编辑 `data/config.json`：
```json
"ai": {
  "provider": "dashscope",
  "model": "qwen-plus",
  "api_key_env": "DASHSCOPE_API_KEY"
}
```

## RSS 源列表

### 科技媒体（tech-media）— 原生 RSS

| 名称 | 来源 | 类型 |
|---|---|---|
| 36氪 | 原生 RSS | 科技/创投 |
| InfoQ 中文 | RSSHub 路由 | 技术资讯 |
| 掘金热门 | RSSHub 路由 | 开发者社区 |
| 开源中国 | 原生 RSS | 开源动态 |
| IT之家 | 原生 RSS | 科技数码 |
| 虎嗅 | 原生 RSS | 商业科技 |
| 钛媒体 | 原生 RSS | 科技财经 |

### 社交热榜（trending）— RSSHub 公版

| 名称 | 来源 | 类型 |
|---|---|---|
| 知乎热榜 | rsshub.app | 综合热点 |
| 微博热搜 | rsshub.app | 社交热搜 |
| B站热门 | rsshub.app | 视频热门 |

### 开源动态（oss）

| 名称 | 来源 | 类型 |
|---|---|---|
| GitHub Trending | 原生 RSS | 开源趋势 |

## 定时任务

配置 cron 每日自动生成日报：

```bash
# 编辑 crontab
crontab -e

# 每天早上 8:00 生成日报
0 8 * * * cd /path/to/Horizon && /bin/bash scripts/run-daily.sh >> logs/cron.log 2>&1

# 每天早上 8:00 和晚上 20:00 各生成一次
0 8,20 * * * cd /path/to/Horizon && /bin/bash scripts/run-daily.sh >> logs/cron.log 2>&1
```

## 切换到自建 RSSHub

当公版 `rsshub.app` 不稳定时，可自建 RSSHub 实例：

1. 一条 Docker 命令部署：
```bash
docker run -d --name rsshub -p 1200:1200 diygod/rsshub
```

2. 修改 `data/config.json` 中所有 `https://rsshub.app` 为 `http://你的IP:1200`

3. 重新运行即可，无需其他改动

## FAQ

**Q: 日报是空的，没有内容？**
A: 检查以下几点：
- 网络是否能访问 rsshub.app 和国内 RSS 源
- AI API Key 是否有效
- 查看 `logs/` 目录下的日志文件

**Q: 如何添加新的 RSS 源？**
A: 编辑 `data/config.json` 的 `sources.rss` 数组，添加格式：
```json
{
  "name": "源名称",
  "url": "https://RSS地址",
  "enabled": true,
  "category": "分类名"
}
```

**Q: AI 评分太严格/太宽松？**
A: 修改 `data/config.json` 中的 `filtering.ai_score_threshold`：
- 值越低，入选新闻越多（如 5.0）
- 值越高，入选新闻越少（如 8.0）

**Q: 如何只获取热榜不要科技媒体？**
A: 在 `config.json` 中将不需要的 RSS 源设为 `"enabled": false`。
