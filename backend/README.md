# AI Document Platform — Backend

Python backend for document ingestion, embedding, hybrid search, and AI-powered question answering.

## Features

- Upload PDF, DOCX, TXT, and Markdown documents.
- Extract text and split it into overlapping chunks.
- Generate embeddings and store them in PostgreSQL with pgvector.
- Hybrid keyword and vector search.
- Retrieval-augmented generation (RAG) for document question answering.
- AI assistant with tool calling.
- Document embedding, reprocessing, search, and management endpoints.
- Automated backend tests.

## Technology

- Python 3.14+
- FastAPI and Uvicorn
- PostgreSQL and pgvector
- SQLAlchemy, asyncpg, and Alembic
- Ollama embeddings
- Groq and Ollama LLM providers
- Pydantic Settings
- uv and Pytest

## Requirements

- Python 3.14+
- PostgreSQL with the pgvector extension
- uv
- Ollama for local embedding generation
- A Groq API key when using the Groq LLM provider

## Local setup

From the repository root:

    cd backend
    uv sync --locked

Configure `backend/.env` with the database and AI-provider settings.

Example Groq configuration:

    LLM_PROVIDER=groq
    GROQ_API_KEY=your-groq-api-key

The application uses `openai/gpt-oss-120b` as its default Groq model.

Ollama is used for document embeddings independently of the selected LLM provider. Configure the embedding model and Ollama URL in the environment as required by the application settings.

Never commit `.env` files or API keys.

Apply database migrations:

    uv run alembic upgrade head

Start the API:

    uv run uvicorn main:app --reload --host 127.0.0.1 --port 8000

API: http://127.0.0.1:8000

Interactive API documentation: http://127.0.0.1:8000/docs

## Database migrations

    uv run alembic upgrade head
    uv run alembic current
    uv run alembic history

## Tests

Run the backend tests:

    uv run --with pytest python -m pytest -q

## Local application deployment

From the repository root:

    ./deploy/deploy-local.sh

Stop the locally launched services:

    ./deploy/deploy-local.sh --stop

This launcher deploys the application on the local workstation. It does not deploy to the VPS.

## VPS production deployment

VPS deployment is handled separately by the GitHub Actions workflow:

    .github/workflows/deploy.yml

Production layout:

- Application releases: `/opt/ai-document-platform`
- Backend configuration: `/etc/ai-document-platform/backend.env`
- Frontend assets: `/var/www/ai-document-platform`
- systemd service: `ai-document-platform.service`

Production secrets belong in the server environment configuration, never in the repository.

## Health checks

- `GET /health`
- `GET /health/database`

## Main API capabilities

- Document upload and management: `/documents`
- Document embedding and reprocessing
- Hybrid document search
- Document question answering: `/documents/{id}/ask`
- AI assistant with tool calling: `/documents/assistant`

See the interactive API documentation at `/docs` for the current request parameters and response schemas.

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
