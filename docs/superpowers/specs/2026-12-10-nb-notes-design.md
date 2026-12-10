# Notes and todos with nb - design

## Intent

Todos sit in the calendar, bookmarks in the browser, snippets in LazyVim
scratch buffers, and notes in a folder. There is no single place to look
and no simple routine for keeping it tidy. Replace the obsidian setup,
which has gone unused for a year, with nb: one tool, one notebook, and one
picker in a tmux popup.

## Goals

- One place for todos, notes, bookmarks and snippets, viewable in one picker.
- Capture in one step, from the shell, nvim or the tmux popup.
- Keyword and tag search over everything, including the saved text of
  bookmarked pages.
- An inbox (untagged notes) that is cleared by a weekly review.
- Fewer parts to maintain than the obsidian setup.

## Non-goals

- Reminders or notifications. Due dates are text, checked by looking at the
  list. (Decided.)
- Sync or a git remote. nb's local git history plus Time Machine is enough
  for now; `nb remote set` can add one later. (Decided.)
- Automatic tagging, browser bookmark import, and wiki-link or backlink
  tooling in nvim.
- Replacing the paper notebook for meeting notes. Type the notes up, or
  photograph the page and `nb import` it.

## Anti-goals

- Building a notes app. If the glue grows much past ~60 lines, stop and
  reconsider.
- More than one notebook. `nb todos` cannot list todos across notebooks.

## Approaches

- **A. nb plus a tv channel and a tmux popup (chosen).** One familiar picker
  over everything, filtered by type. About 60 lines of config to own.
- B. nb for capture, obsidian.nvim for editing. Rejected: two tools with
  different ideas of filenames and frontmatter, which is the maintenance
  this change is meant to remove.
- C. nb alone (`nb shell` or `nb browse` in the popup). Rejected: the least
  glue, but filtering todos and the inbox means typing commands instead of
  pressing a key.

## Design

**Install and config**
- `brew install nb`. `HOMEBREW_BREWFILE_ON_REQUEST=1` records it in the
  Brewfile. The formula brings bat, nmap (for ncat), pandoc, ripgrep, tig and
  w3m. It does not depend on bash; macOS ships bash 3.2.57. Run nb on that
  first and add Homebrew bash only if something fails.
- Keep nb's defaults: notes in `~/.nb`, config in `~/.nbrc`. No env vars.
- Track `.nbrc` at the repo root, linked by stow like `.zshenv`. It sets the
  editor to nvim and turns auto-sync off.
- Use the single default notebook, `home`.

**Item types** (nb's own conventions)
- Todo: `.todo.md` with `## Due` and `- [ ]` tasks.
- Bookmark: `.bookmark.md`, page content saved.
- Snippet: a file with the language's extension (`.sql`, `.lua`, `.sh` ...).
- Note: `.md`. Untagged notes are the inbox.

**tv channel** `.config/television/cable/nb.toml`
- Sources, cycled with `ctrl-s`: All, Todos (open), Bookmarks, Snippets,
  Inbox (notes with no `#tag`).
- Preview: `nb show <id> --print`, which uses bat for snippets.
- `enter`: edit in nvim, or open a bookmark in the browser.
- `ctrl-d`: mark a todo done.
- `ctrl-x`: delete, with nb's own confirmation prompt.

**tmux** (`.config/tmux/conf.d/40-tools.conf`)
- `prefix N` opens `tv nb` in a persistent popup through `hidden-session`,
  in place of `obsidian_notes`. Replace `obsidian_notes` with `nb` in
  `@deps`.

**nvim** (`.config/nvim/lua/plugins/notes.lua`, rewritten)
- Drop obsidian.nvim. Keep the `<leader>o` group, with four keymaps
  (letters are the builder's choice):
  - search snippets: a Snacks picker over `~/.nb/home`, listing only
    non-markdown files, with a file preview. `enter` inserts the snippet's
    contents at the cursor; a second key opens the file for editing.
    *(My call on what `enter` does: inserting is the usual reason to look
    up a snippet while coding.)*
  - save the visual selection as a snippet, with the buffer's filetype as
    the extension
  - save the current buffer as a snippet
  - prompt for a line of text and add it as a quick note

**Removed**
- `bin/obsidian_find`, `obsidian_new`, `obsidian_notes`, `obsidian_ok` and
  `obsidian_today`
- `.config/zsh/aliases/obsidian.zsh`

## Routine

- **Capture:** `nb a "..."`, `nb to add "..." --due YYYY-MM-DD`,
  `nb https://...`, the nvim keymaps, or `prefix N`.
- **Daily:** open `prefix N` and switch to the Todos view.
- **Weekly:** in the Inbox view, tag each note, pin it, or delete it.

## Left to the builder

- The Snacks picker source (files picker with cwd and an exclude glob is
  likely enough).
- Exact tv source commands and output parsing, given nb's list format
  (verify against the installed nb version).
- nvim keymap letters and the prompt UI (Snacks.input, as now).
- Whether the Inbox view needs a short helper script, or can be a
  `rg -L '#\w'` style one-liner over `~/.nb/home`.
