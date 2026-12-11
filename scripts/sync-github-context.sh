#!/bin/sh

set -eu

context_repo="${CONTEXT_REPO:-kshakirov/lambda-synthesis}"
repo_root=$(git rev-parse --show-toplevel)
issues_dir="$repo_root/context/issues"
wiki_dir="$repo_root/context/wiki"
temp_dir=$(mktemp -d "${TMPDIR:-/tmp}/lambda-synthesis-context.XXXXXX")

cleanup() {
  rm -rf "$temp_dir"
}
trap cleanup EXIT INT TERM

mkdir -p "$issues_dir" "$wiki_dir"

fetch_pages() {
  endpoint=$1
  destination=$2

  if gh auth status >/dev/null 2>&1; then
    gh api --paginate --slurp "$endpoint" > "$destination"
    jq 'add // []' "$destination" > "$destination.normalized"
  else
    page=1
    : > "$destination.pages"
    while :; do
      response="$destination.page-$page"
      curl -fsSL "https://api.github.com/$endpoint&per_page=100&page=$page" > "$response"
      jq -c '.' "$response" >> "$destination.pages"
      count=$(jq 'length' "$response")
      [ "$count" -lt 100 ] && break
      page=$((page + 1))
    done
    jq -s 'add // []' "$destination.pages" > "$destination.normalized"
  fi
}

fetch_pages "repos/$context_repo/issues?state=all" "$temp_dir/issues.json"
jq '[.[] | select(has("pull_request") | not)]' \
  "$temp_dir/issues.json.normalized" > "$temp_dir/issues-only.json"

jq -r '.[].number' "$temp_dir/issues-only.json" | while IFS= read -r number; do
  fetch_pages "repos/$context_repo/issues/$number/comments?direction=asc" \
    "$temp_dir/comments-$number.json"

  jq -r --argjson number "$number" \
    --slurpfile comments "$temp_dir/comments-$number.json.normalized" '
      .[] | select(.number == $number) |
      "# Issue #\(.number): \(.title)\n\n" +
      "- State: `\(.state)`\n" +
      "- Author: `\(.user.login)`\n" +
      "- Assignees: " + (if (.assignees | length) == 0 then "—" else ([.assignees[].login] | join(", ")) end) + "\n" +
      "- Labels: " + (if (.labels | length) == 0 then "—" else ([.labels[].name] | join(", ")) end) + "\n" +
      "- Milestone: " + (.milestone.title // "—") + "\n" +
      "- Created: `\(.created_at)`\n" +
      "- Updated: `\(.updated_at)`\n" +
      "- Closed: " + (if .closed_at then "`\(.closed_at)`" else "—" end) + "\n" +
      "- GitHub: \(.html_url)\n\n" +
      "## Description\n\n" + (.body // "_No description._") + "\n\n" +
      "## Comments\n\n" +
      (if ($comments[0] | length) == 0 then
        "_No comments._\n"
       else
        ($comments[0] | map(
          "### \(.user.login) — \(.created_at)\n\n" + (.body // "") + "\n"
        ) | join("\n"))
       end)
    ' "$temp_dir/issues-only.json" > "$temp_dir/issue-$number.md"
done

find "$issues_dir" -maxdepth 1 -type f -name 'issue-*.md' -delete
cp "$temp_dir"/issue-*.md "$issues_dir"/

git clone --quiet --depth 1 \
  "https://github.com/$context_repo.wiki.git" "$temp_dir/wiki"
rsync -a --delete --exclude='.git/' "$temp_dir/wiki/" "$wiki_dir/"

issue_count=$(find "$issues_dir" -maxdepth 1 -type f -name 'issue-*.md' | wc -l | tr -d ' ')
wiki_count=$(find "$wiki_dir" -maxdepth 1 -type f | wc -l | tr -d ' ')
printf 'Synced %s issues and %s wiki files from %s.\n' \
  "$issue_count" "$wiki_count" "$context_repo"
