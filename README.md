# dotfiles

> 🎯 Personal development environment configuration — managed with a lightweight, Stow-inspired symlink system.

```
~/.dotfiles/
├── scripts/
│   ├── install.sh              # Bootstrap: CLI tools, Oh My Zsh, symlinks
│   ├── symlink.sh              # Custom symlink manager (no external deps)
│   ├── load-ssh-aliases.sh     # SOPS decrypt + symlink helper
│   └── update-ai-coding-agent.sh  # Update opencode / qwen and other agents
├── stow/
│   ├── ghostty/                # Terminal emulator config
│   │   └── .config/ghostty/config
│   ├── ssh/                    # 🔐 Encrypted private SSH aliases
│   │   └── .ssh_aliases.local.age
│   └── zshrc/                  # Shell configuration + aliases
│       └── .zshrc
├── .gitignore                  # Ignores secrets (.env, .sops.yaml, etc.)
├── README.md
└── ...                         # Add more packages as needed
```

> `.sops.yaml` is created locally and is not committed (it is listed in `.gitignore`).

---

## 🚀 Quick Start

```bash
# 0. (Optional) Full bootstrap: CLI tools, Oh My Zsh, symlinks, scripts
git clone https://github.com/avkosme/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./scripts/install.sh

# Or apply packages manually:
# 1. (Optional) Preview what will be linked
./scripts/symlink.sh -d ghostty

# 2. Apply configuration for a package
./scripts/symlink.sh ghostty
./scripts/symlink.sh zshrc
./scripts/symlink.sh ssh

# 3. Verify
ls -la ~/.config/ghostty/config  # Should show a symlink → ~/.dotfiles/stow/ghostty/...
```

---

## 📦 Available Packages

