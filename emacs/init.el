;; -*- lexical-binding: t; -*-

;; use-package
(require 'use-package-ensure)
(setq use-package-always-ensure t)

(setq package-archives '(("melpa" . "https://melpa.org/packages/")
                         ("elpa" . "https://elpa.gnu.org/packages/")
                         ("nongnu" . "https://elpa.nongnu.org/nongnu/")))

(setq package-quickstart t)
(setq native-comp-async-report-warnings-errors 'silent)

(defun open-note-file ()
  "Open the ~/temp.md file"
  (interactive)
  (find-file "~/temp.md"))

(defun kill-other-buffers ()
  "Kill all buffers but the current one.
  Doesn't mess with special buffers (buffers not associated with a file)."
  (interactive)
  (dolist (buffer (buffer-list))
    (unless (or (eql buffer (current-buffer))
                (not (buffer-file-name buffer)))
      (kill-buffer buffer))))

(defun unindent-region-or-line ()
  "Unindent the selected region or the current line by one tab width."
  (interactive)
  (let ((beg (if (use-region-p) (region-beginning) (line-beginning-position)))
        (end (if (use-region-p) (region-end) (line-end-position))))
    (indent-rigidly beg end (- tab-width))))

;; defaults
(use-package emacs
  :custom
  (menu-bar-mode nil)
  (scroll-bar-mode nil)
  (tool-bar-mode nil)

  (delete-selection-mode t)
  (electric-indent-mode t)
  (electric-indent-inhibit t)
  (electric-pair-mode t)

  (blink-cursor-mode nil)
  (global-auto-revert-mode t)

  (global-visual-line-mode nil)
  (display-line-numbers-type 'relative)
  (global-display-line-numbers-mode t)

  (mouse-wheel-progressive-speed nil)
  (scroll-margin 0)
  (scroll-conservatively 10000)
  (scroll-step 1)
  (auto-window-vscroll nil)

  (indent-tabs-mode t)
  (tab-width 2)
  (evil-shift-width 2)

  (make-backup-files nil)
  (auto-save-default nil)
  (dired-kill-when-opening-new-dired-buffer t)
  (split-height-threshold nil)
  (split-width-threshold 0)
  :hook
  (prog-mode . hs-minor-mode)
  :config
  (setq custom-file (locate-user-emacs-file "custom-vars.el"))
  (load custom-file 'noerror 'nomessage)
  :bind
  ([escape] . keyboard-escape-quit)
  ("C-+" . text-scale-increase)
  ("C--" . text-scale-decrease)
  ("<C-wheel-up>" . text-scale-increase)
  ("<C-wheel-down>" . text-scale-decrease))

;; j on the last line keeps scrolling the view, one line per press, until the
;; last line reaches the middle of the window
(defun my/evil-next-line-past-eob (fn &rest args)
  (condition-case err
      (apply fn args)
    (end-of-buffer
     (if (evil-operator-state-p)
         (signal (car err) (cdr err))
       (let ((room (- (count-screen-lines (window-start) (line-beginning-position))
                      (/ (window-body-height) 2))))
         (when (> room 0)
           (scroll-up (min room (or (car args) 1)))))))))
(with-eval-after-load 'evil
  (advice-add 'evil-next-line :around #'my/evil-next-line-past-eob))
(setq evil-move-beyond-eol t)


;; evil
(use-package evil
  :init
  (evil-mode)
  :config
  (evil-set-initial-state 'eat-mode 'insert)
  :custom
  (evil-want-keybinding nil) ;; evil-collection provides these
  (evil-want-C-u-scroll t)
  (evil-want-C-i-jump nil)
  (evil-undo-system 'undo-redo)
  (evil-auto-indent t)
  ;; free SPC/RET/TAB for leader keys and org-return-follows-link
  :bind
  (:map evil-motion-state-map
        ("SPC" . nil)
        ("RET" . nil)
        ("TAB" . nil))

  (:map evil-normal-state-map
        ("RET" . nil)
        ("TAB" . nil)
        ("K" . eldoc-doc-buffer)
        ("M-l" . centaur-tabs-forward)
        ("M-h" . centaur-tabs-backward))

  (:map evil-insert-state-map
        ("C-SPC" . completion-at-point)
        ("C-a" . move-beginning-of-line)
        ("C-e" . move-end-of-line)
        ("TAB" . tab-to-tab-stop)
        ("<backtab>" . unindent-region-or-line)))

(use-package evil-collection
  :after evil
  :config
  (setq evil-collection-mode-list '(dired ibuffer magit corfu vertico consult info ediff sly))
  (evil-collection-init))

(use-package evil-goggles
  :custom
  (evil-goggles-duration 0.075)
  :config
  (evil-goggles-mode)
  (evil-goggles-use-diff-faces))

(use-package evil-commentary
  :after evil
  :config
  (evil-commentary-mode 1))

(use-package evil-surround
  :config
  (global-evil-surround-mode 1))

;; General Keybinds
(use-package general
  :config
  (general-evil-setup)
  (general-def 'normal
    "g r" 'xref-find-references)

  (general-create-definer start/leader-keys
    :states '(normal visual motion)
    :keymaps 'override
    :prefix "SPC"
    :global-prefix "SPC")

  ;; 'SPC c' code keys. Not in 'override, so a major/minor mode map can
  ;; bind the same key and win over the generic one (e.g. SPC c c = compile).
  (general-create-definer start/code-keys
    :states '(normal visual motion)
    :prefix "SPC c")

  (start/leader-keys
    "TAB" '(comment-line :wk "Comment lines")
    "SPC" '(execute-extended-command :wk "Execute command")
    "/" '(consult-ripgrep :wk "Search with ripgrep")
    )

  (start/leader-keys
    "f" '(:ignore t :wk "File")
    "f f" '(find-file :wk "Find file")
    "f c" '((lambda () (interactive) (find-file "~/.config/emacs/init.el")) :wk "Find emacs Config")
    "f r" '(consult-recent-file :wk "Find Recent files")
    "f s" '(consult-fd :wk "File Search")
    )

  (start/leader-keys
    "s" '(:ignore t :wk "Search")
    "s f" '(consult-fd :wk "Search files with fd")
    "s g" '(consult-ripgrep :wk "Search with ripgrep")
    "s b" '(consult-line :wk "Search Buffer")
    "s i" '(consult-imenu :wk "Search Imenu buffer locations")
    )

  (start/leader-keys
    "b" '(:ignore t :wk "Buffers & Dired")
    "b b" '(consult-buffer :wk "Switch buffer")
    "b d" '(kill-current-buffer :wk "Delete current buffer")
    "b i" '(ibuffer :wk "Ibuffer")
    "b n" '(next-buffer :wk "Next buffer")
    "b p" '(previous-buffer :wk "Previous buffer")
    "b r" '(revert-buffer :wk "Reload buffer")
    "b v" '(dired :wk "Open dired")
    "b j" '(dired-jump :wk "Dired jump to current")
    "b x" '(open-note-file :wk "Note file")
    "b o" '(centaur-tabs-kill-other-buffers-in-current-group :wk "kill Other buffer")
    )

  (start/leader-keys
    "e" '(treemacs :wk "Explorer (Treemacs)"))

  (start/leader-keys
    "c" '(:ignore t :wk "Code")
    )

  ;; Generic (any language)
  (start/code-keys
    :keymaps 'global
    "r" '(eglot-rename :wk "Rename")
    "d" '(eldoc-doc-buffer :wk "Document")
    )

  ;; C / C++
  (start/code-keys
    :keymaps 'c-ts-base-mode-map
    :package 'c-ts-mode
    "c" '(compile :wk "Compile (make)")
    "C" '(recompile :wk "Recompile")
    )

  ;; Common Lisp (SLY)
  (start/code-keys
    :keymaps 'sly-mode-map
    :package 'sly
    "c" '(sly-compile-defun :wk "Compile defun")
    "C" '(sly-compile-and-load-file :wk "Compile & load file")
    "s" '(sly :wk "Start SBCL")
    "r" '(sly-mrepl :wk "REPL")
    "e" '(sly-eval-last-expression :wk "Eval last expr")
    "p" '(sly-pprint-eval-last-expression :wk "Eval & pprint")
    "m" '(sly-macroexpand-1 :wk "Macroexpand-1")
    "M" '(sly-macroexpand-all :wk "Macroexpand all")
    "i" '(sly-inspect :wk "Inspect")
    "h" '(sly-hyperspec-lookup :wk "HyperSpec")
    "d" '(sly-describe-symbol :wk "Describe symbol")
    "a" '(sly-apropos :wk "Apropos")
    "w" '(sly-who-calls :wk "Who calls")
    "q" '(sly-quit-lisp :wk "Quit Lisp")
    "t" '(parinfer-rust-toggle-paren-mode :wk "Toggle parinfer paren mode")
    )

  (start/leader-keys
    "o" '(:ignore t :wk "Open")
    "o t" '(eat :wk "Terminal (Eat)")
    )

  (start/leader-keys
    "t" '(:ignore t :wk "Toggle")
    "t t" '(toggle-truncate-lines :wk "Toggle truncated lines (wrap)")
    "t h" '(treemacs-hide-gitignored-files-mode :wk "Hidden gitignored file")
    "t l" '(display-line-numbers-mode :wk "Toggle line numbers")
    )

  (start/leader-keys
    "g" '(:ignore t :wk "Git")
    "g g" '(magit-status :wk "Magit status")
    )

  (start/leader-keys
    "h" '(:ignore t :wk "Help")
    "h q" '(save-buffers-kill-emacs :wk "Quit Emacs and Daemon")
    "h r" '((lambda () (interactive)
              (load-file "~/.config/emacs/init.el"))
            :wk "Reload Emacs config")
    "h v" '(helpful-variable :wk "Variable")
    "h h" '(helpful-at-point :wk "Help at point")
    "h c" '(describe-char :wk "Char")
    )

  (start/leader-keys
    "w" '(:ignore t :wk "Window")
    "w d" '(delete-window :wk "Delete window")
    "w h" '(evil-window-left :wk "Move left")
    "w j" '(evil-window-down :wk "Move down")
    "w k" '(evil-window-up :wk "Move up")
    "w l" '(evil-window-right :wk "Move right")
    "w v" '(evil-window-vsplit :wk "Vertical split")
    "w s" '(evil-window-split :wk "Horizontal split")
    )

  (start/leader-keys
    "q" '(:ignore t :wk "Quit")
    "q q" '(evil-quit :wk "QUIT!")
    )

  (start/leader-keys
    "p" '(:ignore t :wk "Project")
    "p a" '(treemacs-add-project-to-workspace :wk "Add to workspace")
    "p d" '(treemacs-remove-project-from-workspace :wk "Delete from workspace")
    "p p" '(projectile-switch-project :wk "open Project")
    "p f" '(projectile-find-file :wk "Find file")
    ))

;; Theme
(use-package autothemer)
(add-to-list 'custom-theme-load-path "~/.config/emacs/themes/")
(load-theme 'arplette t)

(set-face-attribute 'default nil
                    :font "SauceCodeProNerdFontMono-13"
                    :weight 'bold)
(setq-default line-spacing 0.12)
(setq-default sideline-truncate nil)
(setq-default truncate-partial-width-windows nil)
(setq-default truncate-lines nil)

;; Doom Modeline
(use-package doom-modeline
  :custom
  (doom-modeline-height 25)
  :hook (after-init . doom-modeline-mode))

;; Nerd Icons
(use-package nerd-icons
  :if (display-graphic-p))

(use-package nerd-icons-dired
  :hook (dired-mode . (lambda () (nerd-icons-dired-mode t))))

(use-package nerd-icons-ibuffer
  :hook (ibuffer-mode . nerd-icons-ibuffer-mode))

;; Projectile
(use-package projectile
  :config
  (projectile-mode)
  :custom
  (projectile-run-use-comint-mode t)
  (projectile-switch-project-action #'projectile-dired)
  (projectile-project-search-path '("~/projects/" "~/work/" ("~/github" . 1))))

;; Eglot
(use-package eglot
  :ensure nil
  :hook
  ((c-ts-mode
    c++-ts-mode
    lua-ts-mode
    typescript-ts-mode
    clojure-ts-mode
    clojurescript-ts-mode
    clojurec-ts-mode
    tsx-ts-mode) . eglot-ensure)
  :custom
  (eglot-events-buffer-size 0)
  (eglot-autoshutdown t)
  (eglot-report-progress nil)
  :config
  (use-package jarchive
    :config (jarchive-setup))

  (add-to-list 'eglot-server-programs
               '((c-ts-mode c++-ts-mode) .
                 ("clangd"
                  "--background-index"
                  "--header-insertion=never"
                  "--completion-style=detailed"
                  "--fallback-style=llvm"
                  "--function-arg-placeholders=false")))

  (add-to-list 'eglot-server-programs
               '(clojure-ts-mode . ("clojure-lsp"))))

(add-hook 'eglot-managed-mode-hook (lambda () (eglot-inlay-hints-mode -1)))

;; flymake
(use-package sideline-flymake
  :hook (flymake-mode . sideline-mode)
  :custom
  (sideline-flymake-display-mode 'line)
  (sideline-backends-right '(sideline-flymake)))

;; Tree-sitter
(setq treesit-language-source-alist
      '((bash "https://github.com/tree-sitter/tree-sitter-bash")
        (cmake "https://github.com/uyha/tree-sitter-cmake")
        (c "https://github.com/tree-sitter/tree-sitter-c")
        (cpp "https://github.com/tree-sitter/tree-sitter-cpp")
        (css "https://github.com/tree-sitter/tree-sitter-css")
        (go "https://github.com/tree-sitter/tree-sitter-go")
        (gomod "https://github.com/camdencheek/tree-sitter-go-mod")
        (html "https://github.com/tree-sitter/tree-sitter-html")
        (javascript "https://github.com/tree-sitter/tree-sitter-javascript" "master" "src")
        (json "https://github.com/tree-sitter/tree-sitter-json")
        (make "https://github.com/alemuller/tree-sitter-make")
        (markdown "https://github.com/ikatyang/tree-sitter-markdown")
        (python "https://github.com/tree-sitter/tree-sitter-python")
        (rust "https://github.com/tree-sitter/tree-sitter-rust")
        (toml "https://github.com/tree-sitter/tree-sitter-toml")
        (tsx "https://github.com/tree-sitter/tree-sitter-typescript" "master" "tsx/src")
        (typescript "https://github.com/tree-sitter/tree-sitter-typescript" "master" "typescript/src")
        (yaml "https://github.com/ikatyang/tree-sitter-yaml")))

(setq treesit-font-lock-level 4)

(defun start/install-treesit-grammars ()
  "Install missing treesitter grammars"
  (interactive)
  (dolist (grammar treesit-language-source-alist)
    (let ((lang (car grammar)))
      (unless (treesit-language-available-p lang)
        (treesit-install-language-grammar lang)))))

(start/install-treesit-grammars)

(setq major-mode-remap-alist
      '((yaml-mode . yaml-ts-mode)
        (sh-mode . bash-ts-mode)
        (c-mode . c-ts-mode)
        (c++-mode . c++-ts-mode)
        (css-mode . css-ts-mode)
        (python-mode . python-ts-mode)
        (mhtml-mode . html-ts-mode)
        (javascript-mode . js-ts-mode)
        (json-mode . json-ts-mode)
        (typescript-mode . typescript-ts-mode)
        (conf-toml-mode . toml-ts-mode)
        (lua-mode . lua-ts-mode)))

(use-package cmake-ts-mode :ensure nil :mode ("CMakeLists\\.txt\\'" "\\.cmake\\'"))
(use-package go-ts-mode :ensure nil :mode "\\.go\\'")
(use-package go-mod-ts-mode :ensure nil :mode "\\.mod\\'")
(use-package rust-ts-mode :ensure nil :mode "\\.rs\\'")
(use-package typescript-ts-mode :ensure nil :mode "\\.ts\\'")
(use-package tsx-ts-mode :ensure nil :mode "\\.tsx\\'")
(use-package lua-ts-mode
  :ensure nil
  :mode "\\.lua\\'"
  :custom (lua-ts-mode-indent-offset 2))
(use-package yaml-ts-mode
  :ensure nil
  :mode ("\\.ya?ml\\'" . yaml-ts-mode)
  :custom
  (yaml-ts-indent-offset 2))

(use-package clojure-ts-mode
  :mode (("\\.clj\\'"  . clojure-ts-mode)
         ("\\.cljc\\'" . clojure-ts-mode)
         ("\\.cljs\\'" . clojure-ts-mode)
         ("\\.edn\\'"  . clojure-ts-mode)))

;;-- Org Mode
(use-package org
  :ensure nil
  :custom
  (org-edit-src-content-indentation 4)
  (org-return-follows-link t)
  :hook
  (org-mode . org-indent-mode))

(use-package toc-org
  :commands toc-org-enable
  :hook (org-mode . toc-org-mode))

(use-package org-superstar
  :after org
  :hook (org-mode . org-superstar-mode))

(use-package org-tempo
  :ensure nil
  :after org)

;;-- Terminal
(use-package eat
  :hook (eshell-load . eat-eshell-mode))

;;-- Magit
(use-package magit
  :defer
  :custom
  (magit-display-buffer-function #'magit-display-buffer-fullframe-status-v1)
  (magit-bury-buffer-function #'magit-restore-window-configuration)
  :config
  (define-key transient-map (kbd "<escape>") 'transient-quit-one)
  (defun my/magit-commit-fullframe ()
    (when (derived-mode-p 'magit-status-mode 'magit-log-mode 'magit-diff-mode)
      (delete-other-windows)))
  (add-hook 'magit-commit-mode-hook #'my/magit-commit-fullframe)
  (magit-add-section-hook 'magit-status-sections-hook
                          'magit-insert-unpushed-to-upstream-or-recent
                          'magit-insert-unpushed-to-pushremote t))

;;-- Ediff
(use-package ediff
  :defer
  :custom
  (ediff-window-setup-function #'ediff-setup-windows-plain)
  (ediff-split-window-function #'split-window-horizontally)
  (ediff-diff-options "-w")
  :config
  (defvar my/ediff-saved-wconf nil)
  (add-hook 'ediff-before-setup-hook
            (lambda ()
              (setq my/ediff-saved-wconf (current-window-configuration))
              (when (bound-and-true-p centaur-tabs-mode)
                (centaur-tabs-mode -1))))
  (dolist (hook '(ediff-quit-hook ediff-suspend-hook))
    (add-hook hook
              (lambda ()
                (when (window-configuration-p my/ediff-saved-wconf)
                  (set-window-configuration my/ediff-saved-wconf))
                (unless (bound-and-true-p centaur-tabs-mode)
                  (centaur-tabs-mode 1)))
              100)))

(use-package diff-hl
  :hook ((dired-mode         . diff-hl-dired-mode-unless-remote)
         (magit-pre-refresh . diff-hl-magit-pre-refresh)
         (magit-post-refresh . diff-hl-magit-post-refresh))
  :config
  (diff-hl-flydiff-mode)
  (unless (display-graphic-p)
    (diff-hl-margin-mode))
  :init (global-diff-hl-mode))

;;-- Corfu
(use-package corfu
  :custom
  (corfu-cycle t)
  (corfu-auto t)
  (corfu-auto-prefix 2)
  (corfu-popupinfo-mode t)
  (corfu-popupinfo-delay 0.5)
  (corfu-separator ?\s)
  (corfu-preview-current nil)
  (completion-ignore-case t)
  (text-mode-ispell-word-completion nil)
  (tab-always-indent t)
  :init
  (global-corfu-mode)
  :config
  ;; evil insert-state TAB/RET shadow corfu-map, so rebind them while the popup is open
  (evil-define-key 'insert corfu-map
    (kbd "TAB") #'corfu-complete
    (kbd "<tab>") #'corfu-complete
    (kbd "RET") #'corfu-insert
    (kbd "<return>") #'corfu-insert))

(use-package nerd-icons-corfu
  :after corfu
  :init (add-to-list 'corfu-margin-formatters #'nerd-icons-corfu-formatter))

;;-- Cape
(use-package cape
  :after corfu
  :init
  ;; later hooks run first
  (add-hook 'completion-at-point-functions #'cape-dabbrev)
  (add-hook 'completion-at-point-functions #'cape-dict)
  (add-hook 'completion-at-point-functions #'cape-file)
  (add-hook 'completion-at-point-functions #'cape-elisp-block)
  (add-hook 'completion-at-point-functions #'cape-keyword))

;;-- Orderless
(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

;;-- Vertico
(use-package vertico
  :init
  (vertico-mode)
  :bind
  (:map vertico-map
        ("C-j" . vertico-next)
        ("C-k" . vertico-previous)))

(savehist-mode)

(use-package marginalia
  :after vertico
  :init
  (marginalia-mode))

(use-package nerd-icons-completion
  :after marginalia
  :config
  (nerd-icons-completion-mode)
  :hook
  (marginalia-mode . nerd-icons-completion-marginalia-setup))


;;-- Consult
(use-package consult
  :hook (completion-list-mode . consult-preview-at-point-mode)
  :init
  (setq register-preview-delay 0.5
        register-preview-function #'consult-register-format)
  (advice-add #'register-preview :override #'consult-register-window)
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref)
  :config
  (autoload 'projectile-project-root "projectile")
  (setq consult-project-function (lambda (_) (projectile-project-root)))

  (define-key minibuffer-local-map (kbd "C-j") 'next-line)
  (define-key minibuffer-local-map (kbd "C-k") 'previous-line)
  (define-key minibuffer-local-filename-completion-map (kbd "C-j") #'next-line)
  (define-key minibuffer-local-filename-completion-map (kbd "C-k") #'previous-line)
  (define-key minibuffer-local-completion-map (kbd "C-j") #'next-line)
  (define-key minibuffer-local-completion-map (kbd "C-k") #'previous-line)
  (define-key completion-list-mode-map (kbd "C-j") #'next-line)
  (define-key completion-list-mode-map (kbd "C-k") #'previous-line))

;;-- Help
(use-package helpful
  :bind
  ("C-h f" . helpful-callable)
  ("C-h v" . helpful-variable)
  ("C-h k" . helpful-key)
  ("C-h x" . helpful-command))

;;-- Which key
(use-package which-key
  :ensure nil
  :init
  (which-key-mode 1)
  :diminish
  :custom
  (which-key-side-window-location 'bottom)
  (which-key-sort-order #'which-key-key-order-alpha)
  (which-key-sort-uppercase-first nil)
  (which-key-add-column-padding 1)
  (which-key-min-display-lines 6)
  (which-key-idle-delay 0.8)
  (which-key-max-description-length 25)
  (which-key-allow-imprecise-window-fit nil)) ;; fixes window slipping out in daemon

;;-- WS Butler
(use-package ws-butler
  :init (ws-butler-global-mode))

;; editorconfig
(use-package editorconfig
  :config
  (editorconfig-mode 1)
  (setq editorconfig-get-properties-function #'editorconfig-core-get-properties-hash)
  (setq editorconfig-trim-whitespaces-mode 'ws-butler-mode)
  (setq editorconfig-lisp-use-default-indent t))

;;-- hl-line
(use-package hl-line
  :ensure nil
  :hook
  ((prog-mode text-mode) . hl-line-mode)
  :config
  (setq hl-line-sticky-flag t)
  (setq global-hl-line-sticky-flag t))

;; optimize
(setq gc-cons-threshold (* 100 1000 1000))
(setq read-process-output-max (* 1024 1024))

(use-package paren-face
  :hook (prog-mode . paren-face-mode))

(use-package rainbow-mode)

(use-package whitespace
  :ensure nil
  :hook
  ((prog-mode text-mode) . whitespace-mode)
  :custom
  (whitespace-style '(face tabs tab-mark trailing))
  (whitespace-display-mappings '((tab-mark 9 [124 9] [92 9]))))

(use-package treemacs
  :defer t
  :init
  (with-eval-after-load 'winum
    (define-key winum-keymap (kbd "M-0") #'treemacs-select-window))
  :config
  (setq treemacs-buffer-name-function            #'treemacs-default-buffer-name
        treemacs-buffer-name-prefix              " *Treemacs-Buffer-"
        treemacs-collapse-dirs                   (if treemacs-python-executable 3 0)
        treemacs-deferred-git-apply-delay        0.5
        treemacs-directory-name-transformer      #'identity
        treemacs-display-in-side-window          t
        treemacs-eldoc-display                   'simple
        treemacs-file-event-delay                2000
        treemacs-file-extension-regex            treemacs-last-period-regex-value
        treemacs-file-follow-delay               0.2
        treemacs-file-name-transformer           #'identity
        treemacs-follow-after-init               t
        treemacs-expand-after-init               t
        treemacs-find-workspace-method           'find-for-file-or-pick-first
        treemacs-git-command-pipe                ""
        treemacs-goto-tag-strategy               'refetch-index
        treemacs-header-scroll-indicators        '(nil . "^^^^^^")
        treemacs-hide-dot-git-directory          t
        treemacs-indentation                     1
        treemacs-indentation-string              (propertize "| " 'face '(:foreground "#666666"))
        treemacs-is-never-other-window           nil
        treemacs-max-git-entries                 5000
        treemacs-missing-project-action          'ask
        treemacs-move-files-by-mouse-dragging    t
        treemacs-move-forward-on-expand          nil
        treemacs-no-png-images                   nil
        treemacs-no-delete-other-windows         t
        treemacs-project-follow-cleanup          t
        treemacs-persist-file                    (expand-file-name ".cache/treemacs-persist" user-emacs-directory)
        treemacs-position                        'left
        treemacs-read-string-input               'from-child-frame
        treemacs-recenter-distance               0.1
        treemacs-recenter-after-file-follow      nil
        treemacs-recenter-after-tag-follow       nil
        treemacs-recenter-after-project-jump     'always
        treemacs-recenter-after-project-expand   'on-distance
        treemacs-litter-directories              '("/node_modules" "/.venv" "/.cask")
        treemacs-project-follow-into-home        nil
        treemacs-show-cursor                     nil
        treemacs-show-hidden-files               t
        treemacs-silent-filewatch                nil
        treemacs-silent-refresh                  nil
        treemacs-sorting                         'alphabetic-asc
        treemacs-select-when-already-in-treemacs 'move-back
        treemacs-space-between-root-nodes        t
        treemacs-tag-follow-cleanup              t
        treemacs-tag-follow-delay                1.5
        treemacs-text-scale                      -0.1
        treemacs-user-mode-line-format           nil
        treemacs-user-header-line-format         nil
        treemacs-wide-toggle-width               70
        treemacs-width                           35
        treemacs-width-increment                 1
        treemacs-width-is-initially-locked       t
        treemacs-workspace-switch-cleanup        nil)

  (treemacs-follow-mode t)
  (treemacs-filewatch-mode t)
  (treemacs-fringe-indicator-mode 'always)
  (treemacs-project-follow-mode t)

  (pcase (cons (not (null (executable-find "git")))
               (not (null treemacs-python-executable)))
    (`(t . t)
     (treemacs-git-mode 'deferred))
    (`(t . _)
     (treemacs-git-mode 'simple)))

  (treemacs-hide-gitignored-files-mode nil))

(add-hook 'treemacs-mode-hook (lambda () (setq-local truncate-lines t)))

(use-package treemacs-evil
  :after (treemacs evil))

(use-package treemacs-projectile
  :after (treemacs projectile)
  :config
  ;; project-follow-mode's idle timer can miss a project switch, so refresh explicitly
  (add-hook 'projectile-after-switch-project-hook
            (lambda ()
              (when (treemacs-get-local-window)
                (treemacs-add-and-display-current-project-exclusively)))))

(use-package treemacs-magit
  :after (treemacs magit))

(use-package markdown-mode)

(use-package eldoc
  :init
  (global-eldoc-mode))

;; show help-echo text (e.g. SLY compiler notes) in the echo area when the cursor idles on it
(setq help-at-pt-display-when-idle t)
(help-at-pt-set-timer)

(use-package transient
  :custom
  (transient-default-level 5)
  (transient-enable-popup-navigation t)
  :config
  (transient-bind-q-to-quit))

(use-package centaur-tabs
  :demand t
  :hook
  (dired-mode . centaur-tabs-local-mode)
  (treemacs-mode . centaur-tabs-local-mode)
  (dashboard-mode . centaur-tabs-local-mode)
  :init
  (setq centaur-tabs-enable-key-bindings t)
  :config
  (setq centaur-tabs-style                "box"
        centaur-tabs-height               27
        centaur-tabs-set-icons            t
        centaur-tabs-icon-type            'nerd-icons
        centaur-tabs-gray-out-icons       'buffer
        centaur-tabs-set-bar              'under
        x-underline-at-descent-line       t
        centaur-tabs-set-modified-marker  t
        centaur-tabs-modified-marker      "•"
        centaur-tabs-label-fixed-length   25
        centaur-tabs-excluded-prefixes '("*" "magit"))
  (centaur-tabs-headline-match)
  (centaur-tabs-mode t))

(use-package yaml-mode
  :mode ("\\.ya?ml\\'" . yaml-mode)
  :hook (yaml-mode . (lambda () (setq tab-width 2))))

(use-package restclient
  :mode ("\\.http\\'" . restclient-mode)
  :config
  (setq restclient-enable-eval t))

(use-package zig-mode
  :hook (zig-mode . eglot-ensure)
  :init
  (setq zig-format-on-save nil)
  (setq zig-indent-offset 2))

(use-package elixir-mode
  :hook (elixir-mode . eglot-ensure))

(use-package fennel-mode
  :mode "\\.fnl\\'"
  :hook (fennel-mode . eglot-ensure)
  :config
  (with-eval-after-load 'eglot
    (add-to-list 'eglot-server-programs '(fennel-mode . ("fennel-ls")))))

(use-package treesit-auto
  :custom
  (treesit-auto-install 'prompt)
  :config
  (global-treesit-auto-mode 1))

(use-package cider
  :hook ((clojure-ts-mode . cider-mode)
         (cider-repl-mode . subword-mode))
  :config
  (setq cider-repl-pop-to-buffer-on-connect t
        cider-show-error-buffer t
        cider-repl-use-pretty-printing t
        cider-repl-history-file "~/.emacs.d/cider-history"))

(use-package rainbow-delimiters
  :hook ((clojure-ts-mode clojure-mode) . rainbow-delimiters-mode))

;; REPLs at the bottom
(add-to-list 'display-buffer-alist
             '("\\*cider-repl"
               (display-buffer-reuse-window
                display-buffer-in-direction)
               (direction . bottom)
               (dedicated . t)
               (reusable-frames . nil)
               (window-height . 0.3)))

(add-to-list 'display-buffer-alist
             '("^\\*cider-\\(test-report\\|inspector\\|macroexpansion\\)"
               (display-buffer-reuse-window
                display-buffer-in-direction)
               (direction . bottom)
               (window-height . 0.25)))

;;-- Common Lisp (SLY + SBCL)
(use-package sly
  :hook
  (lisp-mode . rainbow-delimiters-mode)
  (sly-mrepl-mode . rainbow-delimiters-mode)
  (sly-mrepl-mode . my/sly-mrepl-insert-ret)
  :custom
  (inferior-lisp-program "sbcl")
  :config
  (sly-symbol-completion-mode -1) ;; let corfu complete
  (defun my/sly-mrepl-insert-ret ()
    ;; evil-collection makes RET a plain newline, so read-line input is never sent.
    ;; bound from the mode hook to run after evil-collection
    (evil-define-key 'insert sly-mrepl-mode-map
      (kbd "RET") #'sly-mrepl-return
      (kbd "<return>") #'sly-mrepl-return)
    ;; up/down arrows recall REPL input history, like a shell
    (evil-define-key '(normal insert) sly-mrepl-mode-map
      (kbd "<up>")   #'sly-mrepl-previous-input-or-button
      (kbd "<down>") #'sly-mrepl-next-input-or-button)
    (evil-normalize-keymaps))

  (defun my/sly-goto-definition ()
    "Go to definition via SLY, falling back to a buffer search.
SLY only knows global definitions loaded into the running Lisp, so for
function arguments, let variables, or defvars not compiled yet, jump to
the first earlier occurrence in the current top-level form (like vim's
gd), else to a (def... NAME) form in the buffer."
    (interactive)
    (let ((name (sly-symbol-at-point)))
      (evil-set-jump)
      (if (not name)
          (call-interactively #'sly-edit-definition)
        (condition-case nil
            (sly-edit-definition name)
          (error
           (let* ((case-fold-search t) ;; Lisp symbols are case-insensitive
                  (sym (concat "\\_<" (regexp-quote name) "\\_>"))
                  (start (car (bounds-of-thing-at-point 'symbol)))
                  (top (syntax-ppss-toplevel-pos (syntax-ppss)))
                  (target
                   (or (and top
                            (save-excursion
                              (goto-char top)
                              (and (re-search-forward sym start t)
                                   (match-beginning 0))))
                       (save-excursion
                         (goto-char (point-min))
                         (and (re-search-forward
                               (concat "^(def[^ \t\n]*[ \t\n]+" sym) nil t)
                              (- (match-end 0) (length name)))))))
             (if target
                 (goto-char target)
               (user-error "No definition found for: %s" name))))))))

  (evil-define-key 'normal sly-mode-map
    "K" 'sly-describe-symbol
    "gd" 'my/sly-goto-definition
    "gr" 'sly-who-calls))

(use-package parinfer-rust-mode
  :hook (lisp-mode . my/lisp-parinfer-setup)
  :init
  (setq parinfer-rust-auto-download t)
  (defun my/lisp-parinfer-setup ()
    ;; disable locally first, otherwise parinfer turns electric-pair-mode off globally
    (setq-local indent-tabs-mode nil)
    (electric-pair-local-mode -1)
    (parinfer-rust-mode 1)))

(use-package lisp-extra-font-lock
  :config
  (lisp-extra-font-lock-global-mode 1))

(add-to-list 'display-buffer-alist
             '("\\*sly-mrepl"
               (display-buffer-reuse-window
                display-buffer-in-direction)
               (direction . bottom)
               (window-height . 0.3)))

(use-package evil-multiedit
  :config
  (evil-multiedit-default-keybinds)

  ;; merge a multiedit `c' into one undo step, otherwise `u' only half-reverts
  (defvar-local my/multiedit-undo-start nil)
  (defun my/multiedit-undo-start (&rest _)
    (undo-boundary)
    (setq my/multiedit-undo-start (or buffer-undo-list t))
    (add-hook 'evil-insert-state-exit-hook #'my/multiedit-undo-end nil t))
  (defun my/multiedit-undo-end ()
    ;; `c' briefly leaves insert state to read the motion (operator state)
    ;; and re-enters it, so wait for a real exit
    (unless (memq evil-next-state '(insert operator))
      (remove-hook 'evil-insert-state-exit-hook #'my/multiedit-undo-end t)
      (let ((start my/multiedit-undo-start)
            (tail buffer-undo-list))
        (setq my/multiedit-undo-start nil)
        (while (and (consp tail) (not (eq tail start)))
          (setq tail (cdr tail)))
        ;; only touch the list if the start point is still in it
        (when (and start (listp buffer-undo-list)
                   (eq tail (if (eq start t) nil start)))
          (setq buffer-undo-list (evil-filter-list #'null buffer-undo-list start))
          ;; evil's own pointer may reference a boundary removed above
          (when evil-undo-list-pointer
            (setq evil-undo-list-pointer (or buffer-undo-list t)))
          (undo-boundary)))))
  (advice-add 'evil-multiedit--change :before #'my/multiedit-undo-start)
  (advice-add 'evil-multiedit--change-line :before #'my/multiedit-undo-start))

(use-package valign
  :hook (markdown-mode . valign-mode))

(column-number-mode 1)

(use-package csv-mode
  :mode ("\\.csv\\'"
         "\\.tsv\\'"
         "\\.tabular\\'")
  :hook (csv-mode . my/csv-mode-setup)
  :config
  (setq csv-align-padding 2)
  (setq csv-align-max-width 30)
  (defun my/csv-mode-setup ()
    (csv-align-mode 1)
    (csv-header-line t)
    (csv-field-index-mode 1)
    (toggle-truncate-lines 1)))

(load-file "~/.emacs-local.el")
