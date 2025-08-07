;;; init-completion.el --- Modern completion system  -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

;; Optionally use the `orderless' completion style.
(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles partial-completion))))
  (orderless-component-separator #'orderless-escapable-split-on-space))

;; VERTical Interactive COmpletion
(use-package vertico
  :ensure t
  :hook ((after-init . vertico-mode)
         (rfn-eshadow-update-overlay . vertico-directory-tidy))
  :bind (:map vertico-map
              ("<escape>" . keyboard-escape-quit)
              ("<return>" . vertico-directory-enter)
              ("<backspace>" . vertico-directory-delete-char)
              ("<M-backspace>" . vertico-directory-delete-word))
  :config
  (setq vertico-count 15
        vertico-resize t
        vertico-scroll-margin 4
        vertico-cycle t)
  (setq vertico-count-format '("[%s] " . "%s/%s")))

;;; Rich annotations for minibuffer
(use-package marginalia
  :ensure t
  :hook after-init
  :config
  (setq marginalia-field-width 60)
  (setq marginalia-separator " "))

;;; Consult is useful previewing current content in buffer
(use-package consult
  :ensure t
  :bind (;; Use remap
         ([remap yank-pop]  . consult-yank-pop)      ; "M-y"
         ([remap goto-line] . consult-goto-line)     ; "M-g g" "M-g M-g"
         ([remap imenu]     . consult-imenu-multi)   ; "M-g i"
         ([remap isearch-forward]  . consult-line)   ; "C-s"
         ([remap switch-to-buffer] . consult-buffer) ; "C-x b"

         ("M-s" . consult-ripgrep)
         ("M-i" . consult-info))
  :init
  (setq register-preview-delay 0.5
        register-preview-function #'consult-register-format)

  (with-eval-after-load 'xref
    (setq xref-show-xrefs-function #'consult-xref
          xref-show-definitions-function #'consult-xref))

  :config
  (setq completion-in-region-function #'consult-completion-in-region)
  (setq consult-async-min-input 3
        consult-async-input-debounce 0.50
        consult-async-input-throttle 0.75)

  (consult-customize
   consult-line consult-line-multi :preview-key 'any
   consult-buffer consult-recent-file consult-theme :preview-key '(:debounce 0.5 any)
   consult-goto-line :preview-key '(:debounce 0.5 any)
   consult-ripgrep consult-git-grep consult-grep
   :initial ((lambda ()
               (if (region-active-p)
                   (buffer-substring-no-properties (region-beginning) (region-end))
                 (thing-at-point 'symbol t))))
   :preview-key '(:debounce 0.5 any))


  ;; Use `consult-ripgrep' instead of `project-find-regexp' in `project'
  (with-eval-after-load 'project
    (keymap-substitute project-prefix-map #'project-find-regexp #'consult-ripgrep)
    (cl-nsubstitute-if '(consult-ripgrep "Find regexp")
                       (pcase-lambda (`(,cmd _))
                         (eq cmd #'project-find-regexp))
                       project-switch-commands))

  (setq consult-narrow-key "<")
  (consult-customize consult-buffer :prompt "Buffer → "))

(use-package emacs
  :ensure nil
  :init
  ;; TAB cycle if there are only few candidates
  (setq completion-cycle-threshold nil) ; Always show candidates in menu

  ;; Do not use the TAB key for `completion-at-point'.
  (setq tab-always-indent 'complete)
  (setq tab-first-completion nil)

  ;; Emacs 30: `cape-dict' is used instead.
  ;; NOTE: `setopt' is necessary.
  (setopt text-mode-ispell-word-completion nil)

  ;;  Hide commands in M-x which do not apply to the current mode.
  (setq read-extended-command-predicate #'command-completion-default-include-p))

(use-package minibuffer
  :ensure nil
  :init
  ;; Sort candidates by `minibuffer-sort-by-history'
  (setq completions-sort 'historical
        completion-auto-help nil
        completion-show-help nil
        completion-show-inline-help nil)

  ;; Ignore cases for completions
  (setq-default completion-ignore-case t)
  (setq read-file-name-completion-ignore-case t
        read-buffer-completion-ignore-case t)

  (setq minibuffer-default-prompt-format " [%s]"
        minibuffer-completion-auto-choose t
        minibuffer-visible-completions nil)

  ;; Support opening new minibuffers from inside existing minibuffers
  (setq enable-recursive-minibuffers t)
  (setq read-minibuffer-restore-windows nil))

