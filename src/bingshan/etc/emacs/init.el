;;; init.el --- User Init File -*- lexical-binding: t; -*-

;; Copyright (C) 2016-2026 Bingshan Chang <chang@bingshan.org>

;; This file is not part of GNU Emacs.

;; This file is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published
;; by the Free Software Foundation, either version 3 of the License,
;; or (at your option) any later version.

;; This file is distributed in the hope that it will be useful, but
;; WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
;; General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this file.  If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:

;; This file is the first loaded file after Emacs is started.

;;; Code:

(require 'bs-ext)
(require 'bs-hooks)
(require 'bs-lib)
(require 'seq)
(require 'subr-x)

(eval-when-compile
  (require 'cl-lib)
  (require 'use-package))



;;
;; use-package (info "(use-package) Top")
;;

(eval-and-compile
  ;; Defer loading of all packages by default.  Each package declared
  ;; with `use-package' will be loaded lazily unless explicitly marked
  ;; otherwise, reducing startup time and making load order explicit.
  (setq use-package-always-defer t
        ;; Keep runtime expansions small.  Build-time byte compilation
        ;; reports configuration errors before activation.
        use-package-expand-minimally t
        ;; Avoid loading `use-package' at startup solely to collect
        ;; diagnostic statistics.
        use-package-compute-statistics nil
        ;; Disable automatic package installation via `use-package'.
        ;; Setting the ensure function to `ignore' prevents
        ;; `use-package' from invoking any package manager, making
        ;; package availability an explicit responsibility of the
        ;; surrounding system configuration.
        use-package-ensure-function #'ignore
        ;; Do not append a suffix to automatically generated hook
        ;; variable names.  This preserves the original hook names
        ;; without modification and avoids implicit renaming.
        use-package-hook-name-suffix nil))



;;
;; The Organization of the Screen (info "(emacs) Screen")
;;

(use-package doom-modeline
  :hook
  ;; Establish the enhanced modeline as part of the normal UI once the
  ;; graphical interface is ready, rather than during early startup.
  (bs-first-ui-hook . doom-modeline-mode))

(use-package doom-modeline-core
  :after (doom-modeline)
  :functions (doom-modeline-remove-segment)

  :custom
  ;; Avoid dedicating vertical space to a rich modeline when the
  ;; window is too narrow, so limited screen width remains focused on
  ;; buffer content rather than status decoration.
  (doom-modeline-window-width-limit 80)

  ;; Keep numeric information in the modeline visually simple and
  ;; unambiguous, avoiding decorative glyphs that may reduce clarity
  ;; or consistency across fonts and environments.
  (doom-modeline-unicode-number nil)

  :config
  ;; Remove the left-edge status bar from every built-in modeline
  ;; template so the layout stays text-focused and visually quieter.
  (doom-modeline-remove-segment 'bar 'all))

(use-package mbtype-doom-modeline
  :hook
  ;; Keep `doom-modeline' font-height caches and bars synchronized
  ;; with MBType font updates.
  (bs-first-ui-hook . mbtype-doom-modeline-mode))

(use-package mbtype-spacious-padding
  :hook
  ;; Coordinate MBType face ownership with `spacious-padding' updates
  ;; so padding borders and typography coexist cleanly.
  (bs-first-ui-hook . mbtype-spacious-padding-mode))

(use-package modus-themes
  :after (doom-modeline-core)

  :config
  ;; Keep the panel highlight background from `mode-line-highlight'
  ;; without inheriting its 1px border inside the padded modeline.
  (set-face-attribute 'doom-modeline-panel nil :box nil)

  :hook
  ;; Reapply the borderless panel style after Modus theme changes.
  (modus-themes-after-load-theme-hook
   .
   (lambda ()
     (set-face-attribute 'doom-modeline-panel nil :box nil))))

(use-package spacious-padding
  :commands (spacious-padding-mode)

  :custom
  ;; Replace filled mode/header line backgrounds with thin
  ;; overlines/underlines that use the dedicated Spacious Padding
  ;; faces, while preserving the configured padding.
  (spacious-padding-subtle-frame-lines
   '( :mode-line-active spacious-padding-line-active
      :mode-line-inactive spacious-padding-line-inactive
      :header-line-active spacious-padding-line-active
      :header-line-inactive spacious-padding-line-inactive))

  :hook
  ;; Enable Spacious Padding once the graphical interface is ready, so
  ;; the additional frame and window spacing is applied with the rest
  ;; of the UI setup.
  (bs-first-ui-hook . spacious-padding-mode))

(use-package spacious-padding
  :when (eq window-system 'pgtk)

  :custom
  ;; Keep PGTK frame chrome compact by using narrower border, fringe,
  ;; scroll-bar, and tab-bar widths while preserving the shared
  ;; mode/header/tab-line padding.
  (spacious-padding-widths '( :custom-button-width 4
                              :fringe-width 8
                              :header-line-width 4
                              :internal-border-width 2
                              :mode-line-width 4
                              :right-divider-width 0
                              :scroll-bar-width 12
                              :tab-bar-width 8
                              :tab-line-width 4
                              :tab-width 4)))

(use-package spacious-padding
  :when (eq window-system 'x)

  :custom
  ;; Use wider X frame chrome widths than the PGTK configuration while
  ;; keeping the text-adjacent mode/header/tab-line padding aligned
  ;; with the shared layout.
  (spacious-padding-widths '( :custom-button-width 4
                              :fringe-width 12
                              :header-line-width 4
                              :internal-border-width 4
                              :mode-line-width 4
                              :right-divider-width 0
                              :scroll-bar-width 24
                              :tab-bar-width 16
                              :tab-line-width 4
                              :tab-width 4)))



;;
;; Entering Emacs (info "(emacs) Entering Emacs")
;;

(use-package startup
  :custom
  ;; Use a simple initial Major Mode to avoid heavy loading overhead.
  (initial-major-mode 'fundamental-mode)

  ;; Let Emacs skip the initial splash screen and splash message on
  ;; startup, so we can taken directly to our editing buffer without
  ;; any introductory distractions.
  (inhibit-startup-screen t)

  :demand t
  :no-require t)



;;
;; Exiting Emacs (info "(emacs) Exiting")
;;

(use-package files
  :custom
  ;; Require explicit confirmation before terminating Emacs.
  (confirm-kill-emacs #'yes-or-no-p))



;;
;; Basic Editing Commands (info "(emacs) Basic")
;;

(use-package mwim
  :bind
  ( :map global-map
    ;; Remap `move-beginning-of-line' globally to
    ;; `mwim-beginning-of-code-or-line'.  The command first moves to
    ;; the first non-whitespace character of the line, and if already
    ;; there, moves to the true beginning of the line.  This preserves
    ;; the original command’s intent while adding context-aware
    ;; behavior.
    ([remap move-beginning-of-line] . mwim-beginning-of-code-or-line)

    ;; Remap `move-end-of-line' globally to
    ;; `mwim-end-of-code-or-line'.  The command first moves to the end
    ;; of code on the line (before trailing whitespace or comments),
    ;; and if already there, moves to the actual end of the line.
    ([remap move-end-of-line] . mwim-end-of-code-or-line)))

(use-package simple
  :hook
  ;; Display the current Column number.
  (bs-first-buffer-hook . column-number-mode)

  ;; Display the current Line number.
  (bs-first-buffer-hook . line-number-mode))



;;
;; The Minibuffer (info "(emacs) Minibuffer")
;;

(use-package cape
  :after (minibuffer)

  :bind-keymap
  ;; Bind `cape' prefix keymap providing all `cape' commands under a
  ;; mnemonic key.
  ("M-p" . cape-prefix-map))

(use-package consult
  :commands (consult-completion-in-region))

(use-package corfu
  :after (vertico)
  :commands (corfu-mode)
  :defines (read-passwd-map)

  :hook
  ;; Enable `corfu' in the minibuffer for CAPF-style in-region
  ;; completion, while avoiding completing-read UIs (`vertico'/`mct')
  ;; and password prompts.
  (minibuffer-setup-hook
   .
   (lambda ()
     (unless (or (bound-and-true-p mct--active)
                 (bound-and-true-p vertico--input)
                 (eq (current-local-map) read-passwd-map))
       (corfu-mode +1)))))

(use-package emacs
  :custom
  ;; Allow nested mini buffers.
  (enable-recursive-minibuffers t)

  ;; Drop duplicated history.
  (history-delete-duplicates t)

  ;; Prefer to use `y-or-n-p' to confirm the interactive commands
  ;; requires reconfirmation.
  (use-short-answers t)

  :demand t
  :no-require t)

(use-package embark
  :custom
  ;; Pop up `embark' buffers below the current buffer.
  (embark-verbose-indicator-display-action
   '(display-buffer-reuse-window display-buffer-below-selected))

  :config
  ;; Show the transient `embark' action menu in a dedicated bottom
  ;; side window so action discovery stays visible without replacing
  ;; the current editing window.
  (add-to-list 'display-buffer-alist
               '("\\*Embark Actions\\*"
                 (display-buffer-in-side-window)
                 (side . bottom)
                 (slot . 0)
                 (window-parameters . ((no-delete-other-windows . t)
                                       (no-other-window . t)))
                 (window-height . fit-window-to-buffer)))

  ;; Place `embark' collect buffers in a persistent side window on the
  ;; right so live candidate views remain inspectable while the main
  ;; window keeps focus on the current task.
  (add-to-list 'display-buffer-alist
               '((derived-mode . embark-collect-mode)
                 (display-buffer-reuse-mode-window
                  display-buffer-in-side-window)
                 (preserve-size . (t . t))
                 (side . right)
                 (window-width . 0.35)
                 (window-parameters . ((no-delete-other-windows . t)
                                       (no-other-window . t)))))

  :bind
  ( :map global-map
    ;; Quick action at point by press \\`C-.'
    ("C-." . embark-act)

    ;; Run default action at point by press \\`C-;'.
    ("C-;" . embark-dwim)

    :map help-map
    ;; Use `embark-bindings' to list keys.
    ("B" . embark-bindings)))

(use-package marginalia
  :custom
  ;; Display `marginalia' at right.
  (marginalia-align 'right)

  :hook
  ;; Show `marginalia' of the mini-buffer completions.
  (bs-first-ui-hook . marginalia-mode))

(use-package mbtype-vertico
  :hook
  ;; Render Vertico group titles in MBType Caps while leaving
  ;; completion candidates unchanged.
  (bs-first-ui-hook . mbtype-vertico-mode))

(use-package minibuffer
  :custom
  ;; Use mini-buffer completion as the UI for ‘completion-at-point’.
  (completion-in-region-function #'consult-completion-in-region)

  ;; Setup our preferred completion styles:
  ;;
  ;; * substring:          bar    -> foo-bar-baz
  ;; * orderless:          f b b  -> foo-bar-baz
  ;; * basic:              fo     -> foo-bar-baz
  ;; * partial-completion: -bar-b -> foo-bar-baz
  (completion-styles '(orderless basic))

  ;; Disable default completion styles.
  (completion-category-defaults nil)

  ;; Override category-specific completion styles.
  (completion-category-overrides
   '((file (styles partial-completion))))

  ;; Let partial-completion behaves as if each word is preceded by
  ;; wildcard.
  (completion-pcm-leading-wildcard t))

(use-package savehist
  :after (bs-lib)

  :custom
  ;; Store persistent data in our state directory.
  (savehist-file (bs-path bs-state-directory "history.el"))

  :hook
  ;; Persist our mini-buffer history.
  (bs-first-ui-hook . savehist-mode))

(use-package switch-window
  :after (embark)

  :config
  ;; Exclude `embark' collect helper windows from `switch-window' so
  ;; window selection targets only primary work buffers.
  (add-to-list 'switch-window-ignore-rules
               '(:mode embark-collect-mode)))

(use-package vertico
  :custom
  ;; Resize the `vertico' buffer size when the number of candidates
  ;; changed.
  (vertico-resize t)

  ;; Return to the top of the candidates when reaching the bottom of
  ;; candidates.
  (vertico-cycle t)

  :hook
  ;; Use the vertical interactive completion by default.
  (bs-first-ui-hook . vertico-mode))

(use-package vertico-directory
  :after (:all rfn-eshadow vertico)

  :bind
  ( :map vertico-map
    ;; Enter current candidate when press \\`<return>'.
    ("<return>" . vertico-directory-enter)

    ;; Delete char or directories before point when press
    ;; \\`<backspace>'.
    ("<backspace>" . vertico-directory-delete-char)
    ("DEL" . vertico-directory-delete-char)

    ;; Delete word or directories before point when press
    ;; \\`M-<backspace>'.
    ("M-<backspace>" . vertico-directory-delete-word)
    ("M-DEL" . vertico-directory-delete-word))

  :hook
  ;; Tidy shadowed file names.
  (rfn-eshadow-update-overlay-hook . vertico-directory-tidy))

(use-package vertico-mouse
  :hook
  ;; Enable mouse support for `vertico-mode'.
  (vertico-mode-hook . vertico-mouse-mode))

(use-package winner
  :after embark

  :config
  ;; Ignore `embark' buffers when undo/redo window layout.
  (add-to-list 'winner-boring-buffers
               "*Embark Collect Completions*" t)
  (add-to-list 'winner-boring-buffers "*Embark Collect Live*" t))



;;
;; Running Commands by Name (info "(emacs) M-x")
;;

(use-package simple
  :custom
  ;; Only show available commands in current mode.
  (read-extended-command-predicate
   #'command-completion-default-include-p))



;;
;; Help (info "(emacs) Help")
;;

(use-package consult-info
  :bind
  ( :map global-map
    ;; Query a text and search it in the all info manuals, instead of
    ;; opening the index.
    ([remap info] . consult-info)))

(use-package emacs
  :custom
  ;; Use `embark-prefix-help-command' to provide the help prompt of
  ;; prefix commands.
  (prefix-help-command #'embark-prefix-help-command))

(use-package embark
  :commands (embark-prefix-help-command))

(use-package help-fns
  :after (help)

  :bind
  ( :map help-map
    ;; Describe a given keymap when press \\`C-h C-k'.
    ("C-k" . describe-keymap)))

(use-package help-mode
  :after (window)

  :config
  ;; Add a display buffer rule to make Help buffers shown in a side
  ;; window at the bottom of the frame with its height set to 40% of
  ;; the total frame height.
  (add-to-list 'display-buffer-alist
               '((derived-mode . help-mode)
                 (display-buffer-in-side-window)
                 (side . bottom)
                 (slot . 0)
                 (window-height . 0.35))))



;;
;; The Mark and the Region (info "(emacs) Mark")
;;

(use-package delsel
  :hook
  ;; When typing with a selected region, replace it directly.
  (bs-first-buffer-hook . delete-selection-mode))

(use-package expreg
  :bind
  ( :map global-map
    ;; Expand the active region outward by Tree-sitter AST or syntax
    ;; units.
    ("C-=" . expreg-expand)

    ;; Contract the active region back through previous `expreg'
    ;; expansion steps.
    ("C-M-=" . expreg-contract)))



;;
;; Killing and Moving Text (info "(emacs) Killing")
;;

(use-package consult
  :bind
  ( :map global-map
    ;; Remap the built-in `yank' command globally to
    ;; `consult-yank-from-kill-ring' which provides an interactive UI
    ;; to select an entry from the kill ring before inserting it,
    ;; while preserving the same keybinding entry point.
    ([remap yank] . consult-yank-from-kill-ring)

    ;; Remap the built-in `yank-pop' command globally to
    ;; `consult-yank-pop' which replaces the default cycling behavior
    ;; with a `consult'-based selection interface over the kill ring,
    ;; keeping the original command semantics (replace the last yanked
    ;; text) but changing the UI.
    ([remap yank-pop] . consult-yank-pop)))

(use-package select
  :custom
  ;; Enable integration with the system clipboard.
  (select-enable-clipboard t))

(use-package simple
  :custom
  ;; Inhibit duplicated contents to kill ring.
  (kill-do-not-save-duplicates t)

  ;; Sync kill ring to the system clipboard.
  (save-interprogram-paste-before-kill t))



;;
;; Registers (info "(emacs) Registers")
;;

(use-package bookmark
  :after (bs-lib)

  :custom
  ;; Store bookmarks in our data directory.
  (bookmark-default-file (bs-path bs-data-directory "bookmarks.el")))

(use-package consult
  :bind
  ( :map global-map
    ;; Replace default bookmark list command with `consult-bookmark'.
    ([remap bookmark-bmenu-list] . consult-bookmark)))



;;
;; Controlling the Display (info "(emacs) Display")
;;

(use-package display-fill-column-indicator
  :hook
  ;; Display an indication of the `fill-column' position.
  (prog-mode-hook . display-fill-column-indicator-mode))

(use-package display-line-numbers
  :hook
  ;; Show line numbers.
  (prog-mode-hook . display-line-numbers-mode))

(use-package emacs
  :custom
  ;; Inhibit automatically adjust the window's vertical position to
  ;; keep point centered vertically.
  (auto-window-vscroll nil)

  ;; Let Emacs prioritize speed over precise scrolling.
  (fast-but-imprecise-scrolling t)

  ;; Allow the pointer can move directly to the left or right edge of
  ;; the window.
  (hscroll-margin 2)

  ;; Smoother and less disruptive horizontal scrolling.
  (hscroll-step 1)

  ;; Smoother and less disruptive scrolling, never recenter the
  ;; pointer when it moves off-screen.
  (scroll-conservatively 10)

  ;; Let the pointer can move directly to the top or bottom edge of
  ;; the window.
  (scroll-margin 0)

  ;; Enable category-based line breaking for word wrapping.
  (word-wrap-by-category t)

  :demand t
  :no-require t)

(use-package form-feed
  :commands (form-feed-mode)

  :hook
  ;; Treat form-feed characters as structural landmarks only in
  ;; buffers that actually contain them.
  (after-change-major-mode-hook
   .
   (lambda ()
     (when (save-restriction
             (widen)
             (save-excursion
               (goto-char (point-min))
               (search-forward "\f" nil t)))
       (form-feed-mode +1)))))

(use-package hl-line
  :hook
  ;; Highlight the current line.
  (prog-mode-hook . hl-line-mode))

(use-package mbtype
  :commands (mbtype-mode)

  :init
  ;; Apply MBType typography after theme, padding, modeline, and
  ;; adapter hooks finish setting up the initial UI, leaving terminal
  ;; frames untouched.
  (add-hook 'bs-first-ui-hook #'mbtype-mode 90))

(use-package tessera
  :custom
  ;; Use `nerd-icons' for entry glyphs.
  (tessera-glyph-style 'nerd-icons)

  ;; Remove vertical padding between members of the same thread.
  (tessera-thread-inner-top-padding 0)
  (tessera-thread-inner-bottom-padding 0))

(use-package whitespace
  :defines (whitespace-line-column)

  :custom
  ;; Focus whitespace highlighting on cases that tend to indicate
  ;; formatting mistakes or policy violations, so attention is drawn
  ;; to issues that matter during writing and review.
  (whitespace-style '(face
                      lines-tail
                      missing-newline-at-eof
                      space-before-tab
                      trailing))

  :config
  (let ((follow-fill-column
         (lambda (&rest _)
           (when (bound-and-true-p whitespace-mode)
             (setq-local whitespace-line-column fill-column)))))
    ;; Keep the visual indication of overlong lines aligned with the
    ;; current column policy, so changes to line width expectations
    ;; are reflected immediately in what is highlighted.
    (add-variable-watcher 'fill-column follow-fill-column)

    ;; Ensure the visual boundary stays consistent whenever whitespace
    ;; highlighting becomes active.
    (add-hook 'whitespace-mode-hook follow-fill-column)))



;;
;; Searching and Replacement (info "(emacs) Search")
;;

(use-package anzu
  :hook
  ;; Get real-time match counts and context search by `anzu-mode'.
  (bs-first-file-hook . global-anzu-mode))

(use-package consult
  :bind
  ( :map goto-map
    ;; Go to line matches entered string.
    ("l" . consult-line)))

(use-package emacs
  :after (bs-ext)

  :config
  ;; Inherit `search-map' under \\`C-c s' so search commands remain
  ;; reachable when minor modes bind \\`M-s' and can be extended.
  (set-keymap-parent ctl-c-s-map search-map)

  :demand t
  :no-require t)



;;
;; Commands for Fixing Typos (info "(emacs) Fixit")
;;

(use-package consult-jinx
  :after (bs-ext)

  :bind
  ( :map ctl-c-map
    ;; Provide a focused, interactive way to review and fix spelling
    ;; issues on demand, so correction happens deliberately instead of
    ;; interrupting normal writing flow.
    ("$" . consult-jinx)))

(use-package jinx
  :config
  ;; Treat CJK Unified Ideographs and their extension blocks as word
  ;; constituents in the `jinx' syntax table.  This prevents the spell
  ;; checker from treating East Asian characters as word boundaries,
  ;; avoiding false-positive spelling flags within mixed-language
  ;; text.
  (add-hook 'jinx-mode-hook
            (lambda ()
              (defvar jinx--syntax-table)
              (let ((st jinx--syntax-table))
                (modify-syntax-entry '(#x4E00 . #x9FFF) "_" st)
                (modify-syntax-entry '(#x3400 . #x4DBF) "_" st)
                (modify-syntax-entry '(#x20000 . #x2A6DF) "_" st)
                (modify-syntax-entry '(#x2A700 . #x2B73F) "_" st)
                (modify-syntax-entry '(#x2B740 . #x2B81F) "_" st)
                (modify-syntax-entry '(#x2B820 . #x2CEAF) "_" st)
                (modify-syntax-entry '(#x2CEB0 . #x2EBEF) "_" st)
                (modify-syntax-entry '(#x30000 . #x3134F) "_" st)
                (modify-syntax-entry '(#x31350 . #x323AF) "_" st)
                (modify-syntax-entry '(#x2EBF0 . #x2EE5F) "_" st))))

  :hook
  ;; Establish global spell checking as part of the normal editing
  ;; environment, while deferring activation until after startup to
  ;; minimize initialization overhead.  It will replace the default
  ;; `ispell'.
  (bs-first-buffer-hook . global-jinx-mode))



;;
;; Keyboard Macros (info "(emacs) Keyboard Macros")
;;

(use-package consult-kmacro
  :after (kmacro)

  :bind
  ( :map kmacro-keymap
    ;; Select and run a recorded macro with \\`C-x C-k m'.
    ("m" . consult-kmacro)))



;;
;; File Handling (info "(emacs) Files")
;;

(use-package autorevert
  :custom
  ;; Suppress verbose revert messages for a quiet editing experience.
  (auto-revert-verbose nil)

  :hook
  ;; Automatically keep buffers in sync with external file changes.
  (bs-first-file-hook . global-auto-revert-mode))

(use-package consult
  :bind
  ( :map goto-map
    ;; Go to matched file.
    ("f" . consult-find)))

(use-package consult
  :bind
  ( :map global-map
    ;; Replace `recentf-open' with the better and preview-able
    ;; `consult-recent-file'.
    ([remap recentf-open] . consult-recent-file)))

(use-package files
  :after (bs-lib)

  :custom
  ;; We enable backups and use copying rather than renaming to
  ;; preserve file links and metadata.
  (make-backup-files t)
  (backup-by-copying t)

  ;; Turn on numbered backups, so Emacs creates multiple versions of
  ;; each file, and automatically prunes excess backups, retaining the
  ;; five oldest and the five most recent versions of each file to
  ;; balance safety with disk usage.
  (version-control t)
  (delete-old-versions t)
  (kept-old-versions 5)
  (kept-new-versions 5)

  ;; Let Emacs create lock-files whenever you open a file, so that if
  ;; another user or Emacs process tries to edit the same file
  ;; simultaneously, we’ll get a warning and avoid accidental
  ;; overwrites or conflicts.
  (create-lockfiles t)

  ;; Enable Emacs’s Auto Saving mechanism by default.
  (auto-save-default t)
  (auto-save-no-message t)

  ;; Emacs treats large text deletions as edits and will trigger an
  ;; auto‐save when they occur.  Disables it to inhibit immediate
  ;; auto‐save when remove large chunks of text, reducing unnecessary
  ;; auto‐save files during big refactors.
  (auto-save-include-big-deletions nil)

  ;; Keep backup files in a single data directory instead of beside
  ;; the files they protect.
  (backup-directory-alist
   `(("." . ,(bs-path* bs-data-directory "backup/"))))

  :config
  ;; Redirects all auto-save files into a dedicated auto-save/ folder
  ;; under our data directory.
  (add-to-list 'auto-save-file-name-transforms
               `(".*" ,(bs-path* bs-data-directory "auto-save/") t)))

(use-package prog-mode
  :after (bs-ext files)

  :hook
  ;; Register buffer-local whitespace cleanup on save in programming
  ;; buffers.
  (prog-mode-hook
   .
   (lambda ()
     ;; Always delete trailing whitespace when programming.
     (add-hook 'before-save-hook
               #'bs/delete-trailing-whitespace nil t)

     ;; Untabify on save when `indent-tabs-mode' is nil.
     (unless indent-tabs-mode
       (add-hook 'before-save-hook #'bs/untabify nil t)))))

(use-package recentf
  :after (bs-lib)

  :custom
  ;; Store recent files list in our state directory.
  (recentf-save-file (bs-path bs-state-directory "recent.el"))

  :config
  ;; Silencing all messages during `recentf' loading and cleanup.
  (advice-add 'recentf-load-list :around #'bs-silence-message)
  (advice-add 'recentf-cleanup   :around #'bs-silence-message)

  :hook
  ;; Enable `recentf-mode' to provide the list of recent files.
  (bs-first-file-hook . recentf-mode))

(use-package so-long
  :hook
  ;; Enable protection for newly visited files as soon as normal
  ;; initialization finishes, so command-line file arguments and early
  ;; file visits can still be checked for pathological long lines.
  (after-init-hook . global-so-long-mode))

(use-package startup
  :after (bs-lib)

  :custom
  ;; Emacs maintains auto-save-list files to track existing auto-save
  ;; backups for crash recovery.  By default these lists live under
  ;; `user-emacs-directory', but to keep session state centralized and
  ;; avoid cluttering `user-emacs-directory' directory, we point
  ;; `auto-save-list-file-prefix' at our data directory’s
  ;; auto-save-list folder with the prefix saves-, so all recovery
  ;; metadata is stored alongside other state files.
  (auto-save-list-file-prefix (concat (bs-path* bs-state-directory
                                                "auto-save-list/")
                                      "saves-"))

  :demand t
  :no-require t)

(use-package switch-window
  :after (treemacs)

  :config
  ;; Keep project navigation panels out of the interactive window
  ;; selection flow, so window switching focuses on editing contexts
  ;; rather than fixed utility sidebars.
  (add-to-list 'switch-window-ignore-rules '(:mode treemacs-mode)))

(use-package treemacs
  :config
  ;; Treat `treemacs' as a persistent project sidebar rather than a
  ;; transient buffer, anchoring it to a fixed location so spatial
  ;; memory can be built around the file tree.
  (add-to-list 'display-buffer-alist
               '((derived-mode . treemacs-mode)
                 (display-buffer-reuse-mode-window
                  display-buffer-in-side-window)
                 (preserve-size . (t . t))
                 (side . left)
                 (slot . -1)
                 (window-parameters . ((no-delete-other-windows . t)
                                       (no-other-window . t)))))

  :bind
  ( :map ctl-c-f-map
    ;; Press \\`C-c f d' to open the specified directory in the
    ;; `treemacs' window.
    ("d" . treemacs-select-directory)

    ;; Press \\`C-c f f' to focus the current file in the `treemacs'
    ;; window.
    ("f" . treemacs-find-file)

    ;; The primary entry.
    ("t" . treemacs)

    ;; Focus to the `treemacs' window.
    ("s" . treemacs-select-window)))

(use-package treemacs-bookmarks
  :after (treemacs)

  :bind
  ( :map ctl-c-f-map
    ;; Press \\`C-c f b' to find bookmark.
    ("b" . treemacs-bookmark)))

(use-package treemacs-customization
  :custom
  ;; Favor a dense tree representation to maximize information within
  ;; limited horizontal space.
  (treemacs-indentation 1)

  ;; Prevent `treemacs' from participating in normal window selection,
  ;; reinforcing its role as a fixed navigation panel rather than an
  ;; editing target.
  (treemacs-is-never-other-window t)

  ;; Include hidden files in the tree to reflect the complete project
  ;; structure instead of an opinionated subset.
  (treemacs-show-hidden-files t)

  ;; Persist `treemacs' state across sessions so project context
  ;; survives restarts and remains stable over time.
  (treemacs-persist-file (bs-path bs-state-directory
                                  "treemacs/state"))
  (treemacs-last-error-persist-file (bs-path bs-state-directory
                                             "treemacs/error"))

  ;; Keep the project tree consistently positioned on the left to
  ;; support spatial navigation habits.
  (treemacs-position 'left)

  ;; Reduce background noise by suppressing non-essential refresh and
  ;; file-watch messages.
  (treemacs-silent-refresh t)
  (treemacs-silent-filewatch t))

(use-package treemacs-filewatch-mode
  :after (treemacs)
  :commands (treemacs-filewatch-mode)

  :init
  ;; Keep the project tree reflecting file-system changes in real
  ;; time, so `treemacs' can be relied on as an accurate
  ;; representation of the current project state during navigation and
  ;; refactoring.
  (treemacs-filewatch-mode +1))

(use-package treemacs-follow-mode
  :after (treemacs)
  :commands (treemacs-follow-mode)

  :init
  ;; Keep the tree aligned with the current editing context, allowing
  ;; quick orientation within large projects.
  (treemacs-follow-mode +1))

(use-package treemacs-nerd-icons
  :after (treemacs)
  :commands (treemacs-nerd-icons-config)

  :init
  ;; Use iconography to make file roles and types recognizable at a
  ;; glance, reducing the need to parse filenames while navigating.
  (treemacs-nerd-icons-config))

(use-package treemacs-scope
  :after (treemacs treemacs-tab-bar)
  :commands (treemacs-set-scope-type)

  :config
  ;; Scope `treemacs' to tabs, treating each tab as an independent
  ;; workspace with its own navigation state.
  (treemacs-set-scope-type 'Tabs))

(use-package treemacs-tab-bar
  :after (treemacs)

  :demand t)



;;
;; Using Multiple Buffers (info "(emacs) Buffers")
;;

(use-package consult
  :bind
  ( :map global-map
    ;; Take a peep when switch to other buffer.
    ([remap switch-to-buffer] . consult-buffer)

    ;; Take a peep when switch to buffer in other window.
    ([remap switch-to-buffer-other-window]
     .
     consult-buffer-other-window)

    ;; Take a peep when switch to buffer in other frame.
    ([remap switch-to-buffer-other-frame]
     .
     consult-buffer-other-frame)))

(use-package ibuffer
  :bind
  ( :map global-map
    ;; Use `ibuffer' when list buffers.
    ([remap list-buffers] . ibuffer)))

(use-package ibuffer-project
  :commands (ibuffer-do-sort-by-project-file-relative
             ibuffer-project-generate-filter-groups)

  :custom
  ;; Avoid calling `project-current' each time.
  (ibuffer-project-use-cache t)

  :hook
  ;; Group and sort `ibuffer' entries by project when opening it.
  (ibuffer-hook
   .
   (lambda ()
     ;; Organize buffers around project boundaries so related files
     ;; are viewed and managed together, making it easier to reason
     ;; about ongoing work without relying on buffer names or manual
     ;; grouping.
     (setq ibuffer-filter-groups
           (ibuffer-project-generate-filter-groups))

     ;; Favor a stable, project-relative ordering that reflects how
     ;; files relate to each other on disk, supporting quick scanning
     ;; and navigation within large buffer sets.
     (unless (eq ibuffer-sorting-mode 'project-file-relative)
       (ibuffer-do-sort-by-project-file-relative)))))

(use-package nerd-icons-ibuffer
  :hook
  ;; Use visual cues to speed up buffer triage, not to decorate the
  ;; buffer list.
  (ibuffer-mode-hook . nerd-icons-ibuffer-mode))

(use-package uniquify
  :custom
  ;; Use `forward' style.
  ;;
  ;; The files ‘/foo/bar/mumble/name’ and ‘/baz/quux/mumble/name’
  ;; will have follow name.
  ;;
  ;;  bar/mumble/name quux/mumble/name
  (uniquify-buffer-name-style 'forward))



;;
;; Multiple Windows (info "(emacs) Windows")
;;

(use-package emacs
  :custom
  ;; Resize window by pixel.
  (window-resize-pixelwise t))

(use-package switch-window
  :after (bs-hooks)

  :bind
  ( :map global-map
    ;; When there are more than two windows, select the window to
    ;; switch to by number.
    ([remap other-window] . switch-window)

    ;; When there are re than two windows, select the window to
    ;; maximize to by number.
    ([remap delete-other-windows] . switch-window-then-maximize)

    ;; When there are more than two windows, split the window below by
    ;; selecting its number.
    ([remap split-window-below] . switch-window-then-split-below)

    ;; When there are more than two windows, split the window right by
    ;; selecting its number.
    ([remap split-window-right] . switch-window-then-split-right)))

(use-package winner
  :hook
  ;; Allow undo or redo of windows layout.
  (bs-first-ui-hook . winner-mode))

(use-package winum
  :after (bs-ext)
  :commands (winum-set-keymap-prefix)

  :custom
  ;; Treat window numbering as a per-frame concern, so window-related
  ;; navigation remains local to the current workspace and does not
  ;; leak across independent frames.
  (winum-scope 'frame-local)

  :config
  ;; Keep window-number commands grouped under the same prefix used
  ;; for other window-management actions, preserving a coherent mental
  ;; model for navigating and manipulating windows.
  (winum-set-keymap-prefix (kbd "C-c 4"))

  :hook
  ;; Make window numbering available as part of the normal UI once
  ;; frames are visible, supporting quick window selection during
  ;; interactive work.
  (bs-first-ui-hook . winum-mode))



;;
;; Frames and Graphical Displays (info "(emacs) Frames")
;;

(use-package beframe
  :custom
  ;; Keep a small set of utility buffers shared across all frames, so
  ;; diagnostic and scratch contexts remain accessible regardless of
  ;; frame boundaries.
  (beframe-global-buffers '("*scratch*" "*Messages*" "*Backtrace*"))

  :config
  ;; Bind `beframe' commands to `ctl-c-5-map'.
  (bs-copy-keymap-recursively beframe-prefix-map ctl-c-5-map)

  :hook
  ;; Activate frame-local buffer scoping once the UI is ready, so each
  ;; frame naturally represents an independent working context.
  (bs-first-ui-hook . beframe-mode))

(use-package consult
  :custom
  ;; Favor buffer selection that is scoped to the current context, so
  ;; switching buffers operates on what is relevant to the active
  ;; workspace or project instead of the entire global buffer set.
  (consult-buffer-list-function #'consult--frame-buffer-list)

  :bind
  ( :map global-map
    ;; Press \\`C-x t b' to switch to buffer in another tab.
    ([remap switch-to-buffer-other-tab] . consult-buffer-other-tab)))

(use-package emacs
  :custom
  ;; Resize frame pixel by pixel.
  (frame-resize-pixelwise t)

  :demand t
  :no-require t)

(use-package menu-bar
  :commands (menu-bar-mode)

  :hook
  ;; Disable the Menu Bar for all frames once the UI is initialized.
  (bs-first-ui-hook . (lambda () (menu-bar-mode -1))))

(use-package scroll-bar
  :commands (scroll-bar-mode)

  :hook
  ;; Disable the Scroll Bar for all frames once the UI is initialized.
  (bs-first-ui-hook . (lambda () (scroll-bar-mode -1))))

(use-package tab-bar
  :init
  ;; Only show the Tab Bar when more than one tab exists.  Set the
  ;; value directly because its Custom setter enables `tab-bar-mode'
  ;; immediately, before `bs-first-ui-hook' runs.
  (setq tab-bar-show 1)

  :hook
  ;; Enable `tab-bar-mode'.
  (bs-first-ui-hook . tab-bar-mode))

(use-package tool-bar
  :commands (tool-bar-mode)

  :hook
  ;; Disable the tool bar for all frames once the UI is initialized.
  (bs-first-ui-hook . (lambda () (tool-bar-mode -1))))

(use-package xt-mouse
  :hook
  ;; Receive mouse clicks and wheel events in terminal frames.
  (after-init-hook . xterm-mouse-mode))



;;
;; International Character Set Support (info "(emacs) International")
;;

(use-package emacs
  :when (fboundp 'pgtk-use-im-context)
  :functions (pgtk-use-im-context)

  :hook
  ;; Disable `GtkIMContext' on non-local PGTK displays (such as
  ;; `waypipe ssh', whose `WAYLAND_DISPLAY' uses a random suffix like
  ;; `wayland-L9oNqLkP4U' or differs from the daemon's display) so
  ;; remote frames do not feed keys into the host's `fcitx5' context.
  ((after-make-frame-functions window-setup-hook)
   .
   (lambda (&optional frame)
     (let* ((term (frame-terminal (or frame (selected-frame))))
            (name (or (terminal-name term) ""))
            (local (getenv "WAYLAND_DISPLAY")))
       (when (and (eq (terminal-live-p term) 'pgtk)
                  (not (string-empty-p name))
                  (or (and local
                           (not (string-empty-p local))
                           (not (equal name local)))
                      (not (string-match-p
                            "\\`\\(?:.*/\\)?wayland-[0-9]+\\'"
                            name))))
         (pgtk-use-im-context nil term)))))

  :no-require t)

(use-package mule-cmds
  :commands (set-language-environment prefer-coding-system)
  :functions (set-default-coding-systems)

  :init
  ;; Set the default coding system to UTF-8 for new buffers, files and
  ;; sub-process.
  (set-default-coding-systems 'utf-8)

  ;; Configure the language environment to UTF-8 for system messages,
  ;; input methods, and other locale-sensitive features.
  (set-language-environment "utf-8")

  ;; Prefer UTF-8 when negotiating coding systems for files,
  ;; processes, and inter-program communication.
  (prefer-coding-system 'utf-8)

  :demand t
  :no-require t)



;;
;; Major and Minor Modes (info "(emacs) Modes")
;;

(use-package bs-ext
  :hook
  ;; Guess major mode when saving the buffer.
  (after-save-hook . bs/guess-file-major-mode))



;;
;; Indentation (info "(emacs) Indentation")
;;

(use-package electric
  :config
  ;; Indent after \\`<delete>'.
  (add-to-list 'electric-indent-chars ?\^? t))

(use-package electric
  :hook
  ;; Auto re-indentation when programming.
  (prog-mode-hook . electric-indent-local-mode))

(use-package indent
  :custom
  ;; Always complete first using \\`TAB' key.
  (tab-always-indent 'complete)

  :demand t
  :no-require t)



;;
;; Commands for Human Languages (info "(emacs) Text")
;;

(use-package abbrev
  :hook
  ;; Expand defined abbreviations while editing human-language text.
  (text-mode-hook . abbrev-mode))

(use-package cape
  :commands (cape-abbrev)

  :hook
  ;; Offer defined abbreviations through
  ;; `completion-at-point-functions' in text buffers.
  (text-mode-hook
   .
   (lambda ()
     (add-hook 'completion-at-point-functions #'cape-abbrev 10 t))))

(use-package emacs
  :custom
  ;; Set the global default value of `fill-column' to 70 characters.
  ;; This serves as the baseline for line filling and wrapping
  ;; commands, while allowing major modes or hooks to override it
  ;; buffer-locally as needed.
  (fill-column 70)

  :demand t
  :no-require t)

(use-package jieba-rs
  :hook
  ;; Enable Jieba-backed word segmentation in text buffers so CJK
  ;; editing commands can move across natural word boundaries.
  (text-mode-hook . jieba-rs-mode))

(use-package paragraphs
  :custom
  ;; Ensure treat two consecutive spaces after sentence-ending
  ;; punctuation as the canonical sentence boundary.  This affects
  ;; commands such as `forward-sentence', `backward-sentence', and
  ;; filling operations, without modifying the buffer contents or
  ;; inserting extra spaces.
  (sentence-end-double-space t)

  :demand t
  :no-require t)

(use-package simple
  :hook
  ;; Enable `auto-fill-mode' in Text Mode buffers.
  (text-mode-hook . auto-fill-mode)

  ;; Set the fill column to 80 characters locally for Text Mode
  ;; buffers.
  (text-mode-hook . (lambda ()
                      (setq-local fill-column 80))))



;;
;; AsciiDoc
;;

(use-package asciidoc-mode
  :defines (asciidoc-code-lang-modes)

  :config
  ;; Map AsciiDoc source blocks whose language names do not resolve
  ;; through `major-mode-remap-alist' to their configured major
  ;; modes.
  (dolist (entry '(("lean" . nael-mode)
                   ("lean4" . nael-mode)
                   ("rust" . rust-ts-mode)
                   ("toml" . toml-ts-mode)
                   ("ts" . typescript-ts-mode)
                   ("tsx" . tsx-ts-mode)
                   ("typescript" . typescript-ts-mode)))
    (setf (alist-get (car entry)
                     asciidoc-code-lang-modes
                     nil
                     nil
                     #'string=)
          (cdr entry))))

(use-package flymake
  :hook
  ;; Enable `flymake' diagnostics backed by `asciidoctor' in AsciiDoc
  ;; buffers.
  (asciidoc-mode-hook . flymake-mode))

(use-package modus-themes
  :after (asciidoc-mode)
  :functions (modus-themes-get-color-value)

  :config
  ;; Derive `asciidoc-mode' admonition backgrounds from the active
  ;; Modus palette once `asciidoc-mode' is loaded.
  (dolist (entry
           '((asciidoc-admonition-note-face . bg-blue-nuanced)
             (asciidoc-admonition-tip-face . bg-green-nuanced)
             (asciidoc-admonition-important-face
              . bg-magenta-nuanced)
             (asciidoc-admonition-caution-face . bg-yellow-nuanced)
             (asciidoc-admonition-warning-face . bg-red-nuanced)))
    (when-let* ((bg (modus-themes-get-color-value (cdr entry))))
      (set-face-attribute (car entry) nil
                          :background bg
                          :extend t)))

  :hook
  ;; Refresh `asciidoc-mode' admonition backgrounds after Modus theme
  ;; changes.
  (modus-themes-after-load-theme-hook
   .
   (lambda ()
     (dolist (entry
              '((asciidoc-admonition-note-face . bg-blue-nuanced)
                (asciidoc-admonition-tip-face . bg-green-nuanced)
                (asciidoc-admonition-important-face
                 . bg-magenta-nuanced)
                (asciidoc-admonition-caution-face
                 . bg-yellow-nuanced)
                (asciidoc-admonition-warning-face . bg-red-nuanced)))
       (when-let* ((bg (modus-themes-get-color-value (cdr entry))))
         (set-face-attribute (car entry) nil
                             :background bg
                             :extend t))))))



;;
;; Markdown
;;

(use-package bs-edit-indirect
  :after (markdown-mode)
  :defines (markdown-mode-map)

  :bind
  ( :map markdown-mode-map
    ;; Edit the fenced code block at point in a separate buffer.
    ("C-c '" . bs-edit-indirect-markdown-code-block)))

(use-package bs-edit-indirect
  :after (markdown-ts-mode)
  :defines (markdown-ts-mode-map)

  :bind
  ( :map markdown-ts-mode-map
    ;; Edit the fenced code block at point in a separate buffer.
    ("C-c '" . bs-edit-indirect-markdown-code-block)))

(use-package files
  :config
  ;; Replace `markdown-mode' with `markdown-ts-mode' When a buffer
  ;; would normally activate `markdown-mode'.
  (add-to-list 'major-mode-remap-alist
               '(markdown-mode . markdown-ts-mode)
               t))

(use-package grip-mode
  :commands (grip-mode)

  :custom
  ;; Prefer an embedded WebKit preview when Emacs supports xwidgets.
  (grip-preview-in-webkit t))

(use-package simple
  :hook
  ;; Enable `auto-fill-mode' in `markdown-ts-mode' buffers.
  (markdown-ts-mode-hook . auto-fill-mode)

  ;; Set the fill column to 80 characters locally for
  ;; `markdown-ts-mode' buffers.
  (markdown-ts-mode-hook . (lambda ()
                             (setq-local fill-column 80))))



;;
;; Org Text
;;

(use-package mbtype-org
  :hook
  ;; Apply MBType typography in Org buffers: Sans headings, Serif
  ;; prose and quotes, Caps tags and task keywords, and Monospace
  ;; code, blocks, and tables.
  (org-mode-hook . mbtype-org-mode))

(use-package olivetti
  :commands (olivetti-mode)
  :defines (org-directory)

  :hook
  ;; Center prose notes with soft wrapping and the EPUB line spacing.
  ;; Keep task files and project documentation in their usual layout.
  (org-mode-hook
   .
   (lambda ()
     (when (and buffer-file-name
                (file-in-directory-p
                 buffer-file-name (bs-path* org-directory "notes")))
       (setq-local line-spacing 0.2)
       (olivetti-mode +1)))))

(use-package org
  :after (bs-lib)

  :preface
  ;; Set the shared root before deferred packages derive their paths.
  (setq org-directory (bs-path "~/doc/org/"))

  :init
  ;; Create the shared root at runtime, avoiding filesystem changes
  ;; during byte compilation.
  (bs-path* org-directory))

(use-package simple
  :hook
  ;; Set the fill column to 80 characters locally for `org-mode'
  ;; buffers.  Hard wrapping is inherited from `text-mode-hook'.
  (org-mode-hook . (lambda ()
                     (setq-local fill-column 80))))



;;
;; Editing Programs (info "(emacs) Programs")
;;

(use-package abbrev
  :hook
  ;; Expand mode-specific abbreviations while editing programs.
  (prog-mode-hook . abbrev-mode))

(use-package apheleia
  :hook
  ;; `apheleia' formats code using external formatter via a
  ;; non-blocking pipeline, typically on save, without interfering
  ;; with interactive editing or modifying buffers outside explicit
  ;; formatting events.
  (prog-mode-hook . apheleia-mode))

(use-package cape
  :commands (cape-abbrev
             cape-dabbrev
             cape-file)

  :hook
  ;; Register abbrev, dabbrev, and file CAPF backends in programming
  ;; buffers.
  (prog-mode-hook
   .
   (lambda ()
     ;; Offer explicitly defined abbreviations before loosely matched
     ;; words from the current buffer.
     (add-hook 'completion-at-point-functions #'cape-abbrev 10 t)

     ;; Make symbols that already exist in the current buffer
     ;; immediately reusable during editing.
     (add-hook 'completion-at-point-functions #'cape-dabbrev 20 t)

     ;; Allow file path completion.
     (add-hook 'completion-at-point-functions #'cape-file -10 t))))

(use-package consult-eglot-embark
  :after (eglot embark)

  :hook
  ;; Enable `consult-eglot-embark-mode' for buffers managed by
  ;; `eglot'.
  (eglot-managed-mode-hook . consult-eglot-embark-mode))

(use-package consult-imenu
  :bind
  ( :map global-map
    ;; Replace `imenu' with `consult-imenu' to provide better go to
    ;; experience.
    ([remap imenu] . consult-imenu)))

(use-package corfu
  :custom
  ;; Enable cycling for `corfu-next' and `corfu-previous'.
  (corfu-cycle t)

  ;; Define behavior when there is an exact match among completion
  ;; candidates.
  (corfu-on-exact-match 'insert)

  ;; Control which candidate is preselected when the completion menu
  ;; appears.
  (corfu-preselect 'prompt)

  ;; Do not preview the currently selected completion candidate in the
  ;; buffer.
  (corfu-preview-current nil)

  ;; Keep the completion menu open when moving across word or symbol
  ;; boundaries, instead of quitting immediately at a boundary.
  (corfu-quit-at-boundary nil)

  ;; Keep the completion menu active even when there is no matching
  ;; candidate, allowing further input without closing the popup.
  (corfu-quit-no-match nil))

(use-package corfu
  :hook
  ;; Support incremental code writing by keeping completion available
  ;; as part of the normal editing flow, so identifiers can be refined
  ;; and reused without interrupting typing.
  (prog-mode-hook . corfu-mode))

(use-package corfu-echo
  :after (corfu)
  :commands (corfu-echo-mode)

  :custom
  ;; Display after a shorter delay.
  (corfu-echo-delay 0.5)

  :config
  ;; Display candidate documentation in echo area.
  (corfu-echo-mode +1))

(use-package corfu-history
  :after (corfu)
  :commands (corfu-history-mode)

  :config
  ;; Sort `corfu' candidates by history.
  (corfu-history-mode +1))

(use-package corfu-popupinfo
  :after (corfu)
  :commands (corfu-popupinfo-mode)

  :custom
  ;; Display after a short delay to prevent excessive flicker during
  ;; rapid switching and appearing too late.
  (corfu-popupinfo-delay 0.5)

  :config
  ;; Display candidate documentation in child frame.
  (corfu-popupinfo-mode +1))

(use-package eglot
  :after (cape)
  :functions (cape-wrap-nonexclusive)

  :config
  ;; Allow language-server completions to coexist with other
  ;; completion sources instead of monopolizing the candidate space.
  (advice-add 'eglot-completion-at-point
              :around #'cape-wrap-nonexclusive))

(use-package eglot-booster
  :hook
  ;; Enhance `eglot' communication and processing pipeline to reduce
  ;; latency and improve responsiveness, without changing LSP
  ;; semantics or server behavior.
  (eglot-managed-mode-hook . eglot-booster-mode))

(use-package eldoc-box
  :hook
  ;; Display `eldoc' documentation in a child frame near point on
  ;; hover, providing contextual information without using the echo
  ;; area or modifying buffer content.
  (eldoc-mode-hook . eldoc-box-hover-at-point-mode))

(use-package elec-pair
  :hook
  ;; Automatically insert matching delimiters in programming buffers.
  (prog-mode-hook . electric-pair-local-mode))

(use-package hideshow
  :hook
  ;; Allow folding and unfolding of code blocks.
  (prog-mode-hook . hs-minor-mode))

(use-package hl-todo
  :hook
  ;; Treat TODO markers as active signals during development, not
  ;; passive comments to be rediscovered later.
  (prog-mode-hook . hl-todo-mode))

(use-package modus-themes
  :after (hl-todo)
  :defines (hl-todo-keyword-faces)

  :config
  ;; Apply local `hl-todo' keyword face overrides after Modus theme
  ;; defaults take effect.
  (dolist (entry '(("CNCL" . warning)
                   ("WAIT" . warning)))
    (setf (alist-get (car entry)
                     hl-todo-keyword-faces
                     nil
                     nil
                     #'string=)
          (cdr entry)))

  :hook
  ;; Reapply local `hl-todo' keyword face overrides after Modus theme
  ;; changes.
  (modus-themes-after-load-theme-hook
   .
   (lambda ()
     (dolist (entry '(("CNCL" . warning)
                      ("WAIT" . warning)))
       (setf (alist-get (car entry)
                        hl-todo-keyword-faces
                        nil
                        nil
                        #'string=)
             (cdr entry))))))

(use-package modus-themes
  :after (quiver-mode)
  :functions (modus-themes-get-color-value quiver-refresh)

  :config
  ;; Derive `quiver' stroke and highlight faces from the active Modus
  ;; palette once `quiver-mode' is loaded.
  (when-let* ((fg (modus-themes-get-color-value 'cyan))
              (bg-def
               (modus-themes-get-color-value 'bg-cyan-subtle))
              (fg-def (modus-themes-get-color-value 'fg-main))
              (bg-ref
               (modus-themes-get-color-value 'bg-cyan-nuanced)))
    (set-face-attribute 'quiver-stroke nil :foreground fg)
    (set-face-attribute 'quiver-definition nil
                        :inherit 'unspecified
                        :background bg-def
                        :foreground fg-def
                        :weight 'semibold)
    (set-face-attribute 'quiver-reference nil
                        :inherit 'unspecified
                        :background bg-ref))

  :hook
  ;; Refresh `quiver' faces and redraw active native arrows after
  ;; Modus theme changes.
  (modus-themes-after-load-theme-hook
   .
   (lambda ()
     (when-let* ((fg (modus-themes-get-color-value 'cyan))
                 (bg-def
                  (modus-themes-get-color-value 'bg-cyan-subtle))
                 (fg-def (modus-themes-get-color-value 'fg-main))
                 (bg-ref
                  (modus-themes-get-color-value 'bg-cyan-nuanced)))
       (set-face-attribute 'quiver-stroke nil :foreground fg)
       (set-face-attribute 'quiver-definition nil
                           :inherit 'unspecified
                           :background bg-def
                           :foreground fg-def
                           :weight 'semibold)
       (set-face-attribute 'quiver-reference nil
                           :inherit 'unspecified
                           :background bg-ref)
       (quiver-refresh)))))

(use-package nerd-icons-corfu
  :after (corfu)
  :commands (nerd-icons-corfu-formatter)

  :custom
  ;; Support faster completion decisions by encoding semantic hints
  ;; visually, so candidate type recognition does not rely solely on
  ;; reading text.
  (corfu-margin-formatters '(nerd-icons-corfu-formatter)))

(use-package newcomment
  :hook
  ;; Restrict auto-fill behavior to comments only in programming
  ;; buffers.  When non-nil, `comment-auto-fill-only-comments' ensures
  ;; that automatic line breaking applies exclusively within comment
  ;; syntax, leaving code lines unaffected.
  (prog-mode-hook
   .
   (lambda ()
     (setq-local comment-auto-fill-only-comments t))))

(use-package puni
  :bind
  ( :map puni-mode-map
    ;; Pull the following sexp into the current delimiter pair
    ;; (ParEdit-style forward slurp).
    ("C-)" . puni-slurp-forward)
    ("C-<right>" . puni-slurp-forward)

    ;; Push the last sexp out of the current delimiter pair
    ;; (ParEdit-style forward barf).
    ("C-}" . puni-barf-forward)
    ("C-<left>" . puni-barf-forward)

    ;; Pull the preceding sexp into the current delimiter pair
    ;; (ParEdit-style backward slurp).
    ("C-(" . puni-slurp-backward)
    ("C-M-<left>" . puni-slurp-backward)

    ;; Push the first sexp out of the current delimiter pair
    ;; (ParEdit-style backward barf).
    ("C-{" . puni-barf-backward)
    ("C-M-<right>" . puni-barf-backward)

    ;; Wrap the following sexp in parentheses.
    ("M-(" . puni-wrap-round)

    ;; Remove the delimiters of the sexp around point.
    ("M-s" . puni-splice)

    ;; Kill sexps before or after point in the current list, then
    ;; splice the enclosing delimiters.
    ("M-<up>" . puni-splice-killing-backward)
    ("M-<down>" . puni-splice-killing-forward)

    ;; Replace the enclosing sexp with the sexp at or after point.
    ("M-r" . puni-raise)

    ;; Split the enclosing list into two sexps at point.
    ("M-S" . puni-split)

    ;; Exchange the two closest outer enclosing forms around point.
    ("M-?" . puni-convolute))

  :hook
  ;; Keep delimiters balanced across programming buffers without
  ;; language-specific paren modes.
  (prog-mode-hook . puni-mode))

(use-package quiver
  :custom
  ;; Route binding arrows around displayed glyphs and existing paths
  ;; when space permits.
  (quiver-routing 'obstacle-aware))

(use-package quiver-eglot
  :hook
  ;; Enable semantic binding arrows in buffers managed by `eglot'.
  (eglot-managed-mode-hook . quiver-eglot-setup))

(use-package rainbow-delimiters
  :hook
  ;; Colorful parentheses.
  (prog-mode-hook . rainbow-delimiters-mode))

(use-package simple
  :hook
  ;; Enable `auto-fill-mode' in Prog Mode buffers.
  (prog-mode-hook . auto-fill-mode))

(use-package subword
  :hook
  ;; Improve cursor movement by treating Camel-case sub-words as
  ;; separate units.
  (prog-mode-hook . subword-mode))

(use-package whitespace
  :hook
  ;; Make invisible formatting issues visible during code writing, so
  ;; unintended whitespace becomes apparent early and can be corrected
  ;; as part of normal editing rather than discovered later.
  (prog-mode-hook . whitespace-mode))



;;
;; C/C++ Programs
;;

(use-package c-ts-mode
  :commands (c-ts-mode c++-ts-mode))

(use-package eglot
  :hook
  ;; Automatically start or reuse an `eglot' session for classic C/C++
  ;; major modes derived from `cc-mode'.
  ((c-mode-hook c++-mode-hook c-or-c++-mode-hook)
   .
   eglot-ensure))

(use-package eglot
  :hook
  ;; Automatically start or reuse an `eglot' session for Tree-sitter
  ;; based C/C++ modes.
  ((c-ts-mode-hook c++-ts-mode-hook)
   .
   eglot-ensure))

(use-package files
  :config
  ;; Replace C Modes with Tree-Sitter based C Modes When a buffer
  ;; would normally activate them.
  (add-to-list 'major-mode-remap-alist '(c-mode . c-ts-mode) t)
  (add-to-list 'major-mode-remap-alist '(c++-mode . c++-ts-mode) t))



;;
;; Common Lisp Programs
;;

(use-package corfu
  :hook
  ;; Favor incremental construction of Lisp forms by keeping symbol
  ;; completion available during expression-oriented editing.
  (lisp-mode-hook . corfu-mode))

(use-package elec-pair
  :hook
  ;; Automatically insert matching delimiters in SLY REPL buffers.
  (sly-mrepl-mode-hook . electric-pair-local-mode))

(use-package puni
  :hook
  ;; Keep delimiters balanced in SLY REPL buffers.
  (sly-mrepl-mode-hook . puni-mode))

(use-package sly ;; (info "(sly) Top")
  :commands (sly sly-setup)

  :custom
  ;; Default to using SBCL as the Common Lisp implementation.
  (inferior-lisp-program "sbcl")

  :init
  ;; Load `sly' contrib packages before running `sly'.
  (advice-add 'sly :before #'sly-setup)

  :config
  ;; Register the `sly' contrib packages we want to use.
  (dolist (feature '(sly-asdf
                     sly-macrostep
                     sly-named-readtables
                     sly-stepper))
    (add-to-list 'sly-contribs feature t)))

(use-package sly-completion
  :custom
  ;; Use the standard completion UI instead of the global,
  ;; Lisp-specific symbol completion interface from `sly'.
  (sly-symbol-completion-mode nil))

(use-package sly-mrepl
  :after (bs-lib)

  :custom
  ;; Store persistent data in our state directory.
  (sly-mrepl-history-file-name
   (bs-path* bs-state-directory "sly/mrepl-history.el")))



;;
;; Emacs Lisp Programs
;;

(use-package pp
  :config
  ;; Add a display buffer rule to make Macroexpand buffers shown in a
  ;; side window at the bottom of the current buffer with its height
  ;; set to 33% of the total buffer height.
  (add-to-list 'display-buffer-alist
               '("\\*Pp Macroexpand Output\\*"
                 (display-buffer-reuse-window
                  display-buffer-below-selected)
                 (window-height . 0.35)))

  :bind
  ( :map ctl-x-map
    ;; Press \\`C-x M-e' to expand macro-expression.
    ("M-e" . pp-macroexpand-last-sexp)))

(use-package quiver-elisp
  :config
  ;; Preload `cl-extra' so `cl-some' does not autoload compiled
  ;; bytecode while `quiver-elisp--analyze' binds `read-circle' nil.
  (require 'cl-extra)

  :hook
  ;; Enable semantic binding arrows in Emacs Lisp buffers using the
  ;; built-in `elisp-scope' analyzer.
  ((emacs-lisp-mode-hook lisp-interaction-mode-hook)
   .
   quiver-elisp-setup))



;;
;; Haskell Programs
;;

(use-package curry-mode
  :commands (curry-mode))

(use-package eglot
  :hook
  ;; Automatically start or reuse an `eglot' session for Haskell
  ;; buffers.
  ((curry-mode-hook haskell-mode-hook) . eglot-ensure))

(use-package files
  :config
  ;; Replace `haskell-mode' with `curry-mode' when a buffer would
  ;; normally activate `haskell-mode'.
  (add-to-list 'major-mode-remap-alist
               '(haskell-mode . curry-mode)
               t))

(use-package haskell-mode
  :mode
  ;; Associate Haskell files with `haskell-mode'.
  ("\\.l?hs\\'" . haskell-mode))

(use-package project
  :defines (project-vc-extra-root-markers)

  :config
  ;; Recognize Cabal and Stack workspace roots outside VC repos.
  (dolist (marker '("cabal.project" "stack.yaml"))
    (add-to-list 'project-vc-extra-root-markers marker t)))



;;
;; JavaScript Programs
;;

(use-package eglot
  :after (js)

  :config
  ;; Use TypeScript 7's native language server for JavaScript and JSX
  ;; buffers.
  (add-to-list 'eglot-server-programs
               '(((js-mode :language-id "javascript")
                  (js-ts-mode :language-id "javascript"))
                 .
                 ("tsc" "--lsp" "--stdio")))

  :hook
  ;; Automatically start or reuse an `eglot' session for JavaScript
  ;; buffers.
  ((js-mode-hook js-ts-mode-hook)
   .
   eglot-ensure))

(use-package files
  :config
  ;; Replace `js-mode' with `js-ts-mode' when a buffer would normally
  ;; activate `js-mode'.
  (add-to-list 'major-mode-remap-alist '(js-mode . js-ts-mode) t))

(use-package js
  :mode
  ;; Associate JavaScript source files with `js-mode'.
  ("\\.\\(?:[cm]?js\\|jsx\\)\\'" . js-mode))

(use-package termint
  :after (js)
  :defines (js-mode-map js-ts-mode-map termint-node-map)

  :config
  ;; Define a Node.js REPL schema at runtime to avoid macro-expanding
  ;; `termint-define' inside a closure during native compilation.
  (eval
   '(termint-define "node" "node"
                    :bracketed-paste-p t
                    :source-syntax ".load {{file}}")
   t)

  ;; Bind Node.js REPL commands under \\`C-c m r'.
  (keymap-set js-mode-map "C-c m r" termint-node-map)
  (keymap-set js-ts-mode-map "C-c m r" termint-node-map)

  ;; Show Node.js REPL buffers in the shared bottom side window.
  ;; Match by buffer name because `termint' displays a new `ghostel'
  ;; buffer before `ghostel-exec' enables `ghostel-mode'.
  (add-to-list 'display-buffer-alist
               '("\\`\\*node\\*"
                 (display-buffer-in-side-window)
                 (side . bottom)
                 (slot . 0)
                 (window-height . 0.35)))

  :demand t)



;;
;; JSON Programs
;;

(use-package eglot
  :hook
  ;; Automatically start or reuse an `eglot' session for JSON buffers.
  (js-json-mode-hook . eglot-ensure))

(use-package eglot
  :hook
  ;; Automatically start or reuse an `eglot' session for Tree-sitter
  ;; JSON buffers.
  (json-ts-mode-hook . eglot-ensure))

(use-package files
  :config
  ;; Replace `js-json-mode' with `json-ts-mode' when a buffer would
  ;; normally activate `js-json-mode'.
  (add-to-list 'major-mode-remap-alist
               '(js-json-mode . json-ts-mode)
               t))

(use-package js
  :mode
  ;; Associate JSON-family files with `js-json-mode'.
  ("\\.json\\(?:ld\\)?\\'" . js-json-mode)
  ("\\.\\(?:geo\\|topo\\)json\\'" . js-json-mode)
  ("\\.\\(?:avsc\\|har\\|ipynb\\|sarif\\|webmanifest\\)\\'"
   .
   js-json-mode))

(use-package json-ts-mode
  :commands (json-ts-mode))



;;
;; Lean Programs
;;

(use-package cape
  :hook
  ;; Remove `cape-abbrev' in `nael-mode' because Nael abbrev tables
  ;; use the `:regexp' property and provide `nael-abbrev-capf'
  ;; instead.
  (nael-mode-hook
   .
   (lambda ()
     (remove-hook 'completion-at-point-functions #'cape-abbrev t))))

(use-package eglot
  :hook
  ;; Automatically start or reuse an `eglot' session for Lean buffers.
  (nael-mode-hook . eglot-ensure))

(use-package nael
  :mode
  ;; Associate Lean source files with `nael-mode'.
  ("\\.lean\\'" . nael-mode))

(use-package project
  :defines (project-vc-extra-root-markers)

  :config
  ;; Recognize Lean 4 Lake and toolchain roots outside VC repos.
  (dolist (marker '("lean-toolchain" "lakefile.toml" "lakefile.lean"))
    (add-to-list 'project-vc-extra-root-markers marker t)))



;;
;; Nix Programs
;;

(use-package bs-edit-indirect
  :after (nix-mode)
  :defines (nix-mode-map)

  :bind
  ( :map nix-mode-map
    ;; Edit the literal string at point in a separate buffer.
    ("C-c '" . bs-edit-indirect-nix-literal-string)))

(use-package bs-edit-indirect
  :after (nix-ts-mode)
  :defines (nix-ts-mode-map)

  :bind
  ( :map nix-ts-mode-map
    ;; Edit the literal string at point in a separate buffer.
    ("C-c '" . bs-edit-indirect-nix-literal-string)))

(use-package eglot
  :hook
  ;; Automatically start or reuse an `eglot' session for Nix buffers.
  (nix-mode-hook . eglot-ensure))

(use-package eglot
  :hook
  ;; Automatically start or reuse an `eglot' session for Tree-sitter
  ;; Nix buffers.
  (nix-ts-mode-hook . eglot-ensure))

(use-package files
  :config
  ;; Replace `nix-mode' with `nix-ts-mode' When a buffer would
  ;; normally activate `nix-mode'.
  (add-to-list 'major-mode-remap-alist '(nix-mode . nix-ts-mode) t))

(use-package nix-mode
  ;; Associate nix files with `nix-mode'.
  :mode
  ("\\.nix\\'" . nix-mode))

(use-package nix-ts-mode
  :commands (nix-ts-mode))

(use-package termint
  :after (nix-ts-mode)
  :defines (nix-ts-mode-map termint-nix-map)

  :config
  ;; Define a Nix REPL schema that loads the enclosing flake root
  ;; when present.  Disable bracketed paste because `nix repl' uses
  ;; `editline', which leaks `0~' and `1~' escape fragments.
  (eval
   '(termint-define
     "nix"
     (lambda ()
       (if-let* ((root (locate-dominating-file default-directory
                                               "flake.nix")))
           (format "nix repl %s"
                   (shell-quote-argument (expand-file-name root)))
         "nix repl"))
     :bracketed-paste-p nil
     :source-syntax "import {{file}}")
   t)

  ;; Bind Nix REPL commands under \\`C-c m r'.
  (keymap-set nix-ts-mode-map "C-c m r" termint-nix-map)

  ;; Show Nix REPL buffers in the shared bottom side window.  Match
  ;; by buffer name because `termint' displays a new `ghostel' buffer
  ;; before `ghostel-exec' enables `ghostel-mode'.
  (add-to-list 'display-buffer-alist
               '("\\`\\*nix\\*"
                 (display-buffer-in-side-window)
                 (side . bottom)
                 (slot . 0)
                 (window-height . 0.35)))

  :demand t)



;;
;; Python Programs
;;

(use-package eglot
  :hook
  ;; Automatically start or reuse an `eglot' session for Python
  ;; buffers.
  (python-mode-hook . eglot-ensure)
  (python-ts-mode-hook . eglot-ensure))

(use-package files
  :config
  ;; Replace `python-mode' with `python-ts-mode' When a buffer would
  ;; normally activate `python-mode'.
  (add-to-list 'major-mode-remap-alist
               '(python-mode . python-ts-mode)
               t))

(use-package python
  :commands (python-ts-mode)

  :mode
  ;; Associate Python source files (including .pyi and .pyw) with
  ;; `python-ts-mode', ensuring Tree-sitter support for all matching
  ;; files.
  ("\\.py[iw]?\\'" . python-mode))

(use-package termint
  :after (python)
  :defines (python-base-mode-map
            termint-ipython-map
            termint-ipython-source-syntax-template)
  :functions (termint-ipython-cmd-function)

  :config
  ;; Define an IPython REPL schema using the project virtualenv
  ;; binary when available, falling back to the global `ipython'.
  ;; Send a trailing blank line for multiline blocks so indented
  ;; suites execute immediately.
  (eval
   '(termint-define
     "ipython"
     #'termint-ipython-cmd-function
     :bracketed-paste-p t
     :end-pattern '(:single-line "\r" :multi-lines "\r\r")
     :source-syntax termint-ipython-source-syntax-template)
   t)

  ;; Bind Python REPL commands under \\`C-c m r'.
  (keymap-set python-base-mode-map "C-c m r" termint-ipython-map)

  ;; Show IPython REPL buffers in the shared bottom side window.
  ;; Match by buffer name because `termint' displays a new `ghostel'
  ;; buffer before `ghostel-exec' enables `ghostel-mode'.
  (add-to-list 'display-buffer-alist
               '("\\`\\*ipython\\*"
                 (display-buffer-in-side-window)
                 (side . bottom)
                 (slot . 0)
                 (window-height . 0.35)))

  :demand t)



;;
;; Rust Programs
;;

(use-package eglot
  :hook
  ;; Automatically start or reuse an `eglot' session for Rust buffers.
  (rust-ts-mode-hook . eglot-ensure)

  ;; Run Clippy for diagnostics through `rust-analyzer'.
  (rust-ts-mode-hook
   .
   (lambda ()
     (setq-local eglot-workspace-configuration
                 '(:rust-analyzer (:check (:command "clippy")))))))

(use-package project
  :defines (project-vc-extra-root-markers)

  :config
  ;; Recognize Cargo workspace roots outside VC repos without
  ;; splitting workspace member crates on `Cargo.toml'.
  (add-to-list 'project-vc-extra-root-markers "Cargo.lock" t))

(use-package rust-ts-mode
  :mode
  ;; Associate Rust source files with `rust-ts-mode'.
  ("\\.rs\\'" . rust-ts-mode))



;;
;; Scheme Programs
;;

(use-package elec-pair
  :hook
  ;; Automatically insert matching delimiters in Geiser REPL buffers.
  (geiser-repl-mode-hook . electric-pair-local-mode))

(use-package flymake-guile
  :commands (flymake-guile)
  :defines (geiser-impl--implementation)

  :hook
  ;; Enable `guild compile' diagnostics only for Guile buffers so
  ;; Chez Scheme files are not checked with Guile.
  (geiser-mode-hook
   .
   (lambda ()
     (when (eq geiser-impl--implementation 'guile)
       (flymake-guile)))))

(use-package geiser-impl
  :custom
  ;; Enable both Guile and Chez Scheme backends, defaulting to Guile
  ;; when Geiser cannot infer the implementation automatically.
  (geiser-active-implementations '(guile chez))
  (geiser-default-implementation 'guile))

(use-package geiser-repl ;; (info "(geiser) Top")
  :after (bs-lib)

  :custom
  ;; Store persistent data in our state directory.
  (geiser-repl-history-filename (bs-path bs-state-directory
                                         "geiser_history")))

(use-package macrostep-geiser
  :hook
  ;; Expand Scheme macros through Geiser in source buffers.
  (geiser-mode-hook . macrostep-geiser-setup))

(use-package macrostep-geiser
  :hook
  ;; Expand Scheme macros through Geiser in REPL buffers.
  (geiser-repl-mode-hook . macrostep-geiser-setup))

(use-package project
  :defines (project-vc-extra-root-markers)

  :config
  ;; Recognize Guix and Guile Hall project roots outside VC repos.
  (dolist (marker '("guix.scm" "hall.scm"))
    (add-to-list 'project-vc-extra-root-markers marker t)))

(use-package puni
  :hook
  ;; Keep delimiters balanced in Geiser REPL buffers.
  (geiser-repl-mode-hook . puni-mode))

(use-package scheme
  :mode
  ;; Associate R6RS Scheme program files with `scheme-mode'.
  ("\\.sps\\'" . scheme-mode))



;;
;; Shell Programs
;;

(use-package termint
  :after (sh-script)
  :defines (bash-ts-mode-map
            sh-mode-map
            termint-bash-map
            termint-bash-source-syntax-template)

  :config
  ;; Define a Bash REPL schema for interactive shell scripting.
  (eval
   '(termint-define
     "bash"
     "bash"
     :bracketed-paste-p t
     :source-syntax termint-bash-source-syntax-template)
   t)

  ;; Bind Bash REPL commands under \\`C-c m r'.
  (keymap-set sh-mode-map "C-c m r" termint-bash-map)
  (keymap-set bash-ts-mode-map "C-c m r" termint-bash-map)

  ;; Show Bash REPL buffers in the shared bottom side window.  Match
  ;; by buffer name because `termint' displays a new `ghostel' buffer
  ;; before `ghostel-exec' enables `ghostel-mode'.
  (add-to-list 'display-buffer-alist
               '("\\`\\*bash\\*"
                 (display-buffer-in-side-window)
                 (side . bottom)
                 (slot . 0)
                 (window-height . 0.35)))

  :demand t)



;;
;; TOML Programs
;;

(use-package apheleia
  :hook
  ;; `toml-ts-mode' derives from Text Mode, so enable save formatting
  ;; explicitly.
  (toml-ts-mode-hook . apheleia-mode))

(use-package corfu
  :hook
  ;; `toml-ts-mode' derives from Text Mode, so enable completion
  ;; explicitly.
  (toml-ts-mode-hook . corfu-mode))

(use-package eglot
  :hook
  ;; Automatically start or reuse an `eglot' session for TOML buffers.
  (toml-ts-mode-hook . eglot-ensure))

(use-package toml-ts-mode
  :mode
  ;; Associate TOML configuration files with `toml-ts-mode'.
  ("\\.toml\\'" . toml-ts-mode))



;;
;; TypeScript Programs
;;

(use-package eglot
  :after (typescript-ts-mode)

  :config
  ;; Use TypeScript 7's native language server for TypeScript and TSX
  ;; buffers.
  (add-to-list 'eglot-server-programs
               '(((typescript-ts-mode :language-id "typescript")
                  (tsx-ts-mode :language-id "typescriptreact"))
                 .
                 ("tsc" "--lsp" "--stdio")))

  :hook
  ;; Automatically start or reuse an `eglot' session for TypeScript
  ;; and TSX buffers.
  ((typescript-ts-mode-hook tsx-ts-mode-hook)
   .
   eglot-ensure))

(use-package termint
  :after (typescript-ts-mode)
  :defines (termint-tsx-map
            tsx-ts-mode-map
            typescript-ts-mode-map)

  :config
  ;; Define a TypeScript REPL schema backed by `tsx'.  Wrap
  ;; multiline snippets in Node's `.editor' mode because `tsx'
  ;; transforms line-by-line input and `.load' fails on multiline
  ;; typed blocks.
  (eval
   '(termint-define
     "tsx"
     "tsx"
     :bracketed-paste-p nil
     :start-pattern '(:single-line "" :multi-lines ".editor\r")
     :end-pattern '(:single-line "\r" :multi-lines "\r\C-d"))
   t)

  ;; Bind TypeScript REPL commands under \\`C-c m r'.
  (keymap-set typescript-ts-mode-map "C-c m r" termint-tsx-map)
  (keymap-set tsx-ts-mode-map "C-c m r" termint-tsx-map)

  ;; Show TypeScript REPL buffers in the shared bottom side window.
  ;; Match by buffer name because `termint' displays a new `ghostel'
  ;; buffer before `ghostel-exec' enables `ghostel-mode'.
  (add-to-list 'display-buffer-alist
               '("\\`\\*tsx\\*"
                 (display-buffer-in-side-window)
                 (side . bottom)
                 (slot . 0)
                 (window-height . 0.35)))

  :demand t)

(use-package typescript-ts-mode
  :mode
  ;; Associate TypeScript source files with their Tree-sitter modes.
  ("\\.[cm]?ts\\'" . typescript-ts-mode)
  ("\\.tsx\\'" . tsx-ts-mode))



;;
;; Compiling and Testing Programs (info "(emacs) Building")
;;

(use-package consult
  :bind
  ( :map goto-map
    ;; Go to matched grep search result.
    ("g" . consult-grep)

    ;; Go to matched ripgrep search result.
    ("r" . consult-ripgrep)))

(use-package consult-flymake
  :after (flymake)

  :bind
  ( :map flymake-mode-map
    ;; Show `flymake' diagnostics when pressing \\`C-c !'.
    ("C-c !" . consult-flymake)))

(use-package flymake
  :hook
  ;; Enable `flymake'.
  (prog-mode-hook . flymake-mode))

(use-package flymake-popon
  :functions (flymake-eldoc-function)

  :hook
  ;; Enable `flymake-popon-mode' whenever `flymake-mode' is active.
  ;; Diagnostic messages are displayed in a child frame (posframe)
  ;; near point, improving visibility while leaving the echo area
  ;; untouched.  Fallback to `popon' if the graphic is unavailable.
  (flymake-mode-hook . flymake-popon-mode)

  ;; Avoid duplicating diagnostic messages between `flymake-popon' and
  ;; `eldoc-box', since both would otherwise present the same
  ;; information in separate frames.
  (flymake-mode-hook
   .
   (lambda ()
     (remove-hook 'eldoc-documentation-functions
                  #'flymake-eldoc-function
                  t))))

(use-package startup
  :custom
  ;; Clearing the *scratch* buffer.
  (initial-scratch-message nil)

  :demand t
  :no-require t)



;;
;; Maintaining Large Programs (info "(emacs) Maintaining")
;;

(use-package bs-project
  :after (tabspaces)

  :bind
  ;; Allow to switch to a new project tab when find file in the new
  ;; project.
  ([remap project-find-file] . bs-project-find-file))

(use-package citre
  :commands (citre-auto-enable-citre-mode)

  :custom
  ;; Enable our `citre' back-ends.
  (citre-auto-enable-citre-mode-backends '(global tags))

  ;; Let auto enabling `citre-mode' behavior work for certain modes.
  (citre-auto-enable-citre-mode-modes '(prog-mode))

  :bind
  ( :map ctl-c-c-map
    ;; Jump to the definition at point using the tags database when
    ;; press \\`C-c c j'.
    ("j" . citre-jump)

    ;; Peek definitions at point using an ace-style selection
    ;; interface when press \\`C-c c p', without leaving the current
    ;; buffer.
    ("p" . citre-ace-peek)))

(use-package citre-config
  :demand t)

(use-package citre-ctags
  :after (citre)

  :custom
  ;; Always use one location to create a tags file.
  (citre-default-create-tags-file-location 'global-cache)

  ;; Use ctags options generated by `citre' directly, rather than
  ;; editing them further.
  (citre-edit-ctags-options-manually nil)

  :bind
  ( :map ctl-c-c-map
    ;; Update the tags file associated with the current buffer or
    ;; project context when press \\`C-c c u'.
    ("u" . citre-update-this-tags-file)))

(use-package citre-ui-jump
  :after (citre)

  :bind
  ( :map ctl-c-c-map
    ;; Jump back to the previous location in the `citre' jump stack
    ;; when press \\`C-c c J'.
    ("J" . citre-jump-back)))

(use-package consult-project-extra
  :after (consult project)

  :bind
  ( :map ctl-c-p-map
    ;; Find a file in the current project via `consult-project-extra'.
    ("f" . consult-project-extra-find)))

(use-package diff-hl
  :hook
  ;; Enable `diff-hl-mode' when visiting a file.
  (find-file-hook . diff-hl-mode))

(use-package diff-hl
  :after (magit)
  :commands (diff-hl-magit-post-refresh)

  :config
  ;; Synchronize `diff-hl' after the `magit' auto-revert pass, so file
  ;; buffers observe the refreshed Git state.
  (add-hook 'magit-post-refresh-hook #'diff-hl-magit-post-refresh t))

(use-package diff-hl-flydiff
  :hook
  ;; Enable live diff updates while editing.
  (diff-hl-mode-hook . diff-hl-flydiff-mode))

(use-package display-fill-column-indicator
  :hook
  ;; Treat commit messages as constrained prose that benefits from
  ;; immediate visual guidance, not as free-form text to be fixed
  ;; later.
  (git-commit-mode-hook . display-fill-column-indicator-mode))

(use-package envrc
  :hook
  ;; Enable `envrc-global-mode' when the first file is visited.  This
  ;; activates direnv-based environment loading for all subsequent
  ;; buffers, ensuring that project-local environment variables are
  ;; applied automatically without affecting startup performance.
  (bs-first-file-hook . envrc-global-mode))

(use-package ghostel-dwim
  :after (project)

  :bind
  ( :map global-map
    ;; Use `ghostel' to create shell based on project root.
    ([remap project-shell] . ghostel-dwim-project)

    :map ctl-c-p-map
    ;; Switch to a `ghostel' buffer associated with the current
    ;; project.
    ("C-s" . ghostel-dwim-project-switch)

    ;; Reuse an idle `ghostel' session for the current project or
    ;; create one.
    ("s" . ghostel-dwim-project)))

(use-package git-commit
  :custom
  ;; Enforce a concise commit subject line to encourage clear,
  ;; scannable commit history and improve readability in tools that
  ;; display summaries in constrained layouts.
  (git-commit-summary-max-length 68)

  :hook
  ;; Use a wider text column for commit message bodies to support
  ;; well-structured explanations while keeping the subject line
  ;; visually and semantically distinct.
  (git-commit-mode-hook . (lambda ()
                            (setq-local fill-column 72))))

(use-package magit
  :after (bs-ext)
  :commands (magit-init
             magit-status-setup-buffer)

  :custom
  ;; Disable the global key bindings from `magit'.
  (magit-define-global-key-bindings nil))

(use-package magit-autorevert
  :after (magit)
  :commands (magit-auto-revert-mode)

  :init
  ;; Enable repository-aware auto-revert only after `magit' is first
  ;; loaded, keeping the integration out of the startup path.
  (magit-auto-revert-mode +1))

(use-package magit-status
  :config
  ;; Show `magit-status' in the shared bottom side window used for
  ;; commit message editing.
  (add-to-list 'display-buffer-alist
               '((derived-mode . magit-status-mode)
                 (display-buffer-in-side-window)
                 (side . bottom)
                 (slot . 0)))

  :bind
  ( :map ctl-c-v-map
    ;; Press \\`C-c v g' to display `magit'.
    ("g" . magit)))

(use-package project
  :after (bs-lib)
  :defines (project-vc-extra-root-markers)

  :custom
  ;; Persist projects list.
  (project-list-file (bs-path bs-state-directory "projects.el"))

  :config
  ;; Recognize explicit `.project' root markers outside VC repos.
  (add-to-list 'project-vc-extra-root-markers ".project" t))

(use-package tabspaces
  :custom
  ;; Keep a small set of global utility buffers visible across all
  ;; workspaces, while preventing project-specific or navigation
  ;; buffers from leaking between tabs.
  (tabspaces-exclude-buffers '())

  ;; Treat workspaces as isolated contexts by default, rather than
  ;; sharing buffers implicitly across tabs.
  (tabspaces-include-buffers '("*Backtrace*"
                               "*Messages*"
                               "*scratch*"))

  ;; Avoid introducing opinionated project artifacts, keeping project
  ;; structure under explicit user control.
  (tabspaces-initialize-project-with-todo nil)

  ;; Disable default key bindings so workspace control can be
  ;; integrated into an existing, coherent key name-space.
  (tabspaces-keymap-prefix nil)

  ;; Persist workspace state across sessions to preserve long-running
  ;; context, without forcing automatic restoration on startup.
  (tabspaces-session t)
  (tabspaces-session-file (bs-path* bs-state-directory
                                    "tabspaces/sessions.el"))
  (tabspaces-session-project-session-store
   (bs-path* bs-state-directory "tabspaces/"))

  ;; Require explicit intent to restore sessions, preventing stale
  ;; workspaces from being resurrected unintentionally.
  (tabspaces-session-auto-restore nil)

  ;; Keep buffer selection unified under a single interface instead of
  ;; fragmenting navigation between competing buffer lists.
  (tabspaces-use-filtered-buffers-as-default nil)

  :bind
  ( :map global-map
    ;; Use `tabspaces' to open or switch project by default.
    ([remap project-switch-project]
     .
     tabspaces-open-or-create-project-and-workspace)

    :map ctl-c-t-map
    ;; Press \\`C-c t C' to clear all buffers in the current
    ;; workspace, keeping the tab structure while resetting its
    ;; working state.
    ("C" . tabspaces-clear-buffers)

    ;; Press \\`C-c t R' to remove a selected buffer from the current
    ;; workspace without affecting other tabs or projects.
    ("R" . tabspaces-remove-selected-buffer)

    ;; Press \\`C-c t S' to switch both buffer and workspace in one
    ;; step, allowing navigation to follow context rather than
    ;; requiring separate tab and buffer operations.
    ("S" . tabspaces-switch-buffer-and-tab)

    ;; Press \\`C-c t b' to create a new workspace or switch to an
    ;; existing one, treating workspaces as the primary unit of task
    ;; separation.
    ("b" . tabspaces-switch-or-create-workspace)

    ;; Press \\`C-c t d' to close the current workspace while leaving
    ;; other workspaces intact.
    ("d" . tabspaces-close-workspace)

    ;; Press \\`C-c t k' to tear down a workspace completely by
    ;; killing its buffers and closing the tab, signaling that the
    ;; task context is finished.
    ("k" . tabspaces-kill-buffers-close-workspace)

    ;; Press \\`C-c t o' to open a project and establish a
    ;; corresponding workspace in one action, aligning project
    ;; boundaries with workspace boundaries.
    ("o" . tabspaces-open-or-create-project-and-workspace)

    ;; Press \\`C-c t r' to remove the current buffer from the
    ;; workspace without killing it, allowing it to be reused in other
    ;; contexts.
    ("r" . tabspaces-remove-current-buffer)

    ;; Press \\`C-c t s' to switch buffers within the current
    ;; workspace, keeping navigation scoped to the active context.
    ("s" . tabspaces-switch-to-buffer))

  :hook
  ;; Activate workspace semantics whenever tab-bar mode is in use, so
  ;; tabs consistently represent isolated work contexts rather than
  ;; merely visual groupings.
  (tab-bar-mode-hook . tabspaces-mode))

(use-package treemacs-async
  :after (treemacs)
  :commands (treemacs-git-mode)

  :init
  ;; Allow Git state updates to be applied asynchronously, so visual
  ;; corrections from version-control actions do not block tree
  ;; navigation.
  (treemacs-git-mode 'deferred))

(use-package treemacs-git-commit-diff-mode
  :after (treemacs)
  :commands (treemacs-git-commit-diff-mode)

  :init
  ;; Make commit diffs visible in relation to the project tree, so
  ;; changes introduced by a commit can be understood in their
  ;; directory context rather than as an isolated list of files.
  (treemacs-git-commit-diff-mode +1))

(use-package treemacs-magit
  :after (magit treemacs)

  :demand t)

(use-package treemacs-project-follow-mode
  :after (treemacs)
  :commands (treemacs-project-follow-mode)

  :init
  ;; Keep the active `treemacs' project aligned with the project of
  ;; the current buffer, so navigation always reflects the context
  ;; being worked on rather than a previously selected tree.
  (treemacs-project-follow-mode +1))

(use-package whitespace
  :hook
  ;; Make whitespace-only changes visible when reviewing diffs, so
  ;; formatting modifications are evaluated explicitly instead of
  ;; being overlooked among substantive code changes.
  (magit-diff-mode-hook . whitespace-mode))



;;
;; Abbrevs (info "(emacs) Abbrevs")
;;

(use-package abbrev
  :after (bs-lib)

  :custom
  ;; Store user-defined abbreviations as persistent data.
  (abbrev-file-name (bs-path bs-data-directory "abbrevs.el"))

  ;; Save changed abbreviations without prompting when Emacs exits.
  (save-abbrevs 'silently))



;;
;; Dired, the Directory Editor (info "(emacs) Dired")
;;

(use-package dired
  :custom
  ;; Favor workflows that treat file operations as transfers between
  ;; visible locations, reducing the need to manually specify targets
  ;; when working across multiple `dired' buffers.
  (dired-dwim-target t)

  ;; Optimize for batch-oriented file management by removing
  ;; confirmation friction when operating on directory trees.
  (dired-recursive-copies 'always)
  (dired-recursive-deletes 'always)

  ;; Present directory listings in a way that supports quick
  ;; structural understanding: focus on meaningful files, readable
  ;; sizes, and a stable ordering that keeps directories prominent.
  (dired-listing-switches (string-join '("-l"
                                         "--almost-all"
                                         "--human-readable"
                                         "--group-directories-first"
                                         "--no-group")
                                       " ")))

(use-package dired
  :after (display-fill-column-indicator)

  :hook
  ;; Keep directory listings visually unconstrained by text-column
  ;; guides, so file names and metadata can be scanned as a
  ;; continuous table rather than as wrapped prose.
  (dired-mode-hook
   .
   (lambda ()
     (when (bound-and-true-p display-fill-column-indicator-mode)
       (display-fill-column-indicator-mode -1)))))

(use-package dired-x
  :custom
  ;; Keep omission behavior quiet and unobtrusive, so directory views
  ;; stay focused on relevant entries without drawing attention to
  ;; what has been filtered out.
  (dired-omit-verbose nil)

  :hook
  ;; Reduce visual noise in directory listings by hiding routinely
  ;; uninteresting files, allowing attention to stay on files that are
  ;; actively worked with.
  (dired-mode-hook . dired-omit-mode))

(use-package diredfl
  :hook
  ;; Emphasize structural differences in directory listings through
  ;; visual distinction, making it easier to separate files,
  ;; directories, and states at a glance during navigation and batch
  ;; operations.
  (dired-mode-hook . diredfl-mode))

(use-package nerd-icons-dired
  :hook
  ;; Support faster visual parsing of directory listings by using
  ;; icons as pre-attentive cues, helping identify file types and
  ;; roles without reading full filenames.
  (dired-mode-hook . nerd-icons-dired-mode))



;;
;; The Calendar and the Diary (info "(emacs) Calendar/Diary")
;;

(use-package bs-khal
  :after (bs-ext)
  :commands (bs-khal-capture
             bs-khal-import-events
             bs-khal-setup)

  :custom
  ;; Check the calendar sources every five minutes, importing only
  ;; when their persisted state differs from the last successful run.
  (bs-khal-import-check-interval 300))

(use-package calfw-org
  :after (org)
  :commands (calfw-org-open-calendar)

  :bind
  ( :map ctl-c-a-map
    ;; Open a calendar view backed by the same `org' files used by the
    ;; agenda.  Press \\`v w' or \\`v m' there to switch between week
    ;; and month views.
    ("k" . calfw-org-open-calendar)))

(use-package khalel
  :defines (khalel-capture-key)

  :custom
  ;; Use \\`c' for calendar events in the `org' capture menu.
  (khalel-capture-key "c")

  ;; Include events up to ninety days in the future in the generated
  ;; `org' calendar mirror.
  (khalel-import-end-date "+90d")

  ;; Let `bs-khal' refresh the mirror asynchronously after exporting a
  ;; captured event.
  (khalel-import-events-after-capture nil)

  ;; Let `bs-khal' refresh the mirror asynchronously after khal edit
  ;; exits successfully.
  (khalel-import-events-after-khal-edit nil)

  ;; Let `bs-khal' refresh the mirror asynchronously after a
  ;; vdirsyncer process exits successfully.
  (khalel-import-events-after-vdirsyncer nil)

  ;; Store the generated calendar mirror alongside the other `org'
  ;; data.
  (khalel-import-org-file
   (bs-path* org-directory "calendar.org"))

  ;; Replace the generated mirror without prompting, since it contains
  ;; imported data rather than user-authored entries.
  (khalel-import-org-file-confirm-overwrite nil)

  ;; Protect imported entries from accidental edits; changes should be
  ;; made through `khalel' or the source calendar.
  (khalel-import-org-file-read-only t)

  ;; Include the previous seven days so recent events remain available
  ;; in agenda and calendar views.
  (khalel-import-start-date "-7d")

  ;; Keep remote synchronization independent from event capture.
  (khalel-run-vdirsyncer-after-capture nil))



;;
;; Sending Mail (info "(emacs) Sending Mail")
;;

(use-package message
  :commands (message-mail-p))

(use-package mml-sec
  :after (message)
  :commands (mml-secure-message-sign-pgpmime)

  :config
  ;; Show MML signing option prompts in a dedicated bottom side
  ;; window, keeping the message buffer visible while choosing signing
  ;; settings.
  (add-to-list 'display-buffer-alist
               '("\\*MML sender signing options\\*"
                 (display-buffer-in-side-window)
                 (side . bottom)
                 (slot . 0)
                 (window-height . fit-window-to-buffer)
                 (window-parameters . ((no-delete-other-windows . t)
                                       (no-other-window . t)))))

  :hook
  ;; Sign outgoing mail with PGP/MIME by default, while leaving Usenet
  ;; articles unsigned.
  (message-setup-hook
   .
   (lambda ()
     (when (message-mail-p)
       (mml-secure-message-sign-pgpmime)))))



;;
;; Reading Mail with Rmail (info "(emacs) Rmail")
;;

(use-package mail-utils
  :custom
  ;; Recognize localized reply, forwarding, automatic-reply, and
  ;; out-of-office prefixes when processing message subject fields.
  (mail-re-regexps
   `(;; Reply prefixes
     "RE" "RÉ\\.?" "رد" "回复" "回覆" "SV" "Antw\\.?" "VS"
     "REF" "AW" "ΑΠ" "ΣΧΕΤ" "השב" "Vá" "R" "RIF" "BLS"
     "RES" "Odp" "YNT" "ATB"
     "答[复復覆]" "回[復应應]"

     ;; Forward prefixes
     "FWD?"
     "[转轉][发發寄]"

     ;; Automatic replies
     "Auto"
     "Auto\\(?:matic\\|mated\\)?[- ]?\\(?:Reply\\|Response\\)"
     "OO[OF]"
     ,(concat "自[动動]\\(?:"
              "[回答][复復覆]\\|回[应應]\\|回信\\|"
              "[应應]答\\|[响響][应應]"
              "\\)")

     ;; Out-of-office and vacation replies
     ,(concat "Out[- ]+of[- ]+Office"
              "\\(?:[- ]+"
              "\\(?:Re\\|Reply\\|Response\\|"
              "Auto\\(?:matic\\|mated\\)?"
              "[- ]?\\(?:Reply\\|Response\\)\\)"
              "\\)?")
     ,(concat "\\(?:外出\\|休假\\)"
              "\\(?:自[动動]\\)?"
              "\\(?:[回答][复復覆]\\|回[应應]\\|回信\\|"
              "[应應]答\\|[响響][应應]\\)")
     "不在[办辦]公室")))



;;
;; Email and Usenet News with Gnus (info "(emacs) Gnus")
;;

(use-package gnus
  :after (bs-lib)
  :commands (gnus)

  :custom
  ;; Store `gnus' state beneath the shared Emacs state directory.
  (gnus-home-directory (bs-path bs-state-directory "gnus/"))

  ;; Store drafts, scores, and other persistent `gnus' data separately
  ;; from runtime state.
  (gnus-directory (bs-path bs-data-directory "gnus/"))

  ;; Mark articles selected for later batch processing with a hash.
  (gnus-process-mark ?#)

  :bind
  ( :map ctl-c-a-map
    ;; Start `gnus' explicitly; loading this init file performs no
    ;; NNTP connection, active-file scan, or `gnus' state
    ;; initialization.
    ("n" . gnus)))

(use-package gnus-agent
  :after (gnus)
  :defines (gnus-agent-predicate)

  :custom
  ;; Cache NNTP data separately from persistent read and subscription
  ;; state.
  (gnus-agent-directory
   (bs-path bs-cache-directory "gnus/agent/"))

  ;; Agentize all NNTP methods automatically when their servers are
  ;; first registered.
  (gnus-agent-auto-agentize-methods '(nntp))

  ;; Apply the Agent predicate only to unread articles instead of
  ;; reconsidering the complete group history.
  (gnus-agent-consider-all-articles nil)

  ;; Preserve all downloaded articles regardless of their read state.
  (gnus-agent-enable-expiration 'DISABLE)

  :init
  ;; This predicate is an ordinary `defvar', so bind it before
  ;; `gnus-agent' loads instead of passing it through Custom.
  (setq gnus-agent-predicate 'false))

(use-package gnus-art
  :after (gnus)
  :defines (gnus-article-mode-map)

  :custom
  ;; Match the full timestamp used by `mu4e' in article Date headers.
  (gnus-article-time-format "%m/%d/%Y %I:%M:%S %p")
  (gnus-article-date-headers '(user-defined)))

(use-package gnus-async
  :after (gnus)

  :custom
  ;; Prefetch articles over a second connection while the current
  ;; article is being read.
  (gnus-asynchronous t)

  ;; Limit asynchronous work to the next ten articles.
  (gnus-use-article-prefetch 10)

  ;; Avoid prefetching articles that have already been read.
  (gnus-async-prefetch-article-p #'gnus-async-unread-p))

(use-package gnus-demon
  :after (gnus)

  :custom
  ;; Scan the subscribed groups on the local INN server every five
  ;; minutes.  Upstream retrieval remains the server's responsibility.
  (gnus-demon-timestep 60)
  (gnus-demon-handlers '((gnus-demon-scan-news 5 nil)))

  :hook
  ;; Start only after `gnus' opens; its shutdown cancels the timers.
  (gnus-started-hook . gnus-demon-init))

(use-package gnus-group
  :after (gnus)

  :custom
  ;; Keep every subscribed group visible even when it has no unread
  ;; articles.
  (gnus-permanently-visible-groups ".*")

  ;; Keep groups alphabetical by their displayed, backend-unprefixed
  ;; names.
  (gnus-group-sort-function #'gnus-group-sort-by-real-name)

  :hook
  ;; Use a concise mode-line name for `gnus-group' buffers.
  (gnus-group-mode-hook . (lambda ()
                            (setq-local mode-name "News Groups"))))

(use-package gnus-start
  :after (gnus)

  :custom
  ;; Keep subscriptions, read ranges, and topic state with the other
  ;; persistent Emacs state.
  (gnus-startup-file (bs-path bs-state-directory "gnus/newsrc"))

  ;; Save read ranges and marks in the writable `.eld' file only.
  ;; Apply subscriptions from the separate Gnus configuration.
  (gnus-read-newsrc-file nil)
  (gnus-save-newsrc-file nil)

  ;; Gnus loads its configuration before opening servers on each
  ;; start.
  (gnus-init-file (bs-path bs-config-directory "gnus-init.el"))

  ;; Do not load site-wide `gnus' configuration outside this
  ;; controlled setup.
  (gnus-site-init-file nil)

  ;; Discover newly created groups only on explicit request instead of
  ;; querying every server when `gnus' starts.
  (gnus-check-new-newsgroups nil)

  ;; Read only the active data needed for subscribed and requested
  ;; groups instead of downloading each server's complete active file.
  (gnus-read-active-file 'some))

(use-package gnus-sum
  :after (gnus)
  :defines (gnus-summary-mode-map)
  :functions (gnus-summary-select-article-buffer)

  :custom
  ;; Match the full timestamp used by `mu4e' for every article age.
  (gnus-user-date-format-alist '((t . "%m/%d/%Y %I:%M:%S %p")))

  ;; Display conversations as threads, matching threaded `mu4e'
  ;; searches.
  (gnus-show-threads t)

  ;; Use only `hl-line' to highlight the current Summary row; do not
  ;; retain a second highlight for the displayed article.
  (gnus-summary-selected-face nil)

  ;; Extend a limited Summary on demand when article movement reaches
  ;; beyond its current boundary.
  (gnus-auto-extend-newsgroup t)

  ;; Retrieve enough older headers to reconnect incomplete threads.
  (gnus-fetch-old-headers 'some)

  ;; Fill only the missing reference nodes needed to connect otherwise
  ;; incomplete threads.
  (gnus-build-sparse-threads 'some)

  ;; Order threads by their root article dates.
  (gnus-thread-sort-functions
   '(gnus-thread-sort-by-number
     (not gnus-thread-sort-by-date)))

  ;; Keep articles within each thread in chronological order.
  (gnus-subthread-sort-functions
   '(gnus-thread-sort-by-number
     gnus-thread-sort-by-date))

  ;; Mark unread articles with the same bullet used by Elfeed Search.
  (gnus-unread-mark ?•)

  ;; Mark articles retained for later attention with a star.
  (gnus-ticked-mark ?★)

  ;; Mark dormant articles with a quiet hollow bullet.
  (gnus-dormant-mark ?◦)

  ;; Mark manually dismissed articles with a minus sign.
  (gnus-del-mark ?−)

  ;; Leave articles read during the current session visually quiet.
  (gnus-read-mark ?\s)

  ;; Mark articles read in earlier sessions with a middle dot.
  (gnus-ancient-mark ?·)

  ;; Mark articles eligible for expiration with a tilde.
  (gnus-expirable-mark ?~)

  ;; Identify articles removed by an explicit kill operation.
  (gnus-killed-mark ?K)

  ;; Highlight articles classified as spam with an exclamation mark.
  (gnus-spam-mark ?!)

  ;; Identify articles excluded by kill-file rules with inequality.
  (gnus-kill-file-mark ?≠)

  ;; Mark articles read because their score fell below the threshold.
  (gnus-low-score-mark ?≤)

  ;; Mark articles skipped by catch-up operations with a double angle.
  (gnus-catchup-mark ?»)

  ;; Mark sparse thread references with an ellipsis.
  (gnus-sparse-mark ?…)

  ;; Mark canceled articles with a multiplication sign.
  (gnus-canceled-mark ?×)

  ;; Mark articles suppressed as duplicates with an equals sign.
  (gnus-duplicate-mark ?=)

  ;; Identify articles stored in the `gnus' article cache with `C'.
  (gnus-cached-mark ?C)

  ;; Mark replied articles with a left arrow, matching `mu4e'.
  (gnus-replied-mark ?←)

  ;; Mark forwarded articles with a right arrow, matching `mu4e'.
  (gnus-forwarded-mark ?→)

  ;; Identify articles saved outside their group with `S'.
  (gnus-saved-mark ?S)

  ;; Mark articles not previously seen by `gnus' with a hollow
  ;; diamond.
  (gnus-unseen-mark ?◊)

  ;; Identify recently arrived articles with `N'.
  (gnus-recent-mark ?N)

  ;; Reserve a blank cell when no auxiliary article mark applies.
  (gnus-no-mark ?\s)

  ;; Mark articles available through the Agent with a down arrow.
  (gnus-downloaded-mark ?↓)

  ;; Mark articles unavailable to the Agent with a minus sign.
  (gnus-undownloaded-mark ?−)

  ;; Mark articles explicitly queued for Agent download with a plus.
  (gnus-downloadable-mark ?+)

  ;; Mark articles that the Agent cannot send with multiplication.
  (gnus-unsendable-mark ?×)

  ;; Mark scores above the group default with an upward arrow.
  (gnus-score-over-mark ?↑)

  ;; Mark scores below the group default with a downward arrow.
  (gnus-score-below-mark ?↓)

  ;; Reserve a blank marker for threads without descendants.
  (gnus-empty-thread-mark ?\s)

  ;; Mark threads containing descendants with a plus sign.
  (gnus-not-empty-thread-mark ?+)

  ;; Prefix each real thread root with a compact asterisk branch.
  (gnus-sum-thread-tree-root "*  ")

  ;; Render synthesized thread roots like real roots.
  (gnus-sum-thread-tree-false-root "*  ")

  ;; Render single-message thread indentation like a root branch.
  (gnus-sum-thread-tree-single-indent "*  ")

  ;; Draw continuing ancestor branches with a vertical box line.
  (gnus-sum-thread-tree-vertical "│  ")

  ;; Reserve three columns for an inactive ancestor branch.
  (gnus-sum-thread-tree-indent "   ")

  ;; Draw non-final children with a branching box line.
  (gnus-sum-thread-tree-leaf-with-other "├─ ")

  ;; Draw final children with a terminating box line.
  (gnus-sum-thread-tree-single-leaf "└─ ")

  :config
  ;; Display the current article and move focus into its window,
  ;; instead of scrolling it remotely from the Summary buffer.
  (keymap-set gnus-summary-mode-map
              "RET" #'gnus-summary-select-article-buffer)
  (keymap-set gnus-summary-mode-map
              "<return>" #'gnus-summary-select-article-buffer)

  :hook
  ;; Use a concise mode-line name for `gnus-sum' buffers.
  (gnus-summary-mode-hook . (lambda ()
                              (setq-local mode-name "News"))))

(use-package gnus-topic
  :after (gnus)
  :defines (gnus-topic-mode-map)

  :custom
  ;; Hide configured topics that contain no visible groups.
  (gnus-topic-display-empty-topics nil)

  ;; Indent each topic hierarchy level by two columns.
  (gnus-topic-indent-level 2)

  :bind
  ( :map gnus-topic-mode-map
    ;; Indent or unindent the current topic in the hierarchy.
    ("T >" . gnus-topic-indent)
    ("T <" . gnus-topic-unindent)

    ;; Unbind the default `T TAB' shortcut so hierarchy changes stay
    ;; behind explicit directional keys.
    ("T TAB" . nil))

  :hook
  ;; Organize subscribed groups into collapsible topics in the normal
  ;; `gnus-group' buffer.
  (gnus-group-mode-hook . gnus-topic-mode))

(use-package gnus-win
  :after (gnus)

  :custom
  ;; Preserve unrelated windows and confine `gnus' layouts to the
  ;; window from which `gnus' was entered.
  (gnus-use-full-window nil))

(use-package hl-line
  :hook
  ;; Highlight the current Group row without changing its contents.
  (gnus-group-mode-hook . hl-line-mode))

(use-package tessera-gnus
  :after (gnus-sum)
  :commands (tessera-gnus-mode)

  :init
  ;; Configure existing and future buffers after the native view
  ;; loads.
  (tessera-gnus-mode +1))

(use-package tessera-gnus-summary
  :after (tessera-gnus)
  :defines (gnus-demon-timers timer-list)
  :functions (timer--time)

  :custom
  ;; Retain native extension and cross-group behavior when article
  ;; navigation reaches the boundary of the current Summary buffer.
  (tessera-gnus-summary-boundary-navigation t)

  ;; Show the next local group scan from the active `gnus-demon'
  ;; timer.
  (tessera-gnus-summary-header-line-next-update-function
   (lambda (_context)
     (when (boundp 'gnus-demon-timers)
       (let ((timer
              (plist-get gnus-demon-timers
                         'gnus-demon-scan-news)))
         (when (and (timerp timer) (memq timer timer-list))
           (timer--time timer)))))))

(use-package window
  :after (gnus-art)
  :defines (gnus-article-mode-map)

  :bind
  ( :map gnus-article-mode-map
    ;; Delete the Article window without exiting its Summary group.
    ("q" . delete-window)))



;;
;; Host Security (info "(emacs) Host Security")
;;

(use-package files
  :custom
  ;; Trust content beneath the user's home directory.
  (trusted-content '("~/")))



;;
;; Network Security (info "(emacs) Network Security")
;;

(use-package nsm
  :after (bs-ext)

  :custom
  ;; Store remembered network-security decisions as persistent state
  ;; instead of placing them under `user-emacs-directory'.
  (nsm-settings-file
   (bs-path bs-state-directory "network-security.eld")))



;;
;; Document Viewing (info "(emacs) Document View")
;;

(use-package modus-themes
  :after (olivetti)

  :config
  ;; Match the `olivetti' fringe to the active default background
  ;; without changing other fringes.
  (set-face-attribute 'olivetti-fringe nil
                      :background (face-background 'default nil t))

  :hook
  ;; Refresh the `olivetti' fringe background after Modus theme
  ;; changes.
  (modus-themes-after-load-theme-hook
   .
   (lambda ()
     (set-face-attribute 'olivetti-fringe nil
                         :background
                         (face-background 'default nil t)))))

(use-package nov
  :after (bs-lib)

  :custom
  ;; Keep EPUB reading positions with the other persistent state.
  (nov-save-place-file (bs-path bs-state-directory "nov-places"))

  ;; Leave paragraphs intact so window resizing uses soft wrapping.
  (nov-text-width t)

  :mode
  ("\\.[eE][pP][uU][bB]\\'" . nov-mode)
  :hook
  ;; Add breathing room without changing the existing font choices.
  (nov-mode-hook . (lambda () (setq-local line-spacing 0.2))))

(use-package olivetti
  :custom
  ;; Center the reading body within an 80-column width.
  (olivetti-body-width 80)

  :hook
  ;; Enable margins and soft wrapping when reading EPUB documents.
  (nov-mode-hook . olivetti-mode))

(use-package pdf-cache
  :functions (image-mode-window-get
              pdf-cache--prefetch-start@pdf-prefetch-ready)

  :config
  ;; The idle timer can run while the first page is still loading.
  ;; Wait for a page number and use the timer's buffer explicitly.
  (define-advice pdf-cache--prefetch-start
      (:around (start buffer) pdf-prefetch-ready)
    "Call START for BUFFER only when its displayed PDF page is ready."
    (when (and (buffer-live-p buffer)
               (eq buffer (window-buffer)))
      (with-current-buffer buffer
        (when (and (derived-mode-p 'pdf-view-mode)
                   (integerp (image-mode-window-get 'page)))
          (funcall start buffer))))))

(use-package pdf-tools
  :defines (pdf-tools-enabled-modes)

  :config
  ;; Trim wide PDF page margins automatically for denser reading of
  ;; two-column papers; press \\`s r' to restore the full page.
  (add-to-list 'pdf-tools-enabled-modes
               'pdf-view-auto-slice-minor-mode)

  :hook
  ;; Enable search, links, outlines and annotations when a PDF opens.
  ;; Nix provides the server, so no runtime installer is needed.
  (pdf-view-mode-hook . pdf-tools-enable-minor-modes))

(use-package pdf-view
  :functions (doc-view-mode
              pdf-view-dark-minor-mode
              pdf-view-midnight-minor-mode
              pdf-view-mode@pdf-frame)

  :custom
  ;; Fit newly opened documents to the available window width.
  (pdf-view-display-size 'fit-width)

  :config
  ;; Choose the viewer at visit time for mixed GUI/terminal sessions.
  ;; Load the supporting modes only when graphical viewing is used.
  (define-advice pdf-view-mode
      (:around (mode &rest arguments) pdf-frame)
    "Call MODE with ARGUMENTS in graphical frames, or use Doc View."
    (if (and (display-graphic-p)
             (image-type-available-p 'png))
        (progn
          (require 'pdf-tools)
          (apply mode arguments))
      (doc-view-mode)))

  :mode
  ("\\.[pP][dD][fF]\\'" . pdf-view-mode)

  :magic
  ;; Recognize PDF contents even when the file has no PDF extension.
  ("%PDF" . pdf-view-mode)

  :hook
  ;; Follow the theme's brightness when opening PDFs or changing
  ;; themes.  Midnight mode preserves the hues of colored figures.
  ((pdf-tools-enabled-hook
    enable-theme-functions
    disable-theme-functions)
   .
   (lambda (&rest _)
     (let ((argument (if (eq (frame-parameter nil 'background-mode)
                             'dark)
                         1
                       -1)))
       (dolist (buffer (buffer-list))
         (with-current-buffer buffer
           (when (derived-mode-p 'pdf-view-mode)
             (pdf-view-dark-minor-mode argument)
             (pdf-view-midnight-minor-mode argument))))))))



;;
;; Running Shell Commands from Emacs (info "(emacs) Shell")
;;

(use-package comint
  :after (cape)
  :functions (cape-wrap-nonexclusive)

  :config
  ;; Favor iterative exploration at REPL prompts by keeping completion
  ;; open to past input and local context, rather than forcing a
  ;; single, authoritative completion source.
  (advice-add 'comint-completion-at-point
              :around #'cape-wrap-nonexclusive))

(use-package corfu
  :hook
  ;; Treat completion as part of interactive exploration rather than a
  ;; separate lookup step in command-driven buffers.
  (comint-mode-hook . corfu-mode))

(use-package esh-mode
  :after (bs-lib)

  :custom
  ;; Keep Eshell history and session state under our state directory.
  (eshell-directory-name (bs-path bs-state-directory "eshell/")))

(use-package ghostel
  :defines (server-name server-socket-dir)

  :config
  ;; Add a display buffer rule to make `ghostel' buffers shown in a
  ;; side window at the bottom of the frame.
  (add-to-list 'display-buffer-alist
               '((derived-mode . ghostel-mode)
                 (display-buffer-in-side-window)
                 (side . bottom)
                 (slot . 0)
                 (window-height . 0.35)))

  :hook
  ;; Export environment variables so that programs launched from
  ;; `ghostel' use Emacs as their editor.
  (ghostel-pre-spawn-hook
   .
   (lambda ()
     ;; Compute EMACS_SERVER_FILE in a reproducible way.  server-name
     ;; defaults to server; server-socket-dir is auto-chosen by Emacs.
     (let* ((server-file (expand-file-name server-name
                                           server-socket-dir))
            ;; Choose how external tools should invoke Emacs.
            ;; -c/--create-frame opens a GUI frame when possible.
            ;; --alternate-editor=\"\" prevents starting a separate
            ;; editor fallback.
            (editor (mapconcat #'identity
                               '("emacsclient"
                                 "--alternate-editor=\"\""
                                 "--create-frame")
                               " ")))
       (setenv "EDITOR" editor)
       (setenv "EMACS_SERVER_FILE" server-file)))))

(use-package ghostel-dwim
  :bind
  ( :map ctl-c-a-map
    ;; Switch to a `ghostel' buffer associated with the current
    ;; directory.
    ("C-s" . ghostel-dwim-switch)

    ;; Reuse an idle `ghostel' session for the current directory or
    ;; create one.
    ("s" . ghostel-dwim)))

(use-package termint
  :custom
  ;; Run `termint' REPL sessions inside `ghostel' terminal buffers.
  (termint-backend 'ghostel))

(use-package with-editor
  :bind
  ( :map global-map
    ;; Remap shell command entry points to `with-editor' variants.
    ([remap async-shell-command] . with-editor-async-shell-command)
    ([remap shell-command] . with-editor-shell-command)))

(use-package with-editor
  :hook
  ;; Export $EDITOR/$VISUAL for Eshell sessions.
  (eshell-mode-hook . with-editor-export-editor))

(use-package with-editor
  :hook
  ;; Export $EDITOR/$VISUAL for `shell-mode' buffers.
  (shell-mode-hook . with-editor-export-editor))

(use-package with-editor
  :hook
  ;; Export $EDITOR/$VISUAL for `term-mode' sessions.
  (term-mode-hook . with-editor-export-editor))



;;
;; Using Emacs as a Server (info "(emacs) Emacs Server")
;;

(use-package bs-ext
  :hook
  ;; Start the Emacs server after early startup initialization has
  ;; completed.  This ensures that the server is launched only once
  ;; the core startup hooks have run, providing a stable environment
  ;; for subsequent emacsclient connections.
  (bs-after-startup-early-hook . bs/server-start))



;;
;; Printing Hard Copies (info "(emacs) Printing")
;;

(use-package bs-htmlize
  :bind
  ( :map ctl-c-f-map
    ;; Print the active region or buffer to a paginated PDF.
    ("p" . bs-htmlize-print-pdf)))



;;
;; Sorting Text (info "(emacs) Sorting")
;;

(use-package bs-sort
  :after (embark)
  :defines (embark-sort-map)

  :bind
  ( :map embark-sort-map
    ;; Open the sort-options menu to configure per-operation sorting.
    ("o" . bs-sort-menu)

    ;; Sort lines in natural (version-aware) order.
    ("v" . bs-sort-lines-natural)))



;;
;; Editing Pictures (info "(emacs) Picture Mode")
;;

(use-package artist
  :commands (artist-mode))

(use-package bs-picture
  :hook
  ;; Both Picture and Artist use these entry and exit hooks.
  (picture-mode-hook . bs-picture-setup)
  (picture-mode-exit-hook . bs-picture-restore))

(use-package picture
  :commands (picture-mode))



;;
;; Editing Binary Files (info "(emacs) Editing Binary Files")
;;

(use-package hexl
  :bind
  ( :map ctl-c-f-map
    ;; Visit a file without character-code conversion and edit its raw
    ;; bytes in hexadecimal form.
    ("h" . hexl-find-file)))



;;
;; Saving Emacs Sessions (info "(emacs) Saving Emacs Sessions")
;;

(use-package multisession
  :after (bs-lib)

  :custom
  ;; Store built-in multisession state under our state directory.
  (multisession-directory
   (bs-path bs-state-directory "multisession/")))

(use-package saveplace
  :after (bs-lib)

  :custom
  ;; Store persistent data in our state directory.
  (save-place-file (bs-path bs-state-directory "place.el"))

  :hook
  ;; Persist and restore cursor positions across sessions.
  (bs-first-file-hook . save-place-mode))

(use-package saveplace-pdf-view
  :after (saveplace)

  ;; Extend the existing place file with PDF pages and scroll
  ;; positions.
  :demand t)



;;
;; Recursive Editing Levels (info "(emacs) Recursive Edit")
;;

(use-package mb-depth
  :after (recursion-indicator)

  :config
  ;; The mode line now distinguishes prompts from recursive edits.
  (minibuffer-depth-indicate-mode -1)

  :demand t)

(use-package recursion-indicator
  :config
  ;; Keep the built-in recursive exit and abort commands unchanged.
  (keymap-unset recursion-indicator-map
                "<remap> <abort-recursive-edit>")
  (keymap-unset recursion-indicator-map
                "<remap> <exit-recursive-edit>")

  :hook
  ;; Display recursive edit depth in the mode line once the UI is
  ;; ready.
  (bs-first-ui-hook . recursion-indicator-mode))



;;
;; Hyperlinking and Web Navigation Features
;; (info "(emacs) Hyperlinking")
;;

(use-package eww
  :after (bs-lib)

  :custom
  ;; Keep EWW bookmarks under our data directory.
  (eww-bookmarks-directory (bs-path bs-data-directory "eww/")))

(use-package goto-addr
  :hook
  ;; Make URLs in source comments and strings directly accessible.
  (prog-mode-hook . goto-address-prog-mode))

(use-package url
  :after (bs-lib)

  :custom
  ;; Keep URL cookies, history, and related state under our state
  ;; directory.
  (url-configuration-directory (bs-path bs-state-directory "url/")))

(use-package url-cache
  :after (bs-lib)

  :custom
  ;; Keep URL response caches under our cache directory.
  (url-cache-directory (bs-path bs-cache-directory "url/")))



;;
;; Games and Other Amusements (info "(emacs) Amusements")
;;

(use-package emacs
  :defines (gamegrid-timer zone-timer)

  :init
  ;; This amusement lives in `misc', alongside useful editing tools.
  (define-advice butterfly
      (:override (&rest _arguments) disable-games)
    "Refuse to run games and amusements."
    (interactive)
    (user-error "Games are disabled by this configuration"))

  ;; Block built-in games and amusements while retaining text tools
  ;; such as `morse', `decipher' and `handwrite'.
  (let* ((libraries
          '("5x5" "animate" "blackbox" "bubbles" "cookie1"
            "dissociate" "doctor" "dunnet" "fortune" "gamegrid"
            "gametree" "gomoku" "hanoi" "life" "mpuz" "pong"
            "snake" "solitaire" "spook" "studly" "tetris" "zone"))
         (pattern
          (concat "\\(?:\\`\\|/\\)" (regexp-opt libraries)
                  "\\(?:\\.el\\(?:c\\|\\.gz\\)?\\)?\\'"))
         (block-loaded-commands
          (lambda ()
            (dolist (entry load-history)
              (when (and (stringp (car entry))
                         (string-match-p pattern (car entry)))
                (dolist (definition (cdr entry))
                  (when (and (consp definition)
                             (eq (car definition) 'defun)
                             (commandp (cdr definition)))
                    (advice-add (cdr definition) :override
                                #'butterfly@disable-games
                                '((name . disable-games))))))))))
    ;; Block autoloaded entry points without loading their libraries.
    ;; The interactive override also avoids argument prompts.
    (mapatoms
     (lambda (symbol)
       (let ((definition (symbol-function symbol)))
         (when (and (autoloadp definition)
                    (nth 3 definition)
                    (string-match-p pattern (nth 1 definition)))
           (advice-add symbol :override #'butterfly@disable-games
                       '((name . disable-games)))))))

    ;; Cover commands already loaded and those defined by later loads.
    ;; Named advice is replaced rather than stacked on configuration
    ;; reloads.
    (dolist (library libraries)
      (eval-after-load library block-loaded-commands))
    (funcall block-loaded-commands))

  ;; Stop an idle animation or an existing grid game when reloading
  ;; this configuration, without starting any game libraries.
  (when (and (boundp 'zone-timer) (timerp zone-timer))
    (cancel-timer zone-timer)
    (setq zone-timer nil))

  (dolist (buffer (buffer-list))
    (with-current-buffer buffer
      (when (and (boundp 'gamegrid-timer)
                 (timerp gamegrid-timer))
        (cancel-timer gamegrid-timer)
        (setq gamegrid-timer nil))))

  :demand t
  :no-require t)

(use-package menu-bar
  :config
  ;; Remove the Games submenu even if the menu bar is enabled later.
  (keymap-unset menu-bar-tools-menu "<games>" t)
  (keymap-unset menu-bar-tools-menu "<separator-games>" t))



;;
;; Emacs Lisp Packages (info "(emacs) Packages")
;;

(use-package package
  :custom
  ;; Keep the built-in package manager available as an optional
  ;; supplement to packages managed declaratively by Nix.
  (package-archives '(("gnu" . "https://elpa.gnu.org/packages/")
                      ("nongnu" . "https://elpa.nongnu.org/nongnu/")
                      ("melpa" . "https://melpa.org/packages/")))

  ;; Prefer curated official archives when a package is available
  ;; from more than one source, while retaining MELPA as a fallback.
  (package-archive-priorities '(("gnu" . 30)
                                ("nongnu" . 20)
                                ("melpa" . 10))))



;;
;; Customization (info "(emacs) Customization")
;;

(use-package auth-source
  :custom
  ;; Centralize all credential lookup to a single, explicitly managed
  ;; secrets file, keeping authentication material under direct
  ;; control rather than scattered across implicit sources.
  (auth-sources `(,(bs-path bs-config-directory "authinfo.gpg"))))

(use-package auth-source-pass
  :after (auth-source)
  :commands (auth-source-pass-enable)

  :custom
  ;; Recognize host/user password-store paths when callers such as the
  ;; NNTP backend query by host before knowing the login name.
  (auth-source-pass-extra-query-keywords t)

  :init
  ;; Enable the password-store backend for any `auth-source' consumer,
  ;; even when `gnus' is never opened in the current Emacs session.
  (auth-source-pass-enable))

(use-package cus-edit
  :after (bs-lib)

  :custom
  ;; To keep state and avoid cluttering our init file with
  ;; auto-generated settings, let Emacs writes `custom-set-variables'
  ;; and `custom-set-faces' to our state directory instead of tacking
  ;; them onto our init file.
  (custom-file (bs-path bs-state-directory "custom.el"))

  :hook
  ;; Load custom values set before init, and properly restore the
  ;; environment.  Because it may include faces, we choose to load it
  ;; in `emacs-startup-hook'.
  (emacs-startup-hook . (lambda ()
                          (load custom-file 'noerror 'nomessage))))

(use-package editorconfig
  :hook
  ;; Enable `editorconfig-mode' after early startup work completes so
  ;; files opened during normal editing apply project coding style
  ;; settings (such as indentation, charset, and end-of-line rules)
  ;; from `.editorconfig' files.
  (bs-after-startup-early-hook . editorconfig-mode))

(use-package emacs
  :init
  ;; Translate the QMK-style Hyper chord emitted by `keyd'
  ;; (`Ctrl+Alt+Shift+Super') into native Emacs `H-' key events.
  (dolist (char (number-sequence ?a ?z))
    (keymap-set key-translation-map
                (format "C-M-S-s-%c" char)
                (key-parse (format "H-%c" char))))

  (dolist (pair '(("!" . "1") ("@" . "2") ("#" . "3") ("$" . "4")
                  ("%" . "5") ("^" . "6") ("&" . "7") ("*" . "8")
                  ("(" . "9") (")" . "0") ("_" . "-") ("+" . "=")
                  ("~" . "`") ("{" . "[") ("}" . "]") ("|" . "\\")
                  (":" . ";") ("\"" . "'") ("<" . ",") (">" . ".")
                  ("?" . "/")))
    (let ((target (key-parse (concat "H-" (cdr pair)))))
      ;; GUI frames consume Shift into the shifted keysym, while
      ;; terminals using enhanced keyboard protocols may retain Shift
      ;; on the unshifted base key.
      (keymap-set key-translation-map
                  (concat "C-M-s-" (car pair))
                  target)
      (keymap-set key-translation-map
                  (concat "C-M-S-s-" (cdr pair))
                  target)))

  (dolist (key '("SPC" "<return>" "<backspace>" "<delete>" "<escape>"
                 "<left>" "<right>" "<up>" "<down>"
                 "<home>" "<end>" "<prior>" "<next>" "<insert>"
                 "<f1>" "<f2>" "<f3>" "<f4>" "<f5>" "<f6>"
                 "<f7>" "<f8>" "<f9>" "<f10>" "<f11>" "<f12>"))
    (keymap-set key-translation-map
                (concat "C-M-S-s-" key)
                (key-parse (concat "H-" key))))

  (dolist (from '("C-M-S-s-<tab>"
                  "C-M-S-s-<iso-lefttab>"
                  "C-M-s-<backtab>"))
    (keymap-set key-translation-map from (key-parse "H-<tab>")))

  :demand t
  :no-require t)

(use-package mbtype-modus
  :hook
  ;; Rebase MBType typography after Modus Themes reload hooks run.
  (bs-first-ui-hook . mbtype-modus-mode))

(use-package modus-themes
  :commands (modus-themes-select)

  :custom
  ;; Disable all other themes when loading a `modus-themes' theme.
  (modus-themes-disable-other-themes t)

  ;; Use bold for code syntax highlighting and related.
  (modus-themes-bold-constructs t)

  ;; Use italics for code syntax highlighting and related.
  (modus-themes-italic-constructs t)

  ;; Themes we used.
  (modus-themes-to-toggle '(modus-operandi
                            modus-vivendi))

  ;; Use `fixed-pitch' face for `org' tables and code blocks.
  (modus-themes-mixed-fonts t)

  ;; Set different font sizes for headings of various levels.
  (modus-themes-headings '((0 . (1.40 ultrabold))
                           (1 . (1.30 extrabold))
                           (2 . (1.20 heavy))
                           (3 . (1.10 bold))
                           (t . (1.05 semibold))))

  ;; Cross-theme modifications.
  (modus-themes-common-palette-overrides
   '(;; Reuse the current-line highlight background for active line
     ;; numbers so the line number column aligns visually with
     ;; `hl-line'.
     (bg-line-number-active bg-hl-line)

     ;; Use the same background for the tab bar and inactive tabs so
     ;; the strip recedes and individual tabs carry the separation.
     (bg-tab-bar bg-tab-other)

     ;; Remove mode line border.
     (border-mode-line-active unspecified)
     (border-mode-line-inactive unspecified)))

  :hook
  ;; Enable the primary configured Modus theme once the UI is ready,
  ;; falling back to `modus-operandi'.
  (bs-first-ui-hook
   .
   (lambda ()
     (require 'modus-themes)
     (modus-themes-select (or (car modus-themes-to-toggle)
                              'modus-operandi)))))

(use-package pass
  :commands (pass)

  :custom
  ;; Allow usernames to be inferred from entry names when no explicit
  ;; username is stored, reducing duplication and keeping the password
  ;; store concise.
  (pass-username-fallback-on-filename t)

  :config
  ;; Present the password store interface as a contextual, temporary
  ;; workspace below the current buffer, so secret lookup does not
  ;; disrupt the main editing context.
  (add-to-list 'display-buffer-alist
               '("\\*Password-Store\\*"
                 (display-buffer-reuse-window
                  display-buffer-below-selected)
                 (window-height . 0.35))))



;;
;; Quitting and Aborting (info "(emacs) Quitting")
;;



;;
;; Contributing to Emacs Development (info "(emacs) Contributing")
;;

(use-package emacsbug
  :commands (submit-emacs-patch))

(use-package git-commit
  :defines (git-commit-font-lock-keywords
            git-commit-summary-max-length)
  :functions (magit-toplevel
              project-current
              project-name
              project-root)

  :config
  ;; Run after ordinary setup and only for a project named emacs
  ;; containing GNU Emacs sources, regardless of its Git remotes.
  (add-hook
   'git-commit-setup-hook
   (lambda ()
     (when-let* ((root (magit-toplevel))
                 (project (project-current nil root)))
       (when (and (equal (project-name project) "emacs")
                  (file-equal-p root (project-root project))
                  (seq-every-p
                   (lambda (file)
                     (file-regular-p (expand-file-name file root)))
                   '("src/emacs.c" "src/lisp.h" "lisp/version.el"))
                  (let ((configure
                         (expand-file-name "configure.ac" root)))
                    (and (file-readable-p configure)
                         (with-temp-buffer
                           (insert-file-contents configure)
                           (goto-char (point-min))
                           (search-forward
                            "AC_INIT([GNU Emacs]," nil t)))))
         (setq-local git-commit-summary-max-length 50
                     fill-column 63)
         ;; Rebuild highlighting with the buffer-local subject limit.
         (font-lock-remove-keywords nil git-commit-font-lock-keywords)
         (font-lock-add-keywords nil git-commit-font-lock-keywords)
         (font-lock-flush)
         ;; Bind \\`C-c C-l' to generate GNU ChangeLog entries for
         ;; Emacs commits.
         (use-local-map (copy-keymap (current-local-map)))
         (keymap-local-set "C-c C-l" #'magit-generate-changelog))))
   90))

(use-package magit-extras
  :commands (magit-generate-changelog))



;;
;; AUCTeX (info "(auctex) Top")
;;

(use-package apheleia-formatters
  :config
  ;; Keep formatting explicit and let project settings override the
  ;; user-level defaults supplied by Home Manager.
  (setf (alist-get 'tex-fmt apheleia-formatters)
        '("tex-fmt" "--stdin"))
  (setf (alist-get 'LaTeX-mode apheleia-mode-alist) 'tex-fmt
        (alist-get 'docTeX-mode apheleia-mode-alist) 'tex-fmt))

(use-package corfu
  :hook
  ;; AUCTeX derives from Text Mode, so enable completion explicitly.
  (LaTeX-mode-hook . corfu-mode))

(use-package eglot
  :config
  ;; Use the same server for LaTeX documents and documented sources.
  (add-to-list 'eglot-server-programs
               '(((LaTeX-mode :language-id "latex")
                  (docTeX-mode :language-id "latex"))
                 .
                 ("texlab")))

  :hook
  ;; Automatically start or reuse an `eglot' session for LaTeX
  ;; buffers.
  (LaTeX-mode-hook . eglot-ensure)

  ;; Keep manual server builds consistent with AUCTeX.  Formatting
  ;; belongs to `apheleia', and saving does not start a second build.
  (LaTeX-mode-hook
   .
   (lambda ()
     (setq-local eglot-workspace-configuration
                 '(:texlab
                   (:build
                    (:args ["-xelatex" "-synctex=1"
                            "-interaction=nonstopmode"
                            "-file-line-error" "%f"]
                           :onSave :json-false)
                    :latexFormatter "none"))))))

(use-package tex
  :custom
  ;; Avoid loading or saving per-directory `auto/*.el' style files so
  ;; untrusted TeX directories cannot execute Lisp on open.
  (TeX-auto-save nil)
  (TeX-parse-self nil)

  ;; Use XeTeX for plain TeX and XeLaTeX for LaTeX documents.
  (TeX-engine 'xetex)
  (TeX-PDF-mode t)

  ;; PDF Tools synchronizes inside Emacs without an external editor
  ;; server.  Generate SyncTeX data for both navigation directions.
  (TeX-source-correlate-method 'synctex)
  (TeX-source-correlate-start-server nil)
  (TeX-view-program-selection '((output-pdf "PDF Tools")))

  :hook
  ;; Enable SyncTeX source-to-PDF correlation in TeX buffers.
  (TeX-mode-hook . TeX-source-correlate-mode)

  ;; The built-in command keeps PDF detection in sync with XeLaTeX.
  ;; Plain TeX keeps its own compiler command.
  (LaTeX-mode-hook . (lambda ()
                       (setq-local TeX-command-default "LaTeXMk")))

  ;; Refresh an already open PDF after a successful compilation.
  (TeX-after-compilation-finished-functions
   .
   TeX-revert-document-buffer))



;;
;; Autotyping (info "(autotype) Top")
;;

(use-package copyright
  :defines (copyright-names-regexp)

  :config
  ;; Ensure file headers include correct copyright information.
  (setq copyright-names-regexp
        (regexp-quote
         (format "%s <%s>" user-full-name user-mail-address))))



;;
;; Biblio
;;

(use-package biblio-core
  :after (bs-ext)

  :custom
  ;; Generate uniform BibTeX keys when importing new records.
  (biblio-bibtex-use-autokey t)

  :bind
  ( :map ctl-c-r-map
    ;; Search bibliographic databases (CrossRef, arXiv, DBLP, etc.).
    ("l" . biblio-lookup)))

(use-package biblio-doi
  :after (bs-ext)

  :bind
  ( :map ctl-c-r-map
    ;; Fetch and insert a BibTeX entry directly from its DOI.
    ("d" . biblio-doi-insert-bibtex)))

(use-package biblio-download
  :after (bs-lib)

  :custom
  ;; Save PDFs downloaded via `biblio' into the synced papers folder.
  (biblio-download-directory (bs-path* "~/doc/papers/")))



;;
;; Citar
;;

(use-package citar
  :after (bs-lib)

  :custom
  ;; Store bibliography entries in a single BibTeX file under
  ;; `org-directory'.
  (citar-bibliography (list (bs-path org-directory "library.bib")))

  ;; Search synced paper and book folders for `<citekey>.pdf' files
  ;; without requiring manual `file' fields in `library.bib'.
  (citar-library-paths (list (bs-path* "~/doc/papers/")
                             (bs-path* "~/doc/books/")))

  :bind
  ( :map ctl-c-n-map
    ;; Open or create a Denote note for a bibliography entry.
    ("N" . citar-open-notes)

    :map ctl-c-r-map
    ;; Insert a citation using the current document's syntax.
    ("c" . citar-insert-citation)

    ;; Browse entries and open their documents, links, or notes.
    ("o" . citar-open)))

(use-package citar-denote
  :after (citar)
  :commands (citar-denote-mode)

  :custom
  ;; Keep bibliographic notes in Org within the existing Denote root.
  (citar-denote-file-type 'org)
  (citar-denote-keyword "reference")

  ;; Let `org-noter' manage the document and notes layout on request.
  (citar-denote-open-attachment nil)

  ;; Prompt for a Denote template when creating a bibliographic note.
  (citar-denote-template t)

  :config
  (citar-denote-mode +1)

  :demand t)

(use-package citar-denote
  :functions (citar-denote-add-reference)

  :bind
  ( :map ctl-c-n-map
    ;; Associate an existing note with a bibliography entry.
    ("k" . (lambda ()
             (interactive)
             (require 'citar)
             (call-interactively #'citar-denote-add-reference)))))

(use-package citar-embark
  :after (citar embark)
  :commands (citar-embark-mode)

  :config
  ;; Offer citation actions through the existing Embark bindings.
  (citar-embark-mode +1)

  :demand t)



;;
;; Contacts
;;

(use-package bs-contacts
  :commands (bs-contacts-create
             bs-contacts-delete
             bs-contacts-edit
             bs-contacts-edit-cancel
             bs-contacts-edit-submit
             bs-contacts-refresh
             bs-contacts-select
             bs-contacts-show
             bs-contacts-sync))

(use-package bs-contacts
  :after (mu4e-compose)
  :commands (bs-contacts-mu4e-completion-enable)
  :defines (bs-contacts-ignored-display-name-regexp)

  :custom
  ;; Ignore account-specific automated and non-person addresses.
  (bs-contacts-ignored-email-regexps
   `(;; Amazon SES envelope sender addresses.
     "\\`[^@]+@\\(?:[^@.]+\\.\\)*amazonses\\.com\\'"

     ;; Atlassian bounce domains whose pre-organization label contains
     ;; "bounces".
     ,(concat "\\`[^@]+@\\(?:[^@.]+\\.\\)*[^@.]*"
              "bounces[^@.]*\\.atlassian\\.[^@]+\\'")

     ;; Stripe's dedicated bounce domain.
     "\\`[^@]+@bounce\\.stripe\\.com\\'"

     ;; Linux Foundation encoded-recipient envelope addresses.
     ,(concat "\\`[[:alnum:]]+-[^@=]+=.+@\\(?:[^@.]+\\.\\)+"
              "linuxfoundation\\.org\\'")

     ;; Mailing-list rewritten senders, preserving normal list posting
     ;; addresses without an equals sign.
     "\\`[^@=]+=.+@lists\\.[^@]+\\'"

     ;; KDE Invent generated incoming addresses.
     "\\`incoming\\+[^@]+@invent\\.kde\\.org\\'"

     ;; SurveyMonkey outbound platform addresses.
     "\\`[^@]+@\\(?:[^@.]+\\.\\)*outbound\\.surveymonkey\\.com\\'"

     ;; Substack platform addresses.
     "\\`[^@]+@\\(?:[^@.]+\\.\\)*substack\\.com\\'"

     ;; SparkPost delivery platform addresses.
     "\\`[^@]+@\\(?:[^@.]+\\.\\)*sparkpost\\.com\\'"

     ;; DingTalk generated forwarding addresses.
     "\\`fw[[:digit:]]+-[[:alnum:]]+@dingtalk\\.com\\'"

     ;; Cloudflare transactional addresses.
     "\\`em@em[[:digit:]]+\\.cloudflare\\.com\\'"

     ;; Mailing-list notice bounce addresses.
     "\\`noticebounce\\(?:\\+[^@]+\\)?@[^@]+\\'"

     ;; Automated notice addresses.
     "\\`\\(?:notice\\|[^@+]+[._-]notice\\)\\(?:\\+[^@]+\\)?@[^@]+\\'"

     ;; Automated verification addresses.
     "\\`[^@+]*verification\\(?:\\+[^@]+\\)?@[^@]+\\'"

     ;; Automated return addresses.
     "\\`return-to\\(?:\\+[^@]+\\)?@[^@]+\\'"

     ;; Generic role addresses that do not identify a person.
     "\\`automation\\(?:\\+[^@]+\\)?@[^@]+\\'"
     "\\`bulletin\\(?:\\+[^@]+\\)?@[^@]+\\'"
     "\\`confluence\\(?:\\+[^@]+\\)?@[^@]+\\'"
     "\\`email\\(?:\\+[^@]+\\)?@[^@]+\\'"
     "\\`events\\(?:\\+[^@]+\\)?@[^@]+\\'"
     "\\`hello\\(?:\\+[^@]+\\)?@[^@]+\\'"
     "\\`help\\(?:\\+[^@]+\\)?@[^@]+\\'"
     "\\`info\\(?:\\+[^@]+\\)?@[^@]+\\'"
     "\\`invoice\\(?:\\+[^@]+\\)?@[^@]+\\'"
     "\\`mailer\\(?:\\+[^@]+\\)?@[^@]+\\'"
     "\\`marketing\\(?:\\+[^@]+\\)?@[^@]+\\'"
     "\\`meetings\\(?:\\+[^@]+\\)?@[^@]+\\'"
     "\\`membership\\(?:\\+[^@]+\\)?@[^@]+\\'"
     "\\`payments\\(?:\\+[^@]+\\)?@[^@]+\\'"
     "\\`receipts\\(?:\\+[^@]+\\)?@[^@]+\\'"
     "\\`reports\\(?:\\+[^@]+\\)?@[^@]+\\'"
     "\\`service\\(?:\\+[^@]+\\)?@[^@]+\\'"
     "\\`shop\\(?:\\+[^@]+\\)?@[^@]+\\'"
     "\\`support\\(?:\\+[^@]+\\)?@[^@]+\\'"
     "\\`webmaster\\(?:\\+[^@]+\\)?@[^@]+\\'"

     ;; Account-specific organization addresses.
     "\\`nscc-cas@cnic\\.cn\\'"
     "\\`cstcloud@cnic\\.cn\\'"
     "\\`dccloud@cnic\\.cn\\'"
     "\\`it_fapiao@meituan\\.com\\'"
     "\\`12306@rails\\.com\\.cn\\'"))

  :init
  ;; Normalize the `mu4e' compose completion candidates so display
  ;; names stay readable and automated senders are hidden.
  (bs-contacts-mu4e-completion-enable)

  :config
  ;; Extend the default automated display names with GitLab after
  ;; `bs-contacts' has initialized its customization variables.
  (unless
      (string-match-p
       bs-contacts-ignored-display-name-regexp
       "gitlab")
    (setq bs-contacts-ignored-display-name-regexp
          (concat
           bs-contacts-ignored-display-name-regexp
           "\\|\\`gitlab\\'"))))



;;
;; Debbugs (info "(debbugs-ug) Top")
;;

(use-package debbugs-browse
  :hook
  ;; Open GNU bug links in the tracker from source and mail buffers.
  ((bug-reference-mode-hook
    bug-reference-prog-mode-hook
    gnus-article-mode-hook
    goto-address-prog-mode-hook
    mu4e-view-mode-hook)
   . debbugs-browse-mode))

(use-package debbugs-gnu
  :after (bs-lib)
  :commands (debbugs-gnu
             debbugs-gnu-bugs
             debbugs-gnu-patches
             debbugs-gnu-search
             debbugs-gnu-tagged)
  :defines (debbugs-gnu-persistency-file)

  :init
  ;; Keep local bug tags and marks with other persistent session data.
  (setq debbugs-gnu-persistency-file
        (bs-path bs-state-directory "debbugs.el")))

(use-package debbugs-org
  :commands (debbugs-org
             debbugs-org-bugs
             debbugs-org-patches
             debbugs-org-search
             debbugs-org-tagged))



;;
;; Denote (info "(denote) Top")
;;

(use-package consult-denote
  :bind
  ( :map ctl-c-n-map
    ;; Search and select `denote' notes using `consult', providing
    ;; narrowing, preview, and live filtering over note filenames.
    ("f" . consult-denote-find)

    ;; Perform full-text search across `denote' notes using `consult'
    ;; as the front-end, enabling interactive narrowing of grep
    ;; results.
    ("g" . consult-denote-grep))

  :hook
  ;; Enable `consult-denote-mode' early after startup.  This activates
  ;; integration between `consult' and `denote', ensuring that
  ;; `consult'-based commands are aware of `denote' notes without
  ;; requiring manual activation per buffer.
  (bs-after-startup-late-hook . consult-denote-mode))

(use-package denote
  :after (bs-lib)
  :commands (denote-rename-buffer-mode)
  :functions (denote-retrieve-front-matter-title-value
              denote-title-prompt
              org-set-regexps-and-options
              outline-next-heading)

  :custom
  ;; Use the `org' date reader when prompting for dates, enabling
  ;; calendar navigation and flexible date input.
  (denote-date-prompt-use-org-read-date t)

  ;; Set the root directory for `denote' notes.  All notes are stored
  ;; beneath this path.
  (denote-directory (bs-path* org-directory "notes"))

  ;; Do not exclude any subdirectories under `denote-directory'.
  (denote-excluded-directories-regexp nil)

  ;; Infer keywords automatically from note content and context when
  ;; creating or renaming notes.
  (denote-infer-keywords t)

  ;; Do not exclude any keywords from the inference process.
  (denote-keywords-to-not-infer-regexp nil)

  ;; Define the set of known keywords used for completion and
  ;; validation.
  (denote-known-keywords '("book"
                           "decision"
                           "emacs"
                           "journal"
                           "meeting"
                           "paper"
                           "person"
                           "project"
                           "reference"))

  ;; Prompt only for title and keywords when creating new notes.
  (denote-prompts '(title keywords))

  ;; Request confirmation when rewriting front matter or modifying
  ;; file names during rename operations.
  (denote-rename-confirmations
   '(rewrite-front-matter modify-file-name))

  ;; Do not automatically save buffers during `denote' operations.
  (denote-save-buffers nil)

  ;; Sort keywords alphabetically when writing them to front matter.
  (denote-sort-keywords t)

  ;; Keep book and paper reading notes under one document heading.
  (denote-templates
   (list
    (cons 'book
          (lambda ()
            ;; Read file tags after `denote' inserts the front matter.
            (org-set-regexps-and-options t)
            (concat
             "* " (denote-retrieve-front-matter-title-value
                   buffer-file-name 'org)
             "\n:PROPERTIES:\n"
             ":AUTHOR:\n"
             ":YEAR:\n"
             ":READING_STATUS: planned\n"
             ":READING_STATUS_ALL: planned reading finished paused\n"
             ":END:\n\n** Summary\n\n** Notes\n\n** Questions\n")))
    (cons 'paper
          (lambda ()
            ;; Read file tags after `denote' inserts the front matter.
            (org-set-regexps-and-options t)
            (concat
             "* " (denote-retrieve-front-matter-title-value
                   buffer-file-name 'org)
             "\n:PROPERTIES:\n"
             ":AUTHOR:\n"
             ":YEAR:\n"
             ":VENUE:\n"
             ":READING_STATUS: planned\n"
             ":READING_STATUS_ALL: planned reading finished paused\n"
             ":END:\n\n"
             "** One-liner\n\n"
             "** Problem\n\n"
             "** Method\n\n"
             "** Evaluation\n\n"
             "** Takeaways\n\n"
             "** Notes\n\n"
             "** Questions\n")))))

  :config
  ;; Enable automatic buffer renaming to keep buffer names in sync
  ;; with `denote' file names.
  (denote-rename-buffer-mode +1)

  :bind
  ( :map ctl-c-n-map
    ;; Create an Org book note; `org-noter' associates its document.
    ("B" . (lambda ()
             (interactive)
             (require 'denote)
             (denote (denote-title-prompt)
                     '("book") 'org nil nil 'book)
             (goto-char (point-min))
             (outline-next-heading)))

    ;; Insert links to existing `denote' notes, with interactive
    ;; selection and completion.
    ("L" . denote-add-links)

    ;; Create an Org paper note; `org-noter' associates its document.
    ("P" . (lambda ()
             (interactive)
             (require 'denote)
             (denote (denote-title-prompt)
                     '("paper") 'org nil nil 'paper)
             (goto-char (point-min))
             (outline-next-heading)))

    ;; Rename the current note using its front matter as the source of
    ;; truth for title and keywords.
    ("R" . denote-rename-file-using-front-matter)

    ;; Display back-links for the current note, showing which notes
    ;; reference it.
    ("b" . denote-backlinks)

    ;; Open a `dired' buffer rooted at the `denote' notes directory.
    ("d" . denote-dired)

    ;; Insert a link to another `denote' note.
    ("l" . denote-link)

    ;; Create a new `denote' note.
    ("n" . denote)

    ;; Insert a link generated from a content-based `denote' query.
    ("q c" . denote-query-contents-link)

    ;; Insert a link generated from a filename-based `denote' query.
    ("q f" . denote-query-filenames-link)

    ;; Rename the current `denote' file interactively.
    ("r" . denote-rename-file)))

(use-package denote
  :after (dired)

  :bind
  ( :map dired-mode-map
    ;; Rename marked `denote' files using their front matter.
    ("C-c C-d C-R"
     .
     denote-dired-rename-marked-files-using-front-matter)

    ;; Insert links to all marked `denote' notes.
    ("C-c C-d C-i" . denote-dired-link-marked-notes)

    ;; Rename marked `denote' files by modifying their keyword sets.
    ("C-c C-d C-k" . denote-dired-rename-marked-files-with-keywords)

    ;; Rename marked `denote' files interactively.
    ("C-c C-d C-r" . denote-dired-rename-files))

  :hook
  ;; Enable `denote-dired-mode' in `dired' buffers.  This augments
  ;; `dired' with `denote'-specific commands and metadata handling.
  (dired-mode-hook . denote-dired-mode))

(use-package denote-journal
  :after (denote)

  :custom
  ;; Reuse one journal entry per calendar day instead of creating a
  ;; separate entry on every invocation.
  (denote-journal-interval 'daily)

  ;; Mark every journal entry with `journal' so it can be identified
  ;; and retrieved independently of ordinary `denote' notes.
  (denote-journal-keyword "journal")

  :bind
  ( :map ctl-c-n-map
    ;; Visit today's journal entry or create it when absent; a prefix
    ;; argument selects another date.
    ("j" . denote-journal-new-or-existing-entry)))



;;
;; EasyPG Assistant (info "(epa) Top")
;;

(use-package epa-file
  :custom
  ;; Set the default recipient(s) for file encryption.  When saving an
  ;; encrypted file without specifying recipients explicitly, these
  ;; keys will be used by default.
  (epa-file-select-keys 'silent))

(use-package epa-file
  :after (epa)
  :commands (epa-file-enable)

  :config
  ;; Silencing all messages during `epa-file-enable' executing.
  (advice-add 'epa-file-enable :around #'bs-silence-message)

  ;; Enable `epa-file' so that Emacs can automatically recognize and
  ;; transparently handle *.gpg files.  When opening an encrypted
  ;; file, it is automatically decrypted; when saving, it is
  ;; automatically encrypted again.
  (epa-file-enable))

(use-package epa-hook
  :defines (epa-file-encrypt-to)

  :config
  ;; Fall back to `user-mail-address' when no default recipient key is
  ;; configured by `default.el'.
  (unless epa-file-encrypt-to
    (setq epa-file-encrypt-to (list user-mail-address))))

(use-package epg-config
  :custom
  ;; Configure `epg-config' to use loop-back pinentry mode, so that
  ;; Emacs handles passphrase prompts internally instead of spawning
  ;; an external pinentry program.  This allows password input
  ;; directly in the mini-buffer.
  (epg-pinentry-mode 'loopback))



;;
;; Language models
;;

(use-package gptel
  :commands (gptel
             gptel-send)
  :defines (gptel-display-buffer-action
            gptel-mode-map
            markdown-ts-mode-hook)
  :functions (gptel--handle-wait@display-read-only-response
              gptel-fsm-info
              gptel-make-preset)

  :custom
  ;; Use `org-mode' for dedicated chats so conversations can use `org'
  ;; native structure without enabling branching context globally.
  (gptel-default-mode 'org-mode)

  ;; Keep backend, model, and request status visible above each chat.
  (gptel-use-header-line t)

  ;; Display chats in a protected side window that adapts to the frame
  ;; width.
  (gptel-display-buffer-action
   `((display-buffer-reuse-window
      ,(lambda (buffer alist)
         (let ((wide-p
                (and (integerp split-width-threshold)
                     (>= (frame-width) split-width-threshold))))
           (display-buffer-in-side-window
            buffer
            (append
             `((preserve-size
                . ,(if wide-p '(t . nil) '(nil . t)))
               (side . ,(if wide-p 'right 'bottom))
               (slot . 1)
               ,(if wide-p
                    '(window-width . 0.5)
                  '(window-height . 0.35)))
             alist)))))
     (body-function . select-window)
     (window-parameters . ((no-delete-other-windows . t)))))

  :config
  ;; Display fallback output as soon as a request from a read-only
  ;; target starts, rather than waiting for its first response chunk.
  (define-advice gptel--handle-wait
      (:around (original-function fsm) display-read-only-response)
    "Call ORIGINAL-FUNCTION with FSM, then show its response target."
    (prog1 (funcall original-function fsm)
      (let* ((info (gptel-fsm-info fsm))
             (position (plist-get info :position))
             (target
              (and (markerp position)
                   (marker-buffer position)))
             (callback (plist-get info :callback)))
        (when (and target
                   (memq callback
                         '(gptel--insert-response
                           gptel-curl--stream-insert-response))
                   (with-current-buffer target
                     (or buffer-read-only
                         (get-char-property position 'read-only))))
          (let* ((response
                  (get-buffer-create "*LLM response*"))
                 (clear-status
                  (or
                   (plist-get info :bs-gptel-clear-response-status)
                   (lambda (_info)
                     (when (buffer-live-p response)
                       (with-current-buffer response
                         (setq-local header-line-format nil)))))))
            (with-current-buffer response
              ;; Wrap long responses at word boundaries for reading.
              (visual-line-mode +1)
              (setq-local
               header-line-format
               (propertize " Waiting for LLM response..."
                           'face 'warning)))
            (unless (plist-get info :bs-gptel-clear-response-status)
              (plist-put info :bs-gptel-clear-response-status
                         clear-status)
              (plist-put
               info :post
               (cons clear-status (plist-get info :post))))
            (display-buffer
             response
             '((display-buffer-reuse-window
                display-buffer-pop-up-window)
               (reusable-frames . visible))))))))

  ;; Guide implementation and review without changing the selected
  ;; backend or model.
  (gptel-make-preset
   'coding
   :description "Write, modify, and review code."
   :system
   (concat
    "Act as a coding assistant. Provide correct, maintainable "
    "solutions, preserve existing conventions, and explain "
    "non-obvious trade-offs concisely. Respond in Simplified Chinese "
    "unless the user explicitly requests another language. Preserve "
    "code, identifiers, commands, paths, and quoted text exactly."))

  ;; Explain technical material while making assumptions and evidence
  ;; explicit.
  (gptel-make-preset
   'explain
   :description "Explain code or technical material clearly."
   :system
   (concat
    "Explain the provided code or technical material clearly. State "
    "assumptions, use the relevant context, and distinguish facts "
    "from inferences. Respond in Simplified Chinese unless the user "
    "explicitly requests another language. Preserve code, "
    "identifiers, commands, paths and technical terms where needed."))

  ;; Extract conclusions, facts, actions, and unresolved questions.
  (gptel-make-preset
   'summary
   :description
   "Summarize conclusions, facts, actions, and open questions."
   ;; Make prepared feed, mail, and news context the required user
   ;; input instead of folding it into the system instructions.
   :use-context 'user
   :system
   (concat
    "Summarize in Simplified Chinese unless the user "
    "explicitly requests another language. Extract the main "
    "conclusions, key facts, action items, and unresolved "
    "questions without adding unsupported claims. Preserve "
    "code, identifiers, paths, and quoted text exactly."))

  ;; Translate between Chinese and English while preserving structure.
  (gptel-make-preset
   'translate
   :description "Translate between Chinese and English."
   :system
   (concat
    "Translate between Chinese and English according to the "
    "source language. Preserve meaning, tone, structure, "
    "formatting, and code exactly unless asked otherwise."))

  :bind
  ( :map ctl-c-x-map
    ;; Create or switch to a dedicated `gptel' chat.
    ("g" . gptel)

    ;; Send the active region or buffer text from any buffer.
    ("RET" . gptel-send)

    :map gptel-mode-map
    ;; Submit prompts; a prefix argument opens the `gptel' menu.
    ("C-c C-c" . gptel-send)

    ;; Keep one unambiguous prompt-submission binding in `gptel'
    ;; chats.
    ("C-c RET" . nil))

  :hook
  ;; Render read-only fallback responses as Markdown without starting
  ;; the `grip-mode' preview normally enabled by
  ;; `markdown-ts-mode-hook'.
  (gptel-pre-response-hook
   . (lambda ()
       (when (string= (buffer-name) "*LLM response*")
         (setq-local header-line-format nil)
         (unless (eq major-mode 'markdown-ts-mode)
           (require 'markdown-ts-mode)
           (cl-letf (((symbol-value 'markdown-ts-mode-hook)
                      (remq #'grip-mode markdown-ts-mode-hook)))
             (markdown-ts-mode))))))

  ;; Distinguish model output from prompts without changing response
  ;; text or moving point while a response is streaming.
  (gptel-mode-hook . gptel-highlight-mode))

(use-package gptel-context
  :commands (gptel-add)

  :custom
  ;; Exclude ignored and other non-project files when a directory is
  ;; added recursively to the request context.
  (gptel-context-restrict-to-project-files t)

  :bind
  ( :map ctl-c-x-map
    ;; Add or remove the active region or buffer from `gptel' context.
    ("a" . gptel-add)))

(use-package gptel-openai-oauth
  :after (bs-lib gptel)
  :defines (gptel--openai-oauth-token-file)

  :config
  ;; Keep the refresh token encrypted with other persistent Emacs
  ;; state instead of placing it below `user-emacs-directory'.
  (setq gptel--openai-oauth-token-file
        (bs-path bs-state-directory "gptel/openai-oauth-token.gpg"))

  :demand t)

(use-package gptel-org
  :custom
  ;; Keep conversations linear unless branching is enabled for a
  ;; specific workflow at run time.
  (gptel-org-branching-context nil))

(use-package gptel-request
  :after (gptel-openai-oauth)
  :functions (gptel-make-openai-oauth)

  :custom
  ;; Use ChatGPT subscription authentication with a balanced Codex
  ;; model as the initial selection.  Both remain adjustable at run
  ;; time through `gptel-menu'.
  (gptel-backend (gptel-make-openai-oauth "Codex"))
  (gptel-model 'gpt-5.6-terra)

  ;; Mark reasoning in the chat while excluding it from subsequent
  ;; conversation turns.
  (gptel-include-reasoning 'ignore)

  ;; Show model responses as they arrive without moving point to keep
  ;; editing and window navigation under explicit user control.
  (gptel-stream t)

  ;; Follow supported `org' links so chats can send linked text,
  ;; images, and other media to capable models.
  (gptel-track-media t)

  :demand t)

(use-package gptel-rewrite
  :commands (gptel-rewrite)

  :custom
  ;; Replace the selected region as soon as a rewrite succeeds.
  (gptel-rewrite-default-action 'accept)

  :bind
  ( :map ctl-c-x-map
    ;; Rewrite the active region with `gptel'.
    ("e" . gptel-rewrite)))

(use-package gptel-transient
  :commands (gptel-menu)
  :functions (transient-append-suffix
               transient-get-suffix)

  :config
  ;; Treat the GUI Return event like \\`RET' in the `gptel' transient.
  ;; `gnus' binds \\`<return>' directly, preventing its usual
  ;; translation to \\`RET' before `transient' sees it.
  (unless (ignore-errors
            (transient-get-suffix 'gptel-menu "<return>"))
    (transient-append-suffix
      'gptel-menu 'gptel--suffix-send
      '("<return>" gptel--suffix-send
        :description "" :format "")
      'always)))

(use-package mcp-server
  :custom
  ;; Keep MCP server sockets under the Emacs state directory so
  ;; runtime files do not live in the source tree.
  (mcp-server-socket-directory (bs-path bs-state-directory "mcp/"))

  :hook
  ;; Start the Unix socket MCP server after late startup, making the
  ;; running Emacs session available to agent clients without adding
  ;; work to the initial startup path.
  (bs-after-startup-late-hook . mcp-server-start-unix))

(use-package org
  :after (gptel)
  :defines (gptel-mode-map)

  :bind
  ( :map gptel-mode-map
    ;; Retain access to `org-ctrl-c-ctrl-c' after taking over its
    ;; usual binding for prompt submission.
    ("C-c C-M-c" . org-ctrl-c-ctrl-c)))



;;
;; mu4e (info "(mu4e) Top")
;;

(use-package consult-mu
  :functions (consult-mu--view-action)

  :custom
  ;; Use the async `mu4e'-backed search by default so selected
  ;; candidates keep the normal `mu4e' header and message actions.
  (consult-mu-default-command #'consult-mu-async)

  ;; Keep enough matches available for broad mailbox searches without
  ;; making the minibuffer completion table unbounded.
  (consult-mu-maxnum 1000)

  ;; Group search results by message date, which keeps recent mail
  ;; easy to scan and can still be overridden with `--group' in input.
  (consult-mu-group-by :date)

  ;; Preview the current candidate immediately while moving through
  ;; completion results.
  (consult-mu-preview-key 'any)

  ;; Do not mark a message as read merely because it was previewed
  ;; during minibuffer navigation.
  (consult-mu-mark-previewed-as-read nil)

  ;; Mark messages as read once they are explicitly opened from the
  ;; search results.
  (consult-mu-mark-viewed-as-read t)

  ;; Open the selected message in the regular `mu4e' view buffer
  ;; instead of using reply, forward, or a custom action as the
  ;; default.
  (consult-mu-action #'consult-mu--view-action)

  :bind
  ( :map goto-map
    ;; Put mail search under the standard `goto-map' prefix.
    ("m" . consult-mu)))

(use-package consult-mu-embark
  :after (embark consult-mu)

  :demand t)

(use-package corfu
  :hook
  ;; Enable `corfu' in compose buffers so CAPF-based recipient
  ;; completion uses the configured popup UI.
  (mu4e-compose-mode-hook . corfu-mode))

(use-package mu4e
  :bind
  ( :map ctl-c-a-map
    ;; Open the `mu4e' mail interface from the custom application map.
    ("m" . mu4e)))

(use-package mu4e-compose
  :hook
  ;; Keep the major-mode label compact in `mu4e-compose' buffers.
  (mu4e-compose-mode-hook . (lambda ()
                              (setq-local mode-name "Mail"))))

(use-package mu4e-headers
  :defines (mu4e-headers-attach-mark
            mu4e-headers-calendar-mark
            mu4e-headers-draft-mark
            mu4e-headers-encrypted-mark
            mu4e-headers-flagged-mark
            mu4e-headers-list-mark
            mu4e-headers-new-mark
            mu4e-headers-passed-mark
            mu4e-headers-personal-mark
            mu4e-headers-replied-mark
            mu4e-headers-seen-mark
            mu4e-headers-signed-mark
            mu4e-headers-trashed-mark
            mu4e-headers-unread-mark
            mu4e-headers-thread-blank-prefix
            mu4e-headers-thread-child-prefix
            mu4e-headers-thread-connection-prefix
            mu4e-headers-thread-duplicate-prefix
            mu4e-headers-thread-first-child-prefix
            mu4e-headers-thread-last-child-prefix
            mu4e-headers-thread-orphan-prefix
            mu4e-headers-thread-root-prefix
            mu4e-headers-thread-single-orphan-prefix)

  :custom
  ;; `:human-date' uses `mu4e-headers-time-format' for today's mail
  ;; and `mu4e-headers-date-format' for older mail, so keep them
  ;; identical.
  (mu4e-headers-date-format "%m/%d/%Y %I:%M:%S %p")
  (mu4e-headers-time-format "%m/%d/%Y %I:%M:%S %p")

  ;; Show compact markers only for flags that distinguish messages.
  ;; Leave out `list' and `personal' because they add no useful
  ;; distinction here, and omit `seen' and `unread' because header
  ;; faces and `new' already expose those states.
  (mu4e-headers-visible-flags '(attach
                                calendar
                                draft
                                encrypted
                                flagged
                                new
                                passed
                                replied
                                signed
                                trashed))

  ;; Keep every non-final field fixed-width. Leave only the last field
  ;; unrestricted.
  (mu4e-headers-fields '(( :flags . 4)
                         ( :human-date . 24)
                         ( :from . 24)
                         ( :subject)))

  ;; Use real padding spaces instead of display-column alignment.
  ;; This keeps copied header rows aligned because `display'
  ;; properties are not preserved when text is copied out of the
  ;; headers buffer.
  (mu4e-headers-precise-alignment nil)

  :init
  ;; These marks are ordinary `defvar' values rather than Custom
  ;; options, so bind them before `mu4e-headers' loads.
  (setq mu4e-headers-draft-mark '("D" . "D")
        mu4e-headers-flagged-mark '("★" . "★")
        mu4e-headers-new-mark '("•" . "•")
        mu4e-headers-passed-mark '("→" . "→")
        mu4e-headers-replied-mark '("←" . "←")
        mu4e-headers-seen-mark '("S" . "S")
        mu4e-headers-trashed-mark '("×" . "×")
        mu4e-headers-attach-mark '("+" . "+")
        mu4e-headers-encrypted-mark '("x" . "x")
        mu4e-headers-signed-mark '("§" . "§")
        mu4e-headers-unread-mark '("◊" . "◊")
        mu4e-headers-list-mark '("=" . "=")
        mu4e-headers-personal-mark '("@" . "@")
        mu4e-headers-calendar-mark '("◦" . "◦"))

  ;; Use three fixed-width cells for every thread-tree level.  These
  ;; box-drawing glyphs are also ordinary `defvar' values.
  (setq mu4e-headers-thread-root-prefix '("*  " . "*  ")
        mu4e-headers-thread-child-prefix '("├─ " . "├─ ")
        mu4e-headers-thread-first-child-prefix '("├─ " . "├─ ")
        mu4e-headers-thread-last-child-prefix '("└─ " . "└─ ")
        mu4e-headers-thread-connection-prefix '("│  " . "│  ")
        mu4e-headers-thread-blank-prefix '("   " . "   ")
        mu4e-headers-thread-orphan-prefix '("╶─ " . "╶─ ")
        mu4e-headers-thread-single-orphan-prefix '("╶─ " . "╶─ ")
        mu4e-headers-thread-duplicate-prefix '("═ " . "═ "))

  :hook
  ;; Keep the major-mode label compact in `mu4e-headers' buffers.
  (mu4e-headers-mode-hook . (lambda ()
                              (setq-local mode-name "Mail"))))

(use-package mu4e-helpers
  :custom
  ;; Select the fancy side of mark pairs.  Every configured glyph
  ;; below is provided by most fonts, which keeps the header layout
  ;; strictly monospaced without font fallback.
  (mu4e-use-fancy-chars t)

  ;; Route `mu4e-read-option' through the configured completion
  ;; function instead of the built-in `mu4e' option reader.
  (mu4e-read-option-use-builtin nil)

  ;; Use the standard completion entry point so the active minibuffer
  ;; completion UI handles the `mu4e' option prompts.
  (mu4e-completing-read-function #'completing-read))

(use-package mu4e-main
  :config
  (add-to-list 'display-buffer-alist
               '("\\*mu4e-main\\*"
                 (display-buffer-same-window)))

  :hook
  ;; Keep the major-mode label compact in `mu4e-main' and info
  ;; buffers.
  ((mu4e-main-mode-hook mu4e-org-mode-hook)
   .
   (lambda ()
     (setq-local mode-name "Mail"))))

(use-package mu4e-modeline
  :custom
  ;; Disable the global `mu4e' modeline indicators while keeping
  ;; buffer-specific `mu4e' modeline information available.
  (mu4e-modeline-show-global nil))

(use-package mu4e-org
  :hook
  ;; Keep the major-mode label compact in `mu4e-org' link buffers.
  (mu4e-org-agenda-links-mode-hook
   .
   (lambda ()
     (setq-local mode-name "Mail"))))

(use-package mu4e-search
  :custom
  ;; Return complete search results so inbox threads retain related
  ;; sent replies after the number of direct matches exceeds the
  ;; `mu4e' default result limit.
  (mu4e-search-full t))

(use-package mu4e-thread
  :bind
  ( :map mu4e-thread-mode-map
    ;; Leave \\`C-<tab>' available outside `mu4e-thread' by removing
    ;; this mode-specific binding.
    ("C-<tab>" . nil)))

(use-package mu4e-update
  :custom
  ;; Hide the annoying "mu4e Retrieving mail..." message in the
  ;; minibuffer.
  (mu4e-hide-index-messages t)

  ;; Retrieving and indexing messages every 5 minutes.
  (mu4e-update-interval 300)

  :config
  ;; Keep background mail indexing from opening a visible update
  ;; buffer.
  (add-to-list 'display-buffer-alist
               '("\\*mu4e-update\\*"
                 (display-buffer-no-window)
                 (allow-no-window . t)))

  :hook
  ;; Keep the major-mode label compact in `mu4e-update' buffers.
  (mu4e--update-mail-mode-hook . (lambda ()
                                   (setq-local mode-name "Mail"))))

(use-package mu4e-view
  ;; Declare the `gnus' MIME preference used below without loading its
  ;; implementation during initialization.
  :defines (mm-discouraged-alternatives)

  :hook
  ;; Prefer a usable plain-text alternative in `mu4e-view', while
  ;; retaining HTML as the fallback when plain text is absent or
  ;; empty.
  (mu4e-view-mode-hook
   .
   (lambda ()
     (setq-local mm-discouraged-alternatives '("text/html"))))

  ;; Keep the major-mode label compact in rendered and raw mail views.
  ((mu4e-raw-view-mode-hook mu4e-view-mode-hook)
   .
   (lambda ()
     (setq-local mode-name "Mail"))))

(use-package simple
  :custom
  ;; Route generic Emacs mail entry points, such as `compose-mail', to
  ;; the `mu4e' compose interface.
  (mail-user-agent 'mu4e-user-agent))

(use-package tessera-mu4e
  :after (mu4e-headers)
  :commands (tessera-mu4e-mode)

  :init
  ;; Configure existing and future buffers after the native view
  ;; loads.
  (tessera-mu4e-mode +1))



;;
;; Org (info "(org) Top")
;;

(use-package bs-org-agenda
  :after (org-agenda)
  :commands (bs-org-agenda-format-date
             bs-org-agenda-project-item-p
             bs-org-agenda-setup
             bs-org-agenda-skip-schedule
             bs-org-agenda-skip-unless-past
             bs-org-agenda-skip-unless-today)
  :defines (bs-org-agenda-day-prefix
            bs-org-agenda-gtd-prefix
            org-agenda-prefix-format)

  :custom
  ;; Reuse or open `*Org Agenda*' full-width at the bottom of the main
  ;; window area so `transient' popups stay below it in the bottom
  ;; side window, fitting between 10 lines and 75% of the frame.
  (bs-org-agenda-display-buffer-action
   `((display-buffer-reuse-window display-buffer-at-bottom)
     (window-height
      . ,(lambda (win)
           (let* ((frame (window-frame win))
                  (max-px
                   (floor (* 0.75 (frame-pixel-height frame))))
                  (lh (max 1
                           (if window-resize-pixelwise
                               (window-default-line-height win)
                             (frame-char-height frame))))
                  (max-lines (max 10 (/ max-px lh))))
             (fit-window-to-buffer win max-lines 10))))))

  :config
  ;; Emit U+200B / U+200C column delimiters so the finalize pass can
  ;; align every agenda and GTD list row onto the same pixel grid.
  (setq org-agenda-prefix-format
        `((agenda . ,bs-org-agenda-day-prefix)
          (todo . ,bs-org-agenda-gtd-prefix)
          (tags . ,bs-org-agenda-gtd-prefix)
          (search . ,bs-org-agenda-gtd-prefix)))

  ;; Install the finalize alignment hook and companion habit/filter
  ;; advice idempotently.
  (bs-org-agenda-setup)

  :demand t)

(use-package bs-org-babel
  :after (ob-core)
  :commands (bs-org-babel-mode)

  :custom
  ;; Lazily load Babel backends for the configured programming, shell,
  ;; and markup languages on first source-block use.
  (bs-org-babel-languages '((C . t)
                            (emacs-lisp . t)
                            (haskell . t)
                            (js . t)
                            (latex . t)
                            (lisp . t)
                            (nix . t)
                            (python . t)
                            (rust . t)
                            (scheme . t)
                            (shell . t)
                            (ts . ob-ts-node)
                            (typescript . ob-ts-node)))

  :config
  (bs-org-babel-mode +1)

  :demand t)

(use-package hl-line
  :hook
  ;; Highlight the current row in `org-agenda' buffers.
  (org-agenda-mode-hook . hl-line-mode))

(use-package mbtype-org-agenda
  :hook
  ;; Map `org-agenda' block and date headings to MBType Sans while
  ;; leaving tabular entry rows and time-grid lines on Monospace.
  (bs-first-ui-hook . mbtype-org-agenda-mode))

(use-package mbtype-org-modern
  :hook
  ;; Map `org-modern' badges and block labels to MBType categories
  ;; while preserving symbol glyphs and label decoration.
  (bs-first-ui-hook . mbtype-org-modern-mode))

(use-package mbtype-org-super-agenda
  :hook
  ;; Map `org-super-agenda' group headings to MBType Caps while
  ;; leaving tabular agenda items on Monospace.
  (bs-first-ui-hook . mbtype-org-super-agenda-mode))

(use-package modus-themes
  :after (bs-org-agenda)
  :functions (modus-themes-get-color-value)

  :config
  ;; Sync the second-line habit ribbon faces with the active Modus
  ;; palette once `bs-org-agenda' is loaded.
  (dolist (spec '((bs-org-agenda-habit-done . bg-green-intense)
                  (bs-org-agenda-habit-missed . bg-red-subtle)
                  (bs-org-agenda-habit-today . bg-blue-intense)
                  (bs-org-agenda-habit-idle . bg-dim)
                  (bs-org-agenda-habit-future . bg-inactive)))
    (when-let* ((bg (modus-themes-get-color-value (cdr spec))))
      (set-face-attribute (car spec) nil
                          :background bg
                          :box nil
                          :height 0.78)))

  :hook
  ;; Refresh the second-line habit ribbon faces after Modus theme
  ;; changes.
  (modus-themes-after-load-theme-hook
   .
   (lambda ()
     (dolist (spec '((bs-org-agenda-habit-done . bg-green-intense)
                     (bs-org-agenda-habit-missed . bg-red-subtle)
                     (bs-org-agenda-habit-today . bg-blue-intense)
                     (bs-org-agenda-habit-idle . bg-dim)
                     (bs-org-agenda-habit-future . bg-inactive)))
       (when-let* ((bg (modus-themes-get-color-value (cdr spec))))
         (set-face-attribute (car spec) nil
                             :background bg
                             :box nil
                             :height 0.78))))))

(use-package modus-themes
  :after (org-modern)
  :defines (org-modern-priority-faces
            org-modern-tag-faces
            org-modern-todo-faces)
  :functions (modus-themes-get-color-value)

  :config
  ;; Derive `org-modern' badge colors from the active Modus theme
  ;; while inheriting `mbtype' Caps faces without double-scaling
  ;; `org-modern-label'.
  (when-let* ((bg-dim (modus-themes-get-color-value 'bg-dim))
              (fg-dim (modus-themes-get-color-value 'fg-dim))
              (bg-blue
               (modus-themes-get-color-value 'bg-blue-subtle))
              (fg-blue (modus-themes-get-color-value 'blue-warmer))
              (bg-yellow
               (modus-themes-get-color-value 'bg-yellow-subtle))
              (fg-yellow
               (modus-themes-get-color-value 'yellow-warmer))
              (bg-red (modus-themes-get-color-value 'bg-red-subtle))
              (fg-red (modus-themes-get-color-value 'red-warmer))
              (bg-magenta
               (modus-themes-get-color-value 'bg-magenta-subtle))
              (fg-magenta
               (modus-themes-get-color-value 'magenta-warmer))
              (bg-green
               (modus-themes-get-color-value 'bg-green-subtle))
              (fg-green (modus-themes-get-color-value 'green-warmer)))
    (setq org-modern-todo-faces
          `(("NEXT" :inherit mbtype-caps-bold-face
             :background ,bg-blue
             :foreground ,fg-blue)
            ("WAIT" :inherit mbtype-caps-bold-face
             :background ,bg-yellow
             :foreground ,fg-yellow)
            ("TODO" :inherit mbtype-caps-bold-face
             :background ,bg-dim
             :foreground ,fg-dim)
            ("DONE" :inherit mbtype-caps-face
             :background ,bg-green
             :foreground ,fg-green)
            ("CNCL" :inherit mbtype-caps-face
             :background ,bg-dim
             :foreground ,fg-dim
             :strike-through t)
            ("FAIL" :inherit mbtype-caps-bold-face
             :background ,bg-red
             :foreground ,fg-red))
          org-modern-priority-faces
          `((?A :inherit mbtype-caps-bold-face
                :background ,bg-red
                :foreground ,fg-red)
            (?B :inherit mbtype-caps-bold-face
                :background ,bg-magenta
                :foreground ,fg-magenta)
            (?C :inherit mbtype-caps-bold-face
                :background ,bg-dim
                :foreground ,fg-dim))
          org-modern-tag-faces nil))

  :hook
  ;; Refresh `org-modern' badge colors after Modus theme changes.
  (modus-themes-after-load-theme-hook
   .
   (lambda ()
     (when-let* ((bg-dim (modus-themes-get-color-value 'bg-dim))
                 (fg-dim (modus-themes-get-color-value 'fg-dim))
                 (bg-blue
                  (modus-themes-get-color-value 'bg-blue-subtle))
                 (fg-blue
                  (modus-themes-get-color-value 'blue-warmer))
                 (bg-yellow
                  (modus-themes-get-color-value 'bg-yellow-subtle))
                 (fg-yellow
                  (modus-themes-get-color-value 'yellow-warmer))
                 (bg-red
                  (modus-themes-get-color-value 'bg-red-subtle))
                 (fg-red (modus-themes-get-color-value 'red-warmer))
                 (bg-magenta
                  (modus-themes-get-color-value 'bg-magenta-subtle))
                 (fg-magenta
                  (modus-themes-get-color-value 'magenta-warmer))
                 (bg-green
                  (modus-themes-get-color-value 'bg-green-subtle))
                 (fg-green
                  (modus-themes-get-color-value 'green-warmer)))
       (setq org-modern-todo-faces
             `(("NEXT" :inherit mbtype-caps-bold-face
                :background ,bg-blue
                :foreground ,fg-blue)
               ("WAIT" :inherit mbtype-caps-bold-face
                :background ,bg-yellow
                :foreground ,fg-yellow)
               ("TODO" :inherit mbtype-caps-bold-face
                :background ,bg-dim
                :foreground ,fg-dim)
               ("DONE" :inherit mbtype-caps-face
                :background ,bg-green
                :foreground ,fg-green)
               ("CNCL" :inherit mbtype-caps-face
                :background ,bg-dim
                :foreground ,fg-dim
                :strike-through t)
               ("FAIL" :inherit mbtype-caps-bold-face
                :background ,bg-red
                :foreground ,fg-red))
             org-modern-priority-faces
             `((?A :inherit mbtype-caps-bold-face
                   :background ,bg-red
                   :foreground ,fg-red)
               (?B :inherit mbtype-caps-bold-face
                   :background ,bg-magenta
                   :foreground ,fg-magenta)
               (?C :inherit mbtype-caps-bold-face
                   :background ,bg-dim
                   :foreground ,fg-dim))
             org-modern-tag-faces nil)))))

(use-package modus-themes
  :after (org-super-agenda)
  :functions (mbtype-call-suspended)

  :config
  ;; Style group headings as muted semibold eyebrows while keeping
  ;; MBType Caps composition intact.
  (let ((style
         (lambda ()
           (set-face-attribute 'org-super-agenda-header nil
                               :inherit 'shadow
                               :height 0.92
                               :weight 'semibold))))
    (if (bound-and-true-p mbtype-mode)
        (mbtype-call-suspended style)
      (funcall style)))

  :hook
  ;; Reapply the group eyebrow style after Modus theme changes.
  (modus-themes-after-load-theme-hook
   .
   (lambda ()
     (let ((style
            (lambda ()
              (set-face-attribute 'org-super-agenda-header nil
                                  :inherit 'shadow
                                  :height 0.92
                                  :weight 'semibold))))
       (if (bound-and-true-p mbtype-mode)
           (mbtype-call-suspended style)
         (funcall style))))))

(use-package ob-lisp
  :custom
  ;; Evaluate Common Lisp Babel blocks through `sly' instead of SLIME.
  (org-babel-lisp-eval-fn 'sly-eval))

(use-package ob-ts-node
  :defines (org-babel-tangle-lang-exts)

  :custom
  ;; Execute TypeScript Babel blocks with `tsx' instead of `ts-node'.
  (ob-ts-node-command "tsx")

  :config
  ;; Register TypeScript file extensions for tangling.
  (add-to-list 'org-babel-tangle-lang-exts '("ts" . "ts"))
  (add-to-list 'org-babel-tangle-lang-exts '("typescript" . "ts")))

(use-package oc
  :after (bs-lib)

  :custom
  ;; Share the bibliography with `citar' for native Org citations.
  (org-cite-global-bibliography
   (list (bs-path org-directory "library.bib")))

  ;; Use `citar' to insert, follow, and display citation references.
  (org-cite-activate-processor 'citar)
  (org-cite-follow-processor 'citar)
  (org-cite-insert-processor 'citar))

(use-package ol
  :custom
  ;; Display links using their description text instead of their raw
  ;; `org' syntax.
  (org-link-descriptive t))

(use-package org
  :after (bs-lib)
  :commands (org-set-tags-command)

  :custom
  ;; Restrict agenda discovery to the GTD subtree so agenda commands
  ;; operate on the curated task set instead of every `org' file under
  ;; `org-directory'.
  (org-agenda-files (list (bs-path* org-directory "gtd/")
                          (bs-path org-directory "calendar.org")))

  ;; Set the string displayed at folded outline boundaries.  Setting
  ;; this to nil disables the display of a custom ellipsis and lets
  ;; `org' fallback to the default three dots.
  (org-ellipsis nil)

  ;; Enable direct TODO state selection for \\`C-c C-t' when shortcut
  ;; keys are defined, and present the available states only in the
  ;; prompt instead of opening the temporary selection window.
  (org-use-fast-todo-selection 'expert)

  ;; Hide the surrounding markup characters for bold, italic,
  ;; verbatim, and similar constructs (e.g. *bold* → bold).  This
  ;; affects only the on-screen representation; the underlying `org'
  ;; syntax remains unchanged in the buffer.
  (org-hide-emphasis-markers t)

  ;; Render LaTeX-like entities using their unicode equivalents when
  ;; possible, such as Greek letters, math symbols, and arrows.
  (org-pretty-entities t)

  ;; Enable indentation-based virtual structure when opening `org'
  ;; buffers.  This affects only visual presentation and does not
  ;; modify file content.
  (org-startup-indented t)

  ;; Set the column where tags should be aligned.  A negative value
  ;; counts from the right edge of the window, let tags aligned 80
  ;; columns from the right border regardless of window width.
  (org-tags-column -80)
  (org-auto-align-tags t)

  ;; Offer only the execution contexts defined for the GTD workflow:
  ;; required locations, calls, errands, and discussion agendas.
  (org-tag-alist '(("@agenda")
                   ("@errand")
                   ("@home")
                   ("@office")
                   ("@phone")))

  ;; Define a single sequential task workflow with active states
  ;; before `|' and terminal states after it: `TODO' for newly
  ;; captured work, `NEXT' for the next actionable item, `WAIT' for
  ;; blocked work, `DONE' for completed work, `CNCL' for intentionally
  ;; canceled work, and `FAIL' for work that ended unsuccessfully.
  (org-todo-keywords '((sequence "TODO(t)" "NEXT(n)" "WAIT(w)"
                                 "|"
                                 "DONE(d)" "CNCL(c)" "FAIL(f)")))

  :config
  ;; Show the Block Structure dispatcher in a dedicated bottom side
  ;; window and keep it out of normal window cycling, so command
  ;; selection does not disturb the main editing layout.
  (add-to-list 'display-buffer-alist
               '("\\*Org Select\\*"
                 (display-buffer-in-side-window)
                 (side . bottom)
                 (slot . 0)
                 (window-height . fit-window-to-buffer)
                 (window-parameters . ((no-delete-other-windows . t)
                                       (no-other-window . t))))))

(use-package org-agenda
  :custom
  ;; Replace the default ASCII block separator with an empty string so
  ;; the post-finalize pass draws pixel-aligned horizontal rules.
  (org-agenda-block-separator "")

  ;; Render the current-time marker as a bold `NOW' bar without hourly
  ;; grid slots while keeping `v G' available to toggle visibility.
  (org-agenda-current-time-string "NOW")
  (org-agenda-time-grid '((daily today require-timed) () "" ""))
  (org-agenda-use-time-grid t)

  ;; Use concise deadline and scheduled slot leaders that fit within
  ;; the right-aligned time/slot column, and hide multi-day timerange
  ;; day counters like `(1/2): '.
  (org-agenda-deadline-leaders '("Deadline" "In %dd" "Over %dd"))
  (org-agenda-scheduled-leaders '("" "Sched %2dx "))
  (org-agenda-timerange-leaders '("" ""))

  ;; Format date headings with left margin and week/today cues.
  (org-agenda-format-date #'bs-org-agenda-format-date)

  ;; Default to a single-day view starting weeks on Monday without
  ;; locking individual blocks, preserving native span switches.
  (org-agenda-span 'day)
  (org-agenda-start-on-weekday 1)

  ;; Keep tags auto-aligned and zero-pad times for vertical alignment.
  (org-agenda-tags-column 'auto)
  (org-agenda-time-leading-zero t)

  ;; Delegate agenda window placement to `display-buffer-alist'.
  (org-agenda-window-setup 'other-window)

  :config
  ;; Show the agenda dispatcher in a dedicated bottom side window and
  ;; keep it out of normal window cycling, so command selection does
  ;; not disturb the main editing layout.
  (add-to-list 'display-buffer-alist
               '("\\*Agenda Commands\\*"
                 (display-buffer-in-side-window)
                 (side . bottom)
                 (slot . 0)
                 (window-height . fit-window-to-buffer)
                 (window-parameters . ((no-delete-other-windows . t)
                                       (no-other-window . t))))))

(use-package org-appear
  :hook
  ;; Enable `org-appear-mode' whenever entering `org-mode'.  This mode
  ;; reveals hidden formatting markers (such as emphasis markers,
  ;; subscript/superscript markers, and link brackets) only when the
  ;; cursor moves onto them.
  (org-mode-hook . org-appear-mode))

(use-package org-capture
  :defines (org-capture-templates))

(use-package org-edna
  :commands (org-edna-mode)

  :hook
  ;; Enable `org-edna' in `org' buffers so TODO-state dependencies and
  ;; trigger properties are enforced when tasks change state.
  (org-mode-hook . (lambda ()
                     (org-edna-mode +1))))

(use-package org-gtd
  :defines (org-gtd-update-ack)
  :no-require t

  :preface
  ;; Acknowledge the required `org-gtd' 4.x upgrade steps up front so
  ;; the package does not emit its one-time migration warning on load.
  (setq org-gtd-update-ack "4.0.0"))

(use-package org-gtd-agenda-transient
  :after (org-agenda)

  :bind
  ( :map org-agenda-mode-map
    ;; Open the `org-gtd' action menu for the agenda item at point,
    ;; including state, time, clocking, and clarification operations.
    ("C-c ." . org-gtd-agenda-transient)))

(use-package org-gtd-areas-of-focus
  :commands (org-gtd-set-area-of-focus)

  :custom
  ;; Classify GTD projects and actions by the continuing
  ;; responsibility they support, independently of their execution
  ;; context tags.
  (org-gtd-areas-of-focus '("Administration"
                            "Development"
                            "Family"
                            "Finance"
                            "Infrastructure"
                            "Personal"
                            "Research")))

(use-package org-gtd-capture
  :after (bs-ext)
  :defines (org-gtd-capture-templates)

  :bind
  ( :map ctl-c-a-map
    ;; Open the unified capture menu for GTD inbox items and calendar
    ;; events.
    ("c" . org-gtd-capture))

  :hook
  ;; Apply the account-derived calendar settings and start
  ;; change-aware background imports shortly after startup, then make
  ;; the registered event template available through `org-gtd'
  ;; capture.
  (bs-after-startup-early-hook
   .
   (lambda ()
     (bs-khal-setup)
     (with-eval-after-load 'org-gtd-capture
       (when-let* ((template
                    (assoc khalel-capture-key org-capture-templates)))
         (add-to-list 'org-gtd-capture-templates template t))))))

(use-package org-gtd-command-center
  :after (bs-ext)

  :bind
  ( :map ctl-c-a-map
    ;; Open the central `org-gtd' menu for capture, engagement, system
    ;; review, reflection, and archival commands.
    ("g" . org-gtd-command-center)))

(use-package org-gtd-core
  :custom
  ;; Store the `org-gtd' inbox, archive, and supporting files inside
  ;; the GTD subtree already included in `org-agenda-files'.
  (org-gtd-directory (bs-path* org-directory "gtd/"))

  ;; Bind the `org-gtd' semantic states to the workflow keywords
  ;; defined above so capture and processing commands follow the same
  ;; naming, including the local `CNCL' spelling for canceled tasks.
  (org-gtd-keyword-mapping '((todo . "TODO")
                             (next . "NEXT")
                             (wait . "WAIT")
                             (done . "DONE")
                             (canceled . "CNCL"))))

(use-package org-gtd-engage
  :after (bs-ext)
  :defines (bs-org-agenda-day-prefix)
  :functions (org-gtd-engage-view-spec@bs-unified-engage)

  :config
  ;; Replace the default Engage view spec with the unified four-block
  ;; layout without locking `org-agenda-span', so native span switches
  ;; (\\`v d', \\`v w', \\`v f', \\`v m', \\`f', \\`b') work
  ;; directly.
  (define-advice org-gtd-engage-view-spec
      (:override () bs-unified-engage)
    "Return the unified GTD Engage view specification."
    `((name . "GTD Engage")
      (blocks
       . (((native
            . (agenda ""
                      ((org-agenda-overriding-header "Schedule")
                       (org-agenda-prefix-format
                        '((agenda . ,bs-org-agenda-day-prefix)))
                       (org-agenda-skip-function
                        #'bs-org-agenda-skip-schedule)))))
          ((native
            . (tags
               ,(concat "ORG_GTD=\"Calendar\"|"
                        "ORG_GTD=\"Delegated\"|"
                        "ORG_GTD=\"Tickler\"")
               ((org-agenda-overriding-header "Overdue & Missed")
                (org-agenda-skip-function
                 #'bs-org-agenda-skip-unless-past)))))
          ((native
            . (tags "ORG_GTD=\"Delegated\"|ORG_GTD=\"Tickler\""
                    ((org-agenda-overriding-header
                      "Tickler & Delegated Today")
                     (org-agenda-skip-function
                      #'bs-org-agenda-skip-unless-today)))))
          ((native
            . (tags-todo
               "ORG_GTD=\"Actions\"/NEXT"
               ((org-agenda-overriding-header "Next Actions")
                (org-super-agenda-groups
                 '(( :name "Focus (#A)"
                     :priority "A"
                     :order 1)
                   ( :name "Active Projects"
                     :pred bs-org-agenda-project-item-p
                     :order 2)
                   ( :name "Single Actions"
                     :anything t
                     :order 3)))))))))))

  :bind
  ( :map ctl-c-a-map
    ;; Open the `org-gtd' agenda view focused on actionable work and
    ;; other GTD-specific reviews.
    ("a" . org-gtd-engage)))

(use-package org-gtd-mode
  :functions (org-gtd-agenda-property-add-properties)

  :hook
  ;; Enable global `org-gtd' integration shortly after startup,
  ;; including inbox counts, dependency handling, and TODO-state
  ;; maintenance.
  (bs-after-startup-early-hook . org-gtd-mode)

  ;; Location and delegate metadata are rendered on the dedicated
  ;; right rail, so drop `org-gtd''s built-in property appender
  ;; whenever `org-gtd-mode' activates.
  (org-gtd-mode-hook
   .
   (lambda ()
     (remove-hook 'org-agenda-finalize-hook
                  #'org-gtd-agenda-property-add-properties))))

(use-package org-gtd-next-action
  :autoload
  ;; Added to `org-after-todo-state-change-hook' by `org-gtd-mode'
  ;; without an autoload cookie upstream.
  (org-gtd-next-action--maybe-convert-to-delegated))

(use-package org-gtd-organize
  :after (org-gtd-clarify)
  :functions (org-gtd-organize-type-member-p)

  :bind
  ( :map org-gtd-clarify-mode-map
    ;; Finish clarifying the current inbox item by opening the
    ;; organizer that assigns its GTD type and files it accordingly.
    ("C-c C-c" . org-gtd-organize)))

(use-package org-gtd-organize-core
  :after (org)
  :functions (org-gtd-organize-type-member-p)

  :custom
  ;; Replace the package default, which prompts for tags on every
  ;; item, with type-aware context and Area of Focus metadata hooks.
  (org-gtd-organize-hooks
   (list
    (lambda ()
      (when (org-gtd-organize-type-member-p
             '(next-action calendar habit project-task))
        (org-set-tags-command)))
    #'org-gtd-set-area-of-focus)))

(use-package org-gtd-process
  :after (bs-ext)

  :bind
  ( :map ctl-c-a-map
    ;; Process inbox items sequentially through the `org-gtd' clarify
    ;; workflow until the configured inbox files are exhausted.
    ("i" . org-gtd-process-inbox)))

(use-package org-gtd-projects
  :autoload
  ;; Added to `org-after-todo-state-change-hook' by `org-gtd-mode'
  ;; without autoload cookies upstream.
  (org-gtd-project--maybe-cancel-from-hook
   org-gtd-project--maybe-update-cookies))

(use-package org-gtd-wip
  :after (org-gtd-mode)

  :demand t)

(use-package org-habit
  :after (org-agenda)

  :custom
  ;; Display a 14-day lookback and 3-day lookahead consistency window
  ;; for today's habits, positioned cleanly before conversion into the
  ;; second-line ribbon.
  (org-habit-following-days 3)
  (org-habit-graph-column 82)
  (org-habit-preceding-days 14)
  (org-habit-show-habits-only-for-today t)

  :demand t)

(use-package org-id
  :after (bs-lib)
  :defines (org-id-locations
            org-id-locations-file)
  :functions (org-id-locations-load
              org-id-update-id-locations)

  :custom
  ;; Store the host-local `org-id' location cache in our state
  ;; directory instead of inside the synchronized `org' tree.
  (org-id-locations-file
   (bs-path bs-state-directory "org-id-locations"))

  :preface
  (defvar bs-org-id--refresh-timer nil
    "Idle timer refreshing `org-id' locations in the background.")

  (defun bs-org-id--refresh-locations ()
    "Silently refresh `org-id' locations when tracked files change."
    (require 'org-id)
    (when (and (not org-id-locations)
               (file-exists-p org-id-locations-file))
      (org-id-locations-load))
    (let ((inhibit-message t))
      (org-id-update-id-locations nil t)))

  (defun bs-org-id--start-refresh-timer ()
    "Start the periodic idle timer for `org-id' location refreshes."
    (unless (timerp bs-org-id--refresh-timer)
      (setq bs-org-id--refresh-timer
            (run-with-idle-timer
             300 t #'bs-org-id--refresh-locations))))

  :init
  ;; Periodically refresh the host-local `org-id' cache during idle
  ;; time so externally synchronized IDs stay resolvable.
  (add-hook 'bs-after-startup-late-hook
            #'bs-org-id--start-refresh-timer))

(use-package org-modern
  :commands (org-modern-agenda)

  :init
  ;; Enable modern rendering for `org-agenda' buffers before
  ;; `bs-org-agenda-align-columns' (depth 0) measures badge widths.
  (add-hook 'org-agenda-finalize-hook #'org-modern-agenda -10)

  :hook
  ;; Activate `org-modern-mode' when entering `org-mode'.  This
  ;; adjusts the visual presentation of headings, lists, blocks, and
  ;; tags to provide a cleaner and more consistent UI layer.
  (org-mode-hook . org-modern-mode))

(use-package org-modern-indent
  :hook
  ;; Add indentation support for `org-modern', aligning visual
  ;; elements with the structural indentation defined by `org'.  This
  ;; improves readability without altering underlying `org' syntax.
  (org-mode-hook . org-modern-indent-mode))

(use-package org-noter
  :after (bs-ext)

  :bind
  ( :map ctl-c-n-map
    ;; Start a reading session from a document or an Org heading.
    ("o" . org-noter))

  ;; Load optional backends only when starting a reading session.
  :no-require t)

(use-package org-noter-core
  :after (bs-lib)

  :custom
  ;; Keep reading sessions in the current frame.
  (org-noter-always-create-frame nil)

  ;; Record the last document location in the Org notes.
  (org-noter-auto-save-last-location t)

  ;; Preserve the frame when a reading session ends.
  (org-noter-kill-frame-at-session-end nil)

  ;; Search and place standalone reading notes inside the Denote notes
  ;; directory instead of `~/Documents'.
  (org-noter-notes-search-path
   (list (bs-path* org-directory "notes")))

  ;; Display the document and its notes side by side.
  (org-noter-notes-window-location 'horizontal-split)

  ;; Use the configured readers, including the terminal PDF fallback.
  (org-noter-supported-modes '(doc-view-mode nov-mode pdf-view-mode))

  :bind
  ( :map org-noter-doc-mode-map
    ;; Import the document outline as Org headings, matching \\`M-T'.
    ("M-S" . org-noter-create-skeleton)

    :map org-noter-notes-mode-map
    ;; Import the document outline as Org headings, matching \\`M-T'.
    ("M-S" . org-noter-create-skeleton)))

(use-package org-ql-view
  :functions (denote-directory-files)

  :config
  ;; Keep reading states separate from the GTD task workflow.
  (dolist (spec '(("Books" . "book")
                  ("Papers" . "paper")))
    (dolist (status '("planned" "reading" "finished" "paused"))
      (let ((name (format "%s: %s" (car spec) (capitalize status))))
        (setf (alist-get name org-ql-views nil nil #'equal)
              (list
               :buffers-files
               (lambda ()
                 (require 'denote)
                 (denote-directory-files "\\.org\\'" nil t nil t))
               :query `(and (tags ,(cdr spec))
                            (property "READING_STATUS" ,status
                                      :inherit nil))
               :title name)))))

  :bind
  ( :map ctl-c-n-map
    ;; Select a reading list and refresh it with \\`g'.
    ("v" . org-ql-view)))

(use-package org-src
  :defines (org-src-lang-modes)

  :config
  ;; Map Org source blocks whose language names do not resolve through
  ;; `major-mode-remap-alist' to their configured major modes.
  (dolist (entry '(("json" . json-ts)
                   ("lean" . nael)
                   ("lean4" . nael)
                   ("rust" . rust-ts)
                   ("toml" . toml-ts)
                   ("ts" . typescript-ts)
                   ("tsx" . tsx-ts)
                   ("typescript" . typescript-ts)))
    (setf (alist-get (car entry)
                     org-src-lang-modes
                     nil
                     nil
                     #'string=)
          (cdr entry))))

(use-package org-super-agenda
  :after (org-agenda)
  :functions (org-super-agenda-mode)

  :custom
  ;; Omit extra blank lines around group headings so the agenda
  ;; layout pass controls vertical spacing consistently.
  (org-super-agenda-header-separator "")

  ;; Suppress the echo-area message when `org-super-agenda-mode' is
  ;; toggled.
  (org-super-agenda-show-message nil)

  :config
  (org-super-agenda-mode +1)

  :demand t)



;;
;; Transient (info "(transient) Top")
;;

(use-package mbtype-transient
  :hook
  ;; Render Transient section headings in MBType Sans while keeping
  ;; keys and suffixes in Monospace.
  (bs-first-ui-hook . mbtype-transient-mode))

(use-package transient
  :after (bs-lib)

  :custom
  ;; Centralizing the storage of `transient' data files to a directory
  ;; under `bs-state-directory'.
  (transient-history-file (bs-path bs-state-directory
                                   "transient"
                                   "history.el"))
  (transient-levels-file  (bs-path bs-state-directory
                                   "transient"
                                   "levels.el"))
  (transient-values-file  (bs-path bs-state-directory
                                   "transient"
                                   "values.el")))



;;
;; Transparent Remote (file) Access (info "(tramp) Top")
;;

(use-package tramp
  :after (bs-lib)

  :custom
  ;; Automatically save remote files to our local directory, of course
  ;; using our data directory.
  (tramp-auto-save-directory (bs-path bs-data-directory
                                      "tramp/auto-save/"))

  :config
  ;; Let `tramp' use the remote path that assigned to the remote user
  ;; by the remote host.
  (add-to-list 'tramp-remote-path 'tramp-own-remote-path))

(use-package tramp-cache
  :after (bs-lib)
  :defines (tramp-persistency-file-name)

  :init
  ;; Bind `tramp-persistency-file-name' before `tramp-loaddefs' runs
  ;; its autoloaded `defvar', which would otherwise ignore a deferred
  ;; `:custom' entry and write to `user-emacs-directory'.
  (setq tramp-persistency-file-name
        (bs-path* bs-state-directory "tramp/connections.el")))



;;
;; Web Feed Reader
;;

(use-package elfeed
  :commands (elfeed)

  :custom
  ;; Enter through the tag and feed hierarchy instead of opening an
  ;; undifferentiated search immediately.
  (elfeed-entry-point #'elfeed-tree)

  :bind
  ( :map ctl-c-a-map
    ;; Open the Elfeed tag and feed hierarchy from the custom
    ;; application map.
    ("f" . elfeed)))

(use-package elfeed-db
  :after (bs-lib)

  :custom
  ;; Keep feed contents, metadata, and related state below the shared
  ;; Emacs data directory.
  (elfeed-db-directory (bs-path bs-data-directory "elfeed/")))

(use-package elfeed-link
  :after (elfeed ol)

  :demand t)

(use-package elfeed-org
  :after (elfeed)
  :functions (elfeed-org)

  :custom
  ;; Maintain subscriptions and inherited tags in a dedicated `org'
  ;; file outside `org-agenda-files'.
  (rmh-elfeed-org-files (list (bs-path org-directory "feeds.org")))

  :config
  (elfeed-org)

  :demand t)

(use-package elfeed-score
  :after (elfeed)
  :defines (elfeed-score-map elfeed-search-mode-map)
  :functions (elfeed-score-enable)

  :config
  ;; Enable automatic scoring while retaining chronological sorting.
  (elfeed-score-enable t)

  ;; Bind \\`=' in the search buffer to the `elfeed-score' prefix map.
  (keymap-set elfeed-search-mode-map "=" elfeed-score-map)

  :demand t)

(use-package elfeed-score-rule-stats
  :after (elfeed-score)

  :custom
  ;; Persist rule hit statistics separately from the rules themselves.
  (elfeed-score-rule-stats-file
   (bs-path elfeed-db-directory "score-stats.el")))

(use-package elfeed-score-serde
  :after (elfeed-score)

  :custom
  ;; Store editable scoring rules beside the `elfeed' database.
  (elfeed-score-serde-score-file
   (bs-path elfeed-db-directory "score.el")))

(use-package elfeed-search
  :custom
  ;; Show unread entries by default without imposing a time cutoff.
  (elfeed-search-filter "+unread")

  ;; Cycle with \\`o' between reverse chronological and score order,
  ;; retaining time order as the initial view.
  (elfeed-search-sort-function '(nil elfeed-score-sort))

  ;; Keep point on the entry displayed in the adjacent article window.
  (elfeed-search-remain-on-entry '(show)))

(use-package elfeed-show
  :custom
  ;; Keep search results above the article, matching the horizontal
  ;; summary/article layouts used by `gnus' and `mu4e', while
  ;; retaining focus in the Search buffer for continuous navigation.
  (elfeed-show-entry-switch
   (lambda (buffer)
     (display-buffer
      buffer
      '((display-buffer-reuse-window
         display-buffer-below-selected)
        (window-height . 0.75))))))

(use-package elfeed-tree
  :after (elfeed)

  :custom
  ;; Build tree counts and searches from unread entries, matching the
  ;; default Search filter.
  (elfeed-tree-filter "+unread"))

(use-package elfeed-webkit
  :if (featurep 'xwidget-internal)
  :after (elfeed-show)
  :defines (elfeed-show-mode-map)

  :bind
  ( :map elfeed-show-mode-map
    ;; Switch the session's article renderer between WebKit and `shr'.
    ("%" . elfeed-webkit-toggle)))

(use-package elfeed-x
  :after (elfeed)
  :commands (elfeed-x-auto-update-mode)

  :custom
  ;; Start fifteen-minute updates after entering `elfeed'.
  (elfeed-x-update-interval 900)

  :config
  ;; Start the update timer on entry into `elfeed', or now if an
  ;; Elfeed buffer already exists.
  (elfeed-x-auto-update-mode +1)

  :demand t)

(use-package elfeed-x-search
  :after (elfeed-search)
  :commands (elfeed-x-search-follow-mode)

  :config
  ;; Follow navigation in an existing article window while keeping
  ;; focus in Search and marking the displayed entry as read.
  (elfeed-x-search-follow-mode +1)

  :demand t)

(use-package elfeed-x-webkit
  :if (featurep 'xwidget-internal)
  :after (elfeed-webkit)
  :commands (elfeed-x-webkit-mode)

  :config
  ;; Fit rendered widgets to the article window while focus stays in
  ;; Search.
  (elfeed-x-webkit-mode +1)

  :demand t)

(use-package tessera-elfeed
  :after (elfeed-search)
  :commands (tessera-elfeed-mode)

  :init
  ;; Configure existing and future buffers after the native view
  ;; loads.
  (tessera-elfeed-mode +1))

(use-package tessera-elfeed-search
  :after (elfeed-x tessera-elfeed)
  :functions (elfeed-x-next-update-time)

  :custom
  ;; Read the schedule through the public `elfeed-x' interface.
  (tessera-elfeed-search-header-line-next-update-function
   (lambda (_context)
     (elfeed-x-next-update-time))))

;;; init.el ends here
;; Local Variables:
;; fill-column: 70
;; indent-tabs-mode: nil
;; sentence-end-double-space: t
;; tab-width: 2
;; End:
