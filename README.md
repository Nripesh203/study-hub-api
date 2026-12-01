# study-hub-api

# Study Hub

An AI-powered study platform for undergraduates. Upload your own lecture slides, notes, and past papers, then ask questions answered **only from your material** (with page citations), generate flashcards and quizzes, track deadlines, and get a weekly study plan.

> **Status:** in development. See the [Roadmap](#roadmap) for what is done and what is next.

<!-- Add a demo GIF or screenshot here once available -->
<!-- ![Demo](docs/demo.gif) -->

## Why this exists

Revision material is scattered across folders and chat groups, deadlines live in different places, and generic AI chatbots know nothing about your course, so their answers can be wrong or off-syllabus. Study Hub grounds an AI assistant in the student's own documents and builds study tools around it.

## Features

- **Ask your notes (RAG):** course-scoped Q&A with file and page citations, plus a clear "not found in your notes" response instead of guessing
- **Summaries:** cached per-document summaries
- **Flashcards:** AI-generated, scheduled with spaced repetition (SM-2)
- **Quizzes:** generated from your material, with attempts and per-topic accuracy
- **Deadlines:** assignments and exams per course
- **Weekly planner:** combines deadlines, due flashcards, and weak topics

## Tech stack

| Concern | Choice |
|---|---|
| Runtime / language | Node.js (LTS), TypeScript, ESM |
| Framework | Express |
| Database | PostgreSQL + pgvector |
| DB access | `pg` with raw, parameterized SQL |
| Migrations | `node-pg-migrate` |
| Validation | Zod |
| API docs | OpenAPI via `@asteasolutions/zod-to-openapi` + Swagger UI |
| Auth | JWT access token + rotating refresh token, argon2 |
| Background jobs | `pg-boss` |
| Logging | pino |
| Testing | Vitest + Supertest |
| AI | Gemini API (LLM + embeddings) behind an internal interface |
| Tooling | ESLint, Prettier, Docker Compose, GitHub Actions |

## Architecture

Code is organised by feature module. Each module keeps these layers separate:

| Layer | Responsibility |
|---|---|
| Routes | URL, middleware chain, which controller handles the request |
| Controller | Reads the request, calls a service, sends the response |
| Service | Business logic; calls repositories and the AI layer |
| Repository | All SQL lives here; maps database rows to typed objects |
| Schemas | Zod schemas used for validation and OpenAPI generation |

### How RAG works here

**Ingestion (background job):** upload PDF → extract text per page → split into chunks → embed → store chunks and vectors in Postgres.

**Query:** embed the question → vector similarity search (pgvector, scoped to the course) → build a prompt from the top chunks → stream the answer with its sources.

<!-- Add the ER diagram image here -->
<!-- ![ER diagram](docs/er-diagram.png) -->

The schema source of truth is [`docs/schema.dbml`](docs/schema.dbml).

## Project structure

```
src/
  server.ts          # listen + graceful shutdown
  app.ts             # Express app (no listen; testable)
  routes.ts          # mounts module routers under /api/v1
  config/            # Zod-validated environment
  db/                # pool, transaction helper, migrations
  common/            # errors, middleware, logger
  modules/           # auth, users, courses, documents, chat,
                     # flashcards, quizzes, deadlines, planner
  ai/                # LLM client, embeddings, chunker, extractors, prompts
  jobs/              # pg-boss workers
  docs/              # OpenAPI registry + Swagger UI
tests/
```

## Getting started

### Prerequisites

- Node.js (current LTS)
- Docker and Docker Compose
- A Gemini API key (free tier)

### Setup

```bash
# 1. Clone and install
git clone <your-repo-url>
cd <your-repo-name>
npm install

# 2. Configure environment
cp .env.example .env
# then fill in the values (see below)

# 3. Start Postgres (with pgvector)
docker compose up -d db

# 4. Run migrations
npm run migrate up

# 5. Start the dev server
npm run dev
```

The API runs at `http://localhost:3000` and Swagger docs are served at `http://localhost:3000/docs`.

### Environment variables

| Variable | Description |
|---|---|
| `NODE_ENV` | `development`, `test`, or `production` |
| `PORT` | Server port (default `3000`) |
| `DATABASE_URL` | Postgres connection string |
| `JWT_ACCESS_SECRET` | Secret for signing access tokens |
| `JWT_REFRESH_SECRET` | Secret for signing refresh tokens |
| `GEMINI_API_KEY` | API key for the LLM and embedding calls |
| `UPLOAD_DIR` | Where uploaded files are stored locally |

Never commit `.env`. Only `.env.example` belongs in the repo.

## Scripts

| Command | What it does |
|---|---|
| `npm run dev` | Start the dev server with auto-reload (`tsx watch`) |
| `npm run build` | Compile TypeScript to `dist/` |
| `npm start` | Run the compiled server |
| `npm run lint` | Lint the codebase |
| `npm test` | Run the test suite (Vitest) |
| `npm run migrate up` / `down` | Apply or roll back migrations |

## API

All routes live under `/api/v1`. Interactive documentation is available at `/docs` when the server is running. Main areas: auth, courses, documents, chat, summaries, flashcards, quizzes, deadlines, and planner.

## Design decisions

- **Raw SQL over an ORM:** full control over queries, and pgvector similarity search is most natural in SQL. All SQL is isolated in repositories.
- **pgvector inside Postgres:** one database for relational data and vectors, so there is no separate vector store to run.
- **`pg-boss` for jobs:** a queue on the existing Postgres, so there is no Redis to host.
- **OpenAPI generated from Zod:** validation and documentation share one source of truth and cannot drift apart.
- **AI behind an interface:** providers can be swapped when free tiers change.
- **`text` over `varchar`:** identical performance in Postgres; limits are enforced with Zod and `CHECK` constraints.
- **Grounded answers:** strict prompting, a similarity cutoff, and visible sources to reduce hallucination. Uploaded text is treated as data, not instructions.

### Out of scope for v1

Shared course libraries, PPTX/DOCX ingestion, OCR for scanned PDFs, mobile app.

## Testing

```bash
npm test
```

Unit tests cover pure logic (chunking, spaced-repetition scheduling, plan building). Integration tests cover the main flows with Supertest against a test database.

## License

Add a license of your choice (MIT is a common default for portfolio projects).