;; Add extensions for the completion backend
(use-package cape
  :ensure t
  :autoload (sny/parse-marginalia-annotate sny/cape--elisp-symbol-annotation)
  :init

  ;; Dict
  (setq cape-dict-case-fold t
        cape-dict-case-replace t)
  (setq cape-dict-limit 40)

  ;; Setup Capfs

  (add-to-list 'completion-at-point-functions #'cape-file)
  (add-to-list 'completion-at-point-functions #'cape-elisp-block)
  (add-to-list 'completion-at-point-functions #'cape-keyword)
  ;; (add-to-list 'completion-at-point-functions #'cape-dabbrev)

  (advice-add 'pcomplete-completions-at-point :around #'cape-wrap-nonexclusive)

  (defun sny/cape--disable-elisp-default-completion ()
    "Disable the default completion backend for `emacs-lisp-mode'."
    (setq-local completion-at-point-functions
                (remq 'elisp-completion-at-point completion-at-point-functions)))
  (add-hook 'emacs-lisp-mode-hook #'sny/cape--disable-elisp-default-completion)

  ;; TODO: Remove duplicates from dabbrev
  (defun sny/capf-elisp ()
    (setq-local completion-at-point-functions
                `(,(cape-capf-super
                    (cape-capf-predicate
                     #'cape-elisp-symbol
                     (lambda (cand)
                       (or (not (keywordp cand))
                           (eq (char-after (car completion-in-region--data)) ?:))))
                    #'cape-dabbrev)
                  cape-file)))
  (add-hook 'emacs-lisp-mode-hook #'sny/capf-elisp)

  ;; (defun sthenno/capf-text ()
  ;;   (setq-local completion-at-point-functions
  ;;               `(,(cape-capf-super
  ;;                   (cape-capf-prefix-length #'cape-dict 4)
  ;;                   #'cape-dabbrev
  ;;                   #'cape-keyword)
  ;;                 cape-elisp-block
  ;;                 cape-file)))
  ;; (add-hook 'text-mode-hook #'sthenno/capf-text)

  :config

  (defun sny/parse-marginalia-annotate (sym)
    "Return an alist of marginalia classifications for symbol SYM."
    (when (require 'marginalia nil t)
      (let* ((class-string (marginalia--symbol-class sym))
             (help-echo (and (stringp class-string)
                             (get-text-property 0 'help-echo class-string))))
        (when help-echo
          (let ((results '()))
            (dolist (line (split-string help-echo "\n" t))
              (when (and (> (length line) 2) (eq (aref line 1) ?\s))
                (push (cons (substring line 0 1) (substring line 2))
                      results)))
            (nreverse results))))))

  (defun sny/cape--elisp-symbol-annotation (s)
    "Return kind of S with marginalia."
    (interactive "sSymbol to classify: ")
    (let* ((sym (intern-soft s))
           (class `(,(cond ((featurep sym) '("R" . "feature, loaded"))
                           ((locate-library (symbol-name sym)) '("r" . "feature, loadable")))
                    ,@(sny/parse-marginalia-annotate sym))))
      (setq class (delq nil class))
      (let ((final (propertize
                    (format "%s" (mapconcat #'car class ""))
                    'help-echo
                    (mapconcat (pcase-lambda (`(,x . ,y)) (concat x " " y)) class "\n"))))
        (if (string-empty-p final)
            " <sym>"
          (concat " " final)))))

  (advice-add 'cape--elisp-symbol-annotation :override #'sny/cape--elisp-symbol-annotation)

  (setq cape--dabbrev-properties
        (plist-put cape--dabbrev-properties
                   :annotation-function (lambda (_) " <dab>")))

  (global-set-key (kbd "C-c p") cape-prefix-map))

;; The main completion frontend by Corfu
(use-package corfu
  :ensure t
  :hook ((after-init . global-corfu-mode)
         (corfu-mode . corfu-history-mode)
         (prog-mode . corfu-popupinfo-mode))
  :bind (:map corfu-map
              ("<escape>" . corfu-quit)
              ("<tab>"    . corfu-insert)
              ("C-i" . corfu-insert-separator))
  :config
  (setq corfu-auto t
        corfu-auto-delay 0.15
        corfu-auto-prefix 2
        corfu-count 8
        corfu-scroll-margin 4
        corfu-min-width 20
        corfu-max-width 40
        corfu-cycle t
        corfu-preselect 'directory)

  (setq corfu-popupinfo-delay '(0.5 . 0.25)
        corfu-popupinfo-hide nil
        corfu-popupinfo-max-width 80
        corfu-popupinfo-min-width 20)

  (with-eval-after-load 'savehist
    (add-to-list 'savehist-additional-variables 'corfu-history))

  ;; Performance optimization

  ;; (with-eval-after-load 'orderless
  ;;   (defun sthenno/completion-style-corfu ()
  ;;     (interactive)
  ;;     (setq-local completion-styles '(orderless-literal-only basic)
  ;;                 completion-category-overrides nil
  ;;                 completion-category-defaults nil))
  ;;   (add-hook 'corfu-mode-hook #'sthenno/completion-style-corfu))

  ;; Combined sorting
  (defun sthenno/corfu-combined-sort (candidates)
    "Sort CANDIDATES using both display-sort-function and corfu-sort-function."
    (let ((candidates
           (let ((display-sort-func (corfu--metadata-get 'display-sort-function)))
             (if display-sort-func
                 (funcall display-sort-func candidates)
               candidates))))
      (if corfu-sort-function
          (funcall corfu-sort-function candidates)
        candidates)))
  (setq corfu-sort-override-function #'sthenno/corfu-combined-sort))

(provide 'init-completion)

;;; init-completion.el ends here
