# Trackback Django backend

Django REST Framework + SQLite API with JWT authentication and Django Admin.

## Requirements
- Python 3.10+
- pip

## Windows setup
From the `backend` directory:

```bat
py -m venv .venv
.venv\Scripts\activate
python -m pip install --upgrade pip
pip install -r requirements.txt
python manage.py makemigrations core
python manage.py migrate
python manage.py createsuperuser
python manage.py runserver
```

- API health: http://127.0.0.1:8000/api/health/
- Django Admin: http://127.0.0.1:8000/admin/
- API root: http://127.0.0.1:8000/api/

## API
- `POST /api/auth/register/` — student/staff registration
- `POST /api/auth/login/` — JWT login (username or email)
- `GET /api/reports/` — public approved found reports
- `POST /api/reports/` — authenticated lost/found report (multipart supported)
- `GET /api/reports/mine/` — current user's reports
- `POST /api/reports/{id}/recover/` — owner/admin closes report
- `GET /api/matches/` — matches involving current user
- `GET /api/notifications/` — current user's notifications
- `POST /api/notifications/read-all/` — mark notifications read
- `GET /api/admin/stats/` — admin-only statistics
- `GET /api/reports/moderation/` — admin moderation queue
- `POST /api/reports/{id}/moderate/` — admin approves/rejects report

## Admin access
Create a Django superuser with `createsuperuser`. Django Admin manages users, reports, matches, notifications and moderation logs. A user with `is_staff=True` or role `admin` can access the protected moderation API. Never expose a superuser account to ordinary users.

## Matching
When a report is created or approved, the matching service compares item name, category, description terms, campus location and date proximity. A score of 45/100 or more creates a match and in-app notifications for both report owners. A match is a lead and does not prove ownership.

## Production checklist
Set a strong secret key from environment variables, `DEBUG=False`, real `ALLOWED_HOSTS`, HTTPS, secure cookies, a production database, persistent media storage, backups, and rate-limit/review policies. SQLite is retained to match the supplied SRS and is suitable for development/small campus deployments; consider PostgreSQL for concurrent production workloads. Add email/push delivery if notifications must reach users outside the web app.
