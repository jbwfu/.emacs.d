;;; early-init.el --- Early initialization -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

;; Optimize Garbage Collection for Startup
(setq gc-cons-threshold most-positive-fixnum)
(setq gc-cons-percentage 0.6)
(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold (* 128 1024 1024))))

;; Set frame
(let ((params '((menu-bar-lines . 0)
                (tool-bar-lines . 0)
                (vertical-scroll-bars . nil)
                (horizontal-scroll-bars . nil)
                (title . "")
                (alpha . 90)
                (width . 0.8)
                (height . 0.7))))
  (dolist (param params)
    (push param default-frame-alist)))

(setq package-enable-at-startup nil)

(provide 'early-init)

;;; early-init.el ends here
