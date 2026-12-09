# Every key decision for the line editor lives here. It loads last, so it
# overrides OMZP::vi-mode and whatever fzf and atuin bind at init: those only
# provide the widgets, this file decides which keys reach them.
#
#   viins   typing: emacs editing keys
#   vicmd   after Esc: vi
#
# OMZP::vi-mode stays for the cursor shape and the vi yank <-> clipboard sync.
# vi mode is on before `bindkey -v`: zsh picks it whenever $EDITOR matches *vi*.

bindkey -v
KEYTIMEOUT=1

# ^W deletes one path segment rather than the whole path.
WORDCHARS=${WORDCHARS//[\/.]}

autoload -Uz edit-command-line up-line-or-beginning-search down-line-or-beginning-search
zle -N edit-command-line
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search

#
# Insert mode: emacs
#
# zsh-autosuggestions wraps the movement widgets: ^F and ^E accept the whole
# suggestion, Alt-f accepts one word of it.

bindkey -M viins '^A'  beginning-of-line
bindkey -M viins '^E'  end-of-line
bindkey -M viins '^B'  backward-char
bindkey -M viins '^F'  forward-char
bindkey -M viins '\eb' backward-word
bindkey -M viins '\ef' forward-word

# The vi-* defaults stop at the point where insert mode was entered; these
# delete past it, as emacs does.
bindkey -M viins '^?'  backward-delete-char
bindkey -M viins '^H'  backward-delete-char
bindkey -M viins '^D'  delete-char-or-list
bindkey -M viins '^W'  backward-kill-word
bindkey -M viins '^U'  backward-kill-line
bindkey -M viins '^K'  kill-line
bindkey -M viins '\ed' kill-word
bindkey -M viins '^Y'  yank

bindkey -M viins '^P'  up-line-or-beginning-search
bindkey -M viins '^N'  down-line-or-beginning-search
bindkey -M viins '\e.' insert-last-word
bindkey -M viins '^X^E' edit-command-line

# Expand !! and !$ as you type the space, rather than only on Enter.
bindkey -M viins ' ' magic-space

#
# Command mode: vi
#
# zsh's vi defaults, plus vv to edit the line in $EDITOR. ^R is redo, as in vi.

bindkey -M vicmd 'vv' edit-command-line
bindkey -M vicmd '^R' redo

#
# Tools
#
#   ^R      atuin    history (insert mode); / in command mode
#   ^T      fzf      files by name, ctrl-w inside switches to rg (conf.d/fzf.zsh)
#   Alt-c   fzf      cd into a subdirectory
#   Tab     fzf-tab  completion -- not bound here: fzf-tab binds ^I itself and
#                    rebinds it when toggled, so a binding here would go stale
#   ^S      free     reserved for a git-status picker

bindkey -M viins '^R'  atuin-search-viins
bindkey -M vicmd '/'   atuin-search
bindkey -M viins '^T'  fzf-file-widget
bindkey -M vicmd '^T'  fzf-file-widget
bindkey -M viins '\ec' fzf-cd-widget
bindkey -M vicmd '\ec' fzf-cd-widget

# OMZP::vi-mode binds ^S to history search; ^R covers that.
bindkey -M viins -r '^S'
