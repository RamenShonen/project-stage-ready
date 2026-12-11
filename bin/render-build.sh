#!/usr/bin/env bash
set -euo pipefail

: "${DATABASE_URL:?Render must supply the internal PostgreSQL URL}"
: "${SECRET_KEY_BASE:?Render must supply the Rails signing secret}"
: "${STAGEREADY_DEMO_PASSWORD:?Set the synthetic demo password in Render}"

if [[ "${STAGEREADY_HOSTED_DEMO:-}" != "1" || "${RAILS_ENV:-}" != "production" ]]; then
  echo "This build requires STAGEREADY_HOSTED_DEMO=1 and RAILS_ENV=production." >&2
  exit 1
fi

bundle install
bundle exec rails assets:precompile
bundle exec rails db:prepare db:seed
