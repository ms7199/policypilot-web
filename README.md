# PolicyPilot Web

The web app for [PolicyPilot](https://github.com/<your-username>/hr-policy-pilot), an HR assistant that
answers employee questions from the company's own policy documents, with citations.

This repo holds the browser app only. The API, database and AI pipeline live in the backend repo
(`hr-policy-pilot`).

**What's here today:** the home page, sign-in (login, company signup, accept invite, one-click demo),
the app shell and profile, and the HR Employees section (list, search, invite, CSV import, roles,
disable). The chat screen comes with backend step 6.

## Quick start

You need **Docker Desktop** only. Node, pnpm and every dependency run inside the container.

```bash
# 1. Start the backend first (in the hr-policy-pilot repo):
make up && make migrate && make seed

# 2. Then, in this repo:
make up            # http://localhost:5173
```

The dev server reloads as you edit files on your Mac. The demo buttons ("Try as employee / as HR") need
`DEMO_LOGIN_ENABLED=true` in the backend's `.env`.

## Commands

| Command                 | What it does                                                                      |
| ----------------------- | --------------------------------------------------------------------------------- |
| `make up` / `make down` | Start / stop the dev server                                                       |
| `make logs`             | Follow dev server logs                                                            |
| `make check`            | Lint (incl. design rules), typecheck, tests, production build: what CI runs       |
| `make types`            | Pull the API schema from the running backend and regenerate `src/api/schema.d.ts` |
| `make add p="pkg"`      | Add a dependency (pinned), then `make up`                                         |
| `make shell`            | Shell inside the container                                                        |

## Keeping in step with the API

The API client is fully typed from the backend's OpenAPI schema (`src/api/openapi.json` →
`src/api/schema.d.ts`). After any backend API change:

1. Run the backend (`make up` there).
2. Run `make types` here, then `make check`. TypeScript fails anywhere the frontend no longer matches.
3. Commit the updated `src/api/` files with the frontend change.

CI fails if `schema.d.ts` was edited by hand instead of generated.

## Stack

React 19, Vite, TypeScript (strict), Tailwind CSS 4, React Router, TanStack Query, openapi-fetch,
react-hook-form + zod, Vitest + Testing Library, ESLint (typescript-eslint, react-hooks, jsx-a11y,
custom design rules), Prettier. pnpm, Node 24, Docker.

## Design

The look is deliberately editorial ("paper and ink"), not a template. The plan is in
[PLAN.md](PLAN.md); the rules every change follows are in [UI-UX-RULES.md](UI-UX-RULES.md), and the
banned patterns are enforced by a lint rule.

## Deploy

Vercel builds this repo (`pnpm build`, output `dist/`). Set in the Vercel project:

- `VITE_API_BASE_URL`: the API's public URL (Hugging Face Space)
- `VITE_DEMO_LOGIN`: `false`

`vercel.json` holds the security headers, CSP and SPA rewrite. Add the Vercel domain to the API's
`CORS_ORIGINS`.

## License

MIT, see [LICENSE](LICENSE).
