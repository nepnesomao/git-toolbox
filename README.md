# Git Branch Cleanup

A simple Bash script to clean up local and remote Git branches safely.

Instead of manually deleting dozens of stale branches, this script lists everything that can be removed, asks for confirmation, and performs the cleanup.

## Features

- 🧹 Deletes local branches
- ☁️ Deletes remote branches
- 🔒 Protects important branches
  - `main`
  - `master`
  - `development`
- 🚫 Never deletes the current branch
- ✅ Shows a summary before making changes
- ⚠️ Asks before force deleting unmerged branches
- 🎨 Colored terminal output

---

## Requirements

- Bash
- Git

---

## Installation

Clone the repository.

```bash
git clone https://github.com/<your-username>/git-branch-cleanup.git
cd git-branch-cleanup
chmod +x cleanup-branches.sh
```

---

## Project Structure

The script expects your repositories to be located in the same directory.

Example:

```
workspace/
│
├── cleanup-branches.sh
├── ProjectA/
├── ProjectB/
└── ProjectC/
```

---

## Usage

```bash
./cleanup-branches.sh ProjectA
```

Example:

```bash
./cleanup-branches.sh MyAwesomeProject
```

---

## What the script does

1. Fetches the latest remote references.
2. Removes deleted remote references (`git fetch --prune`).
3. Detects all local branches.
4. Detects all remote branches.
5. Skips protected branches.
6. Skips the currently checked-out branch.
7. Displays a summary.
8. Waits for confirmation.
9. Deletes local branches.
10. Deletes remote branches.
11. Prints a cleanup report.

---

## Protected Branches

By default:

```bash
master
main
development
```

You can edit the `PROTECTED_BRANCHES` array inside the script.

---

## Example Output

```
Repository : MyProject

Protected:
  main
  master
  development

Current branch:
  feature/login

Local branches to delete:
  feature/cart
  feature/payment

Remote branches to delete:
  feature/cart
  feature/payment

Continue? (y/N):
```

---

## Disclaimer

This script permanently deletes Git branches.

Although protected branches and the current branch are skipped automatically, always review the summary before confirming.

---

## License

MIT
