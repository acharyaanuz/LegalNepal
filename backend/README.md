# LegalNepal backend

LegalNepal REST API built with Django REST Framework. SQLite is used by
default; set `DATABASE_URL` to a PostgreSQL URL to opt into PostgreSQL.

## Local setup (PowerShell)

Use the existing workspace virtual environment from the `backend` directory:

```powershell
..\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
Copy-Item .env.example .env
python manage.py migrate
python manage.py runserver 0.0.0.0:8001
```

The custom account model is configured from the first migration. The migrations
add the starter legal categories. Create an administrator with
`python manage.py createsuperuser` to publish reviewed legal articles and verify
lawyer profiles in Django admin at `/admin/`. Accounts created by the app appear
under **Accounts > Users** (`/admin/accounts/user/`).

To populate local development with five fictional sample profiles for every
legal category, run `python manage.py seed_demo_lawyers` with `DJANGO_DEBUG=True`.
They are marked as samples, remain unverified, cannot be booked, and are hidden
when `DJANGO_DEBUG=False`. They are not real lawyers or legal service providers.

Edit `.env` before sharing or deploying. `0.0.0.0` binds the development
server to network interfaces; use it only on a trusted development network.
Production requires HTTPS, a strong secret, `DEBUG=False`, and explicit hosts.

API schema: `/api/schema/`; interactive Swagger UI: `/api/docs/`.

## API

- `POST /api/accounts/register/`, `GET/PATCH /api/accounts/me/`,
  `POST /api/accounts/change-password/`, `DELETE /api/accounts/delete/`
- `POST /api/auth/token/`, `POST /api/auth/token/refresh/` (JWT)
- `GET/POST /api/lawyers/`, `GET/PATCH /api/lawyers/{id}/`,
  `GET/POST/PATCH /api/lawyers/me/`
- `GET /api/legal/categories/`, `GET /api/legal/articles/`,
  `GET /api/legal/articles/{slug}/`; staff manage categories and articles
- `GET/POST /api/consultations/`, `GET/PATCH /api/consultations/{id}/`
- `GET/POST /api/consultations/{id}/messages/` for consultation participants
- `POST /api/consultations/{id}/review/` for completed consultations
- `GET/POST /api/favourites/lawyers/`, `DELETE /api/favourites/lawyers/{id}/`
- `GET/POST /api/favourites/articles/`, `DELETE /api/favourites/articles/{id}/`

Send authenticated requests with `Authorization: Bearer <access-token>`. Lawyer
search accepts optional `city` and `specialization` query parameters. Article
search accepts an optional category slug in `category`.

## Database

No database URL is needed for SQLite. PostgreSQL is selected when
`DATABASE_URL` begins with `postgres://` or `postgresql://`.

## Flutter connectivity

`localhost` and `127.0.0.1` refer to the device running the app. Android
emulator networking typically reaches the host computer at `10.0.2.2`; a
physical Android phone must use the backend computer's private IPv4 address
(for example `http://192.168.1.20:8001`). On Windows desktop, use
`http://127.0.0.1:8001`. `0.0.0.0` is a server bind address, not a client URL.
Both devices must share Wi-Fi and the host firewall must allow port 8001.
Add the backend computer's private IPv4 address to `DJANGO_ALLOWED_HOSTS` in
`.env` when connecting from another device.
Android may need development-only cleartext HTTP configuration; production
must use HTTPS.

The Flutter app stores its JWT locally and uses it for authenticated API calls.
Its default API root is the Render service at
`https://legalnepal-backend.onrender.com/api`. For local development, override
the API root at build time with
`--dart-define=API_BASE_URL=http://192.168.1.20:8001/api` for a physical phone;
replace the address with the backend computer's private IP. Use
`http://10.0.2.2:8001/api` for the Android emulator, or
`http://127.0.0.1:8001/api` on Windows/web or an iOS simulator.

Use `DEBUG=True` only for local development. For deployment set a private,
random `DJANGO_SECRET_KEY`, `DJANGO_DEBUG=False`, and the exact production
domains in `DJANGO_ALLOWED_HOSTS`; configure HTTPS and a production database.
Production settings enable HTTPS redirects, secure cookies, and HSTS. Legal
articles are intentionally not seeded; an administrator should review their
accuracy and sources before publishing them.

Start Django with `python manage.py runserver 0.0.0.0:8001`, then launch Flutter
from the workspace root with the local API root supplied using
`--dart-define=API_BASE_URL=http://10.0.2.2:8001/api` for an Android emulator. The Android
development manifest allows cleartext HTTP for local testing; use HTTPS for a
production backend.

The client AI lawyer finder uses `POST /api/assistant/chat/` with an
authenticated client token and a JSON body such as
`{"message":"I need help with a rental dispute"}`. Configure `AI_API_KEY`,
`AI_API_URL`, and `AI_MODEL` in the backend `.env`. The default model is
OpenRouter's `openrouter/free` route. Keep the key on the backend. The service
sends the issue description and a limited list of verified lawyer profiles to
OpenRouter and its selected model provider; the app does not save chat messages.
