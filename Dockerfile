# The build context is the checked-out upstream release, not this repository.
# 24-trixie-slim is refreshed on each new candidate; the image version
# is published only after the resulting candidate has passed tests and scan.
FROM node:24-trixie-slim AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --ignore-scripts --no-audit --no-fund
COPY tsconfig.json ./
COPY src/ ./src/
RUN npm run build \
    && mkdir -p /home/appuser/.config/ssh-mcp \
    && chmod 700 /home/appuser/.config /home/appuser/.config/ssh-mcp \
    && chown -R 65532:65532 /home/appuser

FROM node:24-trixie-slim AS production-deps
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev --ignore-scripts --no-audit --no-fund

FROM gcr.io/distroless/nodejs24-debian13:nonroot AS runtime
ENV NODE_ENV=production
ENV SSH_MCP_DISABLE_MAIN=0
ENV HOME=/home/appuser
WORKDIR /app
COPY --from=build --chown=65532:65532 /home/appuser /home/appuser
COPY --from=build --chown=65532:65532 /app/build ./build
COPY --from=production-deps --chown=65532:65532 /app/node_modules ./node_modules
COPY --chown=65532:65532 package.json config.default.toml ./
USER 65532:65532
ENTRYPOINT ["/nodejs/bin/node", "build/index.js"]
