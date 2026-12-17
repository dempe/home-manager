(setq use-package-compute-statistics 1)       ; Generate a report of load times with M-x use-package-report

(use-package emacs
  :config
  (set-face-attribute 'default        nil :height 150  :weight 'regular :font "JetBrains Mono")
  (set-face-attribute 'fixed-pitch    nil :height 150  :weight 'regular :font "JetBrains Mono")
  (set-face-attribute 'variable-pitch nil :height 150  :weight 'regular :font "Gill Sans")
  (electric-pair-mode 1)  ; Automatically insert matching paren, bracket, etc. https://www.emacswiki.org/emacs/ElectricPair
  (show-paren-mode 1)
  (setq electric-indent-mode t)
  (setq-default indent-tabs-mode nil)
  (setq tab-width 2)
  (setq blink-matching-paren t) ; Seems to do nothing :)
  (setq show-paren-highlight-openparen t) ; Seems to do nothing! :)
  (setq show-paren-style 'expression)
  (setq ispell-program-name "aspell")
  (add-hook 'org-mode-hook 'flyspell-mode)
  (setq initial-scratch-message "")
  (setq truncate-lines nil)                      ; Turn on word wrap
  (setq inhibit-startup-screen t)
  (setq tool-bar-mode nil)
  (setq menu-bar-mode nil)
  (setq blink-cursor-mode t)
  (setq make-backup-files nil)
  (recentf-mode 1)
  (setq recentf-max-menu-items 25)
  (setq recentf-max-saved-items 25)
  ;; (find-file "~/Documents/org/todo.org") ; Start with this file open
  ;; (setq inhibit-startup-buffer-menu t)
  ;; (setq initial-buffer-choice "~/Documents/org/todo.org")
  (menu-bar-mode -1)

  (setq auto-save-visited-file-name t)  ; Make auto-save save to same file

  (put 'narrow-to-region 'disabled nil)
  (add-to-list 'default-frame-alist '(background-color . "#000000")))
  ; (scroll-bar-mode -1))                              ; Hide scrollbars

(use-package all-the-icons
  :after doom-themes)

(use-package auto-indent-mode
  :defer t)

(use-package avy
  :config
  (setq
   avy-keys (number-sequence ?a ?z)           ; Any lower-case letter a-z.
   avy-background t))                         ; Grey-out background when searching

(use-package bind-key
  :defer t)

(use-package clipetty
  :hook (after-init . global-clipetty-mode))

(use-package company
  :defer t
  :config
  (global-company-mode 1))

(use-package dash
  :defer t)

