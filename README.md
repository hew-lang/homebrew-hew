# homebrew-hew

Homebrew tap for the [Hew](https://hew.sh) programming language.

## Installation

```sh
brew install hew-lang/hew/hew
```

This installs the newest final release. To try release candidates as well:

```sh
brew uninstall hew
brew install hew-lang/hew/hew-next
```

`hew-next` moves to each candidate and each final release, so it is never older
than `hew`. Only one of the two can be installed at a time. To go back, uninstall
`hew-next` and install `hew`.

If Homebrew answers `Refusing to load formula ... from untrusted tap`, for example
to `brew info`, trust the tap once:

```sh
brew trust hew-lang/hew
```

`hew-stable` and its former spelling `hew@stable` keep working, with the same
releases as `hew`.

Supported platforms are Linux x86_64/aarch64 and macOS on Apple silicon.

## What Gets Installed

- `hew` — the compiler, language server (`hew lsp`) and actor observer (`hew observe`)
- `libhew.a` — the Hew runtime and standard library
- `std/` — the Hew standard library sources
- Shell completions (bash, zsh, fish) when available

## License

Apache-2.0
