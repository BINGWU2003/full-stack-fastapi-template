# FastAPI 项目 - 后端开发指南

## 环境要求

- [Docker](https://www.docker.com/)（包含 Docker Compose）
- [Python 3.14+](https://www.python.org/)
- [uv](https://docs.astral.sh/uv/)（用于管理 Python 包与虚拟环境）

> **Windows 环境提示**：下文中的 `.sh` 脚本命令建议在 **Git Bash** 或 **WSL** 中运行；若在 Windows 本地使用宿主机 `.venv` 运行 `uv run`，请使用 Git Bash 而非 WSL 中的 `bash`。

## 本地开发

在宿主机运行后端服务，并连接 Docker Compose 中启动的 PostgreSQL 与 Mailpit。

首先在仓库根目录启动 PostgreSQL 和 Mailpit：

```bash
bash infra/compose.sh up -d --wait db mailpit
```

然后进入 `./backend/` 目录，安装依赖、初始化数据库并启动开发服务器：

```bash
uv sync --locked
uv run bash scripts/prestart.sh
uv run fastapi dev
```

启动后，API 可通过 `http://localhost:8000` 访问，自动生成的交互式文档位于 `http://localhost:8000/docs`。

## 日常开发工作流

请在 `./backend/` 目录下统一使用 `uv run` 执行后端命令。在编辑器中将 Python 解释器设置为：

- Linux / macOS：`backend/.venv/bin/python`
- Windows：`backend/.venv/Scripts/python.exe`

主要代码位置：

- 数据与数据库表模型（SQLModel）：`./backend/app/models.py`
- API 路由与端点：`./backend/app/api/`
- CRUD（增删改查）逻辑：`./backend/app/crud.py`

## 代码检查与格式化

在 `./backend/` 目录下可直接运行内置的静态检查与格式化脚本：

```bash
# 运行类型检查（mypy、ty）与代码规范/格式校验（ruff）
uv run bash scripts/lint.sh

# 自动修复并格式化代码（ruff）
uv run bash scripts/format.sh
```

## VS Code 配置

仓库已在 `.vscode/launch.json` 中预置了后端 Python 调试配置（`Debug FastAPI Project backend: Python Debugger`）以及前端 Chrome 调试配置，可直接在 VS Code 中打断点、单步调试并查看变量。

同时，`.vscode/extensions.json` 列出了推荐安装的开发插件（包括 FastAPI、Python、Ruff、ty、Docker 等）。

> **说明**：仓库未提供 `.vscode/settings.json` 来预配置 VS Code 的 Python 测试面板（Testing Tab）。如需在侧边栏直接运行 Pytest，可在本地自行配置 `.vscode/settings.json`，或直接按下方说明通过命令行执行测试。

## 使用 Docker Compose 运行全栈服务

如需在 Docker Compose 中运行后端与已构建的前端，可在仓库根目录执行：

```bash
bash infra/compose.sh run --build --rm -T backend bash scripts/prestart.sh
bash infra/compose.sh watch
```

启动后可通过 `http://localhost:8000` 访问应用。

### Docker Compose 本地开发覆盖配置

`infra/compose.sh` 在开发模式下会自动加载 `infra/compose.override.yml`，用于暴露本地调试端口、同步后端源码并触发热重载。

如需进入正在运行的后端容器终端：

```bash
bash infra/compose.sh exec backend bash
```

## 后端测试

在 `./backend/` 目录下运行本地测试（需先通过 Docker Compose 启动 `db` 服务）：

```bash
uv run bash scripts/test.sh
```

测试基于 Pytest 运行，用例位于 `./backend/tests/`，可根据业务需要修改现有测试或新增测试。注意：测试套件会清理所连接数据库中的用户与条目数据。

在 GitHub Actions 中，CI 工作流（`.github/workflows/ci.yml`）会自动运行后端测试，并强制校验测试覆盖率不低于 **90%**（`coverage report --fail-under=90`）。

### 使用隔离数据库运行测试

如需在不影响本地开发数据库的情况下运行测试，可在仓库根目录执行：

```bash
bash infra/test.sh
```

该脚本会启动一个临时隔离的 PostgreSQL 容器执行迁移与测试，并在结束后自动清理。如需在测试结束后保留隔离数据库以便排查数据，可添加 `--keep-running` 参数，脚本会输出对应的清理命令。

### 测试覆盖率报告

在本地运行 `uv run bash scripts/test.sh`（或在加载了 `infra/compose.override.yml` 的后端容器中执行测试）时，会自动生成 HTML 覆盖率报告 `backend/htmlcov/index.html`，可用浏览器打开查看逐行覆盖情况。

> **注意**：`bash infra/test.sh` 运行在未挂载 `compose.override.yml` 数据卷的临时隔离容器中，因此不会将 `htmlcov/` 写回宿主机。

## 数据库迁移（Alembic）

每次修改数据模型后，请务必创建新的迁移版本并升级数据库。在 `./backend/` 目录下使用 `uv` 针对 PostgreSQL 容器运行 Alembic：

- Alembic 已配置为自动导入 `./backend/app/models.py` 中的 SQLModel 模型。
- 修改模型（例如新增字段）后，自动生成迁移脚本：

```bash
uv run alembic revision --autogenerate -m "Add column last_name to User model"
```

- 将 `./backend/app/alembic/versions/` 下新生成的迁移文件提交到 Git 仓库。
- 执行数据库升级，使表结构变更真正生效：

```bash
uv run alembic upgrade head
```

如果你不想使用 Alembic 迁移机制，可以取消注释 `./backend/app/core/db.py` 中用于直接建表的两行代码：

```python
from sqlmodel import SQLModel
SQLModel.metadata.create_all(engine)
```

同时注释掉 `./backend/scripts/prestart.sh` 中的迁移命令：

```bash
alembic upgrade head
```

如果你希望从零开始自定义模型、不保留默认迁移历史，可以删除 `./backend/app/alembic/versions/` 下的现有 `.py` 迁移文件，再按上述步骤重新生成首个迁移版本。

## 邮件模板

邮件模板使用 [React Email](https://react.email) 编写，源码位于 `frontend/packages/react-email/`：

- `emails/`：存放各封具体邮件的组件；
- `ui/`：存放共享基础组件（布局、标题、按钮、链接、提示框等）。

`./backend/app/email-templates/` 目录中的 HTML 文件由上述 React Email 组件导出生成，是后端实际发送的模板内容，**请勿手动直接编辑这些 HTML 文件**。

在编辑邮件模板时，可进入 `frontend` 目录启动预览服务（默认监听 `http://localhost:3333`）：

```bash
pnpm run email:dev
```

来自后端的动态字段在组件属性中以 Jinja 占位符形式声明（例如 `username = "{{ username }}"`）。每封邮件的模板上下文在 `./backend/app/utils.py` 的 `generate_*_email()` 函数中构造，因此新增占位符时需同步更新对应函数。

模板修改完成后，在 `frontend` 目录重新导出 HTML 文件供后端使用：

```bash
pnpm run email:export
```
