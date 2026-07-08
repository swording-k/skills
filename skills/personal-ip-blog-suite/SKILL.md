---
name: personal-ip-blog-suite
description: "个人 IP 数字基建全套工作流：NotionNext 博客搭建、Notion 数据库配置、ObsidianToMP 微信公众号发布、小红书自动同步、抖音手动发布、Vercel 部署。适用于从零搭建个人博客和知识库、发布文章到多平台、排查发布问题。触发场景：用户要求发布文章、搭建博客、配置公众号发布、文章不显示需要排查、或想了解个人 IP 内容工作流。"
agent_created: true
---

# Personal IP Blog Suite

## Overview

个人 IP 数字基建的完整工作流，覆盖从内容创作到多平台发布再到博客沉淀的全链路。

核心原则：**平台优先，博客精选。**

公众号、小红书、抖音负责被看见和互动；NotionNext 博客负责长期沉淀代表作、作品集和个人品牌背书。不是每篇文章都同步博客，只有重要文章和长期有价值的文章才进入 NotionNext。

## 原理：这套系统是怎么工作的

### 整体架构

```text
                    ┌─ 微信公众号（ObsidianToMP 插件上传草稿）→ 手动发布
                    │      ↓ 公众号发布后自动触发
                    │   小红书（小红书 App 绑定微信，自动同步生成图文）
Markdown 主稿 ──────┤
                    ├─ 抖音（抖音创作平台网页版，手动上传 Markdown 文件）
                    └─ NotionNext 博客（Notion MCP + Vercel CLI 部署）
```

单一主稿，各平台按自身机制发布。不需要为每篇文章写多个版本。

三层正源分离：
- **本地 Markdown**：公众号/多平台主稿和长期备份
- **Notion 数据库**：博客内容正源
- **Vercel/NotionNext**：把 Notion 内容构建成公开博客

### 各组件原理

**NotionNext**：开源 Next.js 项目，用 `react-notion-x` / `notion-client` 库通过 Notion 公开页面 API 读取你的 Notion 数据库内容，渲染成博客网站。**不需要 Notion Integration token**，只需要 Notion 页面开启 Share to web。

**ObsidianToMP（NoteToMP）**：Obsidian 插件，调用微信公众号官方 API 把 Markdown 笔记上传到公众号草稿箱。需要配置公众号 AppID 和 AppSecret，需要 IP 白名单。

**小红书自动同步**：小红书 App 绑定微信后，公众号发布的新文章会自动同步到小红书生成图文。不需要额外工具。

**Vercel**：免费托管平台，部署 NotionNext 项目。支持两种模式：ISR（自动同步 Notion 更新）和静态导出（每次更新需重新部署）。

## 内容目录结构

```text
content/
├─ inbox/       # 选题卡、粗略想法、待写稿
├─ publish/     # 最终 Markdown 主稿
├─ review/      # 标题备选、发布检查清单
├─ assets/      # 每篇文章的本地配图源文件
├─ WORKFLOW.md  # 长期工作流说明
└─ AGENT_HANDOFF.md # Agent 交接文档
```

## 快速开始：发布一篇文章

### 1. 写主稿

写高质量 Markdown 主稿，保存到 `content/publish/<slug>.md`。

推荐 frontmatter：

```yaml
---
标题: "文章标题"
作者: "Skyler Yang"
摘要: "一句话摘要"
公众号: "宝剑Skyler"
样式: "obsidian-light"
slug: "my-post-slug"
category: "Personal IP"
tags: ["AI", "个人IP"]
date: "YYYY-MM-DD"
---
```

写作风格：第一人称、真实经历、观点明确。不要写成营销软文。

### 2. 发布到微信公众号

通过 ObsidianToMP 插件上传草稿到公众号草稿箱，然后在公众号后台确认发布。

详细流程见 `references/wechat-publish.md`。

### 3. 小红书（自动同步）

公众号发布后，小红书 App 会自动收到通知并生成图文，在小红书 App 内确认发布即可。不需要单独操作。

详见 `references/multi-platform-adapt.md`。

### 4. 抖音（手动，可选）

在抖音创作平台（creator.douyin.com）手动上传 Markdown 文件，调整格式后发布。不是每篇都适合抖音，看内容决定。

详见 `references/multi-platform-adapt.md`。

### 5. 发布到博客（仅重要文章）

通过 Notion MCP 在 Notion 数据库创建页面，再用 Vercel CLI 部署。

