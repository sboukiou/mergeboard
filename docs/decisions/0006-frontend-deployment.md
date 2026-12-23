# 6. Frontend deployment

- Status: Accepted
- Date: 2026-12-23

## Context

Mergeboard is a React single-page application built with Vite.
The production build produces static HTML, CSS and JavaScript
files. Node.js is needed to build them, but the browser runs
the application.

I already need Nginx to forward requests to the API and later
handle HTTPS. The question is whether Nginx should also serve
the frontend or forward those requests to a separate container.

## Options

- A. One Nginx container serves the React build and proxies
  API requests. Fewer services to configure and maintain, but
  deploying a frontend change also means redeploying Nginx.
- B. A separate frontend container behind Nginx. The frontend
  can be deployed and scaled independently, but this adds
  another service, another network hop and another image to
  maintain.

## Decision

A. Mergeboard is a single application running on one VM,
and I have no requirement to deploy or scale the frontend
independently. Nginx already handles both responsibilities.

A multi-stage Dockerfile builds the frontend with Node.js
and copies the resulting static files into the Nginx image.

## Consequences

- The frontend needs no Node.js runtime in production.
- Three services run permanently: Nginx, the API and MySQL.
- Nginx serves the frontend at `/` and forwards `/api/`
  requests to NestJS, preserving the path.
- The browser accesses both through the same origin,
  so no CORS configuration is needed.
- Frontend changes require rebuilding and redeploying
  the Nginx image.
- Revisit if the frontend needs independent deployments,
  server-side rendering, or a reverse proxy shared with
  other applications.
