# GitHub context

This directory contains local Markdown snapshots of the GitHub project context:

- `issues/` — issues with metadata, descriptions, and comments;
- `wiki/` — pages copied from the repository Wiki.

Refresh both snapshots from the repository root:

```sh
./scripts/sync-github-context.sh
```

The script uses an authenticated GitHub CLI session when available and falls
back to the public GitHub API otherwise. Override the source repository with
the task-specific `CONTEXT_REPO=owner/repository` environment variable.
