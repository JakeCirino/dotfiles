#!/usr/bin/env python3
"""Pick kitty colours and visual style with a live preview.

Run it from any terminal:  ~/.config/kitty/theme-picker.py

It opens a separate kitty "preview" window and shows fzf menus where you ran
it. Moving the highlight in a menu applies that choice to the preview window
immediately; Enter keeps it, Esc goes back to what you had. "Save" writes
theme.conf next to this script (kitty.conf includes it); nothing touches your
real config until then.

Colour themes come from kitty's own theme collection, the same one
`kitten themes` uses. Needs: kitty, fzf.
"""

import json
import os
import shlex
import shutil
import signal
import subprocess
import sys
import tempfile
import time
import zipfile

SELF = os.path.realpath(__file__)
HERE = os.path.dirname(SELF)
REPO = os.path.dirname(os.path.dirname(HERE))
KITTY_CONF = os.path.join(HERE, 'kitty.conf')
THEME_CONF = os.path.join(HERE, 'theme.conf')
CACHE = os.environ.get('XDG_CACHE_HOME') or os.path.expanduser('~/.cache')
THEMES_ZIP = os.path.join(CACHE, 'kitty', 'kitty-themes.zip')
ZIP_ROOT = 'kitty-themes-master/'
STATE_MARK = '# picker-state: '
PY = sys.executable or 'python3'

# Options the style menus own: a colour theme may not set these.
THEME_SKIP = {
    'url_style', 'active_tab_font_style', 'inactive_tab_font_style',
    'tab_separator', 'background_opacity', 'dynamic_background_opacity',
}

# key -> (menu title, [(choice id, label, kitty options)]). First choice is the
# kitty default and sets nothing.
STYLE = {
    'tabs': ('Tab bar', [
        ('default', 'fade  (kitty default)', {}),
        ('slant', 'slant', {'tab_bar_style': 'slant'}),
        ('separator', 'separator', {'tab_bar_style': 'separator'}),
        ('powerline-angled', 'powerline, angled',
         {'tab_bar_style': 'powerline', 'tab_powerline_style': 'angled'}),
        ('powerline-slanted', 'powerline, slanted',
         {'tab_bar_style': 'powerline', 'tab_powerline_style': 'slanted'}),
        ('powerline-round', 'powerline, round',
         {'tab_bar_style': 'powerline', 'tab_powerline_style': 'round'}),
        ('hidden', 'hidden', {'tab_bar_style': 'hidden'}),
    ]),
    'active_tab': ('Active tab text', [
        ('default', 'bold italic  (kitty default)', {}),
        ('bold', 'bold', {'active_tab_font_style': 'bold'}),
        ('italic', 'italic', {'active_tab_font_style': 'italic'}),
        ('normal', 'normal', {'active_tab_font_style': 'normal'}),
    ]),
    'cursor': ('Cursor shape', [
        ('default', 'block  (kitty default)', {}),
        ('beam', 'beam', {'cursor_shape': 'beam'}),
        ('underline', 'underline', {'cursor_shape': 'underline'}),
    ]),
    'trail': ('Cursor trail', [
        ('default', 'off  (kitty default)', {}),
        ('on', 'on', {'cursor_trail': '1'}),
    ]),
    'padding': ('Window padding', [('default', '0  (kitty default)', {})] + [
        (str(n), f'{n} pt', {'window_padding_width': str(n)})
        for n in (2, 4, 6, 8, 12)
    ]),
    'borders': ('Split borders', [
        ('default', 'minimal  (kitty default)', {}),
        ('full', 'full, 1 pt',
         {'draw_minimal_borders': 'no', 'window_border_width': '1pt'}),
        ('thick', 'full, 2 pt',
         {'draw_minimal_borders': 'no', 'window_border_width': '2pt'}),
    ]),
    'url': ('Link underline', [
        ('default', 'curly  (kitty default)', {}),
        *[(s, s, {'url_style': s})
          for s in ('straight', 'double', 'dotted', 'dashed', 'none')],
    ]),
}

