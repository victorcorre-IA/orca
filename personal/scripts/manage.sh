#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
export PATH="$HOME/.cargo/bin:$PATH"
app="$HOME/Applications/Orca Personal.app"
data="$HOME/Library/Application Support/Orca Personal"
backup="$HOME/Library/Application Support/Orca Personal Backups"
built="dist/mac-arm64/Orca Personal.app"
stable() {
  tag=$(gh api repos/stablyai/orca/releases/latest --jq .tag_name)
  [[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]
  echo "Orca estável: $tag"
  git fetch --no-tags upstream "refs/tags/$tag"
  sha=$(git rev-parse 'FETCH_HEAD^{commit}')
  test "$sha" = "$(gh api "repos/stablyai/orca/commits/$tag" --jq .sha)"
}
closed() {
  if pgrep -f '/Orca Personal[.]app/Contents/MacOS/' >/dev/null; then
    echo 'Feche o Orca Personal para continuar.' >&2
    exit 1
  fi
}
build() {
  pnpm -C mobile install --frozen-lockfile
  pnpm run build:mac --arm64 --dir --publish never
  verify "$built"
}
verify() {
  test "$(plutil -extract CFBundleIdentifier raw "$1/Contents/Info.plist")" = com.victorcorreia.orcapersonal
  codesign --verify --deep --strict "$1"
}
swap() {
  closed
  verify "$1"
  mkdir -p "$HOME/Applications" "$backup"
  chmod 700 "$backup"
  slot=$(mktemp -d "$backup/version.XXXXXXXX")
  ditto "$1" "$slot/new.app"
  verify "$slot/new.app"
  if [[ -d "$data" ]]; then ditto "$data" "$slot/profile"; fi
  closed
  if [[ -d "$app" ]]; then
    verify "$app"
    mv "$app" "$slot/previous.app"
    echo "$slot" > "$backup/last"
  fi
  if ! mv "$slot/new.app" "$app"; then
    if [[ -d "$slot/previous.app" ]]; then mv "$slot/previous.app" "$app"; fi
    exit 1
  fi
  echo "Instalado: $app"
}
case "$1" in
  check)
    stable
    if git merge-base --is-ancestor "$sha" HEAD; then echo 'Versão incorporada'; else echo 'Atualização disponível'; fi ;;
  build) pnpm install --frozen-lockfile; build ;;
  install) swap "$built" ;;
  rollback)
    previous=$(cat "$backup/last")
    swap "$previous/previous.app"
    if [[ -d "$data" ]]; then mv "$data" "$slot/replaced-profile"; fi
    if [[ -d "$previous/profile" ]]; then ditto "$previous/profile" "$data"; fi ;;
  update)
    test "$(git branch --show-current)" = main
    test -z "$(git status --porcelain)"
    git pull --ff-only origin main
    stable
    if ! git merge-base --is-ancestor "$sha" HEAD; then
      git merge --no-ff --no-commit "$sha" || { git merge --abort; exit 1; }
      trap 'git merge --abort' EXIT
      pnpm install --frozen-lockfile
      if git diff --cached --name-only | grep -q '^.github/workflows/'; then
        echo 'Revise os workflows novos antes de integrar a versão.' >&2
        exit 1
      fi
      pnpm check:changed --base=HEAD
      build
      git commit -m "chore(sync): Orca $tag"
      trap - EXIT
    else
      pnpm install --frozen-lockfile
      build
    fi
    git push origin main
    swap "$built" ;;
  *) exit 2 ;;
esac
