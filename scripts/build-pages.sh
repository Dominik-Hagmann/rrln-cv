#!/usr/bin/env bash
# Build the public vocabulary browser from the canonical RDF source using Node 22.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
output=${1:-"$root/public"}
revision=3a976b887493d383fb226265b014389813c3c172
if [[ $(node -p 'process.versions.node.split(".")[0]') != 22 ]]; then
  echo "Use Node.js 22 to build this SkoHub release." >&2
  exit 1
fi
if [[ -e "$output" ]]; then
  echo "Choose a new output directory: $output" >&2
  exit 1
fi

build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT
git -C "$build" init --quiet
git -C "$build" fetch --quiet --depth=1 https://github.com/skohub-io/skohub-vocabs.git "$revision"
git -C "$build" checkout --quiet --detach FETCH_HEAD

(
  cd "$build"
  # Upstream's production container also omits its development-only Husky setup.
  npm pkg delete scripts.prepare
  npm ci --omit=dev --no-audit --fund=false
  cp "$root/rrln-cv.ttl" data/
  cp "$root/config.yaml" config.yaml
  export BASEURL=/rrln-cv
  export GATSBY_TELEMETRY_DISABLED=1
  export GATSBY_CPU_COUNT=2
  npm run container-build
)
site="$build/public"
cp "$root/rrln-cv.ttl" "$site/"
touch "$site/.nojekyll"
test -s "$site/index.html"

# Readers and w3id redirects may still use the original SkoHub document paths.
mkdir -p "$site/rrl.univie.ac.at"
publish_alias() {
  local current=$1 previous=$2
  local page="/rrln-cv/$current.html"
  test -s "$site/$current.html"
  for format in json jsonld; do
    cp "$site/$current.$format" "$site/$previous.$format"
  done
  cat > "$site/$previous.html" <<HTML
<!doctype html>
<html lang="en"><head><meta charset="utf-8"><title>RRLN-CV</title>
<link rel="canonical" href="https://dominik-hagmann.github.io/rrln-cv/$current">
<script>location.replace("$page" + location.search + location.hash)</script>
<meta http-equiv="refresh" content="0;url=$page">
</head><body><p><a href="$page">Open the vocabulary record</a></p></body></html>
HTML
}
publish_alias scheme rrl.univie.ac.at
for ((n=1; n<=150; n++)); do
  publish_alias "id/$n" "rrl.univie.ac.at/RRLN-CV-concept-$n"
done
mkdir -p "$(dirname "$output")"
cp -R "$site" "$output"
