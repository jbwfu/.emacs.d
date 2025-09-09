;;; init-org.el --- Org mode configurations.    -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:


;;; Org-mode

;;;; ob-go for Golang
(use-package ob-go
  :ensure t
  :defer t)

(use-package org
  :ensure nil
  :bind ("C-c c" . org-capture)
  :init
  (setq org-directory "~/org/")
  (setq org-persist-directory (expand-file-name ".persist/" org-directory))
  :config

;;;; general settings
  (setq org-special-ctrl-a/e t)
  (setq org-support-shift-select 'always) ; Everywhere except timestamps
  (setq org-hide-emphasis-markers t)
  (setq org-return-follows-link t)
  (setq org-insert-heading-respect-content t)            ; Use this with "C-<return>"
  (setq org-treat-insert-todo-heading-as-state-change t) ; Use this with "C-S-<return>"

  ;; Org Mode buffer init behaviors
  (setq  org-hide-drawer-startup t
         org-startup-with-inline-images t)

;;;; tags
  (setq org-auto-align-tags nil)
  (setq org-tags-column 0)

;;;; todo
  (setq org-todo-keywords
        '((sequence "TODO(t)" "|" "CANCELLED(c@)" "DONE(d!)")))

;;;; log
  (setq org-log-done 'time
        org-log-into-drawer t
        org-log-redeadline 'time
        org-log-reschedule 'time)

;;;; capture
  (defun sny/org-capture-journal-navigate-to-headline (headline)
    "Silently prepare capture target in today's journal under HEADLINE."
    (let* ((file (denote-journal-path-to-new-or-existing-entry))
           (buffer (org-capture-target-buffer file)))
      (set-buffer buffer)
      (widen)
      (goto-char (point-min))
      (if (re-search-forward (format org-complex-heading-regexp-format
                                     (regexp-quote headline))
                             nil t)
          (progn
            (org-end-of-subtree t t)
            (unless (bolp) (insert "\n")))
        (goto-char (point-max))
        (unless (bolp) (insert "\n"))
        (insert "* " headline "\n")
        (forward-line -1))))

  (defun sny/org-capture-journal-tasks-target ()
    "Navigate to the 'Tasks' headline in today's journal for capture."
    (sny/org-capture-journal-navigate-to-headline "Tasks"))

  (defun sny/org-capture-journal-inspirations-target ()
    "Navigate to the 'Inspirations' headline in today's journal for capture."
    (sny/org-capture-journal-navigate-to-headline "Inspirations"))

  (setq org-capture-templates
        `(("u" "Unprocessed" entry
           (file+headline "inbox.org" "Unprocessed")
           ,(concat "* %^{Title}\n"
                    ":PROPERTIES:\n"
                    ":CAPTURED: %U\n"
                    ":END:\n\n"
                    "%a\n%i%?")
           :empty-lines-before 1
           :empty-lines-after 1)
          ("w" "Wishlist" entry
           (file+olp "inbox.org" "All tasks" "Wishlist")
           ,(concat "* %^{Title} %^g\n"
                    ":PROPERTIES:\n"
                    ":CAPTURED: %U\n"
                    ":END:\n\n"
                    "%a\n%?")
           :empty-lines-before 1
           :empty-lines-after 1)
          ("t" "Task to do" entry
           (file+headline "inbox.org" "All tasks")
           ,(concat "* TODO %^{Title} %^g\n"
                    ":PROPERTIES:\n"
                    ":CAPTURED: %U\n"
                    ":END:\n\n"
                    "%a\n%?")
           :empty-lines-before 1
           :empty-lines-after 1)
          ;; Define a group for journal entries with prefix "j"
          ("j" "Capture to Denote Journal")
          ("jt" "Task" entry
           (function sny/org-capture-journal-tasks-target)
           ,(concat "* TODO %^{Title} %^g\n"
                    ":PROPERTIES:\n"
                    ":CAPTURED: %U\n"
                    ":CATEGORY: Journal\n"
                    ":END:\n\n"
                    "%i%a%?")
           :empty-lines-before 1
           :empty-lines-after 1)
          ("ji" "Inspiration" entry
           (function sny/org-capture-journal-inspirations-target)
           ,(concat "* %^{Title} %^g\n"
                    ":PROPERTIES:\n"
                    ":CAPTURED: %U\n"
                    ":END:\n\n"
                    "%i%a%?")
           :empty-lines-before 1
           :empty-lines-after 1)))

;;;; refile
  (setq org-refile-targets
        '(( "tasks.org" :maxlevel . 2)
          (org-agenda-files :maxlevel . 2)))

  (setq org-refile-use-outline-path t)
  (setq org-outline-path-complete-in-steps nil)
  (setq org-refile-allow-creating-parent-nodes 'confirm-after-completion)

;;;; code blocks
  (setq org-confirm-babel-evaluate nil)
  (setq org-src-fontify-natively t)
  (setq org-src-preserve-indentation t
        org-src-tab-acts-natively t
        org-src-window-setup 'current-window)
  (setq org-edit-src-content-indentation 0
        org-edit-src-persistent-message nil
        org-edit-src-turn-on-auto-save t)

  ;; Add language identifiers for fontification.
  (add-to-list 'org-src-lang-modes (cons "dockerfile" 'dockerfile-ts))
  (add-to-list 'org-src-lang-modes (cons "python" 'python-ts))

  ;; Load languages.
  (org-babel-do-load-languages
   'org-babel-load-languages
   (seq-filter
    (lambda (pair)
      (locate-library (concat "ob-" (symbol-name (car pair)))))
    '((emacs-lisp . t)
      (python . t)
      (shell . t)
      (go . t))))

  (setq org-babel-python-command
        (expand-file-name ".venv/bin/python" org-directory)))

;;; Org Agenda
(use-package org-agenda
  :ensure nil
  :bind (("C-c a" . org-agenda))
  :config
  (setq org-agenda-files
        (list (expand-file-name "inbox.org" org-directory)
              (expand-file-name "tasks.org" org-directory)
              (expand-file-name "stages/" org-directory)))

;;;; Basic agenda setup
  (setq org-agenda-start-on-weekday 1)
  (setq org-agenda-span 7)
  (setq org-agenda-window-setup 'current-window)
  (setq org-deadline-warning-days 7)
  (setq org-agenda-dim-blocked-tasks t)

;;;; Custom Agenda Commands
  (setq org-agenda-custom-commands
        '(("d" "Dashboard"
           ((agenda "" ((org-agenda-span 1)
                        (org-agenda-overriding-header "Today's Focus & Deadlines")))
            (alltodo "" ((org-agenda-overriding-header "All Open Tasks (Undated)")
                         (org-agenda-skip-function
                          '(org-agenda-skip-entry-if 'scheduled 'deadline))))))
          ("i" "Inbox Review"
           ((alltodo ""
                     ((org-agenda-overriding-header "Review and Process Inbox")
                      (org-agenda-files (list (expand-file-name "inbox.org" org-directory)))))))))

  (defun sny/org-agenda-close-unmodified-buffers ()
    "Close unmodified Org buffers that were opened for the last agenda view."
    (dolist (buf org-agenda-new-buffers)
      (when (and (buffer-live-p buf)
                 (not (buffer-modified-p buf)))
        (kill-buffer buf)))
    (setq org-agenda-new-buffers nil))
  (advice-add 'org-agenda-quit :after #'sny/org-agenda-close-unmodified-buffers)
  (advice-add 'org-agenda-Quit :after #'sny/org-agenda-close-unmodified-buffers))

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

;;;; Denote
(use-package denote
  :ensure t
  :hook ((dired-mode . denote-dired-mode)
         (org-mode . denote-rename-buffer-mode))
  :init
  ;; (setq denote-directory (expand-file-name "notes/" org-directory))
  (setq denote-directory
        (list (expand-file-name "notes/" org-directory)
              (expand-file-name "stages/" org-directory)))
  :config
  (require 'org)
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
  :init
  (setq denote-journal-directory (expand-file-name "stages/" org-directory))
  :config
  (setq denote-journal-keyword '("stages") ; Stages are journals
        denote-journal-title-format "%d-%b-%Y"))

(provide 'init-org)
