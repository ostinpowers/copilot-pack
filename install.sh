#!/bin/bash
# Sets the AI programs of this Mac with the files of this repository (programs.tsv).
#
#   ./install.sh [--check] [--with <folder>] [--only <item>]
#
# Each run first does `git pull --ff-only`, then shows the plan, and it changes files only after
# a yes. --check shows the plan and changes nothing. --with <folder> gives files that replace the
# general files: <folder>/instructions/<id>/ (one file), <folder>/skills/<name>/ and
# <folder>/settings/<id>/settings.json or mcp-config.json. --only <item> sets only the rows of
# programs.tsv with that item (for example settings), and it does not write the hook.
# A merge adds only the settings that a file does not have. A setting with a different value
# stays, and the plan shows it as "differs".
# A changed file goes first to ~/.copilot-pack/backup/<date-time>/.

usage() { sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//'; }
say() { printf '%s\n' "$*"; }
die() { printf 'install.sh: %s\n' "$*" >&2; exit 1; }
show() { case $1 in "$HOME"/*) printf '~/%s' "${1#"$HOME"/}" ;; *) printf '%s' "$1" ;; esac; }
short() { local s=$1; [ ${#s} -le 60 ] || s="${s:0:57}..."; printf '%s' "$s"; }

START='<!-- copilot-pack start -->'
END='<!-- copilot-pack end -->'
MARK='# copilot-pack: install.sh wrote this hook.'

# Reads a JSON file with comments: "valid", "keys [object]" (the names in it), or "values [object]"
# (each name, a tab, and its value as JSON with its names in sequence).
JSONC_JS='function run(argv) {
  var mode = argv[0], path = argv[1], key = argv[2] || "";
  var s = $.NSString.stringWithContentsOfFileEncodingError(path, $.NSUTF8StringEncoding, null);
  if (s.isNil()) throw new Error("cannot read " + path);
  var t = s.js, out = "", i = 0, n = t.length, str = false;
  while (i < n) {
    var c = t[i], d = t[i + 1];
    if (str) { out += c; if (c === "\\") { out += d; i += 2; continue; } if (c === "\"") str = false; i++; continue; }
    if (c === "\"") { str = true; out += c; i++; continue; }
    if (c === "/" && d === "/") { while (i < n && t[i] !== "\n") i++; continue; }
    if (c === "/" && d === "*") { i += 2; while (i < n && !(t[i] === "*" && t[i + 1] === "/")) i++; i += 2; continue; }
    out += c; i++;
  }
  var o = JSON.parse(out.replace(/,(\s*[}\]])/g, "$1"));
  if (o === null || typeof o !== "object" || Array.isArray(o)) throw new Error("not an object");
  if (mode === "values") {
    if (key) o = (o[key] && typeof o[key] === "object") ? o[key] : {};
    var canon = function (v) {
      if (Array.isArray(v)) return "[" + v.map(canon).join(",") + "]";
      if (v !== null && typeof v === "object") return "{" + Object.keys(v).sort().map(function (k) { return JSON.stringify(k) + ":" + canon(v[k]); }).join(",") + "}";
      return JSON.stringify(v);
    };
    return Object.keys(o).map(function (k) { return k + "\t" + canon(o[k]); }).join("\n");
  }
  if (mode === "keys") {
    if (key) o = (o[key] && typeof o[key] === "object") ? o[key] : {};
    return Object.keys(o).join("\n");
  }
  return "valid";
}'
jsonc() { osascript -l JavaScript -e "$JSONC_JS" "$@" 2>/dev/null; }

expand() {
    local p=$1
    p=${p//\{COPILOT_HOME\}/${COPILOT_HOME:-$HOME/.copilot}}
    p=${p//\{CLAUDE_CONFIG_DIR\}/${CLAUDE_CONFIG_DIR:-$HOME/.claude}}
    p=${p//\{CODEX_HOME\}/${CODEX_HOME:-$HOME/.codex}}
    case $p in "~/"*) p="$HOME/${p#\~/}" ;; esac
    printf '%s' "$p"
}

hash_of() { cat "$@" 2>/dev/null | shasum -a 256 | cut -c1-16; }
# A path keeps the case that the user typed; /bin/realpath gives the case on the disk.
real_dir() { (cd "$1" 2>/dev/null && { /bin/realpath . 2>/dev/null || pwd; }); }
# The models of the Ollama server, one on each line. It fails when no server answers, and it never starts Ollama.
ollama_models() {
    local url=${OLLAMA_HOST:-127.0.0.1:11434} json
    case $url in *://*) ;; *) url="http://$url" ;; esac
    url=${url%/}
    case ${url#*://} in *:*) ;; *) url="$url:11434" ;; esac
    json=$(curl -fsS -m 3 "$url/api/tags" 2>/dev/null) || return 1
    printf '%s' "$json" | grep -oE '"name" *: *"[^"]*"' | sed -E 's/^"name" *: *"//; s/"$//' || true
}
state_get() { [ -f "$STATE/state.txt" ] && awk -v k="$1" '$1 == k { v = $2 } END { print v }' "$STATE/state.txt"; }
state_set() {
    mkdir -p "$STATE"
    { [ -f "$STATE/state.txt" ] && awk -v k="$1" '$1 != k' "$STATE/state.txt"; printf '%s %s\n' "$1" "$2"; } > "$STATE/state.tmp"
    mv "$STATE/state.tmp" "$STATE/state.txt"
}
written() { [ -f "$STATE/written.txt" ] && grep -qxF "$1" "$STATE/written.txt"; }
add_written() { mkdir -p "$STATE"; written "$1" || printf '%s\n' "$1" >> "$STATE/written.txt"; }

backup() {
    local f=$1 rel
    [ -e "$f" ] || [ -L "$f" ] || return 0
    case $f in "$HOME"/*) rel=${f#"$HOME"/} ;; *) rel=${f#/} ;; esac
    mkdir -p "$BACKUP/$(dirname "$rel")"
    cp -pPR "$f" "$BACKUP/$rel"
}

# The text of an instruction file without its front matter (the lines between two "---").
plain_text() { awk 'NR == 1 && /^---$/ { fm = 1; next } fm && /^---$/ { fm = 0; next } !fm' "$1" | awk 'NF { s = 1 } s'; }

found_program() {
    local apps=$1 cmds=$2 a c d IFS='|'
    for a in $apps; do
        [ "$a" = "-" ] && continue
        IFS=':'
        for d in $APPS_DIRS; do [ -d "$d/$a" ] && return 0; done
        IFS='|'
    done
    for c in $cmds; do
        [ "$c" = "-" ] && continue
        command -v "$c" >/dev/null 2>&1 && return 0
    done
    return 1
}

check_os() {
    case ${COPILOT_PACK_UNAME:-$(uname -s)} in
        Darwin) ;;
        Linux)
            if [ -n "${WSL_DISTRO_NAME:-}" ] || grep -qi microsoft /proc/version 2>/dev/null; then
                die "this is WSL. Run install.ps1 in PowerShell on Windows."
            fi
            die "Linux has no test yet, thus the script stops." ;;
        *) die "this system is not macOS. On Windows, run install.ps1 in PowerShell." ;;
    esac
}

pull_then_run_again() {
    local old new
    git -C "$HERE" rev-parse --git-dir >/dev/null 2>&1 || return 0
    old=$(git -C "$HERE" rev-parse HEAD 2>/dev/null)
    if git -C "$HERE" pull --ff-only -q; then
        new=$(git -C "$HERE" rev-parse HEAD 2>/dev/null)
        [ "$old" = "$new" ] || { say "git pull: the changed files of this folder:"; git -C "$HERE" diff --stat "$old" "$new" -- .; }
    else
        say "git pull failed. The script uses the files that are here."
    fi
    exec /bin/bash "$HERE/install.sh" --pulled ${ARGS[@]+"${ARGS[@]}"}
}

# One line for each change: kind, program, source, target, steps (a tab between them).
plan_actions() {
    local os id program app cmd item from to mode src dst name e seen=""
    while IFS=$'\t' read -r os id program app cmd item from to mode _; do
        [ "$os" = mac ] || continue
        [ -z "$ONLY" ] || [ "$item" = "$ONLY" ] || continue
        found_program "$app" "$cmd" || continue
        src="$HERE/$from"
        if [ "$item" = text ] && [ -n "$WITH" ] && [ -d "$WITH/instructions/$id" ]; then
            e=$(find "$WITH/instructions/$id" -maxdepth 1 -type f ! -name '.*' | head -2)
            [ "$(printf '%s\n' "$e" | grep -c .)" = 1 ] && src=$e
        fi
        case $item in settings|mcp)
            name=$(basename "$from")
            [ -n "$WITH" ] && [ -f "$WITH/settings/$id/$name" ] && src="$WITH/settings/$id/$name" ;;
        esac
        case $mode in
            each)
                dst=$(expand "$to")
                for e in "$src"/*; do
                    [ -e "$e" ] || continue
                    name=$(basename "$e")
                    [ "$item" = skills ] && [ -n "$WITH" ] && [ -d "$WITH/skills/$name" ] && e="$WITH/skills/$name"
                    case "$seen" in *"|link $dst/$name|"*) continue ;; esac
                    seen="$seen|link $dst/$name|"
                    printf 'link\t%s\t%s\t%s\t-\n' "$program" "$e" "$dst/$name"
                done ;;
            link|block|merge)
                dst=$(expand "$to")
                case "$seen" in *"|$mode $dst|"*) continue ;; esac
                seen="$seen|$mode $dst|"
                printf '%s\t%s\t%s\t%s\t-\n' "$mode" "$program" "$src" "$dst" ;;
            ollama) printf 'ollama\t%s\t%s\t%s\t-\n' "$program" "$src" "$to" ;;
            manual) printf 'manual\t%s\t%s\t%s\t%s\n' "$program" "$src" "$id" "$to" ;;
            zip)
                for e in "$src"/*; do
                    [ -d "$e" ] || continue
                    name=$(basename "$e")
                    [ -n "$WITH" ] && [ -d "$WITH/skills/$name" ] && e="$WITH/skills/$name"
                    printf '%s\n' "$e"
                done > "$TMP/zip-$id.txt"
                printf 'zip\t%s\t%s\t%s\t%s\n' "$program" "$TMP/zip-$id.txt" "$id" "$to" ;;
        esac
    done < <(grep -v '^#' "$HERE/programs.tsv" | tail -n +2)
}

block_now() { awk -v s="$START" -v e="$END" '$0 == e { on = 0 } on { print } $0 == s { on = 1 }' "$1"; }
markers_ok() {
    local f=$1 a b
    a=$(grep -nxF "$START" "$f" | cut -d: -f1)
    b=$(grep -nxF "$END" "$f" | cut -d: -f1)
    [ -z "$a$b" ] && return 0
    [ "$(printf '%s\n' "$a" | grep -c .)" = 1 ] && [ "$(printf '%s\n' "$b" | grep -c .)" = 1 ] && [ "$a" -lt "$b" ]
}

# The units of a settings template: one file for each name, at the indent of its object.
template_units() {
    rm -rf "$TMP/units"; mkdir -p "$TMP/units"
    awk -v ind="$2" -v start="$3" -v dir="$TMP/units" '
        function emit() { if (key != "") { printf "%s", text > (dir "/" key); close(dir "/" key) } key = ""; text = "" }
        BEGIN { on = 0; il = length(ind) }
        !on { if ($0 ~ start) on = 1; next }
        {
            lead = match($0, /[^ ]/) - 1
            first = substr($0, il + 1, 1)
            if (lead == il && substr($0, il + 1, 2) == "//") { emit(); cbuf = cbuf $0 "\n"; next }
            if (lead == il && first == "\"") {
                emit(); key = substr($0, il + 2); sub(/".*/, "", key)
                text = cbuf $0 "\n"; cbuf = ""; next
            }
            if (lead > il || (lead == il && (first == "}" || first == "]"))) { if (key != "") text = text $0 "\n"; next }
            if (lead < 0) next
            emit(); exit
        }
        END { emit() }' "$1"
}

