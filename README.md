# Trackback Campus — full-stack project

Campus lost-and-found web application based on the supplied SRS.

## Stack
- Frontend: React 18 + Vite + Lucide icons
- Backend: Django + Django REST Framework
- Authentication: JWT access/refresh tokens
- Database: SQLite (as specified in the SRS)
- Administration: Django Admin at `/admin/`
- Uploads: Django media storage with image type and size validation

## Quick start (Windows)
1. Install Python 3.10+ and Node.js 18+.
2. Extract this ZIP.
3. Double-click `start-trackback.bat`.
4. The script creates a project-local Python virtual environment and always uses that environment's exact Python executable for dependency installation, Django checks, migrations and server startup. It checks for an existing Django superuser before prompting you to create one.
5. Open the Vite URL shown in the terminal (usually http://localhost:5173).
6. Open Django Admin at http://127.0.0.1:8000/admin/ and sign in with the superuser you created.

If the batch script is blocked, run backend setup manually using `backend/README.md`, then in a second terminal run `npm install` and `npm run dev` from the project root.

## Implemented workflows
- Public visitors browse approved found-item reports.
- Students and campus staff register and sign in with JWT authentication.
- Authenticated users create lost/found reports and optionally upload JPG/PNG/WebP images.
- Users view their reports and mark their own reports as recovered.
- The backend compares item name, category, description keywords, campus location and date proximity.
- Potential matches create database records and in-app notifications for both report owners.
- Administrators can moderate reports in the frontend and manage users, reports, matches, notifications and moderation records in Django Admin.
- Protected admin statistics and moderation APIs.

## Django admin
Create a superuser during first startup. Django Admin is a real server-side administrative interface, not a frontend role simulation. User management, report moderation, matches, notifications and moderation audit logs are registered there. Never share superuser credentials.

## API
See `backend/README.md` for endpoints and setup details. Default API base is `http://127.0.0.1:8000/api`; override with `VITE_API_URL` in a `.env` file in the project root.

## Notes and production hardening
- The project is configured for local development (`DEBUG=True`, local CORS origins and SQLite). Before deployment, set a strong `DJANGO_SECRET_KEY`, `DJANGO_DEBUG=False`, production `DJANGO_ALLOWED_HOSTS`, HTTPS, secure cookies, and an appropriate production database/media store.
- SQLite is retained to match the SRS. For high concurrent production use, migrate to PostgreSQL.
- In-app notifications are persisted. Email, SMS and push delivery are not included.
- Matching uses an explainable heuristic score, not machine learning. A match is only a lead; campus staff/owners must verify ownership.
- The SRS lists GPS live tracking, CCTV integration, inter-university sharing and built-in chat as out of scope; they are not included.

## Server URLs
- Frontend: `http://localhost:5173/`
- Django API status: `http://127.0.0.1:8000/`
- API health: `http://127.0.0.1:8000/api/health/`
- Django Admin: `http://127.0.0.1:8000/admin/`

The Django root URL returns a JSON service-status response; it is not the React frontend. The favicon endpoint returns HTTP 204 to avoid an unnecessary missing-favicon 404.

## Verification
The launcher explicitly binds pip and Django commands to `backend\.venv\Scripts\python.exe`, preventing a global-Python/virtual-environment mismatch. The project source was reviewed and the frontend JSX had previously been syntax-transpiled. A full runtime and production-build test still needs to be run on a machine with package-registry access; no software can be guaranteed error-free on every Windows configuration.
