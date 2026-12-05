FROM node:26.13.1-alpine

WORKDIR /app
COPY package.json ./
COPY src/adapter.ts src/main.ts ./src/

USER node

# The adapter only serves POST, so any HTTP answer (a 404 for this GET) means it
# is up. It listens on LISTEN_HOST, so probe that unless it is a wildcard.
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD ["node", "-e", "const h = process.env.LISTEN_HOST; const host = !h || h === '0.0.0.0' || h === '::' ? '127.0.0.1' : h.includes(':') ? '[' + h + ']' : h; fetch('http://' + host + ':31662/').then(() => process.exit(0), () => process.exit(1))"]

CMD ["node", "src/main.ts"]
