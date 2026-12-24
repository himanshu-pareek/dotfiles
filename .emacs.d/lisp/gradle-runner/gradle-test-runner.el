;;; gradle-test-runner.el --- Run gradle tests for the current file/method -*- lexical-binding: t; -*-

;; Usage: place this file somewhere on your `load-path` and add
;;   (require 'gradle-test-runner)
;; to your init.el, or just eval-buffer this file directly.
;;
;; C-c t t         -> run the @Test method under point, or the whole
;;                     class if point isn't inside a test method
;; C-u C-c t t      -> force whole-class run even inside a test method

;;; Code:

(defun my/gradle-project-root ()
  "Find the root of the gradle project (where gradlew lives)."
  (or (locate-dominating-file default-directory "gradlew")
      (error "No gradlew found in any parent directory")))

(defun my/gradle-module-path (root)
  "Compute the gradle module path (e.g. :service:auth) for the
current file, relative to ROOT."
  (let* ((build-file-dir (locate-dominating-file
                           default-directory
                           (lambda (dir)
                             (or (file-exists-p (expand-file-name "build.gradle" dir))
                                 (file-exists-p (expand-file-name "build.gradle.kts" dir))))))
         (rel (file-relative-name build-file-dir root))
         (rel (string-remove-suffix "/" rel)))
    (if (or (null rel) (string= rel "."))
        ""  ;; root project itself
      (concat ":" (replace-regexp-in-string "/" ":" rel)))))

(defun my/java-fqcn ()
  "Get fully-qualified class name of current buffer (Java/Kotlin)."
  (let* ((file (file-name-sans-extension (buffer-file-name)))
         (class-name (file-name-nondirectory file))
         (package
          (save-excursion
            (goto-char (point-min))
            (if (re-search-forward
                 "^\\s-*package\\s-+\\([a-zA-Z0-9_.]+\\)\\s-*;?" nil t)
                (match-string 1)
              nil))))
    (if package
        (concat package "." class-name)
      class-name)))

(defvar my/java-method-decl-regexp
  (concat
   "^[ \t]*"
   ;; modifiers (annotations are handled separately, not consumed here)
   "\\(?:public\\|private\\|protected\\|static\\|final\\|synchronized\\|abstract\\|default\\|[ \t]\\)*"
   ;; optional method-level generic type params, e.g. <T>
   "\\(?:<[^>]*>[ \t]*\\)?"
   ;; return type: identifier, optionally dotted/generic, optionally an array
   "[A-Za-z_][A-Za-z0-9_.]*\\(?:<[^>]*>\\)?\\(?:\\[\\][ \t]*\\)*"
   "[ \t]+"
   ;; captured method name
   "\\([a-zA-Z_][a-zA-Z0-9_]*\\)"
   "[ \t]*([^)]*)"
   "[ \t]*\\(?:throws[^{]*\\)?"
   "{")
  "Regexp matching a Java/Kotlin-style method declaration line.
Deliberately does NOT try to consume annotations above it —
that is checked separately so SIG-START unambiguously points at
the modifiers/return-type line itself.")

(defun my/java-method-signature-at-point ()
  "Find the method whose body contains point.
Returns (NAME . SIG-START) where SIG-START is the position of
the first character of the method's modifiers/return-type line,
or nil if point isn't inside a method body."
  (save-excursion
    (let ((case-fold-search nil)
          (start (point))
          (search-from (point))
          (result nil))
      ;; Keep walking backward past candidate declarations until we
      ;; find one whose body (via brace-matching) actually contains
      ;; the original point -- a single re-search-backward would stop
      ;; at the nearest *textual* match even if that method's body
      ;; ends before `start` (e.g. an earlier @Before/@After method).
      (while (and (not result)
                  (goto-char search-from)
                  (re-search-backward my/java-method-decl-regexp nil t))
        (let* ((name (match-string 1))
               (sig-start (match-beginning 0))
               (brace-pos (1- (match-end 0))))
          (setq search-from sig-start)
          (goto-char brace-pos)
          (condition-case nil
              (progn
                (forward-sexp) ;; jump to matching closing brace
                (when (>= (point) start)
                  (setq result (cons name sig-start))))
            (error nil))))
      result)))

(defun my/java-method-has-test-annotation-p (sig-start)
  "Check the lines immediately above SIG-START for a @Test-family annotation."
  (save-excursion
    (goto-char sig-start)
    (let ((found nil) (keep-looking t))
      (while keep-looking
        (forward-line -1)
        (let ((line (thing-at-point 'line t)))
          (cond
           ((null line) (setq keep-looking nil))
           ((string-match "^[ \t]*@\\(Test\\|ParameterizedTest\\|RepeatedTest\\|TestFactory\\|TestTemplate\\)\\b" line)
            (setq found t keep-looking nil))
           ((string-match "^[ \t]*@" line) t) ;; another annotation, keep scanning up
           ((string-match "^[ \t]*$" line) t) ;; blank line, keep scanning up
           (t (setq keep-looking nil)))))
      found)))

(defun my/gradle-test-current-file (&optional whole-class)
  "Run gradle tests defined in the current file.
With prefix arg WHOLE-CLASS, always run the whole class even if
point is inside a @Test method.

Test stdout/stderr are shown in the compilation buffer, and the
tests are always re-executed (cleanTest) so Gradle's up-to-date
check doesn't skip them and hide the output."
  (interactive "P")
  (let* ((root (my/gradle-project-root))
         (module (my/gradle-module-path root))
         (fqcn (my/java-fqcn))
         (method-info (unless whole-class (my/java-method-signature-at-point)))
         (target
          (if (and method-info
                   (my/java-method-has-test-annotation-p (cdr method-info)))
              (format "%s.%s" fqcn (car method-info))
            fqcn))
         (default-directory root)
         (cmd (format "./gradlew %s:cleanTest %s:test --tests \"%s\" --console=plain"
                      module module target)))
    (compile cmd)))

(global-set-key (kbd "C-c t t") #'my/gradle-test-current-file)

(provide 'gradle-test-runner)
;;; gradle-test-runner.el ends here
