# app-builder

This repository is an **app-builder**: the `main` branch is intentionally an empty
placeholder (only this file / `README.md`). Each generated product lives on its own
feature branch. Only one product is checked out at a time — there is no monorepo
workspace tooling and branches do not share code.

## Cursor Cloud specific instructions

### Repo model (read this first)
- `main` has no application code. To run/build anything, check out (or already be on)
  a product branch. Discover them with `git branch -a`.
- Current products (branches) fall into 3 stacks:
  - **Adulting** micro-lessons — Next.js (App Router, React 19, Tailwind 4, TypeScript).
    `package.json` is at the repo root. Branches: `cursor/adulting-*`.
  - **LunaWell** menopause health app — Vite + React 19 + Tailwind 4 + TypeScript.
    Code lives under `menopause-app/` (so `package.json` is `menopause-app/package.json`).
    Branch: `cursor/menopause-health-app-*`.
  - **Galaxy Fleet** space game — Flutter / Dart (Riverpod). `pubspec.yaml` at repo root
    or under `galaxy_fleet_executive/`. Branches: `cursor/galaxy-fleet-*`.
- All three product types are **frontend-only** — no backend server, database, or
  message queue. JS apps persist user state in the browser (localStorage); one Flutter
  variant optionally uses Firebase. No external services are required to run them.

### JS apps (Adulting + LunaWell)
- Node 22 + npm come preinstalled; both apps ship a `package-lock.json`.
- The startup update script already runs `npm install` for a root `package.json` and for
  `menopause-app/package.json`, so dependencies are ready when you start a session on
  those branches. (On `main` or a Flutter branch the script is a no-op.)
- Standard commands are in each product's `package.json` `scripts`:
  - Adulting (run from repo root): `npm run dev` (Next.js, port **3000**),
    `npm run lint`, `npm run build`.
  - LunaWell (run from `menopause-app/`): `npm run dev` (Vite, port **5173**),
    `npm run lint`, `npm run build`.
- Next.js here is a recent major (16.x) with breaking changes vs. older docs — see the
  per-branch `AGENTS.md`/`node_modules/next/dist/docs/` before editing Next.js code.

### Galaxy Fleet (Flutter)
- The Flutter SDK is **not** preinstalled and is intentionally **not** in the update
  script (it's a large system dependency, and `main` has no Flutter code). To work on a
  `cursor/galaxy-fleet-*` branch you must install the Flutter SDK manually first, then
  run `flutter pub get` and `flutter run -d chrome` (from the repo root or
  `galaxy_fleet_executive/`, wherever `pubspec.yaml` lives).
