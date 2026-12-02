FROM node:24-bookworm-slim AS frontend-build

WORKDIR /app/frontend

COPY frontend/package.json frontend/pnpm-lock.yaml frontend/pnpm-workspace.yaml ./
COPY frontend/apps/web/package.json ./apps/web/
COPY frontend/packages/react-email/package.json ./packages/react-email/

RUN npm install --global "$(node -p "require('./package.json').packageManager")" \
    && pnpm --filter fastapi-frontend-workspace --filter frontend install --frozen-lockfile

COPY frontend/turbo.json ./
COPY frontend/apps/web ./apps/web

ARG VITE_API_URL=
RUN pnpm run build


FROM python:3.14

ENV PYTHONUNBUFFERED=1 \
    UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    PATH="/app/backend/.venv/bin:$PATH"

COPY --from=ghcr.io/astral-sh/uv:0.9.26 /uv /uvx /bin/

WORKDIR /app/backend

COPY backend/pyproject.toml backend/uv.lock ./

RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --locked --no-install-project

COPY backend/alembic.ini ./
COPY backend/scripts ./scripts
COPY backend/app ./app
COPY backend/tests ./tests
COPY --from=frontend-build /app/frontend/apps/web/dist ./app/frontend

RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --locked

CMD ["fastapi", "run", "--workers", "4"]
