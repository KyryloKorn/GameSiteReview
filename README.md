# GameSiteReview

Full-stack web platform for game lovers: browse a game catalog, write reviews, build and share **tier lists**, track your game library, and follow what your friends are playing.

**Stack:** Next.js (App Router) · TypeScript · PostgreSQL · Prisma · Redis · Zod · Docker

<!-- Add 2-3 screenshots here, e.g. docs/home.png, docs/tier-list.png, docs/dashboard.png
![Home](docs/home.png) -->

## Features

- **Game catalog** powered by the IGDB API (Twitch): search, filters, pagination, trending games, game detail pages.
- **Reviews** with reactions and comments, plus per-user review history.
- **Tier lists**: drag-and-drop editor, public sharing and a read-only viewer.
- **Personal library**: mark games with a status (want to play, playing, completed, dropped, on hold).
- **Social layer**: friend requests, friends list, activity feed, public user profiles, user search.
- **Release calendar** page.
- **Authentication**: registration / login, password hashing with bcrypt, stateless JWT session stored in an HTTP-only cookie (`jose`), protected routes via Next.js proxy.
- **Validation** of all form input on the server with Zod.
- **Caching** of IGDB responses: in-memory LRU cache in front of Redis.

## Tech and architecture

| Layer | Technology |
|-------|------------|
| Frontend + backend | Next.js App Router, React, Server Actions, Route Handlers |
| Language | TypeScript |
| Database | PostgreSQL 16, Prisma ORM, SQL migrations (`prisma/migrations`) |
| Cache | Redis (ioredis) + `lru-cache` |
| Auth | bcryptjs + signed JWT (`jose`) |
| Validation | Zod |
| Infrastructure | Docker (multi-stage build) and Docker Compose |

Project layout:

```
src/
  app/            pages, route handlers (api/), server actions (actions/)
  components/     UI components (game, review, tierlist, social, layout)
  lib/            prisma client, session, IGDB client, cache, shared types
  proxy.ts        route protection (redirects based on the session cookie)
prisma/
  schema.prisma   User, Review, ReviewReaction, ReviewComment, TierList,
                  TierListItem, GameStatus, Friendship, Activity, GameCache
```

## Getting started

### 1. Get IGDB credentials

Register an application at <https://dev.twitch.tv/console> and copy the **Client ID** and **Client Secret**.

### 2. Configure environment

```bash
cp .env.example .env
```

| Variable | Description |
|----------|-------------|
| `DATABASE_URL` | PostgreSQL connection string |
| `POSTGRES_PASSWORD` | Password of the PostgreSQL container created by Docker Compose (defaults to a dev value; change it) |
| `REDIS_URL` | Redis connection string |
| `NEXTAUTH_SECRET` | Secret used to sign the session JWT (the name is historical; NextAuth itself is not used). Use a long random value. |
| `NEXTAUTH_URL` | Public URL of the app |
| `TWITCH_CLIENT_ID`, `TWITCH_CLIENT_SECRET` | IGDB / Twitch API credentials |

### 3a. Run with Docker Compose (recommended)

```bash
docker compose up --build -d
```

This starts the Next.js app, PostgreSQL 16 and Redis. The entrypoint waits for the database and runs `prisma migrate deploy` automatically.

- App: <http://localhost:3000>
- PostgreSQL is mapped to host port `5433`, Redis to `6379`.

```bash
docker compose logs -f web    # logs
docker compose down           # stop  (add -v to also remove volumes)
```

> `POSTGRES_PASSWORD` and `NEXTAUTH_SECRET` have development defaults. Set strong values in `.env` before deploying anywhere public.

### 3b. Run locally without Docker

Requires Node.js 22+, a running PostgreSQL and Redis.

```bash
npm install
npx prisma migrate deploy
npm run dev
```

## Scripts

| Command | Description |
|---------|-------------|
| `npm run dev` | Development server |
| `npm run build` / `npm start` | Production build / server |
| `npm run lint` | ESLint |

## Possible improvements

- Automated tests (unit tests for server actions, e2e for the main flows)
- CI pipeline (lint, type-check, build)
- Rate limiting on auth endpoints