MENU = ['theme', 'font_family', 'font_size', 'tabs', 'active_tab', 'cursor',
        'trail', 'padding', 'borders', 'url']
TITLES = {'theme': 'Colour theme', 'font_family': 'Font',
          'font_size': 'Font size', **{k: v[0] for k, v in STYLE.items()}}
DEFAULT_STATE = {k: '' for k in MENU}


# --- work dir (shared with the subcommands fzf and kitty run) ---------------

def work(name):
    return os.path.join(os.environ['THEME_PICKER_WORK'], name)


def read_state():
    with open(work('state.json')) as f:
        return json.load(f)


def write_state(state):
    with open(work('state.json'), 'w') as f:
        json.dump(state, f)


# --- themes -------------------------------------------------------------------

def ensure_themes():
    if not os.path.exists(THEMES_ZIP):
        print('Downloading the kitty theme collection…')
        subprocess.run(['kitten', 'themes', '--dump-theme', 'Default'],
                       stdout=subprocess.DEVNULL)
    if not os.path.exists(THEMES_ZIP):
        sys.exit(f'Could not find {THEMES_ZIP}; try running `kitten themes` once.')


def theme_index():
    with zipfile.ZipFile(THEMES_ZIP) as z:
        meta = json.loads(z.read(ZIP_ROOT + 'themes.json'))
    out = []
    for t in meta:
        stem = os.path.splitext(os.path.basename(t['file']))[0]
        out.append((stem, t['name'], bool(t.get('is_dark'))))
    return sorted(out, key=lambda t: t[1].casefold())


def theme_text(theme_id):
    with zipfile.ZipFile(THEMES_ZIP) as z:
        return z.read(f'{ZIP_ROOT}themes/{theme_id}.conf').decode('utf-8', 'replace')


def theme_settings(theme_id):
    """(metadata dict, [(key, value)]) for a theme file."""
    meta, settings = {}, []
    for line in theme_text(theme_id).splitlines():
        line = line.strip()
        if line.startswith('## ') and ':' in line:
            k, v = line[3:].split(':', 1)
            meta[k.strip()] = v.strip()
        elif line and not line.startswith('#'):
            parts = line.split(None, 1)
            if len(parts) == 2 and parts[0] not in THEME_SKIP:
                settings.append((parts[0], parts[1]))
    return meta, settings


def theme_name(theme_id):
    if not theme_id:
        return 'kitty default colours'
    return theme_settings(theme_id)[0].get('name', theme_id)


# --- fonts --------------------------------------------------------------------

def mono_fonts():
    try:
        out = subprocess.run(['fc-list', ':spacing=mono', 'family'],
                             capture_output=True, text=True).stdout
    except FileNotFoundError:
        return []
    return sorted({l.split(',')[0].strip() for l in out.splitlines() if l.strip()},
                  key=str.casefold)


# --- building config ------------------------------------------------------------

def choices(key):
    """[(id, label)] for a menu."""
    if key == 'theme':
        return [('', 'kitty default colours')] + [
            (tid, f'{name}  \x1b[2m{"dark" if dark else "light"}\x1b[0m')
            for tid, name, dark in theme_index()]
    if key == 'font_family':
        return [('', 'kitty default  (monospace)')] + [(f, f) for f in mono_fonts()]
    if key == 'font_size':
        sizes = [f'{s / 2:g}' for s in range(16, 33)]
        return [('', '11  (kitty default)')] + [(s, s) for s in sizes if s != '11']
    return [(cid, label) for cid, label, _ in STYLE[key][1]]


def label(key, value):
    if key == 'theme':
        return theme_name(value)
    for cid, lab in choices(key):
        if cid == (value or ('default' if key in STYLE else '')):
            return lab
    return value


def style_options(state):
    opts = {}
    if state.get('font_family'):
        opts['font_family'] = state['font_family']
    if state.get('font_size'):
        opts['font_size'] = state['font_size']
    for key, (_, items) in STYLE.items():
        for cid, _, o in items:
            if cid == (state.get(key) or 'default'):
                opts.update(o)
    return opts


