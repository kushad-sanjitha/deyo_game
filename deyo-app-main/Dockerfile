# Use specific version for reproducibility
FROM node:22.6.0-alpine AS installer
WORKDIR /app

# Copy package files first for better layer caching
COPY package*.json ./

# Install production dependencies and clean cache
RUN npm ci --omit=dev && npm cache clean --force

# Copy application source code
COPY . .

FROM node:22.6.0-alpine
WORKDIR /app

# Install curl for health checks and create non-root user matching host
ARG USER_ID=1001
ARG GROUP_ID=1001
RUN apk add --no-cache curl && \
    addgroup -g ${GROUP_ID} -S nodejs && \
    adduser -S appuser -u ${USER_ID} -G nodejs

COPY --from=installer --chown=appuser:nodejs /app /app

USER appuser

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD curl -f http://localhost:8000/health || exit 1

EXPOSE 8000

CMD ["npm", "run", "start"]