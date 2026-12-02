# FastAPI 项目 - 前端开发指南

前端基于 [Vite](https://vite.dev/)、[React](https://react.dev/)、[TypeScript](https://www.typescriptlang.org/)、[TanStack Query](https://tanstack.com/query)、[TanStack Router](https://tanstack.com/router)、[Tailwind CSS](https://tailwindcss.com/) 与 [shadcn/ui](https://ui.shadcn.com/) 构建。Oxlint 负责代码检查，Oxfmt 负责格式化与 import 排序。[Oxc 文档](https://oxc.rs/docs/guide/usage/)

## 环境要求

- [Node.js 24+](https://nodejs.org/)
- [pnpm](https://pnpm.io/installation)（请使用 `frontend/package.json` 中 `packageManager` 指定的版本，当前为 `pnpm@12.23.0`）

> **Windows 环境提示**：涉及 `.sh` 脚本或 POSIX 行内环境变量赋值的命令建议在 **Git Bash** / **WSL** 中运行，或按文中提示改用 PowerShell 语法。

## 快速开始

进入 `frontend` 目录，安装 Workspace 依赖并启动前端开发服务器：

```bash
pnpm install --frozen-lockfile
pnpm run dev
```

随后在浏览器中打开 <http://localhost:5173/>。

完整联调需要先在 Docker Compose 中启动 PostgreSQL，并在 `backend` 目录运行 `uv run bash scripts/prestart.sh` 与 `uv run fastapi dev`，具体步骤参见 [../development.md](../development.md)。

在 `frontend` 目录执行 `pnpm run build` 可将 Web 应用构建至 `apps/web/dist`。如需在本地通过 FastAPI 托管构建后的前端资源，参见 [本地开发指南 - 通过 FastAPI 托管前端](../development.md#通过-fastapi-托管前端)。

Turborepo 调度开发、构建、测试和邮件任务，任务定义在 `turbo.json`。Web 构建将 `apps/web/dist` 缓存在本地，`VITE_*` 环境变量和 `apps/web/.env*` 文件参与缓存计算。`pnpm run email:dev` 启动邮件预览，也可用以下命令同时启动 Web 和邮件预览：

```bash
pnpm exec turbo run dev --env-mode=loose
```

更多可用脚本请查看 `frontend/package.json`。

## Workspace 依赖管理与代码检查

`frontend/` 是一个 pnpm Workspace（配置位于 `frontend/pnpm-workspace.yaml`），统一管理 `apps/*`（Web 应用）与 `packages/*`（React Email 模板包）。公共依赖版本集中在 `pnpm-workspace.yaml` 的 `catalog:` 字段中维护，子包通过 `"catalog:"` 引用，便于统一升级与锁定版本。

Oxlint 和 Oxfmt 的依赖与命令统一定义在 `frontend/package.json`。在 `frontend` 目录运行以下命令，可检查 Web 和 React Email。CI 运行这两项只读检查。

```bash
pnpm run lint
pnpm run format:check
```

使用以下命令应用安全修复并格式化文件。

```bash
pnpm run lint:fix
pnpm run format
```

已有 Windows 工作区若在更新后报告换行差异，运行一次 `pnpm run format` 将文件统一为 LF。

## 移除前端（仅保留 API）

如果你只需要构建纯后端 API 服务，可按以下步骤移除前端：

- 删除 `./frontend` 目录。
- 在 `backend/app/main.py` 中移除 `app.frontend(...)` 调用，并同步清理 `FRONTEND_DIR` 变量与不再使用的 `from pathlib import Path` 导入（避免 `ruff` / `mypy` 报错）。
- 在 `infra/Dockerfile` 中移除 `frontend-build` 构建阶段以及 `COPY --from=frontend-build` 指令。
- 在 `infra/compose.override.yml` 中移除 `path: ./frontend` 对应的 `watch` 配置段。
- 在 `.github/workflows/ci.yml` 中移除前端安装、代码检查与 Playwright 测试步骤。
- （可选）在 `.vscode/launch.json` 中移除前端 Chrome 调试启动项。

完成后即可得到一个纯粹的 FastAPI 后端项目。

## 生成 OpenAPI 前端客户端

每当后端接口或 OpenAPI Schema 发生变化时，都需要重新生成前端客户端代码。

### 自动生成（推荐）

在仓库根目录执行脚本，通过 `uv` 导出最新的 `openapi.json` 并重新生成客户端代码。

```bash
bash frontend/scripts/generate-client.sh
```

完成后提交变更即可。

### 手动生成

1. 确保后端服务正在运行。
2. 从 `http://localhost:8000/api/v1/openapi.json` 下载 OpenAPI JSON 文件，并保存为 `frontend/apps/web/openapi.json`。
3. 在 `frontend` 目录下生成客户端代码。

```bash
pnpm --filter frontend run generate-client
```

4. 提交变更。

## 连接远程 API

生产部署时，前端与 FastAPI 共享同一域名（同源访问）。在本地使用 Vite 开发服务器时，如需连接远程后端 API，可在 `frontend/apps/web/.env` 中修改 `VITE_API_URL`：

```env
VITE_API_URL=https://my-domain.example.com
```

重启开发服务器后，前端请求将以该地址作为 API 基础路径。

## 目录结构

`frontend/` 目录组织如下：

- `apps/web/src`：Web 应用源码，包含页面路由、组件、Hooks 以及位于 `src/client` 的自动生成 OpenAPI 客户端。
- `apps/web/public`：静态资源文件。
- `apps/web/tests`：Playwright 端到端测试套件。
- `packages/react-email`：React Email 邮件模板及共享邮件 UI 组件。
- `scripts/generate-client.sh`：OpenAPI 客户端自动生成脚本。
- `pnpm-workspace.yaml`：Workspace 包与 `catalog:` 依赖清单。
- `.oxlintrc.json` 与 `.oxfmtrc.json`：Workspace 统一的代码检查与格式化配置。

## 使用 Playwright 进行端到端测试

前端内置了基于 Playwright 的端到端（E2E）测试套件。运行测试前，需先在仓库根目录通过 Docker Compose 启动后端与 Mailpit 服务：

```bash
bash infra/compose.sh run --build --rm -T backend bash scripts/prestart.sh
bash infra/compose.sh up -d --wait backend mailpit
```

随后进入 `frontend` 目录，安装 Chromium 浏览器并运行测试：

```bash
pnpm --filter frontend exec playwright install chromium
pnpm run test
```

> **测试目标地址说明**：
> - **默认模式**：不设置 `PLAYWRIGHT_BASE_URL` 时，Playwright 会按 `apps/web/playwright.config.ts` 默认访问 `http://localhost:5173`，并自动拉起 Vite 开发服务器（`pnpm run dev`），通过 `http://localhost:8000` 调用后端 API。
> - **直连容器构建产物（与 CI 一致）**：如需直接测试 Docker Compose 中 FastAPI 托管的构建产物，请显式指定环境变量：
>   ```bash
>   PLAYWRIGHT_BASE_URL=http://localhost:8000 VITE_API_URL=http://localhost:8000 pnpm run test
>   ```
>   Windows PowerShell 等价写法：
>   ```powershell
>   $env:PLAYWRIGHT_BASE_URL="http://localhost:8000"; $env:VITE_API_URL="http://localhost:8000"; pnpm run test
>   ```

如需在可视化 UI 模式下运行并交互式调试测试，可执行：

```bash
pnpm run test:ui
```

测试完成后，在仓库根目录停止 Docker Compose 服务：

```bash
bash infra/compose.sh down
```

如需更新或新增测试用例，请编辑 `frontend/apps/web/tests/` 下的测试文件。更多用法请参考 [Playwright 官方文档](https://playwright.dev/docs/intro)。
