;;; x-elisp-completion.el --- Elisp completion annotations -*- lexical-binding: t; -*-

;;; Commentary:
;; Buffer-local minor mode for `emacs-lisp-mode' combining
;; `marginalia--symbol-class', feature tags (`R'/`r'), optional
;; `<sym>' / `<dab>' labels, and native `cape-dabbrev' priority.

;;; Code:

(defvar corfu-sort-function)
(defvar corfu-sort-override-function)
(declare-function cape-capf-super "cape")
(declare-function cape-capf-properties "cape")
(declare-function cape-elisp-symbol "cape")
(declare-function cape-dabbrev "cape")
(declare-function cape-file "cape")
(declare-function marginalia--symbol-class "marginalia")

(defgroup x-elisp-completion nil
  "Completion annotations for `emacs-lisp-mode'."
  :group 'completion
  :prefix "x-elisp-completion-")

(defcustom x-elisp-completion-features
  '(class-tags feature-tags dabbrev symbol-label dabbrev-label)
  "Enabled features for `x-elisp-completion-mode'.
Evaluated dynamically so changes via `setq' or `setq-local' take
effect immediately."
  :type '(set (const :tag "Marginalia symbol class tags" class-tags)
              (const :tag "Loaded feature tag (R)" feature-tags)
              (const :tag "Loadable feature tag (r, via locate-library)" loadable-features)
              (const :tag "Merge deduplicated cape-dabbrev" dabbrev)
              (const :tag "Show <sym> fallback label" symbol-label)
              (const :tag "Show <dab> dabbrev label" dabbrev-label)
              (const :tag "Hide all tags and labels" no-tags))
  :group 'x-elisp-completion)

(defvar-local x-elisp-completion--saved-capfs nil
  "Saved (WAS-LOCAL . VALUE) for `completion-at-point-functions'.")

(defvar-local x-elisp-completion--saved-sort-override nil
  "Saved (WAS-LOCAL . VALUE) for `corfu-sort-override-function'.")

(defun x-elisp-completion--feature-p (feature)
  "Return non-nil if FEATURE is enabled in `x-elisp-completion-features'."
  (memq feature x-elisp-completion-features))

