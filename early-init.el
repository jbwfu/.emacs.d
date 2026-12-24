;;; early-init.el --- Early initialization -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

(setq gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 0.6)
(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold (* 16 1024 1024)
                  gc-cons-percentage 0.1)))

(setq window-resize-pixelwise t)
(setq frame-resize-pixelwise t)
(setq frame-inhibit-implied-resize 'force)

(dolist (param '((background-color . "#000000")
                 (menu-bar-lines . 0) (tool-bar-lines . 0)
                 (vertical-scroll-bars) (horizontal-scroll-bars)
                 (title . "") (undecorated . t)
                 (alpha-background . 0.80)
                 (width . 0.8) (height . 0.7)))
  (setf (alist-get (car param) default-frame-alist) (cdr param)))

(provide 'early-init)
;;; early-init.el ends here
