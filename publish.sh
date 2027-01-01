#!/bin/sh
set -eu
branch=$1 title=$2 body=$3
base=$(gh repo view --json url --jq .url)
pushed=$(git remote get-url --push origin)
pushed=${pushed%/}
pushed=${pushed%.git}
folder=${pushed%/*}
origin=$(gh repo view "${base%/*/*}/${folder##*[/:]}/${pushed##*/}" --json url --jq .url)
if [ "$origin" = "$base" ]; then
    head=$branch
    is_ours='.isCrossRepository | not'
else
    owner=${origin%/*}
    owner=${owner##*/}
    head=$owner:$branch
    is_ours=".isCrossRepository and .headRepositoryOwner.login == \"$owner\""
fi
ours="[.[] | select($is_ours)][0].url // empty"
fields=url,isCrossRepository,headRepositoryOwner
open=$(gh pr list --head "$branch" --state open --limit 1000 --json "$fields" --jq "$ours")
if [ -n "$open" ]; then
    echo "$open"
else
    gh pr create --draft --head "$head" --title "$title" --body "$body"
fi
