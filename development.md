# FastAPI Project - Development

## Local Development

For local development, run PostgreSQL and Mailpit with Docker Compose, and run the FastAPI and Vite development servers locally.

Start the supporting services from the repository root:

```bash
bash infra/compose.sh up -d --wait db mailpit
```

Then, from the `backend` directory, install the dependencies and prepare the database:

```bash
uv sync --locked
uv run bash scripts/prestart.sh
```

Start the FastAPI development server:

```bash
uv run fastapi dev
```

In another terminal, from the `frontend` directory, install the pnpm workspace dependencies and start the Vite development server:

```bash
pnpm install --frozen-lockfile
pnpm run dev
```

Now you can open these URLs:

Frontend development server: <http://localhost:5173>

Backend API: <http://localhost:8000>

Automatic interactive API documentation with Swagger UI: <http://localhost:8000/docs>

Mailpit: <http://localhost:8025>

The frontend development server uses the backend at `http://localhost:8000`, as configured in `frontend/apps/web/.env`.

### Frontend Served by FastAPI

Build the frontend from the `frontend` directory with the API URL set to the same origin:

```bash
VITE_API_URL= pnpm run build
```

The build is written to `frontend/apps/web/dist`. To serve it at <http://localhost:8000>, run this from the `backend` directory:

```bash
FRONTEND_DIR=../frontend/apps/web/dist uv run fastapi dev
```

Rebuild the frontend after making frontend changes.

## Full Stack with Docker Compose

To run the backend and built frontend in Docker Compose:

```bash
bash infra/compose.sh run --build --rm -T backend bash scripts/prestart.sh
bash infra/compose.sh watch
```

Now you can open these URLs:

Application, with the frontend and API served by FastAPI: <http://localhost:8000>

Automatic interactive API documentation with Swagger UI: <http://localhost:8000/docs>

Adminer, database web administration: <http://localhost:8080>

Traefik UI, to see how the routes are being handled by the proxy: <http://localhost:8090>

Mailpit: <http://localhost:8025>

Stop a locally running FastAPI server before starting the Compose backend because both use port `8000`.

Use `bash infra/compose.sh logs backend` to check the backend logs.

## Mailpit

[Mailpit](https://mailpit.axllent.org) captures emails sent during local development instead of delivering them. The local backend connects to it at `localhost:1025`, and the Compose backend connects to the `mailpit` service. Captured emails are available at <http://localhost:8025>.

## Docker Compose Files and Environment Variables

`bash infra/compose.sh` combines `infra/compose.yml` and `infra/compose.override.yml` for local development. The `--prod` option selects `infra/compose.deploy.yml` for HTTPS deployment. Compose still uses the repository directory as the project directory, so existing project names and volume names carry over.

The backend and Compose load local defaults from `infra/.env`. Compose passes its service hostnames for the database and SMTP. Configure production secrets as described in the [FastAPI Cloud guide](infra/deployment.md) or the [Docker Compose guide](infra/deployment-docker-compose.md).

To run backend tests against an isolated Compose database, run `bash infra/test.sh`. Pass `--keep-running` to retain the test database for inspection. The script prints the cleanup command.

## Pre-commit Hooks and Code Linting

The project uses [prek](https://prek.j178.dev/), a modern alternative to [pre-commit](https://pre-commit.com/), for code linting and formatting.

You can find a file `.pre-commit-config.yaml` with configurations at the root of the project.

### Install `prek` to Run Automatically

Install the backend and frontend dependencies before invoking hooks. To install the Git hook from the project root:

```bash
uv tool install --python 3.14 prek==0.5.3
prek install
```

Now whenever you try to commit, for example with:

```bash
git commit
```

`prek` will check and format the code you are about to commit. If it modifies any files, add those files to Git again before committing.

### Run `prek` Manually

You can also run `prek` manually on all files from the project root:

```bash
uvx --python 3.14 prek@0.5.3 run --all-files
```
