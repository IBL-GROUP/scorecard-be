#!/usr/bin/env bash
# Load every setting from a local env file into GitHub, one entry per setting.
# Credentials become repository secrets; everything else becomes repository
# variables. Values go through stdin, never the command line, and are never printed.
#
#   bash deploy/set-github-env.sh                 # reads .env.sandbox
#   bash deploy/set-github-env.sh path/to/file    # reads another file
#
# Needs the GitHub CLI (gh), logged in with access to the repository's
# Actions secrets and variables.
set -euo pipefail

FILE="${1:-.env.sandbox}"
REPO="${REPO:-IBL-GROUP/scorecard-be}"

# Keep in sync with the "Write .env.sandbox" step in .github/workflows/deploy-sandbox.yml.
SECRET_KEYS=" DB_HOST DB_USER DB_PASSWORD DB2_HOST DB2_USER DB2_PASSWORD JWT_ACCESS_SECRET JWT_REFRESH_SECRET GCP_SERVICE_ACCOUNT_BASE64 "
# File paths on a developer machine; meaningless inside the container.
SKIP_KEYS=" BQ_ENV_FILE GOOGLE_APPLICATION_CREDENTIALS "

[ -f "$FILE" ] || { echo "No such file: $FILE" >&2; exit 1; }

while IFS= read -r line || [ -n "$line" ]; do
  line="${line%$'\r'}"                          # tolerate Windows line endings
  [[ "$line" =~ ^[A-Za-z_][A-Za-z0-9_]*= ]] || continue   # skip comments and blanks
  key="${line%%=*}"
  value="${line#*=}"
  if [[ "$SKIP_KEYS" == *" $key "* ]]; then echo "skipped  $key (local file path)"; continue; fi
  if [ -z "$value" ]; then echo "skipped  $key (empty)"; continue; fi
  if [[ "$SECRET_KEYS" == *" $key "* ]]; then
    printf '%s' "$value" | gh secret set "$key" --repo "$REPO"
    echo "secret   $key"
  else
    printf '%s' "$value" | gh variable set "$key" --repo "$REPO"
    echo "variable $key"
  fi
done < "$FILE"
