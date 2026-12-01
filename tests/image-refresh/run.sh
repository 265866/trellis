#!/usr/bin/env bash
# Runs the image refresh steps of a generated service's release workflow, as GitHub runs them,
# with a stand-in `docker` and `gh` that keep the registry's tags and the release in files.
#
# Usage: run.sh <release.yml> <architectures>
#
# <architectures> are the ones the service ships, such as `x86_64 aarch64`. The stand-in
# Debian has updated libc6 on every architecture and git only on ARM64, so the check must name
# git exactly when the service ships ARM64.
#
# The refresh job's check must find no release, an image without apt and an image with Debian's
# newest packages as nothing to rebuild, fail when an image won't run, and otherwise name the
# latest release, the digest it replaces and every architecture's updated packages, once each.
# The image job's tag move must move each tag that names an image the release published, the one
# replaced or one its notes name, keep a newer release's tag, move what a partial run left behind
# on a rerun, and fail without moving a tag when the registry can't be read.
set -euo pipefail
release=${1:?usage: run.sh <release.yml> <architectures>}
architectures=${2:?usage: run.sh <release.yml> <architectures>}
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fail() { echo "error: image-refresh: $1" >&2; exit 1; }

old=sha256:$(printf '1%.0s' {1..64})
new=sha256:$(printf '2%.0s' {1..64})
newer=sha256:$(printf '3%.0s' {1..64})
other=sha256:$(printf '4%.0s' {1..64})

mkdir -p "$work/bin" "$work/state/tags"
cat > "$work/bin/docker" << 'EOF'
#!/usr/bin/env bash
set -euo pipefail
state=$STAND_IN_STATE
case "$1 ${2:-} ${3:-}" in
  "buildx imagetools inspect")
    [ ! -e "$state/registry-down" ] || { echo "ERROR: 503 Service Unavailable" >&2; exit 1; }
    tag=${4##*:}
    [ -e "$state/tags/$tag" ] || { echo "ERROR: $4: not found" >&2; exit 1; }
    printf '{"mediaType": "application/vnd.oci.image.index.v1+json", "digest": "%s"}\n' "$(cat "$state/tags/$tag")" ;;
  "buildx imagetools create")
    [ ! -e "$state/registry-down" ] || { echo "ERROR: 503 Service Unavailable" >&2; exit 1; }
    digest=${4##*@}
    shift 4
    while [ $# -gt 0 ]; do
      [ "$1" = --tag ] && echo "$digest" > "$state/tags/${2##*:}"
      shift 2
    done ;;
  pull*) ;;
  run*)
    platform=$(sed -n 's/.*--platform \([^ ]*\).*/\1/p' <<< "$*")
    if grep --quiet -- '--entrypoint /usr/bin/apt-get' <<< "$*"; then
      [ ! -e "$state/won't-run" ] || { echo 'exec /usr/bin/apt-get: exec format error' >&2; exit 1; }
      [ ! -e "$state/no-apt" ] || { echo 'docker: Error response from daemon: exec: "/usr/bin/apt-get": stat /usr/bin/apt-get: no such file or directory' >&2; exit 127; }
    else
      cat "$state/simulated-${platform//\//-}" 2> /dev/null || true
    fi ;;
  *) echo "stand-in docker: unexpected $*" >&2; exit 1 ;;
esac
EOF
cat > "$work/bin/gh" << 'EOF'
#!/usr/bin/env bash
set -euo pipefail
state=$STAND_IN_STATE
case "$*" in
  "release view --repo "*" --json tagName --jq .tagName")
    [ -e "$state/latest" ] || { echo "release not found" >&2; exit 1; }
    cat "$state/latest" ;;
  "release view "*" --repo "*" --json body --jq .body") printf '%s' "$(cat "$state/body")" ;;
  *) echo "stand-in gh: unexpected $*" >&2; exit 1 ;;
esac
EOF
chmod +x "$work/bin/docker" "$work/bin/gh"

