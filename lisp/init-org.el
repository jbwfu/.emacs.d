;;; init-org.el --- Org mode configurations.    -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

(use-package org
  :ensure nil
  :defer t
  :init
  (use-package ob-go
    :ensure t
    :defer t)
  :config
  ;; Setup default directory
  (setq org-directory "~/org/")
  (setq org-persist-directory (expand-file-name ".persist/" org-directory))

  ;; Org Mode buffer init behaviors
  (setq  org-hide-drawer-startup t
         org-startup-with-inline-images t)

  (setq org-auto-align-tags nil)
  (setq org-tags-column 0)
  (setq org-hide-emphasis-markers t)

  ;; Use this with "C-<return>"
  (setq org-insert-heading-respect-content t)

  ;; Use this with "C-S-<return>"
  (setq org-treat-insert-todo-heading-as-state-change t)

  ;; Better experiences jumping through headlines
  (setq org-special-ctrl-a/e t)

  ;; Using shift-<arrow-keys> to select text
  (setq org-support-shift-select 'always) ; Everywhere except timestamps

  ;; Org Hyperlinks
  (setq org-return-follows-link t)

  ;; Org Babel
  (let ((langs '((emacs-lisp . t)
                 (shell . t)
                 (python . t))))
    (when (locate-library "ob-go")
      (add-to-list 'langs '(go . t)))
    (org-babel-do-load-languages 'org-babel-load-languages langs))

  (setq org-babel-python-command
        (expand-file-name ".venv/bin/python" org-directory))

  ;; (setq org-confirm-babel-evaluate nil)

  ;; Set `org-src-fontify-natively'
  (setq org-src-fontify-natively t)
  (add-to-list 'org-src-lang-modes (cons "dockerfile" 'dockerfile-ts))
  (add-to-list 'org-src-lang-modes (cons "python" 'python-ts))

  (setq org-src-preserve-indentation t
        org-src-tab-acts-natively t
        org-src-window-setup 'current-window
        org-src-ask-before-returning-to-edit-buffer nil)

  (setq org-edit-src-content-indentation 0
        org-edit-src-persistent-message nil
        org-edit-src-turn-on-auto-save t)

  ;; Prefer lower-case drawers
  (setq org-babel-results-keyword "results"))

;;; Modern Org mode theme
(use-package org-modern
  :ensure t
  :hook (org-mode . org-modern-mode)
  :config
  (setq org-modern-star 'replace)
  ;; (setq org-modern-fold-stars '(("" . "")))
  (let ((stars ""))
    (setq org-modern-replace-stars stars
          org-modern-hide-stars stars))
  ;; (setq org-modern-list '((?- . "•")))
  (setq org-modern-checkbox '((?X  . "\U000F0132") ; nf-md-checkbox_marked, 󰄲 (U+F0132)
                              (?-  . "\U000F0856") ; nf-md-checkbox_intermediate, 󰡖 (U+F0856)
                              (?\s . "\uE640"))) ; nf-seti-checkbox_unchecked,  (U+E640)
  (setq org-modern-timestamp '(" %Y-%m-%d " . " %H:%M "))
  (setq org-modern-block-name
        '(("src"   . ("\uF121" "\uF121")) ; nf-fa-code,  (U+F121)
          ;; nf-fa-quote_left,  (U+F10D)
          ;; nf-fa-quote_right,  (U+F10E)
          ("quote" . ("\uF10D" "\uF10E"))
          ("comment" . ("\uF075" "\uF075"))         ; nf-fa-comment,  (U+F075)
          ("example" . ("\U000F0BC2" "\U000F0BC2")) ; nf-md-script_text, 󰯂 (U+F0BC2)
          (t . t)))
  (setq org-modern-keyword '(("title" . "\uF02D")   ; nf-fa-book,  (U+F02D)
                             ("results" . "\uE795") ; nf-dev-terminal,  (U+E795)
                             (t . t))))

(use-package denote
  :ensure t
  :hook ((dired-mode . denote-dired-mode)
         (org-mode . denote-rename-buffer-mode))
  :config
  (require 'org)
  ;; (setq denote-directory (expand-file-name "notes/" org-directory))
  (setq denote-directory
        (list (expand-file-name "notes/" org-directory)
              (expand-file-name "stages/" org-directory)))
  (setq denote-file-type 'org)

  ;; (setq denote-prompts '(subdirectory title keywords))

  (setq denote-known-keywords '("stages" "silos"))
  (setq denote-infer-keywords t)

  (setq denote-org-store-link-to-heading 'context)

  (setq denote-buffer-name-prefix "[D] ")
  ;; (setq denote-rename-buffer-backlinks-indicator " ↔ ")
  (setq denote-rename-buffer-format "%D%b"))

(use-package denote-journal
  :ensure t
  :bind ("C-c d" . denote-journal-new-or-existing-entry)
  :config
  (setq denote-journal-directory (expand-file-name "stages/" org-directory)
        denote-journal-keyword '("stages") ; Stages are journals
        denote-journal-title-format "%d-%b-%Y"))

(provide 'init-org)