def build_conf(state):
    lines = ['# Style']
    for k, v in style_options(state).items():
        lines.append(f'{k:<23} {v}')
    if state.get('theme'):
        meta, settings = theme_settings(state['theme'])
        lines += ['', f'# Colours: {meta.get("name", state["theme"])}'
                  + (f' by {meta["author"]}' if meta.get('author') else '')
                  + ' (kitty-themes)']
        lines += [f'{k:<23} {v}' for k, v in settings]
    return '\n'.join(lines) + '\n'


def load_saved_state():
    state = dict(DEFAULT_STATE)
    try:
        with open(THEME_CONF) as f:
            for line in f:
                if line.startswith(STATE_MARK):
                    state.update(json.loads(line[len(STATE_MARK):]))
                    break
    except (OSError, ValueError):
        pass
    return state


def save(state):
    body = build_conf(state)
    header = (
        '# kitty appearance: fonts, colours and visual style.\n'
        '# Written by theme-picker.py; re-running it overwrites this file.\n'
        f'{STATE_MARK}{json.dumps(state)}\n\n'
    )
    with open(THEME_CONF, 'w') as f:
        f.write(header + body)


# --- talking to the preview window -------------------------------------------

def apply(state):
    with open(work('preview.conf'), 'w') as f:
        f.write(build_conf(state))
    return subprocess.run(
        ['kitten', '@', '--to', 'unix:' + work('sock'), 'load-config',
         work('base.conf'), work('preview.conf')],
        capture_output=True, text=True)


def launch_preview():
    q = shlex.quote
    session = f"""\
new_tab preview
layout splits
launch --title demo {q(PY)} {q(SELF)} _demo
focus
launch --location=vsplit --title files {q(PY)} {q(SELF)} _files
new_tab second tab
launch
new_tab third tab
launch
"""
    with open(work('session.conf'), 'w') as f:
        f.write(session)
    log = open(work('kitty.log'), 'w')
    proc = subprocess.Popen(
        ['kitty', '--config', work('base.conf'), '--config', work('preview.conf'),
         '-o', 'allow_remote_control=socket-only',
         '-o', 'remember_window_size=no',
         '-o', 'initial_window_width=120c', '-o', 'initial_window_height=36c',
         '--listen-on', 'unix:' + work('sock'),
         '--class', 'kitty-theme-preview', '--session', work('session.conf')],
        stdin=subprocess.DEVNULL, stdout=log, stderr=log, start_new_session=True,
        cwd=REPO)
    for _ in range(100):
        if os.path.exists(work('sock')) or proc.poll() is not None:
            break
        time.sleep(0.1)
    if not os.path.exists(work('sock')):
        proc.terminate()
        sys.exit(f'The preview window did not start; see {work("kitty.log")}')
    return proc


# --- fzf ------------------------------------------------------------------------

def fzf(rows, header, live_key=None, preview=None, current=None):
    """Return the chosen id, or None on Esc."""
    pos = next((i for i, (cid, _) in enumerate(rows) if cid == current), 0) + 1
    args = ['fzf', '--ansi', '--delimiter=\t', '--with-nth=2..',
            '--layout=reverse', '--cycle', '--info=inline-right',
            '--with-shell=sh -c', '--header', header,
            '--bind', f'load:pos({pos})']
    if live_key:
        args += ['--bind', f'focus:execute-silent({shlex.quote(PY)} '
                 f'{shlex.quote(SELF)} _apply {live_key} {{1}})']
    if preview:
        args += ['--preview', preview, '--preview-window', 'right,50%,wrap']
    inp = ''.join(f'{cid}\t{lab}\n' for cid, lab in rows)
    r = subprocess.run(args, input=inp, stdout=subprocess.PIPE, text=True)
    if r.returncode != 0:
        return None
    return r.stdout.rstrip('\n').split('\t', 1)[0]


