# The build context is the checked-out upstream release, not this repository.
# 24-trixie-slim is refreshed on each new candidate; the image version
# is published only after the resulting candidate has passed tests and scan.
FROM node:24-trixie-slim AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --ignore-scripts --no-audit --no-fund
COPY tsconfig.json ./
COPY src/ ./src/
RUN npm run build

FROM node:24-trixie-slim AS production-deps
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev --ignore-scripts --no-audit --no-fund

FROM node:24-trixie-slim AS runtime
ENV NODE_ENV=production
ENV SSH_MCP_DISABLE_MAIN=0
WORKDIR /app

# The server doesn't need npm, npx, corepack or yarn at runtime. Upgrade the
# distribution packages too: the moving base can still lag security updates.
RUN apt-get update && apt-get upgrade -y --no-install-recommends \
    && rm -rf /var/lib/apt/lists/* /usr/local/lib/node_modules \
       /usr/local/bin/npm /usr/local/bin/npx /usr/local/bin/corepack \
       /usr/local/bin/yarn /usr/local/bin/yarnpkg /opt/yarn*

RUN groupadd -r -g 65532 appgroup && useradd -r -u 65532 -g appgroup appuser \
    && mkdir -p /home/appuser/.config/ssh-mcp \
    && chmod 700 /home/appuser/.config /home/appuser/.config/ssh-mcp \
    && chown -R appuser:appgroup /home/appuser /app
COPY --from=build --chown=65532:65532 /app/build ./build
COPY --from=production-deps --chown=65532:65532 /app/node_modules ./node_modules
COPY --chown=65532:65532 package.json config.default.toml ./
USER appuser
ENTRYPOINT ["node", "build/index.js"]
