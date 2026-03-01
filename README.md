# Pi Monitor Server

## Purpose
- Lightweight Node.js service running on the Raspberry Pi.
- Exposes `/api/health`, `/api/metrics`, `/api/events`, `/api/config` behind nginx + systemd.
- Intended to be installed and managed via the Electron client (check `client/SPEC.md`).

## Getting started
1. Install Node 18+ on the Pi (the provisioning script handles this).
2. Run `npm ci` (local dev only) and then `npm run build` to compile TypeScript via `tsconfig.server.json`.
3. Use `npm run package` to create a tarball that the client uploads during provisioning.
4. Scripts in `scripts/` cover service installation, API key management, and migrations.

## Structure
- `dist/`: compiled JS artifacts.
- `config/`: server configuration templates.
- `scripts/`: installation helpers (`install-service.sh`, `generate-api-key.js`, etc.).
- `systemd/`, `nginx/`: sample service and proxy configs bundled in the package.
- `build/`: packaging helpers invoked by CI.

## Testing & CI
- Use `npm run build` and `npm test` before packaging.
- CI workflow [`.github/workflows/ci.yml`](`.github/workflows/ci.yml`) runs on `main` pushes/PRs: build, package, and upload artifacts.
- Packaging script produces `build/package/output` with the tarball + checksum for the Electron installer.
