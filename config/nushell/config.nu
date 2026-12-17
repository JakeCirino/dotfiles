source ~/.config/nushell/scripts/globals.nu

$env.EDITOR = "nvim"
$env.MANPAGER = "nvim +Man!"
$env.RIPGREP_CONFIG_PATH = $env.HOME | path join .config ripgrep config
$env.JUST_COMMAND_COLOR = "blue"
$env.SYSTEMD_PAGER = ''
# F - Quit if the contents fit on a single screen,
# R - Output ANSI color escape sequences in raw form
# X - Don't send initialization strings to terminal
$env.LESS = "FRX"
# Make less show nerd font characters
$env.LESSUTFCHARDEF = "23fb-23fe:p,2665:p,26a1:p,2b58:p,e000-e00a:p,e0a0-e0a2:p,e0a3:p,e0b0-e0b3:p,e0b4-e0c8:p,e0ca:p,e0cc-e0d4:p,e200-e2a9:p,e300-e3e3:p,e5fa-e6a6:p,e700-e7c5:p,ea60-ebeb:p,f000-f2e0:p,f300-f32f:p,f400-f532:p,f500-fd46:p,f0001-f1af0:p"
$env.FZF_DEFAULT_OPTS = [
  "--layout=reverse --height=~100% --ansi --preview-window=border-left --info=inline"
  "--bind=tab:accept"
  "--color=16"
] | str join " "

if ($"($env.HOME)/.env" | path exists) {
  open $"($env.HOME)/.env" | from toml | load-env
}

alias gs = git status -uall

neofetch
