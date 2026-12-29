# dotfiles

Personal configuration files.

| File | Purpose |
|---|---|
| `.editorconfig` | Indentation and charset settings for editors |
| `.gitconfig` | Git aliases and defaults |
| `.gitattributes` | Line ending normalization |
| `install.sh` | Links the configs into `$HOME` |

## Install

```bash
git clone https://github.com/Mister-Robot-Cat/dotfiles.git ~/dotfiles
~/dotfiles/install.sh --dry-run   # preview the changes
~/dotfiles/install.sh
```

The script:

- symlinks `.editorconfig` into `$HOME`, moving any existing file to `.editorconfig.bak.<timestamp>`
- adds `.gitconfig` to the global git config via `include.path`
- sets `core.attributesfile` to `.gitattributes`, unless it already points elsewhere

Running it again is safe: steps that are already done are reported as `ok` and skipped.
