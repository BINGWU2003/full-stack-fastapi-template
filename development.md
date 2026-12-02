# FastAPI 项目 - 本地开发指南

## 环境要求

在开始本地开发前，请确保已安装以下工具：

- [Docker](https://www.docker.com/)（包含 Docker Compose）
- [uv](https://docs.astral.sh/uv/)（用于管理后端 Python 3.14+ 环境与依赖）
- [Node.js 24+](https://nodejs.org/) 与 [pnpm](https://pnpm.io/installation)（版本见 `frontend/package.json` 中的 `packageManager` 字段）

> **Windows 环境提示**：本文档及各子文档中的脚本命令（如 `bash infra/compose.sh ...`）基于 Bash 编写。在 Windows 上建议直接使用 **Git Bash** 或 **WSL** 执行；若使用 **PowerShell**，请注意行内环境变量赋值需改用 `$env:VAR="value"; <命令>` 的语法（且避免让 `bash` 指向 WSL 来调用 Windows 本地的 `.venv`）。

## 本地开发流程

本地开发推荐通过 Docker Compose 启动 PostgreSQL 和 Mailpit 支撑服务，并在宿主机直接运行 FastAPI 与 Vite 开发服务器以获得最快的反馈体验。

首先，在仓库根目录启动支撑服务：

```bash
bash infra/compose.sh up -d --wait db mailpit
```

接着，进入 `backend` 目录安装依赖并初始化数据库（执行迁移与初始数据创建）：

```bash
uv sync --locked
uv run bash scripts/prestart.sh
```

启动 FastAPI 开发服务器：

```bash
uv run fastapi dev
```

打开另一个终端，进入 `frontend` 目录安装 pnpm Workspace 依赖并启动 Vite 开发服务器：

```bash
pnpm install --frozen-lockfile
pnpm run dev
```

启动完成后，可访问以下地址：

- 前端开发服务器：<http://localhost:5173>
- 后端 API：<http://localhost:8000>
- Swagger UI 交互式 API 文档：<http://localhost:8000/docs>
- Mailpit 邮件测试界面：<http://localhost:8025>

前端开发服务器默认请求 `http://localhost:8000` 处的后端服务（配置位于 `frontend/apps/web/.env`）。

### 通过 FastAPI 托管前端

如需在本地验证前后端同源部署效果，可在 `frontend` 目录中将 API 地址置空后构建前端：

```bash
VITE_API_URL= pnpm run build
```

> **Windows PowerShell 等价写法**：
> ```powershell
> $env:VITE_API_URL=""; pnpm run build
> ```

构建产物会输出至 `frontend/apps/web/dist`。随后在 `backend` 目录中通过 `FRONTEND_DIR` 指向该构建目录并启动 FastAPI，即可在 <http://localhost:8000> 访问完整应用：

```bash
FRONTEND_DIR=../frontend/apps/web/dist uv run fastapi dev
```

> **Windows PowerShell 等价写法**：
> ```powershell
> $env:FRONTEND_DIR="../frontend/apps/web/dist"; uv run fastapi dev
> ```

每次修改前端代码后，需要重新执行前端构建以更新静态资源。

## 使用 Docker Compose 运行全栈服务

如需直接在 Docker Compose 中运行后端与内嵌构建好的前端，可在仓库根目录执行：

```bash
bash infra/compose.sh run --build --rm -T backend bash scripts/prestart.sh
bash infra/compose.sh watch
```

启动后可访问以下地址：

- 应用入口（由 FastAPI 托管前端与 API）：<http://localhost:8000>（亦可通过 Traefik 在 <http://localhost> 访问）
- Swagger UI 交互式 API 文档：<http://localhost:8000/docs>
- Adminer 数据库 Web 管理界面：<http://localhost:8080>
- Traefik 控制台（查看反向代理路由状态）：<http://localhost:8090>
- Mailpit 邮件测试界面：<http://localhost:8025>

启动 Compose 中的后端服务前，请先停止本地运行的 FastAPI 进程，以免 `8000` 端口冲突。

如需查看容器内后端日志，可运行：

```bash
bash infra/compose.sh logs backend
```

## 代码检查与格式化

- **后端**（在 `backend` 目录运行）：
  - 代码与类型检查（`mypy`、`ty`、`ruff check`、`ruff format --check`）：`uv run bash scripts/lint.sh`
  - 自动修复与格式化（`ruff`）：`uv run bash scripts/format.sh`
- **前端**（在 `frontend` 目录运行）：
  - 代码与格式检查：`pnpm run lint`、`pnpm run format:check`
  - 安全修复与格式化：`pnpm run lint:fix`、`pnpm run format`

## Mailpit 邮件调试

[Mailpit](https://mailpit.axllent.org) 用于在本地开发期间拦截应用发出的所有邮件，而不会真正投递到外部邮箱。

- 本地宿主机运行的后端连接至 `localhost:1025`；
- Docker Compose 中运行的后端自动连接至 `mailpit` 服务。

所有被捕获的邮件均可在 <http://localhost:8025> 中查看。

## Docker Compose 配置与环境变量

`bash infra/compose.sh` 在本地开发模式下会自动合并 `infra/compose.yml` 与 `infra/compose.override.yml`。传入 `--prod` 参数时则会切换为 `infra/compose.deploy.yml`，用于生产环境的 HTTPS 部署。Compose 始终以仓库根目录作为 `--project-directory`，从而保持项目名与数据卷名称的一致性。

本地运行时，后端应用与 Compose 均从 `infra/.env` 加载默认配置（默认超级管理员账号为 `admin@example.com`，密码为 `changethis`，并开启 `FASTAPI_ENV=development`）。Compose 会自动注入容器网络内的数据库与 SMTP 服务主机名。当 `FASTAPI_ENV` 不为 `development` 时，后端会在启动阶段拒绝使用默认的 `changethis` 密钥。生产环境密钥配置请参考 [Docker Compose 部署指南](infra/deployment-docker-compose.md)。

如需在独立的隔离测试数据库中运行后端测试，请在仓库根目录执行：

```bash
bash infra/test.sh
```

如需在测试结束后保留隔离数据库以便排查数据，可附加 `--keep-running` 参数；脚本会自动打印对应的清理命令。
