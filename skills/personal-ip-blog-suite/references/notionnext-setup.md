# NotionNext 从零搭建指南

## 原理：NotionNext 是怎么工作的

NotionNext 是一个开源的 Next.js 项目，把你的 Notion 数据库渲染成公开博客网站。

```text
你的 Notion 数据库（写文章的地方）
    ↓ NotionNext 通过 Notion 公开页面 API 读取
Next.js 构建（生成静态页面）
    ↓ 部署到 Vercel
公开博客网站（你的域名）
```

**关键点**：
- NotionNext 用的是 `react-notion-x` / `notion-client` 库（非官方 API），**不需要 Notion Integration token**
- 只需要你的 Notion 数据库页面开启 **Share to web**（公开分享），NotionNext 就能读取
- 你在 Notion 里写文章、改属性，博客会自动同步（ISR 模式）或重新部署后同步（静态导出模式）

**两种运行模式**：
- **ISR 模式（默认推荐）**：Vercel 部署后，Notion 内容更新会自动同步（有缓存延迟），不需要重新部署
- **静态导出模式（`EXPORT=true`）**：生成纯静态 HTML，API 路由不可用，每次更新 Notion 内容后必须重新部署

> 当前项目使用静态导出模式。新用户建议用默认 ISR 模式，更省事。

## 第一步：复制 Notion 模板

1. 注册登录 [Notion](https://www.notion.so/) 账号
2. 打开官方模板：https://tanghh.notion.site/02ab3b8678004aa69e9e415905ef32a5
3. 点击右上角 **Duplicate**，将模板复制到你的 Notion 空间
4. 在复制后的数据库中写文章：鼠标指向 title 列，点击出现的 **OPEN** 按钮即可编辑

数据库属性说明：

| 属性名 | 类型 | 说明 |
|--------|------|------|
| title | title | 文章标题 |
| type | select | Post（博文）/ Page（页面）/ Menu（菜单）/ Notice（公告） |
| status | select | Published（已发布）/ Draft（草稿）/ Invisible（隐藏） |
| slug | text | 文章 URL 标识，**纯 slug，不带前缀** |
| category | select | 分类 |
| tags | multi_select | 标签 |
| summary | text | 文章摘要 |
| date | date | 发布日期 |
| icon | text | emoji 图标 |

## 第二步：开启 Share to Web 并获取 Page ID

1. 在 Notion 数据库页面右上角点击 **Share**
2. 点击 **Publish** → 开启 **Share to web**
3. 复制共享链接

**如何提取 Page ID**：

Page ID 是共享链接中连续 32 位的字母和数字。只复制这 32 位字符串，不要复制 `?v=` 或 `?pvs=` 后面的参数。

示例一：
```
https://www.notion.so/yourname/02ab3b8678004aa69e9e415905ef32a5?v=b7eb215720224ca5827bfaa5ef82cf2d
                                              ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
                                              这 32 位就是 Page ID
```

示例二（新版 Notion 可能把标题放进链接）：
```
https://www.notion.so/yourname/Today-261c36d269a74acd97682af86d7bc9a0?pvs=4
                                         ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
                                         这 32 位就是 Page ID
```

记下你的 Page ID，下一步要用。

## 第三步：Fork NotionNext 代码

1. 注册登录 [GitHub](https://github.com/)（建议用 Gmail 等国际邮箱）
2. 打开 https://github.com/tangly1024/NotionNext/fork
3. 点击 **Create fork**

## 第四步：部署到 Vercel

### 方式 A：网页一键部署（推荐新手）

1. 注册登录 [Vercel](https://vercel.com/)（用 GitHub 账号登录）
2. 打开 https://vercel.com/new
3. 在仓库列表中选择 **NotionNext**（你 fork 的那个）
4. 在 **Environment Variables** 中添加：
   - 名称：`NOTION_PAGE_ID`
   - 值：你的 Page ID（第二步获取的 32 位字符串）
5. 点击 **Deploy**，等待 2-3 分钟

### 方式 B：Vercel CLI 部署

```bash
# 安装 Vercel CLI
npm i -g vercel

# 登录（设备授权流程，浏览器确认）
vercel login --github

# 在项目根目录部署到生产环境
vercel --prod --yes
```

如果使用静态导出模式，还需要添加环境变量：
- `EXPORT` = `true`

## 第五步：验证

部署完成后，访问 Vercel 分配的域名（如 `your-project.vercel.app`）。

```bash
# 用 curl 验证（不用浏览器，避免缓存干扰）
curl -s -o /dev/null -w "%{http_code}" https://your-project.vercel.app
# 应返回 200
```

如果首页能打开但看不到文章，检查：
1. Notion 数据库中文章的 `status` 是否为 `Published`
2. `type` 是否为 `Post`
3. `slug` 是否为纯 slug（**不带 `article/` 前缀**）
4. Notion 页面是否已开启 Share to web

## 第六步：选择主题

NotionNext 内置 25 个主题。在 `blog.config.js` 中修改 `THEME` 字段：

```javascript
THEME: 'simple',  // 个人博客推荐：simple, hexo, nobelium, typography
```

主题预览：https://preview.tangly1024.com/

主题全览：https://notionnext.tangly1024.com/user-guide/themes/THEMES_CATALOG

## 第七步：配置 blog.config.js

关键配置项：

```javascript
NOTION_PAGE_ID: '你的Page ID',  // 或在 Vercel 环境变量中设置
AUTHOR: '你的名字',
BIO: '一句话简介',
THEME: 'simple',               // 主题
LANG: 'zh-CN',                 // 语言
POST_URL_PREFIX: 'article',    // 文章 URL 前缀，决定 slug 拼接逻辑
```

## slug 规则（最重要的坑）

NotionNext 的 `generateCustomizeSlug` 函数会自动在 slug 前拼接 `POST_URL_PREFIX`（默认 `article`）。

- **正确**：slug = `my-post-slug` → URL = `/article/my-post-slug`
- **错误**：slug = `article/my-post-slug` → URL = `/article/article/my-post-slug`（双前缀，被过滤，文章不显示）

在 Notion 数据库里写 slug 时，**只写纯 slug，不要带 `article/` 前缀**。

## 常见问题

| 问题 | 原因 | 解决方案 |
|------|------|---------|
| 首页空白 | NOTION_PAGE_ID 错误或未配置 | 检查 Vercel 环境变量 |
| 首页有但文章不显示 | slug 带了前缀 / status 不是 Published / type 不是 Post | 检查 Notion 数据库属性 |
| 部署失败 | Node.js 版本过低 | 需要 Node.js >= 18 |
| Notion 内容更新但博客没变 | 静态导出模式需要重新部署 | 用 Vercel CLI 重新部署，或切换到 ISR 模式 |
