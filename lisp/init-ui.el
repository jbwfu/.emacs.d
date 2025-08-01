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
    (set-fontset-font t 'ucs   (font-spec :family "SF Pro") nil 'prepend))
  (remove-hook 'server-after-make-frame-hook #'sny/setup-fonts-and-faces))

;; Set up fonts and faces for all frames.
(if (display-graphic-p)
    (sny/setup-fonts-and-faces)
  (add-hook 'server-after-make-frame-hook #'sny/setup-fonts-and-faces))

(provide 'init-ui)

;;; init-ui.el ends here