(defun x-elisp-completion--extra-tags (sym)
  "Return extra single-letter tags for symbol SYM."
  (cond ((featurep sym)
         (if (x-elisp-completion--feature-p 'feature-tags) "R" ""))
        ((and (x-elisp-completion--feature-p 'loadable-features)
              (locate-library (symbol-name sym)))
         "r")
        (t "")))

(defun x-elisp-completion--format (text)
  "Format annotation TEXT with `completions-annotations' face."
  (if (string-empty-p text)
      ""
    (propertize (concat " " text) 'face 'completions-annotations)))

(defun x-elisp-completion--annotate (cand)
  "Return annotation string for Elisp symbol CAND."
  (if (x-elisp-completion--feature-p 'no-tags)
      ""
    (let* ((sym (intern-soft cand))
           (tags (if sym
                     (concat (x-elisp-completion--extra-tags sym)
                             (if (x-elisp-completion--feature-p 'class-tags)
                                 (string-trim-right (marginalia--symbol-class sym))
                               ""))
                   "")))
      (x-elisp-completion--format
       (cond ((not (string-empty-p tags)) tags)
             ((x-elisp-completion--feature-p 'symbol-label) "<sym>")
             (t ""))))))

(defun x-elisp-completion--annotate-dabbrev (_)
  "Return annotation string for dabbrev candidates."
  (if (and (not (x-elisp-completion--feature-p 'no-tags))
           (x-elisp-completion--feature-p 'dabbrev-label))
      (x-elisp-completion--format "<dab>")
    ""))

(defun x-elisp-completion--provided-by-elisp-p (cand allow-keywords-p)
  "Return non-nil if CAND is emitted by `cape-elisp-symbol'.
When ALLOW-KEYWORDS-P is non-nil, include keyword symbols."
  (when-let* ((sym (cond ((symbolp cand) cand)
                         ((stringp cand) (intern-soft cand)))))
    (and (or allow-keywords-p (not (keywordp sym)))
         (or (fboundp sym) (boundp sym) (symbol-plist sym)))))

(defun x-elisp-completion--with-sort (table sort-fn)
  "Wrap completion TABLE so its metadata uses SORT-FN for display sorting."
  (lambda (str pred action)
    (if (eq action 'metadata)
        `(metadata (display-sort-function . ,sort-fn)
                   ,@(assq-delete-all
                      'display-sort-function
                      (copy-alist (completion-metadata str table pred))))
      (complete-with-action action table str pred))))

(defun x-elisp-completion--capf ()
  "Merge `cape-dabbrev' ahead of `cape-elisp-symbol' without duplicates."
  (when-let* ((elisp (funcall #'cape-elisp-symbol)))
    (pcase-let* ((`(,beg ,end ,elisp-table . ,elisp-props) elisp)
                 (allow-keywords-p (eq (char-after beg) ?:))
                 (elisp-pred (plist-get elisp-props :predicate))
                 (elisp-filter (lambda (sym)
                                 (and (or allow-keywords-p (not (keywordp sym)))
                                      (or (not elisp-pred) (funcall elisp-pred sym)))))
                 (shared-props (plist-put (copy-sequence elisp-props)
                                          :annotation-function
                                          #'x-elisp-completion--annotate))
                 (sort-fn (or (bound-and-true-p corfu-sort-function) #'identity))
                 (sorted-elisp-table (x-elisp-completion--with-sort elisp-table sort-fn))
                 (elisp-only
                  (lambda ()
                    (append (list beg end sorted-elisp-table)
                            (plist-put (copy-sequence shared-props)
                                       :predicate elisp-filter))))
                 (dab (and (x-elisp-completion--feature-p 'dabbrev)
                           (funcall #'cape-dabbrev))))
      (if (not dab)
          (funcall elisp-only)
        (pcase-let ((`(,dab-beg ,dab-end ,dab-table . ,_) dab))
          (let ((dab-elisp
                 (lambda ()
                   (append (list dab-beg dab-end dab-table)
                           (plist-put (copy-sequence shared-props)
                                      :predicate
                                      (lambda (cand)
                                        (x-elisp-completion--provided-by-elisp-p
                                         cand allow-keywords-p))))))
                (dab-only
                 (lambda ()
                   (list dab-beg dab-end dab-table
                         :predicate
                         (lambda (cand)
                           (not (x-elisp-completion--provided-by-elisp-p
                                 cand allow-keywords-p)))
                         :annotation-function #'x-elisp-completion--annotate-dabbrev
                         :exclusive 'no))))
            (funcall (cape-capf-super dab-elisp dab-only elisp-only))))))))

(defun x-elisp-completion--enable ()
  "Install enhanced completion in the current buffer."
  (require 'cape)
  (require 'marginalia)
  (unless x-elisp-completion--saved-capfs
    (setq x-elisp-completion--saved-capfs
          (cons (local-variable-p 'completion-at-point-functions)
                (copy-sequence completion-at-point-functions))))
  (unless x-elisp-completion--saved-sort-override
    (setq x-elisp-completion--saved-sort-override
          (cons (local-variable-p 'corfu-sort-override-function)
                (and (boundp 'corfu-sort-override-function)
                     corfu-sort-override-function))))
  (setq-local corfu-sort-override-function nil)
  (setq-local completion-at-point-functions
              (list (cape-capf-properties
                     #'x-elisp-completion--capf
                     :display-sort-function #'identity)
                    #'cape-file)))

(defun x-elisp-completion--disable ()
  "Restore previous completion settings in the current buffer."
  (when x-elisp-completion--saved-capfs
    (if (car x-elisp-completion--saved-capfs)
        (setq-local completion-at-point-functions
                    (cdr x-elisp-completion--saved-capfs))
      (kill-local-variable 'completion-at-point-functions))
    (setq x-elisp-completion--saved-capfs nil))
  (when x-elisp-completion--saved-sort-override
    (if (car x-elisp-completion--saved-sort-override)
        (setq-local corfu-sort-override-function
                    (cdr x-elisp-completion--saved-sort-override))
      (kill-local-variable 'corfu-sort-override-function))
    (setq x-elisp-completion--saved-sort-override nil)))

;;;###autoload
(define-minor-mode x-elisp-completion-mode
  "Toggle enhanced Elisp completion annotations in the current buffer."
  :lighter nil
  (if x-elisp-completion-mode
      (x-elisp-completion--enable)
    (x-elisp-completion--disable)))

(provide 'x-elisp-completion)
;;; x-elisp-completion.el ends here
