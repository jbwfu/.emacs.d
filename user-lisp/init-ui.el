;;; init-ui.el --- Behaviours of GUI frames -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

(eval-when-compile
  (require 'modus-themes nil t))

(use-package emacs
  :ensure nil
  :init
  (setq use-file-dialog nil)
  (setq use-dialog-box nil)
  (setq inhibit-startup-echo-area-message user-login-name)
  (setq inhibit-startup-buffer-menu t)
  (setq inhibit-startup-screen t)
  (setq inhibit-default-init t)
  (setq initial-scratch-message nil))

(use-package hl-line
  :ensure nil
  :hook (after-init . global-hl-line-mode)
  :init
  (setq global-hl-line-sticky-flag t))

(defun x/customize-region-face (&rest _)
  "Keep original syntax foreground color and extend selection background."
  (when (facep 'region)
    (set-face-attribute 'region nil
                        :extend t
                        :foreground 'unspecified)))
(add-hook 'enable-theme-functions #'x/customize-region-face)

(use-package modus-themes
  :ensure t
  :demand t
  :config
  ;; (setq modus-themes-common-palette-overrides
  ;;       `((border-mode-line-active unspecified)
  ;;         (border-mode-line-inactive unspecified)
  ;;         (fg-line-number-active fg-dim)
  ;;         (bg-line-number-active bg-hl-line)
  ;;         (fg-line-number-inactive "#535353")
  ;;         (bg-line-number-inactive unspecified)
  ;;         (fg-link unspecified)
  ;;         (fg-link-visited unspecified)
  ;;         (prose-todo info)
  ;;         (prose-done "#535353")
  ;;         (fg-paren-match green)
  ;;         (bg-paren-match unspecified)
  ;;         (bg-prose-block-contents  unspecified)
  ;;         (bg-prose-block-delimiter unspecified)
  ;;         (fg-prose-block-delimiter fg-dim)
  ;;         ;; (fg-region unspecified)
  ;;         ,@modus-themes-preset-overrides-faint))
  (load-theme 'modus-vivendi t))

(use-package paren
  :ensure nil
  :hook (after-init . show-paren-mode)
  :config
  (custom-set-faces
   '(show-paren-match ((t (:inherit bold))))))

(use-package paren-face
  :ensure t
  :hook (after-init . global-paren-face-mode))

;; Hightlight parentheses dynamically surrounding point
(use-package highlight-parentheses
  :ensure t
  :diminish
  :hook (after-init . global-highlight-parentheses-mode))

;; (use-package spacious-padding
;;   :ensure t
;;   :hook after-init)

;;; Font settings

(defun x/setup-fonts-and-faces ()
  (set-face-attribute 'default nil :family "Tempestypes" :height 120)
  (set-face-attribute 'fill-column-indicator nil :height 0.1 :weight 'thin)
  ;; (set-face-italic 'italic nil)
  (let ((font "Noto Serif CJK SC"))
    (dolist (charset '(kana han cjk-misc))
      (set-fontset-font t charset (font-spec :family font))))
  (set-fontset-font t 'emoji (font-spec :family "Apple Color Emoji"))
  (set-fontset-font t 'ucs   (font-spec :family "Symbols Nerd Font Mono") nil 'prepend)
  (remove-hook 'server-after-make-frame-hook #'x/setup-fonts-and-faces))

(if (display-graphic-p)
    (x/setup-fonts-and-faces)
  (add-hook 'server-after-make-frame-hook #'x/setup-fonts-and-faces))

;; (use-package ligature
;;   :ensure t
;;   :hook (after-init . global-ligature-mode)
;;   :config (let* ((ligs '("<---" "<--"  "<<-" "<-" "->" "-->" "--->" "<->" "<-->" "<--->"
;;                          "<---->" "<!--"
;;                          "<==" "<===" "<=" "=>" "==>" "===>" ">=" "<=>" "<==>" "<===>"
;;                          "<====>" "<!---"
;;                          "::" ":::" "==" "!=" "===" "!=="
;;                          ":=" ":-" ":+" "<*" "<*>" "*>" "<|" "<|>" "|>" "+:" "-:" "=:"
;;                          "<******>" "++" "+++"))
;;                  (ligs-dict (append '("__" "--") ligs))
;;                  (ligs-text (append '("__")      ligs)))
;;             (ligature-set-ligatures 'prog-mode ligs-dict)
;;             (ligature-set-ligatures 'text-mode ligs-text)))

(provide 'init-ui)
;;; init-ui.el ends here
