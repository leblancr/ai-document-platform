# AI Document Platform — Backend

Python backend for document ingestion, embedding, hybrid search, and AI-powered question answering.

## Features

- Upload PDF, DOCX, TXT, and Markdown documents.
- Extract text and split it into overlapping chunks.
- Generate embeddings and store them in PostgreSQL with pgvector.
- Hybrid keyword and vector search.
- Ask questions about uploaded documents using retrieval-augmented generation.
- AI assistant with tool calling.
- Automated backend tests.

## Technology

- Python 3.14+
- FastAPI and Uvicorn
- PostgreSQL and pgvector
- SQLAlchemy, asyncpg, and Alembic
- Ollama and Groq provider support
- Pydantic Settings
- uv and Pytest

## Requirements

- Python 3.14+
- PostgreSQL with pgvector
- uv

## Local setup

From the repository root:

    cd backend
    uv sync --locked

Configure `backend/.env` with the required database and AI-provider settings. Do not commit secrets.

Apply migrations:

    uv run alembic upgrade head

Start the API:

    uv run uvicorn main:app --reload --host 127.0.0.1 --port 8000

API: http://127.0.0.1:8000
Interactive documentation: http://127.0.0.1:8000/docs

## Database migrations

    uv run alembic upgrade head
    uv run alembic current
    uv run alembic history

## Tests

    uv run --locked python -m pytest -q

## Local application deployment

From the repository root, use the local deployment launcher:

    ./deploy/deploy-local.sh

Stop the locally launched services with:

    ./deploy/deploy-local.sh --stop

The launcher uses the backend and frontend in this repository. It does not deploy to the VPS.

## VPS production deployment

VPS deployments are performed by the GitHub Actions workflow:

    .github/workflows/deploy.yml

The workflow runs backend tests, builds the frontend, creates a release archive, and invokes the VPS deployment command.

Production layout:

- Application releases: `/opt/ai-document-platform`
- Backend configuration: `/etc/ai-document-platform/backend.env`
- Frontend assets: `/var/www/ai-document-platform`
- systemd service: `ai-document-platform.service`

The backend listens on `127.0.0.1:8000`. Nginx serves the frontend at:

    https://skyebeau.com/ai-document-platform/

The API is exposed through:

    https://skyebeau.com/api/

Production secrets belong in `/etc/ai-document-platform/backend.env`, not in the repository.

## Health checks

- `/health`
- `/health/database`

## Project structure

    app/
      api/
      core/
      db/
      models/
      schemas/
      services/
    migrations/
    scripts/
    tests/
    main.py
    pyproject.toml
    uv.lock
