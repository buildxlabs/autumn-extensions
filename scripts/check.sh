#!/bin/sh
# Recompute every payload digest from its manifest and fail on mismatch.
set -eu

cd "$(dirname "$0")/.."

base_url="https://raw.githubusercontent.com/buildxlabs/autumn-extensions/main/"

digest() {
	if command -v shasum >/dev/null 2>&1; then
		shasum -a 256 "$1" | awk '{ print $1 }'
	else
		sha256sum "$1" | awk '{ print $1 }'
	fi
}

field() {
	sed -n "s/.*\"$2\"[[:space:]]*:[[:space:]]*\"\([^\"]*\)\".*/\1/p" "$1"
}

for manifest in extensions/*/manifest.json; do
	url=$(field "$manifest" payload_url)
	expected=$(field "$manifest" sha256)
	case "$url" in
		"$base_url"*) ;;
		*) printf '%s: unexpected payload_url: %s\n' "$manifest" "$url" >&2; exit 1 ;;
	esac
	payload=${url#"$base_url"}
	if [ ! -f "$payload" ]; then
		printf '%s: missing payload %s\n' "$manifest" "$payload" >&2
		exit 1
	fi
	actual=$(digest "$payload")
	if [ "$actual" != "$expected" ]; then
		printf '%s: sha256 is %s, manifest says %s\n' "$manifest" "$actual" "$expected" >&2
		exit 1
	fi
	if ! grep -Fq "\"$expected\"" index.json; then
		printf '%s: digest missing from index.json\n' "$manifest" >&2
		exit 1
	fi
	printf 'ok %s %s\n' "$payload" "$actual"
done
