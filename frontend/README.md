# AI Document Platform — React Frontend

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
- AI Document Platform FastAPI backend

## Local Setup

Install dependencies:

    cd ~/projects/ai-backend-platform-react
    npm install

## Start Development Server

    npm run dev

Vite displays the local development URL in the terminal, normally:

    http://localhost:5173/

Keep this terminal running while using the frontend.

## Stop Development Server

Press Ctrl+C in the terminal running Vite.

## Build for Production

    npm run build

## Preview Production Build

    npm run preview

## Lint

    npm run lint

## Project Structure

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

Public application:

https://skyebeau.com/ai-backend-platform-react/

The production frontend is served separately from the FastAPI backend.
