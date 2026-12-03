# PolicyPilot Web

Frontend for PolicyPilot (HR policy assistant with cited answers). The backend (FastAPI, Postgres +
pgvector, RAG pipeline) is a separate repo, `hr-policy-pilot`, normally checked out next to this one
(`../hr-policy-pilot`). Its CLAUDE.md holds the product rules and build order; they apply here too.

## Read first

- `PLAN.md`: frontend plan (design direction, pages, auth decision, build order).
- `UI-UX-RULES.md`: rules for every UI change. Follow them. No generic or "AI template" styling.

## Stack

React 19 + Vite + TypeScript (strict, `exactOptionalPropertyTypes`, `noUncheckedIndexedAccess`),
Tailwind CSS 4 with our own tokens, React Router, TanStack Query, openapi-fetch with types generated
from the API, react-hook-form + zod, sonner. Vitest + Testing Library. pnpm 12, Node 24.

## Rules

- Everything runs in Docker (`make ...`). Nothing project-specific is installed on the Mac, so VS Code
  may show missing-module errors; trust `make check`.
- API types come from `src/api/schema.d.ts` (`make types` with the backend running). Never hand-write a
  type the API defines; never hand-edit `schema.d.ts`.
- Session lives in memory + sessionStorage; the client ends it on any 401 (except change-password).
- Only `VITE_*` variables reach the browser: no secrets in env. Demo login is never on in production.
- Pin exact dependency versions (`make add p="pkg"` uses `-E`).
- Every bug fix gets a test.
- `main` is protected; one branch and PR per change. Conventional Commits.

## Commands

`make up` / `make down` (http://localhost:5173, `/styleguide` in dev), `make check` (= CI: lint incl.
design rules, typecheck, tests, build), `make types`, `make add p="pkg"`, `make shell`.
