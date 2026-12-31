# 3. Git and GitHub

## Terms

| Term | Meaning |
|---|---|
| Repository | your project folder with its versioned history |
| Commit | a saved point in the history, with message, author and date |
| Branch | a parallel line of work; `main` is the good version |
| Merge | joining a branch back into main |
| Diff | the difference between two versions, line by line |
| Rebase | updating your branch with what entered main while you were working |
| Remote / origin | the repository in the cloud; `origin` is its default name |
| Push / pull | sending your commits to the remote / bringing those from there |
| PR (pull request) | a merge request on GitHub, with room for review |
| Worktree | a second folder linked to the same repository, on another branch (guide 05) |

## The cycle of a task

```bash
# 1. start from an updated main
git checkout main
git pull

# 2. create the task branch
git checkout -b task/007-02-download-endpoint

# 3. ... the agent implements ...

# 4. check what changed
git status
git diff

# 5. save
git add .
git commit -m "feat: download endpoint with expiring token

Meets F007-REQ-002, F007-REQ-003."

# 6. update with main and send
git rebase origin/main
git push -u origin task/007-02-download-endpoint

# 7. open the PR
gh pr create --fill
```

`/task` and `/close` prepare this block for you to paste. **You run it, not the agent.**

## Conventions

| Branch prefix | For |
|---|---|
| `task/NNN-NN-description` | board task |
| `fix/description` | correction outside the flow |
| `spec/NNN-name` | spec work only, without code |

Commit messages start with the type (`feat`, `fix`, `docs`, `test`, `refactor`, `chore`) and cite the requirement met.

## GitHub

```bash
gh auth login       # once per machine
gh auth status      # check
```

In `.spec/profile.md`, set `GitHub: gh-cli`. Prefer the CLI to the GitHub MCP server: the CLI uses no context. Details in guide 08.

### What is included

- **`.github/ISSUE_TEMPLATE/task.md`:** issue template with the REQ table.
- **`.github/pull_request_template.md`:** PR template with the REQ table and the test that proves each one.
- **`.github/workflows/ci.yml`:** runs `./scripts/verify.sh` on every push and PR. The first `/start` uncomments the block of your stack. Without it,
  the job installs nothing.
- **`.github/workflows/security.yml`:** secrets and static analysis.

### Aligned IDs

When GitHub is active, `/plan` writes the issue number next to the task ID:

```
007-02 · #42
```

Task `007-02`, issue `#42`, branch `task/007-02-...` and a PR with `closes #42` in the description. GitHub closes the issue on merge.

## When something goes wrong

```bash
git status                    # always the first command
git diff                      # what changed and is not saved yet
git log --oneline -10         # last commits
git restore <file>            # discards an uncommitted change
git reset --soft HEAD~1       # undoes the last commit, keeps the changes
git stash                     # puts the work aside temporarily
```

If in doubt, run `git status` and show the output to the agent before any command that changes the history.
