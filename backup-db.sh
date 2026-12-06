#!/bin/bash
# Consistent snapshot of the ChannelHoarder SQLite database, keeping the newest N.
# Uses SQLite's online backup API: a plain `cp` of a live WAL-mode database can
# produce a torn copy (recent writes sit in archiver.db-wal, not archiver.db).
set -euo pipefail
DB="${CH_BACKUP_DB:-/home/devilke/youtubetoplex/data/archiver.db}"
BACKUP_DIR="${CH_BACKUP_DIR:-/home/devilke/youtubetoplex/backups}"
KEEP="${CH_BACKUP_KEEP:-10}"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
OUT="$BACKUP_DIR/archiver_${TIMESTAMP}.db"
mkdir -p "$BACKUP_DIR"

python3 - "$DB" "$OUT.tmp" <<'PY'
import sqlite3, sys
src = sqlite3.connect(f"file:{sys.argv[1]}?mode=ro", uri=True)
dst = sqlite3.connect(sys.argv[2])
src.backup(dst)
ok = dst.execute("PRAGMA integrity_check").fetchone()[0]
dst.close(); src.close()
if ok != "ok":
    sys.exit(f"integrity_check failed: {ok}")
PY
mv "$OUT.tmp" "$OUT"

# Keep only the newest $KEEP backups
ls -t "$BACKUP_DIR"/archiver_*.db 2>/dev/null | tail -n +"$((KEEP + 1))" | xargs -r rm --

echo "Backup created: $OUT ($(du -h "$OUT" | cut -f1))"
