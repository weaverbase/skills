#!/bin/sh
set -eu

root=$(git rev-parse --show-toplevel)
cd "$root"
tmp=$(mktemp -d)
trap 'rm -f "$tmp/index" "$tmp/index.lock"; rmdir "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
export GIT_INDEX_FILE="$tmp/index"

git read-tree HEAD
for path do
	shift
	while [ "${path#./}" != "$path" ]; do path=${path#./}; done
	path=${path%/}
	case "/$path/" in
		*//*|*/../*|*/./*) printf 'Invalid exclusion: %s\n' "$path" >&2; exit 1 ;;
	esac
	git rm -rqf --cached --ignore-unmatch -- ":(top,literal)$path"
	set -- "$@" ":(top,exclude,literal)$path"
done
git add -A -- . "$@"
git write-tree