# The names of a template unit that the target does not have.
missing_units() {
    local tpl=$1 dst=$2 sub=$3 have k
    have=$(jsonc keys "$dst" $sub) || return 1
    for k in $(ls "$TMP/units"); do printf '%s\n' "$have" | grep -qxF "$k" || printf '%s\n' "$k"; done
}

merge_units() {
    local tpl=$1 dst=$2
    case $tpl in */mcp-config.json) template_units "$tpl" "    " '"mcpServers"' ;; *) template_units "$tpl" "  " '^[{]' ;; esac
}

merge_status() {
    local tpl=$1 dst=$2 sub="" miss
    [ -s "$dst" ] || { printf 'new'; return; }
    case $tpl in */mcp-config.json) sub=mcpServers ;; esac
    merge_units "$tpl" "$dst"
    miss=$(missing_units "$tpl" "$dst" "$sub") || { printf 'unreadable'; return; }
    [ -z "$miss" ] && { printf 'same'; return; }
    printf 'add %s' "$(printf '%s\n' "$miss" | paste -sd, - | sed 's/,/, /g')"
}

# The settings that the file has with a value that is not the value of the template.
merge_differs() {
    local tpl=$1 dst=$2 sub="" k v w n=0
    [ -s "$dst" ] || return 0
    case $tpl in */mcp-config.json) sub=mcpServers ;; esac
    jsonc values "$tpl" $sub > "$TMP/want" || return 0
    jsonc values "$dst" $sub > "$TMP/have" || return 0
    while IFS=$'\t' read -r k v; do
        [ -n "$k" ] || continue
        w=$(awk -F'\t' -v k="$k" '$1 == k { print $2; exit }' "$TMP/have")
        { [ -n "$w" ] && [ "$w" != "$v" ]; } || continue
        say "          differs $k: yours $(short "$w"), the template $(short "$v")"
        n=$((n + 1))
    done < "$TMP/want"
    [ $n = 0 ] || say "          The script does not change these values. To use the value of the template, change it by hand."
}

