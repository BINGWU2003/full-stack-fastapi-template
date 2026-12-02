# Full Stack FastAPI Template

[![CI](../../actions/workflows/ci.yml/badge.svg)](../../actions/workflows/ci.yml)

## 技术栈与特性

- ⚡ 后端 API 基于 [**FastAPI**](https://fastapi.tiangolo.com)（Python 3.14+，使用 [uv](https://docs.astral.sh/uv/) 管理依赖与虚拟环境）。
  - 🧰 [SQLModel](https://sqlmodel.tiangolo.com) 作为 Python SQL 数据库 ORM。
  - 🔍 [Pydantic](https://docs.pydantic.dev) 与 `pydantic-settings` 负责数据校验与配置管理。
  - 💾 [PostgreSQL](https://www.postgresql.org) 作为关系型数据库，配合 [Alembic](https://alembic.sqlalchemy.org) 管理数据库迁移。
  - 🧹 集成 [Ruff](https://docs.astral.sh/ruff/)、[mypy](https://mypy-lang.org/) 与 [ty](https://docs.astral.sh/ty/) 进行代码格式化、静态检查与类型校验。
- 🚀 前端基于 [React](https://react.dev) 与 [pnpm](https://pnpm.io/) Workspace（Node.js 24+，通过 `catalog:` 集中管理依赖版本）。
  - 🧩 构建产物可直接集成到后端镜像中，由 FastAPI 在同源域名下统一托管。
  - 💃 采用 TypeScript、[Vite](https://vite.dev)、[TanStack Router](https://tanstack.com/router) 与 [TanStack Query](https://tanstack.com/query) 等现代前端技术栈。
  - 🎨 使用 [Tailwind CSS](https://tailwindcss.com) 与 [shadcn/ui](https://ui.shadcn.com) 构建界面组件，支持暗色模式。
  - 🤖 基于后端 OpenAPI Schema 自动生成强类型前端 API 客户端。
  - 🧹 使用 Oxlint 检查前端代码，使用 Oxfmt 格式化并排序 import。[Oxc 文档](https://oxc.rs/docs/guide/usage/)
  - 🧪 使用 [Playwright](https://playwright.dev) 进行端到端（E2E）测试。
- 🐋 使用 [Docker Compose](https://www.docker.com) 管理本地支撑服务与自托管生产部署。
  - 📞 内置 [Traefik](https://traefik.io) 作为反向代理，并在生产部署中提供自动 HTTPS 证书签发与续期。
- 🔒 默认启用安全密码哈希（`pwdlib` + Argon2 / bcrypt）。
- 🔑 基于 JWT（JSON Web Token）的身份认证机制。
- 📫 支持基于邮件的密码找回流程。
- ✉️ 使用 [React Email](https://react.email) 编写与预览邮件模板。
- 📬 开发环境集成 [Mailpit](https://mailpit.axllent.org) 捕获本地测试邮件。
- ✅ 使用 [Pytest](https://pytest.org) 与 Coverage 运行后端单元测试与覆盖率检查。
- 🏭 基于 GitHub Actions 的 CI（持续集成）与 CD（持续部署）工作流。

### 控制台登录页

![控制台登录页截图](img/login.png)

### 控制台 - 管理员界面

![管理员控制台截图](img/dashboard.png)

### 控制台 - 条目管理

![条目管理界面截图](img/dashboard-items.png)

### 控制台 - 暗色模式

![暗色模式控制台截图](img/dashboard-dark.png)

### React Email 邮件模板

![React Email 邮件模板截图](img/react-email.png)

### Mailpit 本地邮件测试

![Mailpit 本地邮件测试截图](img/mailpit.png)

### 交互式 API 文档

![交互式 API 文档截图](img/docs.png)

## 使用方式

你可以通过以下任一方式基于本仓库开始开发：

- 在 GitHub 仓库页面顶部点击 **Use this template** 按钮创建新仓库；
- 或直接克隆本仓库到本地：

```bash
git clone <your-repo-url>
cd full-stack-fastapi-template
```

完成代码获取后，请参考 [development.md](./development.md) 启动本地开发环境。

## 项目目录结构

- `frontend/`：pnpm Workspace，包含 Web 前端应用（`apps/web`）、React Email 邮件模板包（`packages/react-email`），以及通过 `pnpm-workspace.yaml` 的 `catalog:` 统一维护的依赖版本清单。
- `backend/`：独立的 `uv` Python 项目，包含 FastAPI 应用源码、Alembic 数据库迁移脚本、后端测试及辅助脚本。
- `infra/`：Docker Compose 编排配置、多阶段构建 `Dockerfile`、共享本地环境变量 `infra/.env` 以及自托管部署文档。

## 后端开发

查看后端详细文档：[backend/README.md](./backend/README.md)。

## 前端开发

查看前端详细文档：[frontend/README.md](./frontend/README.md)。

## 生产部署

使用 Docker Compose 进行自托管部署：[infra/deployment-docker-compose.md](./infra/deployment-docker-compose.md)。

## 本地开发指南

查看通用开发文档：[development.md](./development.md)。

文档涵盖本地 FastAPI 与 Vite 联调流程、Docker Compose 全栈运行、Mailpit 邮件调试、隔离测试数据库以及 `infra/.env` 环境变量说明。

## 许可证

本项目采用 MIT 许可证开源，详情请参阅根目录下的 [LICENSE](./LICENSE) 文件。
