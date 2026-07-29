#!/usr/bin/env bash

set -eo pipefail

########################################
# CONFIG
########################################

REMOTE="origin"

PROTECTED_BRANCHES=(
    master
    main
    development
)

########################################
# COLORS
########################################

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

########################################
# USAGE
########################################

if [ $# -ne 1 ]; then
    echo "Usage:"
    echo "  ./cleanup-branches.sh ProjectName"
    exit 1
fi

PROJECT="$1"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_PATH="$SCRIPT_DIR/$PROJECT"

if [ ! -d "$PROJECT_PATH/.git" ]; then
    echo "Repository not found:"
    echo "$PROJECT_PATH"
    exit 1
fi

cd "$PROJECT_PATH"

echo -e "${BLUE}"
echo "===================================="
echo "Repository : $PROJECT"
echo "===================================="
echo -e "${NC}"

echo "Fetching latest branches..."
git fetch "$REMOTE" --prune

########################################
# HELPERS
########################################

is_protected() {

    local branch="$1"

    for protected in "${PROTECTED_BRANCHES[@]}"
    do
        if [[ "$branch" == "$protected" ]]; then
            return 0
        fi
    done

    return 1
}

CURRENT_BRANCH=$(git branch --show-current)

LOCAL_TO_DELETE=()
REMOTE_TO_DELETE=()

########################################
# LOCAL
########################################

while read -r branch
do

    [ -z "$branch" ] && continue

    if is_protected "$branch"; then
        continue
    fi

    if [[ "$branch" == "$CURRENT_BRANCH" ]]; then
        continue
    fi

    LOCAL_TO_DELETE+=("$branch")

done < <(
    git for-each-ref \
        --format='%(refname:short)' \
        refs/heads
)

########################################
# REMOTE
########################################

while read -r branch
do

    [ -z "$branch" ] && continue

    if is_protected "$branch"; then
        continue
    fi

    REMOTE_TO_DELETE+=("$branch")

done < <(
    git for-each-ref \
        --format='%(refname:strip=3)' \
        "refs/remotes/$REMOTE"
)

########################################
# SUMMARY
########################################

echo
echo -e "${GREEN}Protected:${NC}"
printf "  %s\n" "${PROTECTED_BRANCHES[@]}"

echo
echo -e "${GREEN}Current branch:${NC}"
echo "  $CURRENT_BRANCH"

echo

echo -e "${YELLOW}Local branches to delete:${NC}"

if [ ${#LOCAL_TO_DELETE[@]} -eq 0 ]; then
    echo "  None"
else
    printf "  %s\n" "${LOCAL_TO_DELETE[@]}"
fi

echo

echo -e "${YELLOW}Remote branches to delete:${NC}"

if [ ${#REMOTE_TO_DELETE[@]} -eq 0 ]; then
    echo "  None"
else
    printf "  %s\n" "${REMOTE_TO_DELETE[@]}"
fi

echo
read -rp "Continue? (y/N): " ANSWER

[[ ! "$ANSWER" =~ ^[Yy]$ ]] && exit 0

########################################
# LOCAL DELETE
########################################

LOCAL_COUNT=0

for branch in "${LOCAL_TO_DELETE[@]}"
do

    echo -e "${RED}Deleting local:${NC} $branch"

    if git branch -d "$branch" 2>/dev/null; then
        ((LOCAL_COUNT++))
    else
        echo "  Branch not merged. Force delete? (y/N)"
        read -r FORCE

        if [[ "$FORCE" =~ ^[Yy]$ ]]; then
            git branch -D "$branch"
            ((LOCAL_COUNT++))
        else
            echo "  Skipped."
        fi
    fi

done

########################################
# REMOTE DELETE
########################################

REMOTE_COUNT=0

for branch in "${REMOTE_TO_DELETE[@]}"
do

    echo -e "${RED}Deleting remote:${NC} $branch"

    if git push "$REMOTE" --delete "$branch"; then
        ((REMOTE_COUNT++))
    else
        echo "  Failed or already deleted."
    fi

done

########################################
# DONE
########################################

echo
echo -e "${GREEN}"
echo "===================================="
echo "Cleanup completed."
echo "===================================="
echo -e "${NC}"

echo "Repository      : $PROJECT"
echo "Current branch  : $CURRENT_BRANCH"
echo "Local deleted   : $LOCAL_COUNT"
echo "Remote deleted  : $REMOTE_COUNT"

echo