# Creates a new directory and cds to it.
export def --env mcd [
  dir: string # The directory to create
] {
  mkdir $dir
  cd $dir
}

# Searches for a GitHub repo and clones it.
export def --wrapped gh-clone [
  ...query: string
] {
  let results = do -c { ^gh search repos ...$query --json fullName,description }

  let repo = $results
  | from json
  | select fullName description
  | insert name { $"($in.fullName | fill -w 50) ($in.description)" }
  | input list --fuzzy -d name
  | get -o fullName

  if $repo == null {
    return
  }

  if ($repo | is-empty) {
    error make { msg: "No repos found" }
  }

  ^gh repo clone $repo
}

# Searches for a GitHub repo and forks it.
export def --wrapped gh-fork [
  ...query: string
] {
  let results = do -c { ^gh search repos ...$query --json fullName,description }

  let repo = $results
  | from json
  | select fullName description
  | insert name { $"($in.fullName | fill -w 50) ($in.description)" }
  | input list --fuzzy -d name
  | get -o fullName

  if $repo == null {
    return
  }

  if ($repo | is-empty) {
    error make { msg: "No repos found" }
  }

  ^gh repo fork $repo
}

# Gets a less cluttered $env.
export def nv [] {
  $env | reject -o config LS_COLORS ENV_CONVERSIONS PROMPT_COMMAND PROMPT_COMMAND_RIGHT PROMPT_INDICATOR PROMPT_MULTILINE_INDICATOR
}

# Shows the terminal cheatsheet. Add words to filter it, e.g. `keys split`.
export def keys [
  ...filter: string # only show rows containing all these words
] {
  use ../scripts/cheatsheet.nu
  cheatsheet ...$filter | ^less -R
}