| Package   | Description                          | Target Path                     |
|-----------|--------------------------------------|---------------------------------|
| `ghostty` | [Ghostty](https://ghostty.org) terminal config | `~/.config/ghostty/config`      |
| `ssh`     | 🔐 Encrypted private SSH aliases (SOPS + Age) | `~/.ssh_aliases.local`          |
| `zshrc`   | Zsh shell config + aliases + helper functions | `~/.zshrc`                      |

> 💡 Add new packages by creating `stow/<package-name>/.<path>/` mirroring your `$HOME` structure.

---

## ⚙️ `symlink.sh` Usage

```bash
./scripts/symlink.sh [OPTIONS] <package>

Options:
  -d, --dry-run   Show what would be linked (no changes)
  -f, --force     Overwrite existing files/dirs at target
  -h, --help      Show this help message

Examples:
  ./scripts/symlink.sh ghostty           # Normal apply
  ./scripts/symlink.sh -d zshrc          # Preview zshrc links
  ./scripts/symlink.sh -f -d ghostty     # Force + dry-run (preview overwrites)
```

### How It Works
```
stow/ghostty/.config/ghostty/config
          ↓
~/.config/ghostty/config → ~/.dotfiles/stow/ghostty/.config/ghostty/config
```

---

## 🤖 AI Coding Agents

### Updating agents

```bash
./scripts/update-ai-coding-agent.sh              # update opencode + qwen
./scripts/update-ai-coding-agent.sh --dry-run    # preview
./scripts/update-ai-coding-agent.sh --add aider  # extra agent
```

### Isolated agent sessions in a git worktree (`zshrc` package)

`oc-wt` and `oc-src-wt` create a separate git worktree on a new branch
`agent/<name>` (or `agent/<timestamp>`), `cd` into it and launch the agent,
so it does not touch your current branch:

```bash
oc-wt feat/new-api              # opencode in ../<repo>-agent-feat-new-api
oc-src-wt feat/new-api          # src code in the same kind of worktree
```

Base branch is `origin/main`/`origin/master` (after `git fetch`), or current
`HEAD` if there is no remote. The agent branch is created with `--no-track`.
After the session the helpers print merge/cleanup hints.

---

## 🔐 Encrypted Secrets with SOPS + Age

Store private SSH aliases, API keys, or credentials securely in your dotfiles using **[SOPS](https://github.com/getsops/sops)** + **[age](https://age-encryption.org)**.

### 📦 Install Dependencies

```bash
# macOS (Homebrew)
brew install age sops

# Linux (Debian/Ubuntu)
sudo apt install age sops

# Linux (Arch)
sudo pacman -S age sops
```

### 🔑 Generate Your Age Key Pair (One-Time Setup)

```bash
mkdir -p ~/.config/sops/age
age-keygen -o ~/.config/sops/age/keys.txt
chmod 600 ~/.config/sops/age/keys.txt

# Extract your public key
AGE_PUB=$(grep "public key:" ~/.config/sops/age/keys.txt | awk '{print $3}')
echo "✅ Public key: $AGE_PUB"
```

### ⚙️ Configure SOPS (Optional, local only)

`.sops.yaml` is listed in `.gitignore` and stays local. Create it in the repo root to avoid repeating `--age` flags:

```yaml
# ~/.dotfiles/.sops.yaml
creation_rules:
  - path_regex: \.(yaml|yml|json|env|local)$
    age: <YOUR_PUBLIC_KEY_HERE>  # Replace with output from above
```

### 🔒 Encrypt Your Private Aliases

```bash
# 1. Create your plaintext aliases file (NEVER commit this)
cat > stow/ssh/.ssh_aliases.local << 'EOF'
# Private SSH aliases — DO NOT COMMIT
alias deploy-prod='ssh admin@prod.example.com -i ~/.ssh/id_prod'
alias db-tunnel='ssh -L 5432:localhost:5432 db-admin@prod-db'
EOF

# 2. Encrypt with SOPS + Age (--age works even without a local .sops.yaml)
export SOPS_AGE_KEY_FILE="$HOME/.config/sops/age/keys.txt"
sops -e --age "$AGE_PUB" stow/ssh/.ssh_aliases.local > stow/ssh/.ssh_aliases.local.age

# 3. Remove plaintext immediately
rm stow/ssh/.ssh_aliases.local

# 4. Commit ONLY the encrypted file
git add stow/ssh/.ssh_aliases.local.age
git commit -m "feat(ssh): add encrypted private aliases"
```

### 🔓 Decrypt & Load Aliases

```bash
# Option A: One-time decrypt + symlink (using helper script)
./scripts/load-ssh-aliases.sh
source ~/.ssh_aliases.local

# Option B: Decrypt to memory only (more secure)
SOPS_AGE_KEY_FILE="$HOME/.config/sops/age/keys.txt" \
  sops -d stow/ssh/.ssh_aliases.local.age | source /dev/stdin

# Option C: Auto-load on shell start
# ~/.zshrc already sources ~/.ssh_aliases.local if it exists, so after
# running ./scripts/load-ssh-aliases.sh the aliases load automatically.
```

### ✏️ Editing Encrypted Files (Add/Change Aliases)

**Recommended: Edit in-place with SOPS** (opens in your `$EDITOR`, auto-re-encrypts on save):

```bash
# 1. Set your Age key (if not in .zshrc/.bashrc)
export SOPS_AGE_KEY_FILE="$HOME/.config/sops/age/keys.txt"

# 2. Open encrypted file for editing
sops stow/ssh/.ssh_aliases.local.age

# 3. Edit in your editor (e.g., nvim, vscode)
#    - Add new aliases:
#      alias new-server='ssh user@new.example.com'
#    - Save & exit

# 4. SOPS auto-re-encrypts on save ✅
# 5. Commit the updated .age file
git add stow/ssh/.ssh_aliases.local.age
git commit -m "feat(ssh): add new-server alias"
git push
```

**Alternative: Manual decrypt → edit → re-encrypt**

```bash
# 1. Decrypt to plaintext (temporary)
sops -d stow/ssh/.ssh_aliases.local.age > /tmp/ssh_aliases.local

# 2. Edit the plaintext file
nvim /tmp/ssh_aliases.local

# 3. Re-encrypt (overwrites original)
sops -e /tmp/ssh_aliases.local > stow/ssh/.ssh_aliases.local.age

# 4. Securely delete plaintext
shred -u /tmp/ssh_aliases.local  # or: rm -P /tmp/ssh_aliases.local

# 5. Commit changes
git add stow/ssh/.ssh_aliases.local.age
git commit -m "feat(ssh): update aliases"
```

> ⚠️ **Never edit the `.age` file directly** — it's encrypted binary data. Always use `sops <file>` or the decrypt→edit→encrypt workflow.

### 🧹 Clean Up Decrypted Secrets

```bash
# Remove decrypted file and symlink
./scripts/load-ssh-aliases.sh --clean

# Or manually
rm -f ~/.ssh_aliases.local ~/.config/sops/decrypted/ssh_aliases.local
```

### 🔄 Auto-load Private Aliases

`stow/zshrc/.zshrc` already contains this block, so no extra setup is needed:

```bash
# Load private aliases (if file exists)
if [[ -f ~/.ssh_aliases.local ]]; then
  source ~/.ssh_aliases.local
fi
```

---

## 🛠️ Adding a New Package

1. **Create the package directory**  
   ```bash
   mkdir -p ~/.dotfiles/stow/mytool/.config/mytool
   ```

2. **Add your config file(s)**  
   ```bash
   cp ~/.config/mytool/settings.toml ~/.dotfiles/stow/mytool/.config/mytool/
   ```

3. **Apply with the script**  
   ```bash
   ./scripts/symlink.sh mytool
   ```

4. **Commit & push**  
   ```bash
   git add stow/mytool
   git commit -m "feat: add mytool config"
   git push
   ```

---

## 🔒 Security & Best Practices

### General
- ✅ **Never commit secrets**: Use `.env.example`, `git-crypt`, or SOPS+age
- ✅ **Test in dry-run mode first**: `./scripts/symlink.sh -d <pkg>`
- ✅ **Backup before force**: `mv ~/.config/ghostty/config ~/.config/ghostty/config.bak`
- ✅ **Keep secrets ignored**: repository `.gitignore` already excludes
  `.env`, `.env-*`, `.sops.yaml` and the plaintext `stow/ssh/.ssh_aliases.local`.

### Encrypted Secrets (SOPS+Age)
| ✅ Do | ❌ Don't |
|-------|----------|
| Store `keys.txt` in a password manager or encrypted backup | Commit `keys.txt` or `AGE-SECRET-KEY-...` to git |
| Use `chmod 600` on key files | Share your private Age key |
| Decrypt to memory when possible (`source /dev/stdin`) | Leave decrypted files on disk longer than needed |
| Use `sops file.age` to edit in-place | Edit `.age` files with a text editor |
| Set `export EDITOR=nvim` for consistent editing | Leave plaintext files in `/tmp` without shredding |

### `.gitignore`

Current repository rules include:

```gitignore
# Secrets & local-only config
.env
.env-*
.sops.yaml
stow/ssh/.ssh_aliases.local

# Dependency/build output
vendor/
bin/
tmp

# OS / IDE noise
.DS_Store
.vscode
.idea/
```

> 🔑 Age private keys live outside the repo (`~/.config/sops/age/keys.txt`)
> and decrypted secrets go to `~/.config/sops/decrypted/` — never store them here.

---

## 🔄 Maintenance

```bash
# Check for broken symlinks
find ~/.dotfiles/stow -type l -exec test ! -e {} \; -print

# Update all packages (if you manage multiple machines)
git -C ~/.dotfiles pull --rebase

# Remove a package's symlinks manually
unlink ~/.config/ghostty/config  # Then optionally: rm -rf ~/.dotfiles/stow/ghostty

# Rotate Age keys (if compromised)
age-keygen -o ~/.config/sops/age/keys-new.txt
# Re-encrypt all .age files with new key
find . -name "*.age" -exec sops --rotate --update-mac {} \;
```

---

## 🤝 Contributing

1. Fork the repo
2. Create a feature branch: `git checkout -b feat/add-kitty-config`
3. Follow the `stow/` structure convention
4. Test with `--dry-run` on a clean VM/container
5. Submit a PR with a description of what's added/changed

> 🔐 For encrypted files: Document the public key used in the PR description so reviewers can verify decryption.

---

## 📄 License

MIT © [Andrei Kostiuchenko](https://github.com/avkosme)  
*Free to use, modify, and share — but please credit the source.*

---

> 💬 **Tip**: Keep this README updated! Future-you (and your teammates) will thank you.  
> 🔄 **Sync across machines**: `git clone && ./scripts/symlink.sh <pkg>` = fully configured dev env in <60s.  
> 🔐 **Encrypted secrets**: `./scripts/load-ssh-aliases.sh` = secure aliases in seconds.  
> ✏️ **Edit encrypted files**: `sops stow/ssh/.ssh_aliases.local.age` = safe, in-place editing.