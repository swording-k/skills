# personal-ip-blog-suite

个人 IP 数字基建全套工作流 Skill：从 NotionNext 博客搭建到多平台内容发布。

## 功能

- **NotionNext 博客**：Notion 数据库作 CMS + Vercel 部署，自动同步
- **微信公众号**：ObsidianToMP 插件上传草稿，手动发布
- **小红书**：公众号发布后自动同步生成图文
- **抖音**：创作平台网页版手动上传 Markdown
- **一键部署脚本**：`scripts/deploy.sh`

## 文件结构

```
personal-ip-blog-suite/
├── SKILL.md                          # 主工作流文档
├── references/
│   ├── notionnext-setup.md           # 从零搭建 NotionNext（含原理、模板、部署）
│   ├── wechat-publish.md             # ObsidianToMP 插件配置和公众号发布流程
│   ├── multi-platform-adapt.md       # 小红书/抖音发布机制（非改写模板）
│   └── troubleshooting.md            # 文章不显示、部署失败等排查指南
└── scripts/
    └── deploy.sh                     # Vercel CLI 一键部署脚本
```

## 安装

```bash
# 方式 1：直接复制到 WorkBuddy skills 目录
cp -r skills/personal-ip-blog-suite ~/.workbuddy/skills/

# 方式 2：git clone
git clone https://github.com/swording-k/skills.git
cp -r skills/personal-ip-blog-suite ~/.workbuddy/skills/
```

## 使用

安装后，在 WorkBuddy 对话中说：
- "帮我发一篇文章到博客"
- "搭建个人博客"
- "配置公众号发布"
- "文章在博客上不显示"

WorkBuddy 会自动加载此 Skill 并按流程执行。

## 适用场景

1. **从零搭建**：新用户想建立 NotionNext 博客 + 公众号发布体系
2. **日常发布**：已有配置的用户写完文章后发布到各平台
3. **排查问题**：文章不显示、部署失败、公众号上传失败

## 核心原则

**平台优先，博客精选。** 公众号、小红书、抖音负责被看见和互动；NotionNext 博客负责长期沉淀代表作。不是每篇文章都同步博客，只有重要文章才进入 NotionNext。

## 技术栈

| 组件 | 技术 | 说明 |
|------|------|------|
| 博客 | NotionNext (Next.js) | Notion 数据库作 CMS |
| 部署 | Vercel | 自动 CI/CD |
| 公众号 | ObsidianToMP | Obsidian 插件 |
| 小红书 | 公众号绑定同步 | 自动生成图文 |
| 抖音 | 创作平台网页版 | 手动上传 |