status_of() {
    local kind=$1 src=$2 dst=$3 id=$4 cur
    case $kind in
        link)
            if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then printf 'same'
            elif [ -e "$dst" ] || [ -L "$dst" ]; then written "$dst" && printf 'update' || printf 'keep'
            else printf 'new'; fi ;;
        block)
            [ -f "$dst" ] || { printf 'new'; return; }
            markers_ok "$dst" || { printf 'broken'; return; }
            plain_text "$src" > "$TMP/text"
            grep -qxF "$START" "$dst" || { printf 'add'; return; }
            block_now "$dst" > "$TMP/now"
            cmp -s "$TMP/text" "$TMP/now" && printf 'same' || printf 'update' ;;
        merge) merge_status "$src" "$dst" ;;
        ollama)
            command -v ollama >/dev/null 2>&1 || { printf 'no-command'; return; }
            ollama_models > "$TMP/models" || { printf 'not-running'; return; }
            grep -q . "$TMP/models" || { printf 'no-model'; return; }
            cur=$(plain_text "$src" | hash_of)
            if [ "$(state_get "ollama:$dst")" = "$cur" ] && grep -qxE "$dst(:latest)?" "$TMP/models"; then printf 'same'; else printf 'new'; fi ;;
        manual)
            cur=$(plain_text "$src" | hash_of)
            [ "$(state_get "manual:$id")" = "$cur" ] && printf 'same' || printf 'steps' ;;
        zip)
            cur=$(while read -r d; do find "$d" -type f -exec cat {} +; done < "$src" | hash_of)
            [ "$(state_get "zip:$id")" = "$cur" ] && printf 'same' || printf 'steps' ;;
    esac
}

