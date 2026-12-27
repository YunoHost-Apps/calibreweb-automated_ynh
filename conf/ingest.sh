#!/bin/bash
# Import every book dropped in the CWA ingest folder.
# Upstream runs this from a Docker-only s6 service (cwa-ingest-service); here it is
# triggered by __APP__-ingest.path whenever the ingest folder changes.
cd "__INSTALL_DIR__/cwa" || exit 1
sleep 5 # let uploads finish writing
find "__INSTALL_DIR__/config/cwa-book-ingest" -maxdepth 1 -type f ! -name '*.cwa.json' ! -name '.*' -print0 |
	while IFS= read -r -d '' file; do
		echo "Ingesting $file"
		timeout 900 "__INSTALL_DIR__/cwa/venv/bin/python3" scripts/ingest_processor.py "$file"
	done
