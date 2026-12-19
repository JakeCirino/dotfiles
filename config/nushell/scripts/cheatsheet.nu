# Terminal cheatsheet: kitty keys, Nushell shortcuts, tools and aliases.
#
#   keys              full cheatsheet in a pager
#   keys split        only rows mentioning "split"
#   Ctrl+Shift+/      (in kitty) opens it as an overlay
#
# kitty and Nushell keys are written out by hand below: keep them in step with
# config/kitty/kitty.conf and config/nushell/autoload/config-keybindings.nu.
# Aliases are read live from the autoload files, so they never go stale.

const AUTOLOAD = ($nu.default-config-dir | path join autoload)
const COL_WIDTH = 50
const GAP = "  "

# ---------------------------------------------------------------------------
# Hand-written sections
# ---------------------------------------------------------------------------

const KITTY = [
  {title: "Tabs", rows: [
    ["Mod T", "new tab (same folder)"]
    ["Mod N", "new tab running nvim"]
    ["Mod Y", "new tab running yazi"]
    ["Mod F", "new tab running spf"]
    ["Mod [  Mod ]", "previous / next tab"]
    ["Ctrl Tab", "next tab  (also Ctrl PgDn)"]
    ["Ctrl Shift Tab", "previous tab  (also Ctrl PgUp)"]
    ["Mod W", "close split / tab"]
  ]}
  {title: "Splits", rows: [
    ["Mod \\", "split side by side"]
    ["Mod -", "split top / bottom"]
    ["Mod H J K L", "focus left / down / up / right"]
    ["Mod ← ↓ ↑ →", "move the current split"]
    ["Mod =", "rotate the layout"]
  ]}
  {title: "Scrolling", rows: [
    ["Shift ↑ ↓", "scroll a line"]
    ["Shift PgUp PgDn", "scroll a page"]
    ["Mod Z  Mod X", "jump to prev / next prompt"]
    ["Mod .", "open scrollback in nvim"]
  ]}
  {title: "Clipboard & misc", rows: [
    ["Mod C", "copy selection"]
    ["Mod V", "paste"]
    ["Mod O", "pick a URL on screen to open"]
    ["Mod /", "this cheatsheet"]
    ["Mod ,", "edit kitty.conf"]
    ["Mod F1", "kitty manual"]
  ]}
]

const NUSHELL = [
  {title: "Finding things", rows: [
    ["Ctrl R", "fuzzy search command history"]
    ["Ctrl T", "fuzzy pick a file, insert path"]
    ["Alt C", "fuzzy pick a folder, insert path"]
    ["Alt G", "fuzzy search inside files"]
    ["Tab", "completion menu"]
  ]}
  {title: "Editing the line", rows: [
    ["Ctrl H", "delete previous word"]
    ["Ctrl K  Ctrl J", "up / down in menus and history"]
    ["Ctrl Q", "wrap the whole line in quotes"]
    ["Alt E", "open what you typed in nvim"]
    ["Ctrl L", "clear the screen"]
    ["Ctrl C", "cancel line / running command"]
    ["Ctrl D", "exit the shell"]
  ]}
  {title: "Clipboard", rows: [
    ["Ctrl Insert", "copy"]
    ["Shift Delete", "cut"]
    ["Shift Insert", "paste"]
  ]}
]

const TOOLS = [
  {title: "Moving around", rows: [
    ["z <words>", "jump to a folder you've visited"]
    ["zi", "pick a visited folder from a list"]
    ["mcd <dir>", "make a folder and cd into it"]
    ["y", "yazi file manager, cd on quit"]
    ["f", "spf file manager"]
    ["br", "broot tree browser"]
    ["tree", "folder tree (broot)"]
  ]}
  {title: "Apps", rows: [
    ["n <file>", "nvim"]
    ["lg", "lazygit (git in a TUI)"]
    ["keys [word]", "this cheatsheet (filterable)"]
    ["nv", "tidy view of environment vars"]
  ]}
  {title: "GitHub", rows: [
    ["gh-clone <words>", "search GitHub, clone a repo"]
    ["gh-fork <words>", "search GitHub, fork a repo"]
  ]}
]

# A short list to learn first; the full set is under "Git aliases".
const GIT_ESSENTIALS = [
  ["gst", "status"]
  ["gaa", "stage everything"]
  ["gapa", "stage piece by piece"]
  ["gcmsg \"msg\"", "commit with a message"]
  ["gc!", "amend the last commit"]
  ["gundo", "undo last commit, keep changes"]
  ["gp", "push"]
  ["gpl", "pull"]
  ["gsw <branch>", "switch branch"]
  ["gswc <branch>", "create + switch branch"]
  ["glog", "compact history graph"]
  ["gd", "diff unstaged changes"]
  ["gds", "diff staged changes"]
  ["gsta  gstp", "stash / pop stash"]
]

