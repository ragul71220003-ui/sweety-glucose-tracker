# Sweety — Blood Glucose Tracker

Sweety is a full-stack blood glucose tracking web application built with **Node.js + Express**, **PostgreSQL**, and **React (Vite)**. A patient can register, sign in, log up to 4 blood glucose readings per day across meal/fasting slots, edit or delete entries, and inspect daily, month-to-date, and previous-month reports with an interactive monthly trend chart.

---

## Features

### Required Features
- **Authentication**: Register (`name`, `email`, `password`) and log in with `bcrypt`-hashed passwords and JWT sessions. Every user only accesses their own readings.
- **Readings CRUD**: Add, view, edit, and delete blood glucose readings (`date`, `slot`, `value` in `mg/dl`) across four slots:
  - `Morning (fasting)`
  - `After breakfast`
  - `After lunch`
  - `After dinner`
- **Strict Validation (API + UI)**:
  - Value required: `"Please enter a glucose value."`
  - Whole number between 40 and 600: `"Value must be between 40 and 600 mg/dl."`
  - One reading per slot per day: `"You already have a(n) <Slot> reading for this date."`
  - Maximum 4 readings per day: `"You can add only 4 readings per day."`
  - Future dates disallowed: `"Date cannot be in the future."`
- **Reports**:
  - **Daily Report** (selected date, also lists each reading with its slot)
  - **Month-to-Date Report** (1st of the selected month to selected date)
  - **Previous Month Report** (full previous calendar month)
  - Displays highest, lowest, average (rounded to 1 decimal), reading count, and friendly empty states.

### Bonus Features Implemented
- **Pagination**: `GET /api/readings?page=1&limit=20` (with optional `date`, `startDate`, `endDate`, and `slot` filters) and paginated Reading History table in the UI.
- **Monthly Trend Chart**: Responsive line chart using `recharts` with Month-to-Date / Previous Month toggle and target range lines (`70` and `180 mg/dl`).
- **Docker Support**: `docker-compose.yml` + `Dockerfile`s for PostgreSQL, Express API, and Nginx-served React client.
- **Frontend Tests**: React Testing Library + Vitest suite for `ReadingForm` validation, submission, edit mode, and API error display.

---

## Tech Stack

- **Backend**: Node.js, Express, `pg` (PostgreSQL), `bcryptjs`, `jsonwebtoken`, `helmet`, `cors`
- **Database**: PostgreSQL 16
- **Frontend**: React 18, Vite, Recharts, Lucide React
- **Testing**: Vitest + Supertest (API & unit tests), Vitest + React Testing Library (frontend)

---

## Getting Started (Local Development)

> **Windows Quick Launch (`scripts/`):** You can use the batch scripts in [`scripts/`](scripts/README.md) (`setup-and-seed.bat`, `start-all.bat`, `run-tests.bat`, `stop-all.bat`) instead of running commands manually.

### 1. Prerequisites
- Node.js 20+ (LTS)
- PostgreSQL 14+

### 2. Environment Variables
Copy the example environment files and update values as needed:

```bash
cp .env.example server/.env
cp client/.env.example client/.env
```

Or create `server/.env` and `client/.env` using [`.env.example`](.env.example).

### 3. Database Setup
Create the PostgreSQL database (for example `sweety_db`):

```bash
createdb -U postgres sweety_db
```

Install backend dependencies, run the schema migration, and optionally seed demo data:

```bash
cd server
npm install
npm run migrate
npm run seed
```

**Seeded Demo Account**:
- **Email**: `demo@sweety.app`
- **Password**: `Sweety123!`

### 4. Run the Backend API

```bash
cd server
npm run dev
```

The API runs on `http://localhost:5000` (health check at `GET /api/health`).

### 5. Run the React Frontend

```bash
cd client
npm install
npm run dev
```

Open `http://localhost:5173` in your browser.

---

## Running with Docker Compose

To start PostgreSQL, the API server, and the frontend together:

```bash
docker compose up --build
```

- Frontend: `http://localhost:5173`
- API: `http://localhost:5000/api`
- PostgreSQL: `localhost:5432`

To seed demo data inside the running server container:

```bash
docker compose exec server npm run seed
```

---

## Running Tests

### Backend Unit & Integration Tests
Make sure PostgreSQL is running and `server/.env` points to a reachable database:

```bash
cd server
npm test
```

### Frontend Component Tests

```bash
cd client
npm test
```

---

## API Endpoints

| Method | Path | Auth | Description |
| --- | --- | --- | --- |
| `POST` | `/api/auth/register` | No | Register user (`name`, `email`, `password`) |
| `POST` | `/api/auth/login` | No | Authenticate user and receive JWT |
| `GET` | `/api/auth/me` | Yes | Return current authenticated user |
| `GET` | `/api/readings` | Yes | List user readings (`?page=1&limit=20&date=&startDate=&endDate=&slot=`) |
| `POST` | `/api/readings` | Yes | Add a glucose reading |
| `PUT` | `/api/readings/:id` | Yes | Update an existing reading |
| `DELETE` | `/api/readings/:id` | Yes | Delete a reading |
| `GET` | `/api/reports` | Yes | Fetch Daily, Month-to-Date, and Monthly reports (`?date=YYYY-MM-DD`) |

---

## Notes (Assumptions & Future Improvements)

### Assumptions
- **Date & Timezone Handling**: Readings are stored as PostgreSQL `DATE` values (`YYYY-MM-DD`) without timezone offsets, and `pg` OID `1082` is configured to return raw `YYYY-MM-DD` strings so dates do not shift across timezones. Future-date validation compares against the server's local calendar date (`YYYY-MM-DD`).
- **Rule Precedence on Full Days**: Since there are exactly 4 allowed slots per day, if a user already has 4 readings on a date and tries to add another reading on that same date, the API checks the 4-readings-per-day cap before the duplicate-slot check so `"You can add only 4 readings per day."` is clearly surfaced.
- **Glucose Target Reference**: The UI tags `< 70` as Low, `70–140` as In Target, `141–180` as Moderate, and `> 180` as High for quick visual scanning; actual clinical targets vary by patient and physician guidance.

### What I Would Improve with More Time
- **Separate Test Database & Migrations Tooling**: Add a dedicated `DATABASE_URL_TEST` configuration and versioned SQL migrations (e.g., `node-pg-migrate`) instead of a single idempotent `schema.sql`.
- **CSV / PDF Report Export**: Allow patients to export their monthly report to share directly with their doctor.
- **Timezone-Aware Client Validation**: Pass or configure user timezone preferences so travelers across UTC offsets have exact midnight boundaries.
- **Additional Bonus Features**: Redis caching for report aggregations (invalidated on reading create/update/delete), BullMQ daily reminder jobs, and a Doctor role view.
