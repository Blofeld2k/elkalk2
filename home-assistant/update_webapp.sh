#!/bin/sh
# Downloads the newest index.html of a web app from GitHub, bypassing GitHub's 5-minute file cache:
# it first asks git for the latest commit, then downloads the file from that exact commit.
# Install as /config/update_webapp.sh on Home Assistant.
# Usage: sh /config/update_webapp.sh <repo>
owner=Blofeld2k
repo=$1
case "$repo" in ''|*[!A-Za-z0-9_.-]*|.*) echo "Bad repo name: $repo" >&2; exit 1;; esac
www=${WWW_DIR:-/config/www}
sha=$(curl -fsSL -m 20 "https://github.com/$owner/$repo.git/info/refs?service=git-upload-pack" | tr -d '\000' \
  | sed -n 's/.*\([0-9a-f]\{40\}\) refs\/heads\/main$/\1/p' | head -n 1)
[ -n "$sha" ] || { echo "Could not find the latest version of $repo on GitHub" >&2; exit 1; }
mkdir -p "$www/$repo" || exit 1
tmp="$www/$repo/index.html.tmp"
curl -fsSL -m 30 -o "$tmp" "https://raw.githubusercontent.com/$owner/$repo/$sha/index.html" || { rm -f "$tmp"; echo "Download failed" >&2; exit 1; }
grep -qi '</html>' "$tmp" || { rm -f "$tmp"; echo "Downloaded file is incomplete" >&2; exit 1; }
mv "$tmp" "$www/$repo/index.html" || exit 1
echo "Updated $repo to $sha"
