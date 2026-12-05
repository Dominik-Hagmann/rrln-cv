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
cp "$root/rrln-cv.ttl" "$build/public/"
touch "$build/public/.nojekyll"
test -s "$build/public/index.html"
test -s "$build/public/rrl.univie.ac.at.html"
test -s "$build/public/rrl.univie.ac.at/RRLN-CV-concept-16.jsonld"
mkdir -p "$(dirname "$output")"
cp -R "$build/public" "$output"
