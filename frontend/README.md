# AI Document Platform — Frontend

React frontend for the AI Document Platform. Communicates with the FastAPI backend to upload documents, generate embeddings, search document content, and ask questions using retrieval-augmented generation (RAG).

## Features

- Upload supported documents.
- Select documents and generate embeddings.
- Ask questions about document content.
- Display AI-generated answers and retrieved sources.
- Communicate with the backend through the `/api` endpoint.

## Technologies

- React 19
- TypeScript
- Vite
- React Markdown
- Remark GFM

## Requirements

- Node.js
- npm
- AI Document Platform backend

## Local setup

From the repository root:

    cd frontend
    npm ci

## Development server

    npm run dev

Vite normally serves the development frontend at:

    http://localhost:5173/

The Vite development proxy forwards `/api` requests to the local backend at `127.0.0.1:8000`.

Start the backend separately before testing API-dependent frontend functionality.

## Build

    npm run build

The production build is generated in:

    frontend/dist/

## Preview production build

    npm run preview

## Lint

    npm run lint

## Local application deployment

The complete application is deployed locally from the repository root:

    ./deploy/deploy-local.sh

To stop the locally launched services:

    ./deploy/deploy-local.sh --stop

See `backend/README.md` for backend setup, configuration, and local deployment details.

## Project structure

    src/
      components/
        AskDocument.tsx
        DocumentUpload.tsx
        EmbedDocument.tsx
      App.tsx
      App.css
      index.css
      main.tsx

## Production

The public application is:

    https://skyebeau.com/ai-document-platform/

The production frontend is built into `frontend/dist` and served from:

    /var/www/ai-document-platform
