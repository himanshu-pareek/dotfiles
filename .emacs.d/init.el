;; Put all Emacs-generated Customize settings into a separate file
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))

;; Load custom.el if it exists (remove this line if you want Emacs to ignore saved UI changes completely)
(when (file-exists-p custom-file) (load custom-file))

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(display-line-numbers t)
 '(package-selected-packages
   '(magit markdown-mode protobuf-mode typescript-mode yaml-mode))
 '(ring-bell-function 'ignore))

(use-package markdown-mode
  :ensure t
  :mode ("\\.\\(?:md\\|markdown\\|mkd\\|mdown\\|mkdn\\|mdwn\\)" . markdown-mode)
  :init (setq markdown-command "multimarkdown"))

(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
(global-auto-revert-mode 1)

;; Set font to 20pt (Increase: C-x + / Decrease: C-x -)
(set-face-attribute 'default nil :height 200)

;; Enable support for .editorconfig files
(editorconfig-mode 1)

;; Use spaces instead of hard tabs everywhere
(setq-default indent-tabs-mode nil)

(add-hook 'java-mode-hook
          (lambda ()
            ;; Set Java indentation to 4 spaces
            (setq c-basic-offset 4
                  tab-width 4
                  indent-tabs-mode nil)

            ;; Indent first wrapped argument by c-basic-offset
            (c-set-offset 'arglist-intro '+)

            ;; Align subsequent wrapped arguments with the first one
            (c-set-offset 'arglist-cont-nonempty '+)

            ;; Align the closing parenthesis with the start of the method declaration
            (c-set-offset 'arglist-close 0)

            ;; Indent case/default labels inside switch statements
            (c-set-offset 'case-label '+)

            ;; Optional: Keep statements inside a case indented one more level
            (c-set-offset 'statement-case-intro '+)))

;; Custom directory for backup files (filename~)
(setq backup-directory-alist '(("." . "~/.emacs.d/backups")))

;; Custom directory for Auto-save files (#filename#)
(setq auto-save-file-name-transforms
      '((".*" "~/.emacs.d/auto-save/" t)))

;; Disable lock files
(setq create-lockfiles nil)

;; ORG MODE SETUP: START
;; Enable Org mode
(require 'org)

;; Key binding for opering org files (optional, but recommended)
(global-set-key (kbd "C-c l") 'org-store-link)
(global-set-key (kbd "C-c a") 'org-agenda)

;; Enable inline image display by default
(setq org-startup-with-inline-images t)

;; Allow resizing of images in the editor
(setq org-image-actual-width nil)

;; ORG MODE SETUP: END

;; ORG-EXCALIDRAW SETUP: START

;; Clone org-excalidraw repository
;; git clone https://github.com/4honor/org-excalidraw.git ~/.emacs.d/lisp/org-excalidraw
;; Do some setups mentioned in the README (if want to see the svg thumbnail)

;; Add org-excalidraw to the list
(add-to-list 'load-path "~/.emacs.d/lisp/org-excalidraw")

;; Load org-excalidraw
(require 'org-excalidraw)

;; Setup the directory to store the .excalidraw files
(setq org-excalidraw-default-directory "~/org/excalidraw")

;; System Integration
;; - Install excalidraw.com as an PWA
;; - Associate .excalidraw file types to use excalidraw app to open
;;   - Create any dummy.excalidraw file
;;   - Right click -> Always Open with "Excalidraw App"
;; Workflow
;; - Create drawing in an org buffer: M-x org-excalidraw-create-drawing
;;   - Emacs creates a file in configured directory and inserts a link [[excalidraw:my-drawing.excalidraw]]
;; - Edit the Drawing by clicking on the link (or "C-c C-o")
;; - Visualize in Emacs
;;   - In excalidraw, click Export Image
;;   - Save it as an SVG or PNG with the same name as data file
;;   - In emacs, press "C-c C-x C-v" (refresh inline images)
;; ORG-EXCALIDRAW SETUP: END

;; GRADLE SETUP: START

(add-to-list 'load-path "~/.emacs.d/lisp/gradle-runner")

(require 'gradle-test-runner)

;; GRADLE SETUP: END