apply_link() {
    local src=$1 dst=$2 st=$3
    mkdir -p "$(dirname "$dst")"
    [ "$st" = update ] && { backup "$dst"; rm -rf "$dst"; }
    ln -s "$src" "$dst"
    add_written "$dst"
}

apply_block() {
    local src=$1 dst=$2
    plain_text "$src" > "$TMP/text"
    mkdir -p "$(dirname "$dst")"
    backup "$dst"
    if [ -f "$dst" ] && grep -qxF "$START" "$dst"; then
        awk -v s="$START" -v e="$END" -v f="$TMP/text" '
            $0 == s { print; while ((getline l < f) > 0) print l; skip = 1; next }
            $0 == e { skip = 0 }
            !skip { print }' "$dst" > "$TMP/block"
    else
        { [ -s "$dst" ] && { cat "$dst"; printf '\n'; }; printf '%s\n' "$START"; cat "$TMP/text"; printf '%s\n' "$END"; } > "$TMP/block"
    fi
    cat "$TMP/block" > "$dst"
}

apply_merge() {
    local tpl=$1 dst=$2 sub="" miss k at
    mkdir -p "$(dirname "$dst")"
    if [ ! -s "$dst" ]; then backup "$dst"; cp "$tpl" "$dst"; return 0; fi
    case $tpl in */mcp-config.json) sub=mcpServers ;; esac
    merge_units "$tpl" "$dst"
    miss=$(missing_units "$tpl" "$dst" "$sub") || return 1
    [ -z "$miss" ] && return 0
    : > "$TMP/insert"
    for k in $miss; do sed '$ s/,[[:space:]]*$//' "$TMP/units/$k" | sed '$ s/$/,/' >> "$TMP/insert"; done
    if [ -n "$sub" ] && ! jsonc keys "$dst" | grep -qxF "$sub"; then
        { printf '  "%s": {\n' "$sub"; sed '$ s/,$//' "$TMP/insert"; printf '  },\n'; } > "$TMP/insert2"
        mv "$TMP/insert2" "$TMP/insert"; sub=""
    fi
    if [ -n "$sub" ]; then
        at=$(grep -n "\"$sub\"" "$dst" | head -1 | cut -d: -f1)
    else
        at=$(grep -nv '^[[:space:]]*//' "$dst" | grep '{' | head -1 | cut -d: -f1)
    fi
    [ -n "$at" ] || return 1
    backup "$dst"
    if sed -n "${at}p" "$dst" | grep -q '{[[:space:]]*}'; then
        awk -v at="$at" -v f="$TMP/insert" '
            NR == at { i = index($0, "{"); print substr($0, 1, i); n = 0
                       while ((getline l < f) > 0) buf[++n] = l
                       for (j = 1; j <= n; j++) { if (j == n) sub(/,$/, "", buf[j]); print buf[j] }
                       rest = substr($0, i + 1); sub(/^[[:space:]]*/, "", rest); print rest; next }
            { print }' "$dst" > "$TMP/merged"
    else
        awk -v at="$at" -v f="$TMP/insert" 'NR == at { print; while ((getline l < f) > 0) print l; next } { print }' "$dst" > "$TMP/merged"
    fi
    cp "$TMP/merged" "$dst"
    [ "$(jsonc valid "$dst")" = valid ] && return 0
    cp -p "$BACKUP/${dst#"$HOME"/}" "$dst"
    return 1
}