# Prints the shell GitHub runs a step with: `bash -e` without a `shell:`, and with pipefail for
# `shell: bash`.
shell_of() {
  local declared
  declared=$(uv run --quiet --no-project --with pyyaml==6.0.3 python -I -c '
import sys, yaml
steps = yaml.safe_load(open(sys.argv[1]))["jobs"][sys.argv[2]]["steps"]
print(next(s for s in steps if s.get("name") == sys.argv[3]).get("shell", ""))' "$release" "$1" "$2")
  case "$declared" in
    "") echo "bash -e" ;;
    bash) echo "bash --noprofile --norc -eo pipefail" ;;
    *) fail "the step $2 runs in $declared" ;;
  esac
}
# Runs a step of the release workflow with the stand-ins and the state in $work/state, from a
# fresh $GITHUB_OUTPUT; prints its output and returns its status.
step() {
  local script
  script=$(uv run --quiet --no-project --with pyyaml==6.0.3 python -I "$here/../release-build/step.py" "$release" "$1" "$2") \
    || fail "the release workflow's $1 job has no step named $2"
  local -a shell
  read -ra shell <<< "$(shell_of "$1" "$2")"
  : > "$work/output"
  PATH="$work/bin:$PATH" STAND_IN_STATE="$work/state" IMAGE=ghcr.io/owner/demo GITHUB_REPOSITORY=owner/demo \
    RUNNER_TEMP="$work" GITHUB_OUTPUT="$work/output" "${shell[@]}" -c "$script" 2>&1
}
reset() {
  rm -rf "$work/state"
  mkdir -p "$work/state/tags"
}
tick='`'
tags() { printf '%s %s %s' "$(cat "$work/state/tags/v1.2.3")" "$(cat "$work/state/tags/1.2")" "$(cat "$work/state/tags/latest")"; }

check="Find Debian's updates to the latest release's image"
reset
log=$(step refresh "$check") || fail "the check failed without a release: $log"
[ ! -s "$work/output" ] || fail "the check named a release to rebuild when there is none"
echo v1.2.3 > "$work/state/latest"
echo "$old" > "$work/state/tags/v1.2.3"
touch "$work/state/no-apt"
log=$(step refresh "$check") || fail "the check failed on an image without apt: $log"
[ ! -s "$work/output" ] || fail "the check rebuilds an image built without packages"
rm "$work/state/no-apt"
touch "$work/state/won't-run"
if log=$(step refresh "$check"); then
  fail "the check passed when the image wouldn't run: $log"
fi
rm "$work/state/won't-run"
log=$(step refresh "$check") || fail "the check failed on an up-to-date image: $log"
[ ! -s "$work/output" ] || fail "the check rebuilds an image with Debian's newest packages"
printf 'Inst libc6 [2.41-12] (2.41-12+deb13u1 Debian-Security:13/stable-security [arm64])\nConf libc6 (2.41-12+deb13u1)\nInst git [1:2.47.2-0.2] (1:2.47.3-0+deb13u1 Debian:13.2/stable [arm64])\n' \
  > "$work/state/simulated-linux-arm64"
printf 'Inst libc6 [2.41-12] (2.41-12+deb13u1 Debian-Security:13/stable-security [amd64])\n' > "$work/state/simulated-linux-amd64"
log=$(step refresh "$check") || fail "the check failed on an image with updates: $log"
packages=libc6
[[ " $architectures " != *" aarch64 "* ]] || packages="git libc6"
expected=$(printf 'tag=v1.2.3\ndigest=%s\npackages=%s' "$old" "$packages")
[ "$(cat "$work/output")" = "$expected" ] || fail "the check's outputs are $(cat "$work/output"), not $expected"

move="Move the release's tags to the rebuilt image"
reset
printf '%s\n' "$old" > "$work/state/tags/v1.2.3"
printf '%s\n' "$other" > "$work/state/tags/1.2"
printf '%s\n' "$old" > "$work/state/tags/latest"
printf "Notes.\n\nImage: ${tick}ghcr.io/owner/demo@%s${tick}\n\nImage rebuilt on 2026-12-01 with Debian's updates to git: ${tick}ghcr.io/owner/demo@%s${tick}\n" \
  "$old" "$new" > "$work/state/body"
log=$(TAG=v1.2.3 DIGEST=$new REPLACED=$old step image "$move") || fail "the tag move failed: $log"
[ "$(tags)" = "$new $other $new" ] || fail "the tag move left v1.2.3, 1.2 and latest at $(tags), not $new, $other (a newer release's) and $new"
printf '%s\n' "$old" > "$work/state/tags/latest"
printf "\nImage rebuilt on 2026-12-08 with Debian's updates to git: ${tick}ghcr.io/owner/demo@%s${tick}\n" "$newer" >> "$work/state/body"
log=$(TAG=v1.2.3 DIGEST=$newer REPLACED=$old step image "$move") || fail "the tag move's rerun failed: $log"
[ "$(tags)" = "$newer $other $newer" ] || fail "a rerun left v1.2.3, 1.2 and latest at $(tags), not $newer, $other and $newer"
printf '%s\n' "$old" > "$work/state/tags/latest"
touch "$work/state/registry-down"
if log=$(TAG=v1.2.3 DIGEST=$new REPLACED=$old step image "$move"); then
  fail "the tag move passed when the registry couldn't be read: $log"
fi
rm "$work/state/registry-down"
[ "$(cat "$work/state/tags/latest")" = "$old" ] || fail "the tag move moved latest when the registry couldn't be read"
echo "The image refresh's check and tag move behave as they should."
