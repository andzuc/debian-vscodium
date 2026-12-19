#!/usr/bin/env bash
set -euo pipefail

: "${SOURCE_OWNER:?}"
: "${SOURCE_REPO:?}"
: "${TARGET_OWNER:?}"
: "${TARGET_REPO:?}"

GH_TOKEN="${GH_TOKEN:-}"
SOURCE_TOKEN="${SOURCE_TOKEN:-}"
DRY_RUN="${DRY_RUN:-true}"
DOCKER_FLAVOR="${DOCKER_FLAVOR:-debian:trixie-slim}"

encode_git_tag() {
  local s="$1"
  s="${s//%/%25}"
  s="${s//:/%3A}"
  printf '%s\n' "$s"
}

decode_git_tag() {
  local s="$1"
  s="${s//%3A/:}"
  s="${s//%25/%}"
  printf '%s\n' "$s"
}

gh_source() {
  if [ -n "${SOURCE_TOKEN}" ]; then
    GH_TOKEN="${SOURCE_TOKEN}" gh api "$@"
  else
    GH_TOKEN="" gh api "$@"
  fi
}

gh_target() {
  if [ -n "${GH_TOKEN}" ]; then
    GH_TOKEN="${GH_TOKEN}" gh api "$@"
  else
    gh api "$@"
  fi
}

DEFAULT_BRANCH=$(gh_target "repos/${TARGET_OWNER}/${TARGET_REPO}" --jq '.default_branch')
TARGET_SHA=$(gh_target "repos/${TARGET_OWNER}/${TARGET_REPO}/git/ref/heads/${DEFAULT_BRANCH}" --jq '.object.sha')

RELEASE_TAG=$(gh_source "repos/${SOURCE_OWNER}/${SOURCE_REPO}/releases" \
  --jq '[.[] | select(.draft == false)][0].tag_name // empty')

if [ -z "${RELEASE_TAG}" ]; then
  echo "Nessuna release trovata su ${SOURCE_OWNER}/${SOURCE_REPO}"
  exit 0
fi

DOCKER_TAG="${RELEASE_TAG}-${DOCKER_FLAVOR}"
GIT_TAG=$(encode_git_tag "${DOCKER_TAG}")

if command -v git >/dev/null 2>&1; then
  git check-ref-format "refs/tags/${GIT_TAG}" >/dev/null
fi

if gh_target "repos/${TARGET_OWNER}/${TARGET_REPO}/git/ref/tags/${GIT_TAG}" >/dev/null 2>&1; then
  echo "Tag ${GIT_TAG} (${DOCKER_TAG}) già presente su ${TARGET_OWNER}/${TARGET_REPO}"
  exit 0
fi

if [ "${DRY_RUN}" = "true" ]; then
  echo "[dry-run] Creerei refs/tags/${GIT_TAG} (docker: ${DOCKER_TAG}) su ${TARGET_OWNER}/${TARGET_REPO} @ ${TARGET_SHA}"
  exit 0
fi

: "${GH_TOKEN:?Serve GH_TOKEN con permessi di scrittura su ${TARGET_OWNER}/${TARGET_REPO} quando DRY_RUN=false}"

echo "Creo refs/tags/${GIT_TAG} (docker: ${DOCKER_TAG}) su ${TARGET_OWNER}/${TARGET_REPO} @ ${TARGET_SHA}"
gh_target --method POST "repos/${TARGET_OWNER}/${TARGET_REPO}/git/refs" \
  -f ref="refs/tags/${GIT_TAG}" \
  -f sha="${TARGET_SHA}"
