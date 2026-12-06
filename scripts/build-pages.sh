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

# w3id redirects to these existing document paths. Use the same mapping in
# Gatsby's page generator, client navigation and search, preserving the RDF IDs.
# Include dct:replaces from the Turtle in each scheme and concept JSON-LD record.
git -C "$build" apply - <<'PATCH'
diff --git a/src/common.js b/src/common.js
--- a/src/common.js
+++ b/src/common.js
@@ -6,4 +6,9 @@
 const getFilePath = (url, extension, pattern) => {
+  const vocabulary = "https://w3id.org/rrln-cv/"
+  if (url.startsWith(vocabulary)) {
+    const number = url.slice(vocabulary.length)
+    url = number ? `/id/${number}` : "/scheme"
+  }
   if (!pattern) {
     pattern = /^https?:\//
   } else if (pattern.endsWith("/")) {
diff --git a/src/context.js b/src/context.js
--- a/src/context.js
+++ b/src/context.js
@@ -124,2 +124,6 @@ const jsonld = {
     },
+    replaces: {
+      "@id": "dct:replaces",
+      "@container": "@set",
+    },
     isReplacedBy: {
diff --git a/src/queries.js b/src/queries.js
--- a/src/queries.js
+++ b/src/queries.js
@@ -131,2 +131,3 @@ module.exports.allConcept = (inScheme, languages) => `
           deprecated
+          replaces { id }
           isReplacedBy {
@@ -169,2 +170,3 @@ module.exports.allConceptScheme = (languages) => `
           }
+          replaces { id }
           preferredNamespaceUri
diff --git a/src/types.js b/src/types.js
--- a/src/types.js
+++ b/src/types.js
@@ -3,3 +3,7 @@
   type License {
     id: String
+  }
+
+  type IdentifierReference {
+    id: String!
   }
@@ -15,2 +19,3 @@ module.exports = (languages) => `
     title: LanguageMap,
+    replaces: [IdentifierReference],
     dc_title: LanguageMap,
@@ -56,2 +61,3 @@ module.exports = (languages) => `
     deprecated: Boolean,
+    replaces: [IdentifierReference],
     isReplacedBy: [Concept]
PATCH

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

# Keep links to the original SkoHub documents working.
mkdir -p "$site/rrl.univie.ac.at"
publish_alias() {
  local current=$1 previous=$2 canonical=$3
  local page="/rrln-cv/$current.html"
  test -s "$site/$current.html"
  for format in json jsonld; do
    cp "$site/$current.$format" "$site/$previous.$format"
  done
  cat > "$site/$previous.html" <<HTML
<!doctype html>
<html lang="en"><head><meta charset="utf-8"><title>RRLN-CV</title>
<link rel="canonical" href="$canonical">
<script>location.replace("$page" + location.search + location.hash)</script>
<meta http-equiv="refresh" content="0;url=$page">
</head><body><p><a href="$page">Open the vocabulary record</a></p></body></html>
HTML
}
publish_alias scheme rrl.univie.ac.at "https://w3id.org/rrln-cv/"
for ((n=1; n<=150; n++)); do
  publish_alias "id/$n" "rrl.univie.ac.at/RRLN-CV-concept-$n" "https://w3id.org/rrln-cv/$n"
done
mkdir -p "$(dirname "$output")"
cp -R "$site" "$output"