apply_ollama() {
    local src=$1 model=$2 n choice base
    plain_text "$src" > "$TMP/text"
    if grep -qF '"""' "$TMP/text"; then say "  Ollama: the text has \"\"\". The script does not make the model."; return 1; fi
    ollama_models > "$TMP/models" || { say "  Ollama does not run now. Open Ollama, then run this script again."; return 1; }
    n=$(grep -c . "$TMP/models")
    if [ "$n" = 0 ]; then say "  Ollama has no model. Run \`ollama pull <model>\`, then run this script again."; return 1; fi
    say "  The models of Ollama:"; awk '{ printf "    %d. %s\n", NR, $0 }' "$TMP/models"
    printf '  The number of the model for %s (Enter: no model): ' "$model"
    read -r choice || choice=""
    case $choice in ''|*[!0-9]*) say "  No model."; return 1 ;; esac
    base=$(sed -n "${choice}p" "$TMP/models")
    [ -n "$base" ] || { say "  No model has number $choice."; return 1; }
    mkdir -p "$STATE"
    { printf 'FROM %s\nSYSTEM """' "$base"; cat "$TMP/text"; printf '"""\n'; } > "$STATE/Modelfile"
    ollama create "$model" -f "$STATE/Modelfile" >/dev/null || return 1
    say "  Ollama: the model $model, from $base."
    state_set "ollama:$model" "$(hash_of "$TMP/text")"
}

