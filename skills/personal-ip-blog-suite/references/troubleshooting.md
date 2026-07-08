# 问题排查指南

## 博客文章不显示

### 按顺序排查

#### 1. 检查 slug 格式（最常见问题）

用 Notion MCP fetch 文章页面，确认 slug 属性值。

- slug **不能**和 `POST_URL_PREFIX`（默认 `article`）重复，否则会生成双前缀被过滤
- **正确**：`my-post-slug`
- **错误**：`article/my-post-slug`（会生成 `article/article/my-post-slug`，被过滤）

修复：用 Notion MCP update-page 修改 slug。

**根因**：NotionNext 的 `generateCustomizeSlug` 会自动在 slug 前拼接 `POST_URL_PREFIX`（默认 `article`）。如果 slug 已含 `article/`，拼接后变成 `article/article/my-post-slug`（双前缀），被 `checkSlugHasOneSlash`（要求恰好 1 个 `/`）过滤掉。

#### 2. 检查 status 和 type

- status 必须是 `Published`（注意大小写，首字母大写）
- type 必须是 `Post`（不是 Page、Menu 或 Notice）

#### 3. 检查 Notion 页面是否开启 Share to Web

NotionNext 通过 Notion 公开页面 API 读取数据。如果页面没有开启 Share to web，NotionNext 读不到任何内容。

1. 在 Notion 数据库页面右上角点击 Share
2. 确认 Share to web 已开启

#### 4. 是否需要重新部署

**ISR 模式（默认）**：Notion 内容更新后，博客会自动同步（有缓存延迟，通常几分钟），不需要重新部署。

**静态导出模式（`EXPORT=true`）**：
- Notion 改了数据后**必须重新部署** Vercel
- API 路由（/api/cache, /api/revalidate）在静态导出模式下被禁用
- 无法运行时清缓存，只能重新部署

如何确认当前模式：检查 Vercel 项目的环境变量中是否有 `EXPORT=true`。

#### 5. 检查构建日志

部署时查看构建输出，搜索文章 slug：

```text
Generating static pages (20/40)
[article/my-post-slug-XXX] ✅ 完成解析文章: article/my-post-slug
```

如果出现在 `Generating static pages` 阶段，说明成功生成。

#### 6. 验证 URL

用 curl（不用 WebFetch，有缓存）：

```bash
curl -s --max-time 15 "https://<blog-url>/article/<slug>" | grep -o '<title>.*</title>'
```

## Vercel 部署失败

### 认证过期

```bash
vercel login --github
```

用户在浏览器确认设备授权。

### 网络问题

如果 GitHub push 失败（DPI 防火墙等）：
- 不需要 push GitHub — 直接用 Vercel CLI 部署
- Vercel API 走的是不同的网络路径，通常不受影响

### 构建失败

检查 Vercel 构建日志中的错误：
- `NOTION_PAGE_ID` 未配置或错误
- Notion 页面未开启 Share to web
- Node.js 版本不兼容（需要 >= 18）

### Vercel 账号被封

Vercel 不支持大部分国内邮箱注册。如果提示 `This user account is blocked`，需要用 Gmail 等国际邮箱注册 GitHub，再用 GitHub 登录 Vercel。

## 微信公众号上传失败

### IP 白名单错误

错误信息：`invalid ip xxx.xxx.xxx.xxx not in whitelist`

解决方案：
1. 查询当前公网 IP：`curl -s ifconfig.me`
2. 登录微信公众平台 → 设置与开发 → 基本配置 → IP 白名单 → 添加当前 IP
3. 重新触发上传

长期方案：搭建固定公网 IP 的发布网关。

### access_token 错误

- 检查 AppID 和 AppSecret 是否正确
- 确认 AppSecret 没有过期或被重置

### 上传成功但公众号看不到草稿

- 检查 `publish-result.json` 中的 `media_id` 是否存在
- 登录公众号后台 → 草稿箱 → 查看是否有新草稿
- 草稿可能需要几秒钟才出现在后台

## 小红书不同步

如果公众号发布后小红书没有收到通知：
1. 检查小红书 App 是否已绑定微信（我 → 设置 → 账号与安全 → 绑定微信）
2. 检查小红书 App 通知权限是否开启
3. 尝试退出小红书 App 重新登录
4. 并非所有公众号文章格式都适合小红书，某些内容可能需要在小红书 App 内手动调整后发布

## 抖音上传问题

抖音创作平台（creator.douyin.com）对 Markdown 的支持有限：
- 代码块可能显示不正常，需要手动调整格式
- 图片需要单独上传
- 长文章可能需要拆分为多条图文
- 不要在内容中放站外链接或二维码，可能被限流

## Notion MCP 连接器断开

如果 ToolSearch 搜不到 notion 工具：
1. 在 WorkBuddy 连接器管理中重新激活 Notion 连接器
2. **退出 Notion 桌面应用**（Notion 桌面应用可能截获 OAuth 跳转，导致连接失败）
3. 在浏览器中完成 OAuth 授权
4. 授权成功后重新打开 Notion 桌面应用