详细流程见下方「博客发布流程」和 `references/troubleshooting.md`。

## 博客发布流程

### Step 1: Notion 数据库创建文章

通过 Notion MCP 连接器创建页面，设置属性：

| 属性 | 值 | 注意事项 |
|------|-----|---------|
| title | 文章标题 | 必填 |
| status | `Published` | 必须是 Published 才会显示 |
| type | `Post` | 必须是 Post |
| slug | `my-post-slug` | **纯 slug，不带任何前缀！** |
| category | `Personal IP` 等 | |
| tags | `AI` / `个人IP` 等 | |
| date | `2026-07-08` | 发布日期 |
| summary | 一句话摘要 | |
| icon | emoji | |

**slug 规则（最重要）**：
- NotionNext 的 `generateCustomizeSlug` 会自动在 slug 前拼接 `POST_URL_PREFIX`（默认 `article`）
- 如果 slug 写成 `article/my-post`，拼接后变成 `article/article/my-post`（双前缀）
- `checkSlugHasOneSlash` 会过滤掉含多个 `/` 的路径，文章不会显示
- **正确**：`slug = my-post-slug`
- **错误**：`slug = article/my-post-slug`

### Step 2: Vercel CLI 部署

如果博客使用静态导出模式（`EXPORT=true`），修改 Notion 后必须重新部署。ISR 模式则自动同步，不需要重新部署。

```bash
bash scripts/deploy.sh
```

或手动执行：

```bash
# 首次需认证
vercel login --github  # 设备授权流程，浏览器确认

# 部署到生产环境
vercel --prod --yes
```

部署约 3 分钟。

### Step 3: 验证

```bash
curl -s --max-time 15 "https://<blog-url>/article/<slug>" | grep -o '<title>.*</title>'
```

用 curl 而非 WebFetch 检查（WebFetch 有缓存）。

## 首次使用检查清单

新用户或新 Agent 接手项目时，按此清单确认配置是否就绪：

### NotionNext 博客
- [ ] Notion 数据库已从官方模板复制（模板地址见 `references/notionnext-setup.md`）
- [ ] Notion 页面已开启 Share to web
- [ ] 已获取 Page ID（32 位字符串）
- [ ] Vercel 项目已创建，环境变量 `NOTION_PAGE_ID` 已配置
- [ ] blog.config.js 中 AUTHOR、BIO、THEME 等已自定义
- [ ] 博客首页能正常访问（返回 200）
- [ ] Vercel CLI 已认证（`vercel login --github`）

### 微信公众号
- [ ] ObsidianToMP（NoteToMP）插件已安装并启用
- [ ] AppID 和 AppSecret 已配置在插件设置中
- [ ] 当前公网 IP 已加入公众号 IP 白名单
- [ ] 测试上传一篇草稿成功

### 小红书
- [ ] 小红书 App 已绑定微信
- [ ] 公众号发布后小红书能收到同步通知

### 抖音
- [ ] 抖音创作平台（creator.douyin.com）可正常登录
- [ ] 了解手动上传 Markdown 的流程

### Notion MCP（如使用 AI Agent 发布）
- [ ] WorkBuddy 中 Notion 连接器已激活
- [ ] 能通过 MCP 工具搜索和创建 Notion 页面

## 从零搭建指南

新用户搭建个人博客和发布系统，按以下顺序操作：

1. **NotionNext 搭建** — 见 `references/notionnext-setup.md`
2. **微信公众号配置** — 见 `references/wechat-publish.md`
3. **多平台发布流程** — 见 `references/multi-platform-adapt.md`
4. **问题排查** — 见 `references/troubleshooting.md`

## 文末入口策略

平台规则（2026-07 保守判断）：

- **公众号**：可加文字链接（个人主页 + 博客原文），不默认强塞二维码
- **小红书**：自动同步自公众号，注意文末链接可能需要手动删除
- **抖音**：不默认放站外网址、二维码、联系方式，避免被判定为导流

固定入口：

```text
个人网站：https://swording-k.github.io
个人博客：https://baojian-notionnext-blog.vercel.app
```

## 最终回复要求

完成发布后，必须说明：
- 主稿文件路径
- 公众号草稿是否成功（附 media_id）
- 博客是否成功部署（附 URL 和 HTTP 验证结果）
- 有哪些失败或需人工步骤
- Git commit hash（如有提交）