def pick(key, state):
    preview = None
    if key == 'theme':
        preview = f'{shlex.quote(PY)} {shlex.quote(SELF)} _swatch {{1}}'
    title = TITLES[key]
    header = f'{title}: the preview window follows the highlight · Enter keep · Esc cancel'
    current = state.get(key) or ('default' if key in STYLE else '')
    return fzf(choices(key), header, live_key=key, preview=preview, current=current)


def main():
    for cmd in ('kitty', 'kitten', 'fzf'):
        if not shutil.which(cmd):
            sys.exit(f'theme-picker needs `{cmd}` on PATH.')
    ensure_themes()

    tmp = tempfile.mkdtemp(prefix='kitty-theme-picker-',
                           dir=os.environ.get('XDG_RUNTIME_DIR'))
    os.environ['THEME_PICKER_WORK'] = tmp
    # The preview uses your kitty.conf without the saved theme, so what you see
    # is exactly what would be saved.
    with open(KITTY_CONF) as src, open(work('base.conf'), 'w') as dst:
        dst.writelines(l for l in src if l.split() != ['include', 'theme.conf'])

    saved = load_saved_state()
    state = dict(saved)
    write_state(state)
    with open(work('preview.conf'), 'w') as f:
        f.write(build_conf(state))
    proc = launch_preview()
    last = MENU[0]
    try:
        while True:
            if proc.poll() is not None:
                print('Preview window was closed; reopening it.')
                proc = launch_preview()
            rows = [(k, f'{TITLES[k]:<16} {label(k, state.get(k, ""))}') for k in MENU]
            changed = state != saved
            rows += [('save', '\x1b[32m✔ Save to theme.conf and quit\x1b[0m'),
                     ('quit', '\x1b[31m✘ Quit without saving\x1b[0m'
                      + (' (discard changes)' if changed else ''))]
            choice = fzf(rows, 'kitty theme picker · Enter opens a menu', current=last)
            if choice in (None, 'quit'):
                if changed and choice is None:
                    sure = fzf([('back', 'Back to the menu'),
                                ('quit', 'Quit and discard changes')],
                               'You have unsaved changes')
                    if sure != 'quit':
                        continue
                print('Nothing saved.')
                return
            if choice == 'save':
                save(state)
                print(f'Saved {THEME_CONF}')
                print('Reload open kitty windows with:  kill -USR1 <kitty pid>  '
                      '(or restart kitty)')
                return
            last = choice
            result = pick(choice, state)
            if result is not None:
                state[choice] = '' if result == 'default' else result
                write_state(state)
            r = apply(state)  # also reverts the preview after Esc
            if r.returncode != 0:
                print(r.stderr.strip() or r.stdout.strip(), file=sys.stderr)
    finally:
        if proc.poll() is None:
            proc.terminate()
        shutil.rmtree(tmp, ignore_errors=True)


# --- subcommands run by fzf and inside the preview window ---------------------

def cmd_apply(key, value):
    state = read_state()
    state[key] = '' if value == 'default' else value
    apply(state)


def rgb(h):
    h = h.lstrip('#')
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) if len(h) == 6 else None


def cmd_swatch(theme_id):
    if not theme_id:
        print("kitty's built-in colours.")
        return
    meta, settings = theme_settings(theme_id)
    s = dict(settings)
    print(f'\x1b[1m{meta.get("name", theme_id)}\x1b[0m')
    for k in ('author', 'license', 'blurb'):
        if meta.get(k):
            print(f'\x1b[2m{k}: {meta[k]}\x1b[0m')
    print()
    bg, fg = rgb(s.get('background', '#000000')), rgb(s.get('foreground', '#ffffff'))
    on_bg = '\x1b[48;2;%d;%d;%dm' % bg if bg else ''
    def fgc(c):
        c = rgb(c) if c else None
        return '\x1b[38;2;%d;%d;%dm' % c if c else ''
    words = ['black', 'red', 'green', 'yellow', 'blue', 'magenta', 'cyan', 'white']
    for base in (0, 8):
        line = on_bg + fgc(s.get('foreground')) + ' '
        for i, w in enumerate(words):
            line += fgc(s.get(f'color{base + i}')) + w + ' '
        print(line + '\x1b[0m')
        blocks = ''
        for i in range(8):
            c = rgb(s.get(f'color{base + i}', ''))
            blocks += ('\x1b[48;2;%d;%d;%dm' % c if c else '') + '      \x1b[0m'
        print(blocks)
    print(on_bg + fgc(s.get('foreground')) + ' foreground on background  '
          + '\x1b[0m')
    sel_bg, sel_fg = s.get('selection_background'), s.get('selection_foreground')
    if sel_bg:
        c = rgb(sel_bg)
        print(('\x1b[48;2;%d;%d;%dm' % c if c else '') + fgc(sel_fg)
              + ' selected text  \x1b[0m')


