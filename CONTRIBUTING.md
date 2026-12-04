# Contributing

## Flow

1. Branch from `main`: `feat/<topic>`, `fix/<topic>`, `chore/<topic>`, `docs/<topic>`.
2. Open a PR. The **PR title** must follow [Conventional Commits](https://www.conventionalcommits.org/).
3. PRs are **squash-merged**; the title becomes the commit on `main`.
4. Releases are cut by merging the bot-maintained **Release PR**. Don't edit versions or `CHANGELOG.md` by hand.

## Commit types

| Title prefix | Effect (pre-1.0) |
|---|---|
| `fix:` | patch release |
| `feat:` | patch release |
| `feat!:` / `BREAKING CHANGE:` | minor release |
| `chore:` `ci:` `docs:` `test:` `refactor:` | no release on its own, hidden from changelog |

## Local checks

```shell
cargo fmt --all
cargo clippy --all-targets -- -D warnings
cargo test
```
