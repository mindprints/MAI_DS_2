#!/bin/sh
set -e

: "${GITHUB_REPO:?GITHUB_REPO is required (e.g. mindprints/MAI_DS_2)}"
: "${AGENT_BRANCH:=preview/telegram-agent}"
: "${REPO_DIR:=/work}"

# Git auth. Preferred: an SSH deploy key (never expires). Set GIT_SSH_KEY_B64
# to the base64 of the private key (base64 keeps it on one line, which env-var
# UIs handle reliably). Fallback: GITHUB_TOKEN, a personal access token, which
# expires and has to be rotated.
if [ -n "$GIT_SSH_KEY_B64" ]; then
  mkdir -p /root/.ssh
  chmod 700 /root/.ssh
  printf '%s' "$GIT_SSH_KEY_B64" | base64 -d > /root/.ssh/deploy_key
  chmod 600 /root/.ssh/deploy_key
  # GitHub's published host keys (docs.github.com, "GitHub's SSH key
  # fingerprints"). Pinned so the first connection can't be intercepted.
  cat > /root/.ssh/known_hosts <<'EOF'
github.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl
EOF
  export GIT_SSH_COMMAND="ssh -i /root/.ssh/deploy_key -o IdentitiesOnly=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/root/.ssh/known_hosts"
  CLONE_URL="git@github.com:${GITHUB_REPO}.git"
  echo "Git auth: SSH deploy key."
elif [ -n "$GITHUB_TOKEN" ]; then
  CLONE_URL="https://x-access-token:${GITHUB_TOKEN}@github.com/${GITHUB_REPO}.git"
  echo "Git auth: GITHUB_TOKEN (expires; consider GIT_SSH_KEY_B64 instead)."
else
  echo "Set GIT_SSH_KEY_B64 (deploy key, preferred) or GITHUB_TOKEN." >&2
  exit 1
fi

if [ ! -d "$REPO_DIR/.git" ]; then
  echo "Cloning $GITHUB_REPO ($AGENT_BRANCH) into $REPO_DIR..."
  git clone --branch "$AGENT_BRANCH" "$CLONE_URL" "$REPO_DIR"
  echo "Installing site dependencies in $REPO_DIR (for build validation)..."
  # --include=dev: the site build needs devDependencies (tailwind/postcss)
  # even when NODE_ENV=production.
  cd "$REPO_DIR" && npm ci --include=dev && cd /app
fi

exec node /app/agent/index.js
