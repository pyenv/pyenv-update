setup() {
  workdir="$(mktemp -d "${BATS_TMPDIR:-/tmp}/pyenv-update.XXXXXX")"
  export PYENV_ROOT="$workdir/pyenv"
  unset PYENV_BRANCH PYENV_REMOTE
  pyenv() { [ "$1" = rehash ]; }
  export -f pyenv

  git init -q "$workdir/upstream"
  cd "$workdir/upstream"
  git symbolic-ref HEAD refs/heads/master
  git config user.name "Test"
  git config user.email "test@example.com"
  git commit -q --allow-empty -m first
  git clone -q . "$PYENV_ROOT"
  git commit -q --allow-empty -m second
  cd "$PYENV_ROOT"
  before="$(git rev-parse HEAD)"
}

teardown() {
  cd "$BATS_TEST_DIRNAME"
  [[ "$workdir" == "${BATS_TMPDIR:-/tmp}"/pyenv-update.?????? ]] && rm -rf "$workdir"
}

@test "does not update a topic branch at the same commit as master" {
  git checkout -qb topic
  run "$BATS_TEST_DIRNAME/../bin/pyenv-update"
  [ "$(git rev-parse HEAD)" = "$before" ]
  [ "$status" -ne 0 ]
}

@test "does not update a detached HEAD at the tip of master" {
  git checkout -q --detach
  run "$BATS_TEST_DIRNAME/../bin/pyenv-update"
  [ "$(git rev-parse HEAD)" = "$before" ]
  [ "$status" -ne 0 ]
}

@test "updates master when another branch points at the same commit" {
  git branch another
  run "$BATS_TEST_DIRNAME/../bin/pyenv-update"
  [ "$status" -eq 0 ]
  [ "$(git rev-parse HEAD^)" = "$before" ]
}
