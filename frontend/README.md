# AI Document Platform — Frontend

React frontend for the AI Document Platform. Communicates with the FastAPI backend to upload documents, generate embeddings, search document content, and ask questions using RAG.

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

## Build

    npm run build

## Preview production build

    npm run preview

## Lint

    npm run lint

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

The production frontend is built into `frontend/dist` and deployed to `/var/www/ai-document-platform`.
