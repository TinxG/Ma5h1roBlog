# 樱花庄 (Ma5h1ro's Blog)

基于 Hexo 7 + Butterfly 5 主题的个人博客源码仓库。

## 架构说明

本项目采用 **本地统一开发，双端独立部署**：

- **GitHub Pages (`TinxG.github.io`)**：推送到本仓库 `main` 分支后，由 `.github/workflows/deploy.yml` 自动构建并发布静态页面。
- **自有域名 (`https://www.ma5h1ro.site`)**：由云服务器 Nginx 托管 `/var/www/ma5h1ro-blog`（保持 `/home/ubuntu` 为 `0700`），与 GitHub 之间不再直接通信，通过本机 SSH 同步静态产物和点赞后端 `api-server.js`。
- **后端服务（服务器 PM2 管理）**：
  - `like-api`：`api-server.js`（监听 `127.0.0.1:3000`，数据文件 `likes.json`）
  - `twikoo-api`：Twikoo 评论/留言服务（监听 `127.0.0.1:8080`）

## 日常工作流

```powershell
# 1. 新建文章（会自动生成固定 date 字段）
npm exec hexo new "文章标题"

# 2. 本地预览
npm run server

# 3. 推送到源码仓库（自动触发 GitHub Actions 更新 GitHub Pages）
git add -A
git commit -m "feat: add new post"
git push

# 4. 同步到自有服务器（不覆盖服务器 likes.json）
.\tools\sync-server.ps1 -KeyPath "<你的私钥路径.pem>"
```

## 目录说明

- `source/_posts/`：博客文章（Markdown）
- `source/img/`：线上静态图片（推荐使用 WebP 压缩）
- `source/css/custom.css`：自定义样式（如点赞按钮与暗色模式适配）
- `source/js/like-button.js`：点赞按钮交互脚本
- `assets/unused_img/`：暂存但未发布到线上的原图素材
- `api-server.js`：轻量点赞计数 API 服务（独立运行在服务器上）
- `tools/sync-server.ps1`：本地构建并通过 SSH 同步到服务器的脚本
