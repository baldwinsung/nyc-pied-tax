#!/bin/sh
# install.sh: download nyc-pied-tax into ~/nyc-pied-tax, fetch the tax roll and build the databases.
# curl -fsSL https://raw.githubusercontent.com/baldwinsung/nyc-pied-tax/main/install.sh | sh
# NYC_PIED_TAX_DIR chooses another folder.
set -eu

URL=https://github.com/baldwinsung/nyc-pied-tax/archive/refs/heads/main.tar.gz

main() {  # the whole script is read before anything runs (curl | sh)
  for c in bash curl unzip python3; do command -v $c >/dev/null || die "$c is required"; done
  dir=${NYC_PIED_TAX_DIR:-$HOME/nyc-pied-tax}
  mkdir -p "$dir"
  tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
  curl -fsSL -o "$tmp/src.tar.gz" "$URL" || die "download failed"
  tar -xzf "$tmp/src.tar.gz" -C "$tmp"
  cp -R "$tmp/nyc-pied-tax-main/." "$dir/"
  cd "$dir"
  bash ./fetch.sh
  # DOF changes the case of these names between releases, so look them up
  python3 build_db.py "$(csv tc1)" tc1.db data/tc1_master/PROPMAST_TC1_2027_FIN.txt
  python3 build_db.py "$(csv tc2)" tc2.db
  printf '\nDone. Search with:\n  cd %s && python3 search.py tc2 "PEARL LLC"\n' "$dir"
}

csv() { find "data/$1" -iname "supplemental_roll_$1_2027.csv" | head -1; }
die() { echo "install.sh: $1" >&2; exit 1; }

main