# Plain-English descriptions for aliases whose expansion is hard to read.
const READABLE = {
  glod: "graph log with author and date", glods: "graph log, short dates"
  glol: "graph log, relative dates", glola: "graph log, all branches"
  glols: "graph log with file stats", groh: "reset --hard to origin/<this branch>"
  gpodc: "delete this branch on origin", gpsup: "push, set upstream for this branch"
  gbmc: "rename this branch", gdct: "name of the latest tag", grt: "cd to the repo root"
  gstu: "stash push --include-untracked"
  nc: "view piped text in nvim with colors", lsd: "lsd with icons, git status, dirs first"
}

# Git functions defined with `def` rather than `alias`.
const GIT_DEFS = [
  ["gupdate", "fetch --all --prune, pull --all", "Sync"]
  ["gpoat", "push all branches and tags", "Sync"]
  ["gtv", "list tags, sorted", "Tags"]
]

# git subcommand -> group title
const GIT_GROUPS = {
  add: "Staging", apply: "Staging", rm: "Staging", "update-index": "Staging"
  commit: "Committing"
  branch: "Branches", checkout: "Branches", switch: "Branches"
  diff: "Diff & show", "diff-tree": "Diff & show", show: "Diff & show", describe: "Diff & show", blame: "Diff & show"
  status: "Status"
  log: "History", shortlog: "History"
  fetch: "Sync", pull: "Sync", push: "Sync", clone: "Sync"
  merge: "Merge & rebase", mergetool: "Merge & rebase", rebase: "Merge & rebase", "cherry-pick": "Merge & rebase", revert: "Merge & rebase"
  reset: "Undo", restore: "Undo", clean: "Undo"
  stash: "Stash"
  remote: "Remotes"
  bisect: "Bisect"
  tag: "Tags"
  worktree: "Worktrees & submodules", submodule: "Worktrees & submodules"
  am: "Patches", config: "Misc", help: "Misc"
}
const GIT_ORDER = [Status Staging Committing Undo Branches Sync History "Diff & show" Stash "Merge & rebase" Remotes Tags "Worktrees & submodules" Bisect Patches Misc]

# first command word -> group title for non-git aliases
const CMD_GROUPS = {
  systemctl: "Services (systemctl)", journalctl: "Logs (journalctl)"
  yay: "Packages (yay)", lsd: "Listing files", bat: "Viewing files", mdfried: "Viewing files"
  just: "Just", sudo: "Sudo"
}

# ---------------------------------------------------------------------------
# Parsing
# ---------------------------------------------------------------------------

def parse-aliases [file: string] {
  let path = $AUTOLOAD | path join $file
  if not ($path | path exists) { return [] }
  open --raw $path
  | lines
  | parse --regex '^\s*export alias (?<name>\S+) = (?<expansion>.+)$'
  | update expansion { str replace --regex '^\^' '' }
}

def git-rows [] {
  let aliases = parse-aliases config-git-aliases.nu
  let names = $aliases | get name
  let by_name = $aliases | reduce --fold {} {|a, acc| $acc | insert $a.name $a.expansion }

  let rows = $aliases | each {|a|
    let words = $a.expansion | split row " "
    # an alias of another alias (gstu = gsta ...) joins that alias's group
    let words = if $words.0 in $names { ($by_name | get $words.0 | split row " ") ++ ($words | skip 1) } else { $words }
    let sub = $words | get -o 1 | default ""
    let short = $a.expansion | str replace --regex '^git ' ''
    {name: $a.name, desc: ($READABLE | get -o $a.name | default $short), group: ($GIT_GROUPS | get -o $sub | default "Misc")}
  }
  $rows ++ ($GIT_DEFS | each {|d| {name: $d.0, desc: $d.1, group: $d.2} })
}

def other-alias-rows [] {
  parse-aliases config-aliases.nu
  | each {|a|
    let words = $a.expansion | split row " "
    let cmd = if $words.0 == "sudo" and ($words | length) > 1 { $words.1 } else { $words.0 }
    let group = $CMD_GROUPS | get -o $cmd | default "Shortcuts"
    {name: $a.name, desc: ($READABLE | get -o $a.name | default $a.expansion), group: $group}
  }
}

def to-sections [rows: list, order: list] {
  let groups = $rows | group-by group
  let titles = ($order | where {|t| $t in $groups }) ++ ($groups | columns | where {|t| $t not-in $order } | sort)
  $titles | each {|t| {title: $t, rows: ($groups | get $t | each {|r| [$r.name, $r.desc] })} }
}

# ---------------------------------------------------------------------------
# Rendering
# ---------------------------------------------------------------------------

def vlen [s: string] { $s | ansi strip | str length --grapheme-clusters }

def pad [s: string, width: int] {
  let n = $width - (vlen $s)
  if $n > 0 { $s + ('' | fill -c ' ' -w $n) } else { $s }
}

def clip [s: string, width: int] {
  if ($s | str length --grapheme-clusters) <= $width { $s } else {
    ($s | str substring --grapheme-clusters 0..($width - 2)) + "…"
  }
}

