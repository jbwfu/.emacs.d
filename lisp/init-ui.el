;;; init-ui.el --- Behaviours of GUI frames -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

;; Suppress GUI features
(use-package emacs
  :init
  (setq use-file-dialog nil
        use-dialog-box nil
        inhibit-startup-echo-area-message user-login-name
        inhibit-startup-buffer-menu t
        inhibit-startup-screen t
        inhibit-default-init t
        initial-scratch-message nil))

(use-package hl-line
  :ensure nil
  :init
  (setq global-hl-line-sticky-flag t)
  (global-hl-line-mode 1))

;; Prevent automatic frame resizing for better performance
(setq frame-inhibit-implied-resize 'force)

;;; Modus Themes
(use-package modus-themes
  :ensure t
  :demand t
  :config

  ;; Mapping colors
  (setq modus-themes-common-palette-overrides
        `(
          ;; Make the mode line borderless
          (border-mode-line-active unspecified)
          (border-mode-line-inactive unspecified)

          ;; Set color faces for `display-line-numbers-mode'
          (fg-line-number-active fg-dim)
          (bg-line-number-active bg-hl-line)
          (fg-line-number-inactive "#535353")
          (bg-line-number-inactive unspecified)

          ;; Make links the same color as `fg-main'
          ;; This also affects `button' faces in Modus Themes
          (fg-link unspecified)
          (fg-link-visited unspecified)

          ;; Prose colors
          (prose-todo info)
          (prose-done "#535353")

          ;; Matching parenthesis
          (fg-paren-match green)
          (bg-paren-match unspecified)

          ;; Make code blocks more minimal
          (bg-prose-block-contents  unspecified)
          (bg-prose-block-delimiter unspecified)
          (fg-prose-block-delimiter fg-dim)

          ;; Apply the presets
          ,@modus-themes-preset-overrides-faint))

  ;; Load the theme of your choice.
  (modus-themes-load-theme 'modus-vivendi)
  :custom-face
  (region ((t (:extend nil)))))

;;; Parentheses
(use-package paren
  :ensure nil
  :hook (after-init . show-paren-mode)
  :config
  (custom-set-faces
   '(show-paren-match ((t (:inherit bold))))))

;; Dim parenthesis for s-expressions
;; Set face `parenthesis' by modus-themes
(use-package paren-face
  :ensure t
  :hook (after-init . global-paren-face-mode))

;; Hightlight parentheses dynamically surrounding point
(use-package highlight-parentheses
  :ensure t
  :diminish
  :hook (after-init . global-highlight-parentheses-mode))

;;; Add paddings
(use-package spacious-padding
  :ensure t
  :hook after-init)

;;; Font settings

(defun sny/setup-fonts-and-faces ()
  "Set up fonts and faces."
  (progn
    (set-face-attribute 'default nil :family "Tempestypes" :height 120)
    (set-face-attribute 'fill-column-indicator nil :height 0.1 :weight 'thin)
    ;; No need for italic fonts
    ;; (set-face-italic 'italic nil)
    ;; Set up font for non-ascii fontset
    (set-fontset-font t 'han (font-spec :family "Noto Serif CJK SC"))
    ;; (set-fontset-font t 'kana (font-spec :family "Noto Serif CJK JP"))
    (set-fontset-font t 'emoji (font-spec :family "Apple Color Emoji"))
    (set-fontset-font t 'ucs   (font-spec :family "Symbols Nerd Font Mono") nil 'prepend))
  (remove-hook 'server-after-make-frame-hook #'sny/setup-fonts-and-faces))

;; Set up fonts and faces for all frames.
(if (display-graphic-p)
    (sny/setup-fonts-and-faces)
  (add-hook 'server-after-make-frame-hook #'sny/setup-fonts-and-faces))

;; Typographic ligatures
(use-package ligature
  :ensure t
  :hook (after-init . global-ligature-mode)
  :config (let* ((ligs '("<---" "<--"  "<<-" "<-" "->" "-->" "--->" "<->" "<-->" "<--->"
                         "<---->" "<!--"
                         "<==" "<===" "<=" "=>" "==>" "===>" ">=" "<=>" "<==>" "<===>"
                         "<====>" "<!---"
                         "::" ":::" "==" "!=" "===" "!=="
                         ":=" ":-" ":+" "<*" "<*>" "*>" "<|" "<|>" "|>" "+:" "-:" "=:"
                         "<******>" "++" "+++"))
                 (ligs-dict (append '("__" "--") ligs))
                 (ligs-text (append '("__")      ligs)))
            (ligature-set-ligatures 'prog-mode ligs-dict)
            (ligature-set-ligatures 'text-mode ligs-text)))

(provide 'init-ui)

;;; init-ui.el ends here
