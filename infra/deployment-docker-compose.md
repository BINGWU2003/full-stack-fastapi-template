# FastAPI 项目 - Docker Compose 部署指南

你可以使用 Docker Compose 将本项目部署到自己的远程服务器。部署配置内置了 Traefik 反向代理，可自动处理 HTTPS 证书签发与流量路由。

## 准备工作

- 准备一台可访问的远程 Linux 服务器。
- 将应用域名的 DNS 记录解析到该服务器的公网 IP。
- 在服务器上安装并配置 [Docker Engine](https://docs.docker.com/engine/install/)（生产服务器请安装 Docker Engine，而非 Docker Desktop）。

## 上传代码到服务器

在本地项目根目录使用 `rsync` 同步代码：

```bash
rsync -av --exclude=".git/" --filter=":- .gitignore" ./ root@your-server.example.com:/root/code/app/
```

`--filter=":- .gitignore"` 会让 `rsync` 遵循与 Git 一致的忽略规则，避免上传本地虚拟环境、构建缓存等无关文件。

> **Windows 环境提示**：Windows 未内置 `rsync`，可通过 WSL 或安装带 `rsync` 的 Git Bash 执行上述命令，也可以直接在远程服务器上通过 `git clone` 拉取代码。

## 配置应用环境

### 环境变量

在部署终端中设置应用域名、项目名称和初始超级管理员邮箱：

```bash
export DOMAIN=fastapi-project.example.com
export PROJECT_NAME="Full Stack FastAPI Project"
export FIRST_SUPERUSER=admin@example.com
```

按需配置以下可选环境变量：

- `SMTP_HOST`：邮件服务商提供的 SMTP 服务器主机名。
- `SMTP_USER`：SMTP 登录用户名。
- `EMAILS_FROM_EMAIL`：用于发送系统邮件的发件人邮箱地址。
- `SENTRY_DSN`：Sentry 错误追踪 DSN。

> **重要提醒（关于 `infra/.env` 继承）**：`infra/compose.sh --prod` 仍会将 `infra/.env` 作为默认 `--env-file` 传入，其中包含用于本地 Mailpit 调试的 `SMTP_HOST=localhost` 与 `EMAILS_FROM_EMAIL=info@example.com`。在手动部署时，如果**暂不启用邮件功能**，请显式将这两个变量置空，以免生产环境错误继承本地默认值：
>
> ```bash
> export SMTP_HOST=""
> export EMAILS_FROM_EMAIL=""
> ```

### 敏感密钥

生成并设置高强度随机密钥，用于数据库密码、JWT 签名密钥与初始超级管理员密码：

```bash
export POSTGRES_PASSWORD="$(python3 -c 'import secrets; print(secrets.token_urlsafe(32))')"
export SECRET_KEY="$(python3 -c 'import secrets; print(secrets.token_urlsafe(32))')"
export FIRST_SUPERUSER_PASSWORD="$(python3 -c 'import secrets; print(secrets.token_urlsafe(32))')"
```

如果使用需要身份认证的 SMTP 邮件服务，还需设置 `SMTP_PASSWORD`。

## 执行部署

在服务器上进入项目目录并依次执行构建、初始化与启动命令：

```bash
cd /root/code/app/
bash infra/compose.sh --prod build backend
bash infra/compose.sh --prod run --rm -T backend bash scripts/prestart.sh
bash infra/compose.sh --prod up -d --wait --remove-orphans
```

`--prod` 选项会启用 `infra/compose.deploy.yml`，自动配置 HTTPS 与 Let's Encrypt 证书续期。后续升级部署时，请保持代码位于同一检出目录中，以确保 Docker Compose 继续复用原有的数据库数据卷。

构建阶段中，`infra/Dockerfile` 会通过 pnpm 构建前端应用，并将生成的静态资源打包进后端镜像中由 FastAPI 统一托管。

## 通过 GitHub Actions 部署

仓库内置了 `.github/workflows/deploy-docker-compose.yml` 工作流，支持在 GitHub Actions 页面手动触发并在服务器上自动执行部署命令。

> **安全提示**：仅在仓库贡献者与工作流代码完全受信任的前提下使用自托管 Runner（Self-Hosted Runner）。由于工作流会直接在服务器本机执行，GitHub 建议仅在私有仓库中配置自托管 Runner。

### 配置仓库变量（Variables）与密钥（Secrets）

在 GitHub 仓库中依次进入 **Settings** > **Secrets and variables** > **Actions**，添加以下必填 **Repository variables**：

- `DOMAIN`
- `PROJECT_NAME`
- `FIRST_SUPERUSER`

如需启用邮件发送，添加以下可选 **Repository variables**：

- `SMTP_HOST`
- `SMTP_USER`
- `EMAILS_FROM_EMAIL`

如需启用 Sentry，添加可选 **Repository variable**：`SENTRY_DSN`。

添加以下必填 **Repository secrets**：

- `POSTGRES_PASSWORD`
- `SECRET_KEY`
- `FIRST_SUPERUSER_PASSWORD`

如使用需要认证的 SMTP 服务，还需添加可选 **Repository secret**：`SMTP_PASSWORD`。

### 安装自托管 Runner

在远程服务器上创建专用系统用户，并赋予其操作 Docker 的权限：

```bash
sudo adduser github
sudo usermod -aG docker github
sudo su - github
```

在 GitHub 仓库中进入 **Settings** > **Actions** > **Runners**，点击 **New self-hosted runner**，选择 Linux 平台，按照页面提示下载、配置并注册 Runner，将其安装到 `/home/github/actions-runner` 目录。

完成注册后，退出 `github` 用户会话，并将 Runner 安装为系统服务：

```bash
exit
cd /home/github/actions-runner
sudo ./svc.sh install github
sudo ./svc.sh start
sudo ./svc.sh status
```

更多细节请参考 GitHub 官方文档：[添加自托管 Runner](https://docs.github.com/en/actions/how-tos/manage-runners/self-hosted-runners/add-runners) 与 [将 Runner 配置为系统服务](https://docs.github.com/en/actions/how-tos/manage-runners/self-hosted-runners/configure-the-application?platform=linux)。

### 触发部署

当 Runner 显示在线后，打开仓库的 **Actions** 选项卡，选择 **Deploy with Docker Compose** 工作流，点击 **Run workflow** 即可开始部署。

## 访问地址

将下方示例中的 `fastapi-project.example.com` 替换为你的实际域名：

- 应用首页（前端与 API）：`https://fastapi-project.example.com`
- 交互式 API 文档：`https://fastapi-project.example.com/docs`
