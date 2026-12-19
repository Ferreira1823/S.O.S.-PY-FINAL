#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPO_URL="https://github.com/Ferreira1823/S.O.S.-PY-FINAL.git"
BRANCH="integration/source-import-2026-12-19"
command -v git >/dev/null 2>&1 || { echo 'ERROR: Git no está instalado.' >&2; exit 2; }
[[ -n "${GH_TOKEN:-}" ]] || { echo 'ERROR: Definí GH_TOKEN en tu terminal; nunca lo pegues en el chat ni lo guardes en el repositorio.' >&2; exit 3; }
if find "$ROOT" -type f \( -name '.env' -o -name '.env.*' -o -name 'google-services.json' -o -name 'GoogleService-Info.plist' -o -name 'firebase_options.dart' -o -name '*.jks' -o -name '*.keystore' -o -name '*.p12' -o -name '*.pfx' -o -name '*service-account*.json' \) -print -quit | grep -q .; then
  echo 'ERROR: Se detectaron archivos locales/secretos. Revisá y saneá antes de publicar.' >&2; exit 4
fi
WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT
AUTH="basic $(printf 'x-access-token:%s' "$GH_TOKEN" | base64 | tr -d '\n')"
git -c "http.extraheader=AUTHORIZATION: $AUTH" clone --branch "$BRANCH" "$REPO_URL" "$WORK/repo"
cp -a "$ROOT/." "$WORK/repo/"
cd "$WORK/repo"
rm -rf compare22
find . -type f \( -name '*.db' -o -name '*.sqlite' -o -name '*.sqlite3' -o -name '*.pem' -o -name '*.key' -o -name '*.p12' -o -name '*.pfx' -o -name '*.jks' -o -name '*.keystore' \) -delete
git config user.name 'S.O.S.PY Source Import'
git config user.email 'sospy-source-import@users.noreply.github.com'
git add -A
git diff --cached --check
if git diff --cached --quiet; then echo 'No hay cambios para publicar.'; exit 0; fi
git commit -m 'Importar fuente maestra integrada S.O.S.PY FINAL'
git -c "http.extraheader=AUTHORIZATION: $AUTH" push origin "HEAD:refs/heads/$BRANCH"
echo "Publicado en $REPO_URL/tree/$BRANCH"