def exec_shell():
    for sh in ('nu', os.environ.get('SHELL'), 'sh'):
        if sh and shutil.which(sh):
            os.execvp(sh, [sh, '-i'])


def cmd_demo():
    e = lambda c: f'\x1b[{c}m'
    r = e(0)
    print(f'{e(1)}Text{r}  normal {e(1)}bold{r} {e(2)}dim{r} {e(3)}italic{r} '
          f'{e(4)}underline{r} {e("4:3")}curly{r} {e(7)}reverse{r} {e(9)}strike{r}')
    print()
    names = ['black', 'red', 'green', 'yellow', 'blue', 'magenta', 'cyan', 'white']
    for base, label_ in ((0, 'normal'), (8, 'bright')):
        print(f'{e(1)}Palette, {label_}{r}')
        print(''.join(f'\x1b[48;5;{base + i}m      {r}' for i in range(8)))
        print(''.join(f'\x1b[38;5;{base + i}m{n[:5]:<6}{r}' for i, n in enumerate(names)))
    print()
    print(f'{e(1)}Code{r}')
    print(f'{e(35)}def{r} {e(34)}greet{r}(name: {e(33)}str{r}, n: {e(33)}int{r} = {e(36)}3{r}):')
    print(f'    {e(90)}# say hello a few times{r}')
    print(f'    {e(35)}return{r} {e(32)}f"hello {{name}}! "{r} * n')
    print()
    print(f'{e(1)}Diff{r}')
    print(f'{e(36)}@@ -1,3 +1,3 @@{r}')
    print(f'{e(31)}-background_opacity 0.8{r}')
    print(f'{e(32)}+include theme.conf{r}')
    print()
    print(f'{e(1)}Log{r}  {e(32)}INFO{r} ok  {e(33)}WARN{r} hmm  {e(31)}ERROR{r} no  {e(34)}DEBUG{r} …')
    url = 'https://sw.kovidgoyal.net/kitty/'
    print(f'{e(1)}Link{r}  \x1b]8;;{url}\x1b\\kitty docs\x1b]8;;\x1b\\  {url}')
    print()
    print(f'{e(2)}Select some text to see the selection colours. This is a real shell.{r}')
    exec_shell()


def cmd_files():
    os.chdir(REPO)
    subprocess.run(['ls', '-A', '--color=always', '-w', '60'])
    print()
    subprocess.run(['git', 'log', '--oneline', '--graph', '--decorate',
                    '--color=always', '-6'])
    print()
    if shutil.which('bat'):
        # The ansi theme uses the terminal palette, so it changes with the theme.
        subprocess.run(['bat', '--theme=ansi', '--color=always', '--paging=never',
                        '--style=numbers', '--line-range=1:12',
                        os.path.join(HERE, 'theme-picker.py')])
    exec_shell()


if __name__ == '__main__':
    signal.signal(signal.SIGINT, signal.default_int_handler)
    args = sys.argv[1:]
    sub = {'_apply': (cmd_apply, 2), '_swatch': (cmd_swatch, 1),
           '_demo': (cmd_demo, 0), '_files': (cmd_files, 0)}
    if args and args[0] in sub:
        fn, n = sub[args[0]]
        fn(*(args[1:1 + n] + [''] * (n - len(args[1:]))))
    else:
        try:
            main()
        except KeyboardInterrupt:
            pass
