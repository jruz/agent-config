set working-directory := '..'

dev:
    sandbox \
      --publish 48123:48123 \
      -- pnpm exec next dev \
      --hostname 0.0.0.0 \
      --port 48123

build:
    sandbox pnpm exec next build

start:
    sandbox \
      --publish 48123:48123 \
      -- pnpm exec next start \
      --hostname 0.0.0.0 \
      --port 48123

test:
    sandbox pnpm exec vitest run