# One rounded box, exactly $width cells wide.
def box [section: record, width: int, key_color: string] {
  let border = ansi dark_gray
  let reset = ansi reset
  let inner = $width - 4
  let key_w = [($section.rows | each {|r| vlen $r.0 } | math max), 18] | math min
  let title = $" (ansi cyan_bold)($section.title)(ansi reset) "
  let top_fill = '' | fill -c '─' -w ($width - 3 - (vlen $title))
  let top = $"($border)╭─($reset)($title)($border)($top_fill)╮($reset)"
  let bottom = $"($border)╰('' | fill -c '─' -w ($width - 2))╯($reset)"
  let body = $section.rows | each {|r|
    let key = clip $r.0 $key_w
    let desc = clip $r.1 ($inner - $key_w - 2)
    let line = $"($key_color)(pad $key $key_w)($reset)  ($desc)"
    $"($border)│($reset) (pad $line $inner) ($border)│($reset)"
  }
  [$top ...$body $bottom]
}

# Pack boxes into columns (shortest column first), then join row by row.
def grid [boxes: list, cols: int, width: int] {
  let columns = $boxes | reduce --fold (0..<$cols | each { [] }) {|b, acc|
    let heights = $acc | each { length }
    let target = $heights | enumerate | sort-by item | first | get index
    $acc | update $target {|c| $c ++ $b }
  }
  let height = $columns | each { length } | math max
  let blank = '' | fill -c ' ' -w $width
  0..<$height | each {|i|
    $columns | each {|c| $c | get -o $i | default $blank } | str join $GAP | str trim --right
  }
}

def heading [text: string, color: string, width: int] {
  let label = $" ($text) "
  let rule = '' | fill -c '━' -w ([($width - (vlen $label) - 2), 4] | math max)
  ["", $"(ansi $color)━━(ansi reset)(ansi {fg: default, attr: b})($label)(ansi reset)(ansi $color)($rule)(ansi reset)", ""]
}

def term-width [] {
  let size = term size
  if $size.columns > 0 { return $size.columns }
  let stty = do -i { ^stty -F /dev/tty size e> /dev/null } | default "" | str trim | split row " "
  if ($stty | length) == 2 { $stty.1 | into int } else { 120 }
}

# ---------------------------------------------------------------------------
# Entry point
# ---------------------------------------------------------------------------

# Print the cheatsheet. Optional words filter rows (case-insensitive, all must match).
export def main [
  ...filter: string  # only show rows containing all these words
] {
  let width = term-width
  let cols = [([1, (($width + ($GAP | str length)) // ($COL_WIDTH + ($GAP | str length)))] | math max), 4] | math min

  let parts = [
    {name: "KITTY", note: "Mod = Ctrl+Shift", color: blue, key: (ansi yellow_bold), sections: $KITTY}
    {name: "NUSHELL KEYS", note: "while typing a command", color: purple, key: (ansi yellow_bold), sections: $NUSHELL}
    {name: "COMMANDS", note: "type these at the prompt", color: green, key: (ansi green_bold), sections: ($TOOLS ++ [{title: "Git: learn these first", rows: $GIT_ESSENTIALS}])}
    {name: "SHELL ALIASES", note: "from config-aliases.nu", color: green, key: (ansi green_bold), sections: (to-sections (other-alias-rows) [Shortcuts "Viewing files" "Listing files" "Packages (yay)" "Services (systemctl)" "Logs (journalctl)" Just Sudo])}
    {name: "GIT ALIASES", note: "from config-git-aliases.nu", color: red, key: (ansi green_bold), sections: (to-sections (git-rows) $GIT_ORDER)}
  ]

  let words = $filter | each { str lowercase }
  let matches = {|row| let text = ($row | str join " " | str lowercase); $words | all {|w| $text | str contains $w } }

  let title = $"(ansi {fg: default, attr: b})Terminal cheatsheet(ansi reset)"
  let hint = if ($words | is-empty) {
    $"(ansi dark_gray)q quit · / search · n next match · keys <word> to filter(ansi reset)"
  } else {
    $"(ansi dark_gray)filtered by: ($filter | str join ' ')(ansi reset)"
  }

  let out = $parts | each {|p|
    let sections = $p.sections
    | each {|s| $s | update rows { where {|r| do $matches $r } } }
    | where {|s| $s.rows | is-not-empty }
    if ($sections | is-empty) { [] } else {
      let boxes = $sections | each {|s| box $s $COL_WIDTH $p.key }
      (heading $"($p.name)  (ansi reset)(ansi dark_gray)($p.note)" $p.color ($width - 1)) ++ (grid $boxes $cols $COL_WIDTH)
    }
  } | flatten

  if ($out | is-empty) {
    $"($title)\n($hint)\n\nNo matches."
  } else {
    [$title $hint ...$out ""] | str join "\n"
  }
}