apply_manual() {
    local program=$1 src=$2 id=$3 steps=$4 size
    plain_text "$src" > "$TMP/text"
    pbcopy < "$TMP/text"
    size=$(wc -m < "$TMP/text" | tr -d ' ')
    say "  $program: the text ($size characters) is on the clipboard. Paste it in $program:"
    say "    $steps"
    [ "$id" = chatgpt ] && [ "$size" -gt 1500 ] && say "    ChatGPT Free and Go keep only 1,500 characters."
    printf '  Press Enter after you paste it. '; read -r _ || true; printf '\n'
    state_set "manual:$id" "$(hash_of "$TMP/text")"
}

apply_zip() {
    local program=$1 list=$2 id=$3 steps=$4 d
    mkdir -p "$STATE/zips/$id"
    while read -r d; do
        rm -f "$STATE/zips/$id/$(basename "$d").zip"
        (cd "$(dirname "$d")" && zip -qr "$STATE/zips/$id/$(basename "$d").zip" "$(basename "$d")")
    done < "$list"
    say "  $program: the skills are in $(show "$STATE/zips/$id"), one .zip for each skill. In $program:"
    say "    $steps"
    state_set "zip:$id" "$(while read -r d; do find "$d" -type f -exec cat {} +; done < "$list" | hash_of)"
}

