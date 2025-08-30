;;; init-org.el --- Org mode configurations.    -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

(use-package org
  :ensure nil
  :defer t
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
  (setq org-return-follows-link t))

(provide 'init-org)
