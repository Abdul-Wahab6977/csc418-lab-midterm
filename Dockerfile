FROM node:22-alpine
WORKDIR /app
ENV NODE_ENV=production PORT=3000 DATA_DIR=/data DISABLE_GIT_ACTIONS=1

# Pehle dependencies, taa-ke yeh layer cache rahe
COPY package.json package-lock.json ./
RUN npm ci --omit=dev --no-audit --no-fund && npm cache clean --force

COPY --chown=node:node . .
RUN mkdir -p /data && chown node:node /data /app

USER node
EXPOSE 3000
CMD ["node", "server.js"]