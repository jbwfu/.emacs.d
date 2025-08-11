;;; init-go.el --- Initialize Golang configurations.    -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(use-package go-ts-mode
  :ensure nil
  :config
  (setq-default go-ts-mode-indent-offset 4))

(use-package go-mode
  :ensure t
  :autoload (go-ensure-tools-installed)
  :hook ((go-mode go-ts-mode) . sny/go-add-before-save-hook)
  :bind (:map go-mode-map
              ("<f1>" . godoc))
  :config
  (setq godoc-at-point-function #'godoc-gogetdoc)

  (with-eval-after-load 'go-ts-mode
    (keymap-set go-ts-mode-map "<f1>" #'godoc))

  ;; Install tools
  (defconst go--tools
    '(("gopls"       . "golang.org/x/tools/gopls")
      ("gotests"     . "github.com/cweill/gotests/gotests")
      ("gomodifytags". "github.com/fatih/gomodifytags")
      ("impl"        . "github.com/josharian/impl")
      ("goplay"      . "github.com/haya14busa/goplay/cmd/goplay")
      ("dlv"         . "github.com/go-delve/delve/cmd/dlv")
      ("staticcheck" . "honnef.co/go/tools/cmd/staticcheck")
      ("goimports"   . "golang.org/x/tools/cmd/goimports")
      ("gogetdoc"    . "github.com/zmb3/gogetdoc"))
    "A list of essential Go tools.
Format is (EXECUTABLE . \"PACKAGE_PATH\").")

  (defun go-ensure-tools-installed (&optional force-update-p)
    "Install or update Go tools asynchronously, one by one.
With a prefix argument (C-u), force update all tools."
    (interactive "P")
    (unless (executable-find "go")
      (user-error "Unable to find `go' in `exec-path'!"))

    ;; Build a queue of tools that need installation.
    (let ((install-queue
           (cl-loop for (exec . pkg) in go--tools
                    when (or force-update-p (not (executable-find exec)))
                    collect (cons exec pkg)))
          (output-buffer "*Go Tools Output*"))

      (if (null install-queue)
          (message "All Go tools are already installed.")
        (message "Starting Go tools installation...")
        (with-current-buffer (get-buffer-create output-buffer)
          (erase-buffer))

        (cl-labels ((install-next (queue)
                      ;; Helper function to process the queue recursively.
                      (if (null queue)
                          (message "Go tools installation complete.")
                        (let* ((tool-spec (car queue))
                               (executable (car tool-spec))
                               (pkg-path (cdr tool-spec))
                               (rest-queue (cdr queue)))
                          (message "Installing/updating %s..." executable)
                          (let ((proc (start-process "go-install" output-buffer
                                                     "go" "install" "-v" (concat pkg-path "@latest"))))
                            (set-process-sentinel
                             proc
                             (lambda (p _)
                               (let ((status (process-exit-status p)))
                                 (if (= 0 status)
                                     (message "Successfully installed %s." executable)
                                   (message "Failed to install %s (exit code: %d). See `%s'."
                                            executable status output-buffer)))
                               ;; Whether success or fail, process the next item.
                               (install-next rest-queue))))))))
          (install-next install-queue)))))

  (when (executable-find "go")
    ;; Ensure GOBIN is in the executable path
    (let* ((go-env (shell-command-to-string "go env GOPATH GOBIN"))
           (lines (split-string go-env "\n" t))
           (gopath (car lines))
           (gobin (or (cadr lines) (expand-file-name "bin" gopath))))
      (setenv "GOBIN" gobin)
      (add-to-list 'exec-path gobin t))

    (go-ensure-tools-installed))

  (defun sny/go-add-before-save-hook ()
    "Add save hook for go."
    (add-hook 'before-save-hook #'gofmt nil t)
    (add-hook 'before-save-hook
              #'(lambda ()
                  (when (fboundp 'eglot-code-action-organize-imports)
                    (call-interactively 'eglot-code-action-organize-imports)))
              nil t)))

(use-package go-dlv :ensure t :defer t)

(use-package go-impl :ensure t :defer t)

(use-package go-tag
  :ensure t
  :after go-ts-mode
  :bind (:map go-ts-mode-map
              ("C-c t a" . go-tag-add)
              ("C-c t r" . go-tag-remove))
  :init (setq go-tag-args (list "-transform" "camelcase")))

(use-package go-gen-test
  :ensure t
  :after go-ts-mode
  :bind (:map go-ts-mode-map
              ("C-c t g" . go-gen-test-dwim)))

(use-package gotest
  :ensure t
  :after go-ts-mode
  :bind (:map go-ts-mode-map
              ("C-c t f" . go-test-current-file)
              ("C-c t t" . go-test-current-test)
              ("C-c t p" . go-test-current-project)
              ("C-c t b" . go-test-current-benchmark)
              ("C-c t c" . go-test-current-coverage)
              ("C-c t x" . go-run)))

(use-package go-playground
  :ensure t
  :vc (:url "https://github.com/jbwfu/go-playground.git"
            :branch "master")
  :init
  (setq go-playground-basedir "~/.cache/go-playground"))


(provide 'init-go)

;;; init-go.el ends here
