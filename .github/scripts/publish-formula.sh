#!/usr/bin/env bash
# Copy the formula from the checked-out commit to TARGET_BRANCH in a commit
# that GitHub signs. Delete the source branch afterward.
set -euo pipefail

FORMULA_PATH="Formula/periphery.rb"
CONTENTS_ENDPOINT="repos/$GITHUB_REPOSITORY/contents/$FORMULA_PATH"

commit_formula() {
  local current_blob="$1"
  local message content result
  message=$(git log -1 --format=%s)
  content=$(base64 <"$FORMULA_PATH" | tr -d '\n')
  result=$(gh api --method PUT "$CONTENTS_ENDPOINT" \
    -f message="$message" \
    -f content="$content" \
    -f sha="$current_blob" \
    -f branch="$TARGET_BRANCH" \
    --jq '"\(.commit.sha) verified=\(.commit.verification.verified)"')
  echo "Created commit $result on $TARGET_BRANCH"
}

delete_source_branch() {
  local branch_commit
  branch_commit=$(gh api "repos/$GITHUB_REPOSITORY/git/ref/heads/$GITHUB_REF_NAME" --jq .object.sha)
  if [[ "$branch_commit" != "$GITHUB_SHA" ]]; then
    echo "Keep $GITHUB_REF_NAME because it has a newer commit $branch_commit"
    return
  fi
  gh api --method DELETE "repos/$GITHUB_REPOSITORY/git/refs/heads/$GITHUB_REF_NAME"
}

main() {
  local new_blob base_blob current_blob
  new_blob=$(git rev-parse "HEAD:$FORMULA_PATH")
  base_blob=$(git rev-parse "HEAD^:$FORMULA_PATH")
  current_blob=$(gh api "$CONTENTS_ENDPOINT?ref=$TARGET_BRANCH" --jq .sha)

  if [[ "$new_blob" == "$current_blob" ]]; then
    echo "$TARGET_BRANCH already has this formula"
  elif [[ "$base_blob" != "$current_blob" ]]; then
    echo "::error::$FORMULA_PATH changed on $TARGET_BRANCH after the release started. Run the Periphery release workflow again with the release tag."
    exit 1
  else
    commit_formula "$current_blob"
  fi

  delete_source_branch
}

main
