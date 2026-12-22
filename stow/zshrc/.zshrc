# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

export SCRIPTS="$HOME/scripts"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="robbyrussell"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"
#

alias ggs='git status'
ggc() { git commit -m "`git branch --show-current` - $1" ; }
ggp() { git push origin "`git branch --show-current`" ; }
myip() { curl -s http://whatismyip.akamai.com/; }

# Convert GB to bytes
gb2bytes() {
	local gb=$1
	echo "$(echo "$gb * 1000000000" | bc -l)"
}

# If using binary gibibytes (GiB):
# Convert GiB to bytes (1 GiB = 2^30 bytes)
gbb2bytes() {
	local gb=$1
	echo "$(echo "$gb * 1073741824" | bc -l)"
}

passcreate() {
	openssl passwd -1 your_password

}
## Разрешить в чужую сторону
alias git-theirs="grep -lr '<<<<<<<' . | xargs git checkout --theirs"
alias git-only-master="git branch | grep -v "master" | xargs git branch -D"

# opencode
export PATH="$HOME/.opencode/bin:$PATH"

# ─────────────────────────────────────────────────────────────────────────────
# oc-wt / oc-src-wt — изолированная сессия агента в git worktree
#
# Назначение:
#   Создаёт отдельный git worktree (рабочую копию репозитория) в новой ветке,
#   переходит туда и запускает агента. Агент работает в изоляции и не трогает
#   вашу текущую рабочую директорию и ветку.
#
#   Есть две обёртки над общей логикой (_oc_wt_setup):
#     oc-wt      → запускает opencode
#     oc-src-wt  → запускает `src code` (SourceCraft CLI)
#
# Использование:
#   oc-wt                      # ветка agent/<unix-timestamp>, opencode
#   oc-wt feat/my-feature      # ветка agent/feat/my-feature, opencode
#   oc-src-wt feat/my-feature  # ветка agent/feat/my-feature, src code
#   oc-src-wt                  # ветка agent/<unix-timestamp>, src code
#
#   Запускать из любого места внутри git-репозитория (можно из поддиректории).
#
# Что делает:
#   1. Имя ветки: agent/<аргумент> или agent/<timestamp>, если аргумент не задан.
#   2. Worktree создаётся рядом с корнем репозитория:
#        ../<repo-name>-agent-<slug>   (слэши в имени ветки заменяются на "-").
#   3. Базовая ветка выбирается автоматически:
#        origin/main или origin/master (через origin/HEAD, иначе перебором),
#        затем делается git fetch. Если remote нет — берётся текущий HEAD.
#      Флаг --no-track: ветка агента НЕ привязывается к main/master,
#      поэтому случайный `git push` не уйдёт в основную ветку.
#   4. cd в worktree и запуск агента. После выхода печатаются подсказки.
#
# Типичный сценарий:
#   cd ~/Code/my-project
#   oc-wt feat/new-api      # открылся opencode в ../my-project-agent-feat-new-api
#   oc-src-wt feat/new-api  # то же, но открылся src code
#   ...работа агента...
#   # выйти из агента, вернуться в основной репозиторий:
#   cd ~/Code/my-project
#   git merge agent/feat/new-api            # влить изменения
#   git worktree remove ../my-project-agent-feat-new-api   # убрать worktree
#   git branch -d agent/feat/new-api        # удалить ветку
#
# Полезные команды:
#   git worktree list                       # список всех worktree
#   git worktree remove <путь>              # удалить worktree
#   git worktree prune                      # подчистить «мёртвые» записи
# ─────────────────────────────────────────────────────────────────────────────

# Общий помощник: создаёт worktree и готовит данные для обёртки.
# Заполняет OC_WT_DIR, OC_WT_REPO_ROOT и OC_WT_BRANCH для обёрток и подсказок.
_oc_wt_setup() {
    # 1. Генерируем имя ветки (можно передать свой аргумент, например: oc-wt feat/refactor-bounded-context)
    local branch="agent/${1:-$(date +%s)}"
    # 2. Путь для worktree (рядом с основным репозиторием)
    local repo_root
    repo_root="$(git rev-parse --show-toplevel 2>/dev/null)" || {
        echo "❌ Текущая директория не является git-репозиторием." >&2
        return 1
    }
    local wt_dir
    wt_dir="$(dirname "$repo_root")/$(basename "$repo_root")-${branch//\//-}"
    # 3. Базовая ветка: origin/main или origin/master (что найдётся), иначе текущий HEAD
    #    Важно: origin/HEAD может «протухнуть» (указывать на удалённую/переименованную
    #    ветку), поэтому найденное имя дополнительно проверяем через rev-parse.
    local base="HEAD" def="" default_ref cand
    default_ref="$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null)"
    if [[ -n "$default_ref" ]]; then
        def="${default_ref#origin/}"
    fi
    if [[ -z "$def" ]] || ! git rev-parse --verify --quiet "origin/$def" >/dev/null; then
        def=""
        for cand in main master; do
            if git rev-parse --verify --quiet "origin/$cand" >/dev/null; then def="$cand"; break; fi
        done
    fi
    if [[ -n "$def" ]]; then
        git fetch origin "$def" || echo "⚠️  Не удалось обновить origin/$def, использую локальный ref."
        base="origin/$def"
    fi

    echo "🌳 Создаю worktree в $wt_dir для ветки $branch (база: $base)..."
    git worktree add --no-track "$wt_dir" -b "$branch" "$base" || return 1

    # 4. Переходим в worktree
    cd "$wt_dir" || return 1

    # Данные для обёртки (запуск агента и подсказки — на её стороне)
    OC_WT_DIR="$wt_dir"
    OC_WT_REPO_ROOT="$repo_root"
    OC_WT_BRANCH="$branch"
}

# Подсказки после завершения сессии агента. $1 — имя раннера.
_oc_wt_hints() {
    echo "✅ Сессия $1 завершена. Ты находишься в $OC_WT_DIR"
    echo "👉 Чтобы влить изменения: cd \"$OC_WT_REPO_ROOT\" && git merge $OC_WT_BRANCH"
    echo "🧹 Чтобы удалить worktree: git worktree remove \"$OC_WT_DIR\" && git branch -d $OC_WT_BRANCH"
}

# oc-wt — изолированная сессия opencode
oc-wt() {
    _oc_wt_setup "$@" || return 1
    echo "🚀 Запускаю opencode в изолированном окружении..."
    opencode
    _oc_wt_hints opencode
}

# oc-src-wt — изолированная сессия src (SourceCraft CLI, `src code`)
oc-src-wt() {
    _oc_wt_setup "$@" || return 1
    echo "🚀 Запускаю src code в изолированном окружении..."
    src code
    _oc_wt_hints "src code"
}

# Directory with scripts
# Add ~/.local/bin to PATH if it exists and isn't already in PATH
if [[ -d "$HOME/.local/bin" ]] && [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
  export PATH="$HOME/.local/bin:$PATH"
fi


# Load private aliases (if file exists)
if [[ -f ~/.ssh_aliases.local ]]; then
  source ~/.ssh_aliases.local
fi

# Load opencode environment variables
if [ -f ~/.opencode/.env ]; then
    source ~/.opencode/.env
fi

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# The next line updates PATH for src CLI.
if [ -f "$HOME/sourcecraft/path.zsh.inc" ]; then source "$HOME/sourcecraft/path.zsh.inc"; fi

# The next line enables shell command completion for src.
if [ -f "$HOME/sourcecraft/completion.zsh.inc" ]; then source "$HOME/sourcecraft/completion.zsh.inc"; fi

# Go toolchain binaries (gopls, dlv)
export PATH="$HOME/go/bin:$PATH"

# === Neo4j 5 LTS (dev) ===
export JAVA_HOME="/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home"
export NEO4J_HOME="$HOME/tools/neo4j"
export PATH="$NEO4J_HOME/bin:$PATH"
alias neo4j-dev-start='neo4j start'
alias neo4j-dev-stop='neo4j stop'
alias neo4j-dev-status='neo4j status'

# === Конвертация изображений в PDF (ImageMagick) ===
# A4, авто-ориентация по EXIF, белый фон, вписывание по центру.
# Размер страницы в пикселях считается от DPI: 210x297 мм при <density> DPI
# (300 DPI → 2480x3508, 150 DPI → 1240x1754).
#
# Для уменьшения размера файла (по умолчанию):
#   • DPI 150 вместо 300 (в 4 раза меньше пикселей)
#   • JPEG quality 70 вместо 85
#   • -strip: удаление EXIF/XMP/ICC-профилей (метаданные не нужны в PDF)
#   • -sampling-factor 4:2:0: прореживание цветовых каналов (JPEG chroma subsampling)
#
# Использование:
#   img2pdf *.jpg                        # → out.pdf (150 DPI, q=70)
#   img2pdf doc.pdf *.jpg                # → doc.pdf
#   img2pdf -q 60 -d 150 *.jpg           # свои параметры
#   img2pdf --gray scan*.jpg             # ч/б — для текстовых сканов ещё меньше
#   img2pdf -d 300 -q 85 hi.pdf *.jpg    # исходное «максимальное» качество
img2pdf() {
    if ! command -v magick >/dev/null 2>&1; then
        echo "❌ magick не найден. Установи: brew install imagemagick" >&2
        return 1
    fi

    local quality=70 density=150 gray=0 out="" f files=()

    while (( $# )); do
        case "$1" in
            -q|--quality)
                quality="$2"; shift 2 ;;
            -d|--density)
                density="$2"; shift 2 ;;
            -g|--gray)
                gray=1; shift ;;
            -h|--help)
                echo "Использование: img2pdf [-q quality] [-d dpi] [--gray] [out.pdf] <images...>" >&2
                return 0 ;;
            -*)
                echo "❌ Неизвестный флаг: $1 (см. img2pdf -h)" >&2
                return 1 ;;
            *)
                if [[ "$1" == *.pdf && -z "$out" ]]; then
                    out="$1"
                else
                    files+=("$1")
                fi
                shift ;;
        esac
    done

    if (( ${#files} == 0 )); then
        echo "Использование: img2pdf [-q quality] [-d dpi] [--gray] [out.pdf] <images...>" >&2
        return 1
    fi
    [[ -z "$out" ]] && out="out.pdf"

    # Размеры A4 в пикселях: 210x297 мм → (мм * dpi / 25.4), округление.
    local width=$(( (2100 * density + 127) / 254 ))
    local height=$(( (2970 * density + 127) / 254 ))

    local extra=()
    (( gray )) && extra+=(-colorspace Gray) || extra+=(-sampling-factor 4:2:0)

    magick "${files[@]}" \
        -auto-orient \
        -strip \
        -units PixelsPerInch -density "$density" \
        -resize "${width}x${height}" \
        -background white -gravity center -extent "${width}x${height}" \
        "${extra[@]}" \
        -compress jpeg -quality "$quality" \
        "$out" || return 1

    echo "✅ Готово: $out (${#files[@]} изображ., ${density} DPI, q=${quality}$( (( gray )) && echo ', gray' ), $(du -h "$out" | cut -f1))"
}