hook_plan() {
    local gitdir hp
    gitdir=$(git -C "$HERE" rev-parse --absolute-git-dir 2>/dev/null) || return 1
    hp=$(git -C "$HERE" config core.hooksPath 2>/dev/null)
    if [ -n "$hp" ]; then
        say "  Git does not run .git/hooks/post-merge, because core.hooksPath is $hp. After each git pull, run $(show "$HERE")/install.sh."
        return 1
    fi
    HOOK="$gitdir/hooks/post-merge"
    case "$HERE$WITH" in *[\"\$\`\\]*) say "  The path of this folder has a quote, \$, \` or \\. The script does not write the hook."; return 1 ;; esac
    local w=""
    [ -n "$WITH" ] && w=" --with \"$WITH\""
    {
        printf '#!/bin/sh\n%s\n' "$MARK"
        printf 'if (exec </dev/tty) 2>/dev/null; then\n'
        printf '    COPILOT_PACK_FROM_HOOK=1 exec "%s/install.sh" --pulled%s </dev/tty\n' "$HERE" "$w"
        printf 'fi\n'
        printf 'echo "copilot-pack: to use the files of this pull, run %s/install.sh%s"\n' "$HERE" "${w//\"/}"
    } > "$TMP/hook"
    if [ -f "$HOOK" ] && ! grep -qxF "$MARK" "$HOOK"; then
        say "  keep    $(show "$HOOK") (a hook that the script did not write). After each git pull, run $(show "$HERE")/install.sh."
        return 1
    fi
    cmp -s "$TMP/hook" "$HOOK" && return 1
    return 0
}

main() {
    set -u -o pipefail
    ARGS=("$@")
    HERE=$(real_dir "$(dirname "$0")")
    STATE="$HOME/.copilot-pack"
    BACKUP="$STATE/backup/$(date +%Y-%m-%d-%H%M%S)"
    APPS_DIRS=${COPILOT_PACK_APPS:-/Applications:$HOME/Applications}
    local check=0 pulled=0 ans kind program src dst steps st n=0 failed=0 id
    WITH=""
    ONLY=""
    while [ $# -gt 0 ]; do
        case $1 in
            --check) check=1 ;;
            --with) [ $# -ge 2 ] || die "--with needs a folder"; WITH=$(real_dir "$2") || die "no folder $2"; shift ;;
            --only)
                [ $# -ge 2 ] || die "--only needs an item"
                case $2 in text|skills|agents|hook|settings|mcp) ONLY=$2 ;; *) die "unknown item $2: text, skills, agents, hook, settings or mcp" ;; esac
                shift ;;
            --pulled) pulled=1 ;;
            -h|--help) usage; return 0 ;;
            *) die "unknown option $1 (see --help)" ;;
        esac
        shift
    done
    check_os
    [ $check = 1 ] || [ $pulled = 1 ] || pull_then_run_again
    if [ "${COPILOT_PACK_FROM_HOOK:-}" = 1 ]; then
        say "The pull changed these files of $(show "$HERE"):"
        git -C "$HERE" diff --stat ORIG_HEAD HEAD -- . 2>/dev/null
    fi
    TMP=$(mktemp -d "${TMPDIR:-/tmp}/copilot-pack.XXXXXX")
    trap 'rm -rf "$TMP"' EXIT

    plan_actions > "$TMP/actions"
    if [ ! -s "$TMP/actions" ]; then say "The script found no AI program of programs.tsv on this Mac."; return 0; fi
    say "The plan (new, update, add: the script changes it. same: no change. keep: the script does not change it):"
    : > "$TMP/todo"
    while IFS=$'\t' read -r kind program src dst steps <&3; do
        id=$dst
        st=$(status_of "$kind" "$src" "$dst" "$id")
        case $kind in
            ollama) say "  $(printf '%-7s' "$st") Ollama model $dst ($program)" ;;
            manual|zip) say "  $(printf '%-7s' "$st") $program, $( [ "$kind" = zip ] && echo skills || echo text), a manual step" ;;
            *) say "  $(printf '%-7s' "$st") $(show "$dst") ($program)" ;;
        esac
        case $st in
            keep) say "          The script did not write it, thus it stays." ;;
            broken) say "          The copilot-pack lines in it are not complete. The script does not change it." ;;
            unreadable) say "          The script cannot read it as JSON. Add the settings of $(show "$src") by hand." ;;
            no-command) say "          The command ollama is not in PATH." ;;
            not-running) say "          Ollama does not run. Open Ollama, then run this script again." ;;
            no-model) say "          Ollama has no model. Run \`ollama pull <model>\`, then run this script again." ;;
        esac
        case $dst in "${CODEX_HOME:-$HOME/.codex}/AGENTS.md")
            [ -s "${dst%AGENTS.md}AGENTS.override.md" ] && say "          Codex reads $(show "${dst%AGENTS.md}AGENTS.override.md"), not this file. The script does not change it." ;;
        esac
        [ "$kind" = merge ] && [ "$st" != unreadable ] && merge_differs "$src" "$dst"
        case $st in same|keep|broken|unreadable|no-command|not-running|no-model) ;; *) printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$st" "$kind" "$program" "$src" "$dst" "$steps" >> "$TMP/todo"; n=$((n + 1)) ;; esac
    done 3< "$TMP/actions"
    if [ -z "$ONLY" ] && hook_plan; then
        say "  new     $(show "$HOOK") (after a git pull in a terminal, it runs this script)"
        [ $check = 1 ] || { n=$((n + 1)); echo hook >> "$TMP/todo"; }
    fi
    if [ $check = 1 ]; then say "--check: the script changed nothing."; return 0; fi
    if [ $n = 0 ]; then say "Nothing to change."; return 0; fi

    printf 'Apply these %d changes? [y/N] ' "$n"
    read -r ans || ans=""
    case $ans in y|Y|yes|Yes|YES) ;; *) say "No change."; return 0 ;; esac

    while IFS=$'\t' read -r st kind program src dst steps <&3; do
        case $st in hook) cp "$TMP/hook" "$HOOK" && chmod +x "$HOOK" && say "  wrote   $(show "$HOOK")"; continue ;; esac
        case $kind in
            link) apply_link "$src" "$dst" "$st" && say "  linked  $(show "$dst")" ;;
            block) apply_block "$src" "$dst" && say "  wrote   $(show "$dst")" ;;
            merge)
                if apply_merge "$src" "$dst"; then say "  merged  $(show "$dst")"
                else failed=1; say "  The script could not add the settings to $(show "$dst"). It put back the file. Add the settings of $(show "$src") by hand."; fi ;;
            ollama) apply_ollama "$src" "$dst" || failed=1 ;;
            manual) apply_manual "$program" "$src" "$dst" "$steps" ;;
            zip) apply_zip "$program" "$src" "$dst" "$steps" ;;
        esac
    done 3< "$TMP/todo"
    [ -d "$BACKUP" ] && say "The backup of the changed files is in $(show "$BACKUP")."
    [ -n "$ONLY" ] || say "For a project: open it, and give the first prompt of $(show "$HERE")/PROMPT.md to the agent."
    return $failed
}

main "$@"; exit $?
