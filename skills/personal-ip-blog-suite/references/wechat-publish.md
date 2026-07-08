# 微信公众号发布指南

## 原理：ObsidianToMP 是怎么工作的

ObsidianToMP（社区插件名 NoteToMP）是一个 Obsidian 插件，把你本地写的 Markdown 笔记直接上传到微信公众号草稿箱。

```text
本地 Markdown 主稿（Obsidian 中编写）
    ↓ ObsidianToMP 插件调用微信公众号 API
微信公众号草稿箱
    ↓ 用户在公众号后台确认发布
公众号文章上线
    ↓ 公众号发布后自动触发
小红书 App 收到通知，生成图文
```

**关键点**：
- ObsidianToMP 使用微信公众号官方 API（草稿箱接口）
- 需要配置公众号的 AppID 和 AppSecret
- 微信 API 会校验调用方 IP，需要在公众号后台配置 IP 白名单
- 上传成功 ≠ 发布成功，上传只是进了草稿箱，需要手动在公众号后台点发布

## 插件安装

### 方式 A：Obsidian 社区插件市场（推荐）

1. 打开 Obsidian → 设置 → 社区插件
2. 关闭"安全模式"
3. 点击"浏览"，搜索 **NoteToMP**
4. 点击安装并启用

### 方式 B：手动安装

1. 从 GitHub 下载：https://github.com/sunbooshi/note-to-mp
2. 将插件文件放入 `.obsidian/plugins/obsidian-to-mp/`
3. 在 Obsidian 设置中启用插件

使用指南：https://sunboshi.tech/doc

## 配置公众号信息

### 获取 AppID 和 AppSecret

1. 登录 [微信公众平台](https://mp.weixin.qq.com/)
2. 进入 **设置与开发** → **基本配置**
3. 复制 **AppID** 和 **AppSecret**（注意保密，不要提交到版本库）

### 在 Obsidian 中配置

1. 打开 Obsidian 设置 → ObsidianToMP 配置面板
2. 填入 AppID 和 AppSecret
3. 配置存储在 `.obsidian/plugins/obsidian-to-mp/data.json`（已在 .gitignore 中忽略）

### 配置 IP 白名单

微信公众号 API 校验调用方公网 IP。需要把你的出口 IP 加入白名单：

1. 微信公众平台 → **设置与开发** → **基本配置** → **IP 白名单**
2. 查询当前公网 IP：`curl -s ifconfig.me`
3. 将 IP 添加到白名单

**动态 IP 问题**：如果你的网络 IP 会变化（如家庭宽带），每次 IP 变化后都需要更新白名单，否则会报 `invalid ip ... not in whitelist` 错误。

长期解决方案：搭建固定公网 IP 的发布网关（云服务器），只把云服务器 IP 加入白名单。

## 发布流程

### 1. 准备主稿

文章主稿在 `content/publish/<slug>.md`，frontmatter 包含：

```yaml
---
标题: "文章标题"
作者: "Skyler Yang"
摘要: "一句话摘要"
公众号: "宝剑Skyler"
样式: "obsidian-light"
代码高亮: "默认"
slug: "my-post-slug"
category: "Personal IP"
tags: ["AI", "个人IP"]
date: "YYYY-MM-DD"
---
```

### 2. 生成上传请求

创建 `content/.obsidiantomp/publish-request.json`：

```json
{
  "note": "content/publish/<slug>.md",
  "account": "宝剑Skyler",
  "resultPath": "content/.obsidiantomp/publish-result.json",
  "requestId": "<slug>-YYYY-MM-DD"
}
```

### 3. 触发上传

在 Obsidian 中执行命令：

```bash
obsidian vault="<vault-name>" command id="obsidian-to-mp:obsidian-to-mp-publish-queued-draft"
```

### 4. 检查结果

```bash
cat content/.obsidiantomp/publish-result.json
```

成功标志：

```json
{
  "ok": true,
  "status": "success",
  "media_id": "..."
}
```

**注意**：命令输出 `Executed` 只表示触发了插件，**不表示上传成功**。必须以 `publish-result.json` 为准。

### 5. 在公众号后台发布

上传成功后，文章进入公众号草稿箱。登录 [微信公众平台](https://mp.weixin.qq.com/) → 草稿箱 → 预览确认 → 发布。

## 小红书自动同步

公众号文章发布后，小红书 App 会自动收到通知并生成图文（前提是小红书已绑定微信）。

### 如何绑定小红书与微信

1. 打开小红书 App
2. 进入 **我** → **设置** → **账号与安全**
3. 找到 **绑定微信** 选项，按提示完成绑定
4. 绑定后，公众号发布的新文章会自动同步到小红书

### 注意事项

- 小红书对站外链接敏感，公众号文末的文字链接在同步到小红书时可能被过滤
- 如果公众号文章有明显的导流文案（"扫码关注"等），建议在发布前处理好
- 同步后在小红书 App 内确认发布即可

## 常见错误

| 错误 | 原因 | 解决方案 |
|------|------|---------|
| `invalid ip ... not in whitelist` | 公网 IP 不在白名单 | 查询当前 IP，添加到白名单 |
| `水印图片不存在` | 水印路径错误 | 清空水印设置或填入真实路径 |
| `请先在 ObsidianToMP 设置中保存公众号信息` | AppID/AppSecret 未配置 | 在 Obsidian 设置中填写 |
| `access_token` 相关 | AppSecret 错误或过期 | 检查 AppSecret 是否正确 |
| `45166` | 内容格式不符合微信要求 | 检查 Markdown 中是否有不支持的 HTML 标签 |

## 人工发布兜底

如果 API 上传失败（IP 白名单等问题），改为人工发布：

1. 打开 Markdown 主稿
2. 复制内容到公众号后台网页编辑器
3. 手动排版（标题、图片、代码块等）
4. 预览确认后发布
