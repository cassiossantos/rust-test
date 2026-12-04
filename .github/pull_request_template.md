<!--
PR title must follow Conventional Commits — it becomes the commit on main (squash)
and decides the next version:
  feat: ...      new capability
  fix: ...       bug fix
  feat!: ...     breaking change
  chore|ci|docs|test|refactor: ...   no release on its own
-->

## What

<!-- One or two sentences. -->

## Why

<!-- Link the issue: Closes #123 -->

## How to test

```shell

```

## Checklist

- [ ] `cargo fmt` and `cargo clippy -- -D warnings` pass
- [ ] `cargo test` passes
- [ ] Docs/README updated if behavior or flags changed
- [ ] Breaking change? Title uses `!` and the PR explains the migration
