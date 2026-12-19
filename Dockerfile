# syntax=docker/dockerfile:1
FROM node:22-bookworm-slim AS frontend-build
WORKDIR /web
COPY web/package.json web/package-lock.json ./
RUN npm ci
COPY web/ ./
ENV STUDIO_BACKEND_URL=http://127.0.0.1:8008
RUN npm run build

FROM python:3.12-slim
COPY --from=frontend-build /usr/local/bin/node /usr/local/bin/node
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends ffmpeg libgl1 libglib2.0-0 git curl && rm -rf /var/lib/apt/lists/*
COPY requirements.lock ./
RUN pip install --no-cache-dir -r requirements.lock
COPY . .
COPY --from=frontend-build /web/.next/standalone ./web-runtime
COPY --from=frontend-build /web/.next/static ./web-runtime/.next/static
RUN useradd --create-home studio && mkdir -p data workspace outputs agent_workspace assets videofx_outputs && chmod 700 data && chown -R studio:studio /app
USER studio
ENV NODE_ENV=production HOSTNAME=0.0.0.0
EXPOSE 10000
CMD ["bash", "start-render.sh"]
