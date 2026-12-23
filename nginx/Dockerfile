FROM node:26-slim AS build
WORKDIR /app

COPY --from=web package.json package-lock.json ./
RUN npm ci

COPY --from=web index.html vite.config.ts tsconfig*.json ./
COPY --from=web public/ ./public/
COPY --from=web src/ ./src/
RUN npm run build


FROM nginx:stable-alpine AS runtime

COPY --from=build /app/dist /usr/share/nginx/html
COPY default.conf /etc/nginx/conf.d/default.conf
