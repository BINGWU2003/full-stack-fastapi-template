# FastAPI Project - Frontend

The frontend is built with [Vite](https://vitejs.dev/), [React](https://react.dev/), [TypeScript](https://www.typescriptlang.org/), [TanStack Query](https://tanstack.com/query), [TanStack Router](https://tanstack.com/router), [Tailwind CSS](https://tailwindcss.com/), and [shadcn/ui](https://ui.shadcn.com/).

## Requirements

- [Node.js 24](https://nodejs.org/)
- [pnpm](https://pnpm.io/installation) at the version in `package.json`

## Quick Start

From the `frontend` directory, install the workspace dependencies and start the frontend development server:

```bash
pnpm install --frozen-lockfile
pnpm run dev
```

Then open <http://localhost:5173/> in your browser.

Run `uv run bash scripts/prestart.sh` and `uv run fastapi dev` from the `backend` directory, with PostgreSQL running in Docker Compose. See [../development.md](../development.md) for the complete setup.

Run `pnpm run build` from `frontend` to build the web app into `apps/web/dist`. See the [development guide](../development.md#frontend-served-by-fastapi) to serve the build from FastAPI locally.

Check `frontend/package.json` to see the other available commands.

## Removing the Frontend

If you are developing an API-only app and want to remove the frontend, you can do it easily:

- Remove the `./frontend` directory.

- In the `backend/app/main.py` file, remove the `app.frontend()` call.

- In the `deploy/Dockerfile` file, remove the frontend build stage and the `COPY --from=frontend-build` instruction. Remove `deploy/Dockerfile.playwright` and the Playwright workflow.

- In the `compose.override.yml` file, remove the `playwright` service.

- In `.github/workflows/deploy.yml`, remove the Node.js and pnpm setup, frontend install, build, and asset copy steps. Remove the frontend lint and client generation hooks in `.pre-commit-config.yaml` and the pnpm setup and install steps in the pre-commit workflow.

- In the `.fastapicloudignore` file, remove the `!backend/app/frontend/` entry.

Done, you now have an API-only app. 🤓

## Generate Client

### Automatically

- From the project root, run the script:

```bash
bash ./scripts/generate-client.sh
```

- Commit the changes.

### Manually

- Make sure the backend is running.

- Download the OpenAPI JSON file from `http://localhost:8000/api/v1/openapi.json` and save it to `frontend/apps/web/openapi.json`.

- To generate the frontend client from the `frontend` directory, run:

```bash
pnpm --filter frontend run generate-client
```

- Commit the changes.

Regenerate the client whenever backend changes affect the OpenAPI schema.

## Using a Remote API

The deployment builds use the same origin as the FastAPI app. To use a remote API with the Vite development server, set `VITE_API_URL` to the URL of the remote API in `frontend/apps/web/.env`:

```env
VITE_API_URL=https://my-domain.example.com
```

Then, when you run the frontend, it will use that URL as the base URL for the API.

## Code Structure

The frontend code is structured as follows:

- `apps/web/src` contains the web app, including its routes, components, hooks, and generated OpenAPI client in `src/client`.
- `apps/web/public` contains static assets.
- `apps/web/tests` contains the Playwright suite.
- `packages/react-email` contains the React Email templates and their shared UI components.

## End-to-End Testing with Playwright

The frontend includes initial end-to-end tests using Playwright. To run the tests, you need to have the Docker Compose stack running. Start the stack with the following command:

```bash
docker compose run --rm backend bash scripts/prestart.sh
docker compose up -d --wait backend
```

Then, install Chromium and run the tests from the `frontend` directory:

```bash
pnpm --filter frontend exec playwright install chromium
pnpm run test
```

You can also run your tests in UI mode to see the browser and interact with it running:

```bash
pnpm run test:ui
```

To stop and remove the Docker Compose stack and clean the data created in tests, use the following command:

```bash
docker compose down -v
```

To update the tests, navigate to the tests directory and modify the existing test files or add new ones as needed.

For more information on writing and running Playwright tests, refer to the official [Playwright documentation](https://playwright.dev/docs/intro).
