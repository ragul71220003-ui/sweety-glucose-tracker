# Sweety Run Scripts (`scripts/`)

Run any of these scripts from the project folder or double-click them in Windows Explorer:

| Script | Purpose |
| --- | --- |
| `setup-and-seed.bat` | Creates `.env` files if missing, installs dependencies, ensures PostgreSQL + `sweety_db` are ready, runs migrations, and seeds the demo account (`demo@sweety.app` / `Sweety123!`). |
| `start-all.bat` | Starts PostgreSQL (if not running), opens the Backend API (`http://localhost:5000`) and React Frontend (`http://localhost:5173`) in separate windows, and opens the app in your browser. |
| `start-db.bat` | Starts only the local PostgreSQL server on port `5432`. |
| `run-tests.bat` | Ensures PostgreSQL is running, then executes both `server` and `client` Vitest suites. |
| `stop-all.bat` | Stops the Sweety API/Client windows and gracefully shuts down local PostgreSQL. |