(use-package diminish
  :config
  (diminish 'eldoc-mode))

(use-package doom-modeline
:after doom-themes
:init (doom-modeline-mode 1))

;; [[https://github.com/hlissner/emacs-doom-themes][repo]]
;; [[https://github.com/hlissner/emacs-doom-themes/tree/screenshots][screenshots]]
(use-package doom-themes
  :config
  ;; Global settings (defaults)
  (setq doom-themes-enable-bold t    ; if nil, *bold* is universally disabled
        doom-themes-enable-italic t) ; if nil, /italics/ is universally disabled
  (load-theme 'doom-vibrant t)
  (unless (display-graphic-p)
    (set-face-background 'default "unspecified-bg")
    (set-face-background 'fringe "unspecified-bg"))

  ;; Enable flashing mode-line on errors
  (doom-themes-visual-bell-config)
  ;; Enable custom neotree theme (all-the-icons must be installed!)
  (doom-themes-neotree-config)
  ;; or for treemacs users
  (setq doom-themes-treemacs-theme "doom-atom") ; use "doom-colors" for less minimal icon theme
  (doom-themes-treemacs-config)
  ;; Corrects (and improves) org-mode's native fontification.
  (doom-themes-org-config))

(use-package evil
  :init
  (setq evil-want-C-i-jump nil)
  :config
  (evil-mode 1)

  (add-to-list 'evil-emacs-state-modes 'git-rebase-mode)
  (add-to-list 'evil-emacs-state-modes 'term-mode)

  (setq evil-search-wrap t
        evil-regexp-search t)
  (setq evil-want-C-u-scroll t)
  (setq-default tab-width 2))

(use-package evil-terminal-cursor-changer
  :after evil
  :unless (display-graphic-p)
  :config
  (evil-terminal-cursor-changer-activate)
  ;; Optional: customize per-state shapes. Defaults are sensible:
  ;;   normal/visual = box, insert = bar, replace = hbar
  (setq evil-motion-state-cursor 'box
        evil-normal-state-cursor 'box
        evil-visual-state-cursor 'box
        evil-insert-state-cursor 'bar
        evil-replace-state-cursor 'hbar))


(use-package evil-commentary
  :after evil
  :diminish
  :config
  (evil-commentary-mode))

(use-package evil-rsi
  :after evil
  :diminish
  :config
  (evil-rsi-mode))

(use-package evil-surround
  :after evil
  :config
  (global-evil-surround-mode 1))


(use-package helm
  :demand t
  :diminish
  :init
  (setq
   helm-always-two-windows               t
   helm-recentf-fuzzy-match              t
   helm-locate-fuzzy-match               nil ; locate fuzzy is worthless
   helm-M-x-fuzzy-match                  t
   helm-buffers-fuzzy-matching           t
   helm-semantic-fuzzy-match             t
   helm-apropos-fuzzy-match              t
   helm-imenu-fuzzy-match                t
   helm-lisp-fuzzy-completion            t
   helm-completion-in-region-fuzzy-match t
   helm-move-to-line-cycle-in-source     t ; move to end or beginning of source when reaching top or bottom of source.
   helm-ff-search-library-in-sexp        t ; search for library in `require' and `declare-function' sexp.
   helm-scroll-amount                    8 ; scroll 8 lines other window using M-<next>/M-<prior>
   helm-ff-file-name-history-use-recentf t
   helm-echo-input-in-header-line        t
   helm-split-window-default-side        'left)
  ;; (when (executable-find "ack-grep")
  ;; (setq helm-grep-default-command "ack-grep -Hn --no-group --no-color %e %p %f"
  ;;       helm-grep-default-recurse-command "ack-grep -H --no-group --no-color %e %p %f"))
  (helm-mode 1)

  :config
  ;; Adding these functions here until they become available in the main source in version 3.6.1
  (defun helm-toggle-visible-mark-forward ()
    (interactive)
    (helm-toggle-visible-mark 1))

  (defun helm-toggle-visible-mark-backward ()
    (interactive)
    (helm-toggle-visible-mark -1))

  (add-to-list 'helm-completing-read-handlers-alist '(org-capture . aj/org-completing-read-tags))
  (add-to-list 'helm-completing-read-handlers-alist '(org-set-tags . aj/org-completing-read-tags))

  (defun aj/org-completing-read-tags (prompt coll pred req initial hist def inh)
    (if (not (string= "Tags: " prompt))
        ;; Not a tags prompt.  Use normal completion by calling
        ;; `org-icompleting-read' again without this function in
        ;; `helm-completing-read-handlers-alist'
        (let ((helm-completing-read-handlers-alist (rassq-delete-all
                                                    'aj/org-completing-read-tags
                                                    helm-completing-read-handlers-alist)))
          (org-icompleting-read prompt coll pred req initial hist def inh))
      ;; Tags prompt
      (let* ((initial (and (stringp initial)
                           (not (string= initial ""))
                           initial))
             (curr (when initial
                     (org-split-string initial ":")))
             (table (org-uniquify
                     (mapcar 'car org-last-tags-completion-table)))
             (table (if curr
                        ;; Remove current tags from list
                        (cl-delete-if (lambda (x)
                                        (member x curr))
                                      table)
                      table))
             (prompt (if initial
                         (concat "Tags " initial)
                       prompt)))
        (concat initial (mapconcat 'identity
                                   (nreverse (aj/helm-completing-read-multiple
                                              prompt table pred nil nil hist def
                                              t "Org tags" "*Helm org tags*" ":"))
                                   ":")))))

  (defun aj/helm-completing-read-multiple (prompt choices
                                                  &optional predicate require-match initial-input hist def
                                                  inherit-input-method name buffer sentinel)
    "Read multiple items with `helm-completing-read-default-1'. Reading stops
  when the user enters SENTINEL. By default, SENTINEL is
  \"*done*\". SENTINEL is disambiguated with clashing completions
  by appending _ to SENTINEL until it becomes unique. So if there
  are multiple values that look like SENTINEL, the one with the
  most _ at the end is the actual sentinel value. See
  documentation for `ido-completing-read' for details on the
  other parameters."
    (let ((sentinel (or sentinel "*done*"))
          this-choice res done-reading)
      ;; Uniquify the SENTINEL value
      (while (cl-find sentinel choices)
        (setq sentinel (concat sentinel "_")))
      (setq choices (cons sentinel choices))
      ;; Read choices
      (while (not done-reading)
        (setq this-choice (helm-completing-read-default-1 prompt choices
                                                          predicate require-match initial-input hist def
                                                          inherit-input-method name buffer nil t))
        (if (equal this-choice sentinel)
            (setq done-reading t)
          (setq res (cons this-choice res))
          (setq prompt (concat prompt this-choice ":"))))
      res)))

(use-package helm-org-rifle
  :defer t)

(use-package helpful
  :bind
  ([remap describe-function] . helpful-function)
  ([remap describe-key] . helpful-key)
  ([remap describe-variable] . helpful-variable))

(use-package org
  :demand t
  :config

  ;; Make bullets purtty
  (font-lock-add-keywords 'org-mode
                          '(("^ *\\([-]\\) "
                             (0 (prog1 () (compose-region (match-beginning 1) (match-end 1) "•"))))))

  (setq org-cycle-hide-drawers nil)  ; Show the drawers when TAB cycling headlines. EDIT: this actually performs no observable behavior (classic emacs). I guess I'll leave it here in case someday it decides to perform its intended function. Emacs.
  (setq org-latex-create-formula-image-program 'dvipng)
  (setq org-format-latex-options (plist-put org-format-latex-options :scale 2.0))

  (setq org-adapt-indentation nil)
  (setq org-tags-column 0)  ; Don't align tags-just put them directly after the headline
  (setq org-agenda-tags-column 0)

  (setq org-todo-repeat-to-state "TODO")  ; Automagically reset state to TODO when a repeating task is marked DONE

  (setq org-agenda-files
    '("~/workspace/org/todo.org"
      "~/workspace/org/habits.org"))

  (setq org-habit-graph-column 60)        ;; Show graph aligned at column 60
  (setq org-habit-preceding-days 21)      ;; Show last 21 days
  (setq org-habit-following-days 7)       ;; Show next 7 days
  (setq org-habit-show-habits-only-for-today nil) ;; Show habits even if not scheduled today

  (setq org-agenda-window-setup 'only-window) ;; focus the agenda buffer
  (setq org-agenda-start-with-log-mode t)
  (setq org-archive-location "~/workspace/org/archive.org::datetree/")

  ;; Ensure that every new org entry gets an ID
  (require 'org-id)
  (add-hook 'org-capture-prepare-finalize-hook 'org-id-get-create)
  (add-hook 'org-insert-heading-hook 'org-id-get-create)
  (setq org-enforce-todo-dependencies t)

  (setq org-capture-templates
        '(("t"
           "To-Do" entry (file+headline "~/Documents/org/todo.org" "UNTRIAGED")
           "* TODO %?" :prepend t)))
  (setq org-confirm-babel-evaluate nil) ; Turn off confirmation for code block execution
  ;; (setq org-ellipsis " ⤵") ; Change character used for ellipsis
  (setq org-footnote-section "References")
  (setq org-hide-emphasis-markers nil)
  (setq org-hide-leading-stars nil)
  (setq org-id-link-to-org-use-id t)
  (setq org-indent-mode-turns-on-hiding-stars nil)
  (setq org-indent-mode-turns-off-org-adapt-indentation t)
  (setq org-log-done 'time)
  (setq org-log-into-drawer t)
  (setq org-refile-use-outline-path 'file)
  (setq org-refile-targets
        '((nil :maxlevel . 1)
          (org-agenda-files :maxlevel . 1)))
  (setq org-startup-indented t)
  (setq org-startup-truncated nil)               ; org-mode does not obey general word wrap setting
  (setq org-startup-folded t)
  (setq org-todo-keyword-faces
        '(("TODO" . org-todo)
          ("STARTED" . org-done)
          ("BLOCKED" . org-warning)
          ("CANCELED" . org-meta-line)
          ("DONE" . org-done)))
  (setq org-yank-adjusted-subtrees t) ; Non-nil means when yanking subtrees, adjust the level.


  (set-face-attribute 'org-document-title nil :height 250 :foreground "#ff0000" :inherit 'fixed-pitch :weight 'bold :family "JetBrains Mono")
  (set-face-attribute 'org-level-1 nil        :height 225 :foreground "#ffaa00" :inherit 'fixed-pitch :weight 'bold :family "JetBrains Mono")
  (set-face-attribute 'org-level-2 nil        :height 200 :foreground "#ffff00" :inherit 'fixed-pitch :weight 'bold :family "JetBrains Mono")
  (set-face-attribute 'org-level-3 nil        :height 200 :foreground "#00ff00" :inherit 'fixed-pitch :weight 'bold :family "JetBrains Mono")
  (set-face-attribute 'org-level-4 nil        :height 200 :foreground "#0000ff" :inherit 'fixed-pitch :weight 'bold :family "JetBrains Mono")
  (set-face-attribute 'org-level-5 nil        :height 200 :foreground "#5500ff" :inherit 'fixed-pitch :weight 'bold :family "JetBrains Mono")
  (set-face-attribute 'org-level-6 nil        :height 200 :foreground "#aa00ff" :inherit 'fixed-pitch :weight 'bold :family "JetBrains Mono")

  ;; Keeping both sets so I can switch when I want.
  (set-face-attribute 'org-document-title nil :height 250 :inherit 'fixed-pitch :weight 'bold    :family "JetBrains Mono")
  (set-face-attribute 'org-level-1 nil :height 225       :foreground "#ffffff"  :inherit 'fixed-pitch :weight 'bold :family "JetBrains Mono")
  (set-face-attribute 'org-level-2 nil :height 200       :foreground "#dddddd"  :inherit 'fixed-pitch :weight 'bold :family "JetBrains Mono")
  (set-face-attribute 'org-level-3 nil :height 200       :foreground "#bbbbbb"  :inherit 'fixed-pitch :weight 'bold :family "JetBrains Mono")
  (set-face-attribute 'org-level-4 nil :height 200       :foreground "#999999"  :inherit 'fixed-pitch :weight 'bold :family "JetBrains Mono")
  (set-face-attribute 'org-level-5 nil :height 200       :foreground "#777777"  :inherit 'fixed-pitch :weight 'bold :family "JetBrains Mono")
  (set-face-attribute 'org-level-6 nil :height 200       :foreground "#555555"  :inherit 'fixed-pitch :weight 'bold :family "JetBrains Mono")

  (set-face-attribute 'default      nil :foreground "#aaffaa" :height 180 :inherit 'fixed-pitch :weight 'thin :family "JetBrains Mono")
  (set-face-attribute 'org-default  nil                       :height 180 :inherit 'fixed-pitch :weight 'regular :family "JetBrains Mono")
  (set-face-attribute 'org-footnote nil :foreground "#7e7e87" :height 150 :inherit 'fixed-pitch :weight 'regular :family "JetBrains Mono")
  (set-face-attribute 'org-done     nil :foreground "#7bc275" :strike-through nil)
  (set-face-attribute 'org-todo     nil :foreground "#ff665c" :background nil)
  (set-face-attribute 'org-priority nil :foreground "#000000" :background "#ff0000" :height 180)
  (set-face-attribute 'org-tag      nil :foreground "#00bb44" :background nil :height 200 )
  (set-face-attribute 'org-code     nil :foreground "#aaaaaa" :background nil)
  ;; (set-face-attribute 'org-link     nil  :foreground "#7bc275" :background nil :slant 'italic)
  (set-face-attribute 'org-block    nil :background "#1a1a1a" :height 180 :inherit 'fixed-pitch :weight 'regular :family "JetBrains Mono")
  (set-face-attribute 'org-priority nil :background "#000000" :foreground "#00ffff" :height 200 :inherit 'fixed-pitch :weight 'bold :family "JetBrains Mono"))

(use-package rainbow-delimiters
  :defer t
  :config
  (set-face-attribute 'show-paren-match nil :inherit 'default :foreground "#aaaaaa" :family "JetBrains Mono")
  (custom-set-faces
   '(rainbow-delimiters-depth-1-face ((t (:inherit rainbow-delimiters-base-face :background "#111111" :foreground "#ff0000"))))
   '(rainbow-delimiters-depth-2-face ((t (:inherit rainbow-delimiters-base-face :background "#111111" :foreground "#ffaa00"))))
   '(rainbow-delimiters-depth-3-face ((t (:inherit rainbow-delimiters-base-face :background nil       :foreground "#ffff00"))))
   '(rainbow-delimiters-depth-4-face ((t (:inherit rainbow-delimiters-base-face :background nil       :foreground "#aaff00"))))
   '(rainbow-delimiters-depth-5-face ((t (:inherit rainbow-delimiters-base-face :background "#111111" :foreground "#00ff00"))))
   '(rainbow-delimiters-depth-6-face ((t (:inherit rainbow-delimiters-base-face :background "#111111" :foreground "#00aaff"))))
   '(rainbow-delimiters-depth-7-face ((t (:inherit rainbow-delimiters-base-face :background "#111111" :foreground "#0000ff"))))
   '(rainbow-delimiters-depth-8-face ((t (:inherit rainbow-delimiters-base-face :background nil       :foreground "#aa00ff"))))
   '(rainbow-delimiters-depth-9-face ((t (:inherit rainbow-delimiters-base-face :background nil       :foreground "#ff00ff")))))
  :hook
  (prog-mode . rainbow-delimiters-mode))

(use-package rainbow-mode
  :defer t)

(use-package which-key
  :diminish
  :config
  (which-key-setup-side-window-right-bottom)  ; Open on side if space, bottom otherwise.
  (setq which-key-allow-evil-operators t)
  (setq which-key-show-docstrings t)
  (setq which-key-show-remaining-keys t)
  (setq which-key-idle-delay 0)
  (setq which-key-show-remaining-keys t)
  (setq which-key-compute-remaps t)
  (which-key-mode))

(defun org-git-backup ()
  (interactive)
  (let ((default-directory (expand-file-name "~/workspace/org")))
    (shell-command "git add . && git commit -am 'org update' && git push")))

(defun enable-org-git-backup-on-save ()
  (when (and buffer-file-name
             (member (file-name-nondirectory buffer-file-name)
                     '("archive.org" "habits.org" "todo.org")))
    (add-hook 'after-save-hook #'org-git-backup nil t)))

(add-hook 'org-mode-hook #'enable-org-git-backup-on-save)

(eval-after-load "evil-maps"
  (define-key evil-motion-state-map "\C-b" nil))
(eval-after-load "evil-maps"
  (define-key evil-motion-state-map "\C-f" nil))
(eval-after-load "evil-maps"
  (define-key evil-motion-state-map "\C-y" nil))

(global-unset-key (kbd "C-j"))
(global-unset-key (kbd "C-t")) ;; This fucks with every word that contains "'t"
(global-unset-key (kbd "C-]"))
(global-unset-key (kbd "C-["))

(defvar my-leader-map (make-sparse-keymap))

(define-key evil-normal-state-map (kbd "SPC") my-leader-map) ;; set leader to SPC
(define-key evil-normal-state-map (kbd "<tab>") #'org-cycle)
(define-key evil-normal-state-map "M" 'evil-execute-macro) ;; Go to middle of screen is not useful.  Bind it to something useful -- macro execution

(define-key helm-map (kbd "C-a")         #'helm-select-action)
(define-key helm-map (kbd "C-d")         #'helm-next-page)
(define-key helm-map (kbd "C-u")         #'helm-previous-page)
(define-key helm-map (kbd "C-n")         #'helm-next-line)
(define-key helm-map (kbd "C-p")         #'helm-previous-line)
(define-key helm-map (kbd "<C-tab>")     #'helm-toggle-visible-mark-forward)
(define-key helm-map (kbd "<C-S-tab>")   #'helm-toggle-visible-mark-backward)

(global-set-key (kbd "C-u") 'evil-scroll-page-up)

(define-key my-leader-map "a" 'avy-goto-char-2)
(define-key my-leader-map "b" 'helm-buffers-list)
(define-key my-leader-map "c" 'org-capture)
(define-key my-leader-map "f" 'helm-find-files)
(define-key my-leader-map "g" 'helm-grep)
(define-key my-leader-map "jf" 'evil-window-vnew)
(define-key my-leader-map "jh" 'evil-window-left)
(define-key my-leader-map "jj" 'evil-window-down)
(define-key my-leader-map "jk" 'evil-window-up)
(define-key my-leader-map "jl" 'evil-window-right)
(define-key my-leader-map "jn" 'next-buffer)
(define-key my-leader-map "jp" 'previous-buffer)
(define-key my-leader-map "jr" (lambda () (interactive) (evil-window-rotate-downwards)))
(define-key my-leader-map "jc" 'evil-window-new)
(define-key my-leader-map "k" 'helm-show-kill-ring)
(define-key my-leader-map "m" 'helm-M-x)
(define-key my-leader-map "s" 'helm-org-rifle-current-buffer)
(define-key my-leader-map "S" 'helm-org-rifle)
(define-key my-leader-map "r" 'helm-recentf)
(define-key my-leader-map "w" 'save-buffer)
(define-key my-leader-map "x" (lambda () (interactive) (kill-buffer) (delete-window)))
(define-key my-leader-map "oa" 'org-archive-subtree-default)
(define-key my-leader-map "oih" 'org-insert-todo-heading-respect-content)
(define-key my-leader-map "ois" 'org-insert-structure-template)
(define-key my-leader-map "osp" 'org-set-property)
