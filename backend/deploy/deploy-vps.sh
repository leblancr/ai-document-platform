#!/usr/bin/env bash
set -Eeuo pipefail

ROOT=/opt/ai-document-platform
RELEASES="$ROOT/releases"
CURRENT="$ROOT/current"
ARCHIVE=/tmp/ai-document-platform-release.tar.gz
ENV_FILE=/etc/ai-document-platform/backend.env
SERVICE=ai-document-platform.service
UV=/usr/local/bin/uv

if [[ ! -f "$ARCHIVE" ]]; then
    echo "Release archive not found." >&2
    exit 1
fi

if [[ ! -f "$ENV_FILE" ]]; then
    echo "Production environment file not found." >&2
    exit 1
fi

if [[ ! -x "$UV" ]]; then
    echo "uv is not installed at $UV." >&2
    exit 1
fi

install -d -o ilya -g ilya -m 0755 "$ROOT" "$RELEASES"
install -d -o ilya -g ilya -m 0755 "$ROOT/python-runtime" "$ROOT/uv-cache"
install -d -o root -g root -m 0755 /var/www/ai-document-platform

RELEASE="$(date -u +%Y%m%d%H%M%S)"
DEST="$RELEASES/$RELEASE"

install -d -o ilya -g ilya -m 0755 "$DEST"
tar -xzf "$ARCHIVE" -C "$DEST"
chown -R ilya:ilya "$DEST"

test -f "$DEST/backend/pyproject.toml"
test -f "$DEST/backend/uv.lock"
test -f "$DEST/backend/main.py"
test -f "$DEST/backend/deploy/ai-document-platform.service"
test -f "$DEST/frontend/dist/index.html"

runuser -u ilya -- env \
    UV_PYTHON_INSTALL_DIR="$ROOT/python-runtime" \
    UV_CACHE_DIR="$ROOT/uv-cache" \
    "$UV" python install 3.14

runuser -u ilya -- env \
    UV_PYTHON_INSTALL_DIR="$ROOT/python-runtime" \
    UV_CACHE_DIR="$ROOT/uv-cache" \
    "$UV" sync \
        --project "$DEST/backend" \
        --locked \
        --no-dev \
        --python 3.14

install -o root -g root -m 0644 \
    "$DEST/backend/deploy/ai-document-platform.service" \
    "/etc/systemd/system/$SERVICE"

OLD_RELEASE="$(readlink -f "$CURRENT" 2>/dev/null || true)"

ln -sfn "$DEST" "$ROOT/current.new"
mv -Tf "$ROOT/current.new" "$CURRENT"

rsync -a --delete \
    "$CURRENT/frontend/dist/" \
    /var/www/ai-document-platform/

systemctl daemon-reload
systemctl enable "$SERVICE"
systemctl restart "$SERVICE"

for attempt in {1..20}; do
    if curl -fsS http://127.0.0.1:8000/health >/dev/null; then
        echo "Deployment successful: $RELEASE"
        exit 0
    fi
    sleep 2
done

echo "Health check failed. Rolling back." >&2

if [[ -n "$OLD_RELEASE" ]]; then
    ln -sfn "$OLD_RELEASE" "$ROOT/current.rollback"
    mv -Tf "$ROOT/current.rollback" "$CURRENT"
    rsync -a --delete \
        "$CURRENT/frontend/dist/" \
        /var/www/ai-document-platform/
    systemctl restart "$SERVICE"
fi

journalctl -u "$SERVICE" -n 60 --no-pager >&2
exit 1
