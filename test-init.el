;; Load org-mode
(require 'org)

;; Syntax highlighting for source blocks.
;; -Q skips package-initialize, so htmlize (installed from ELPA in the normal
;; config) is not on the load-path and ox-html falls back to plain text with
;; "Cannot fontify source block (htmlize.el >= 1.34 required)".
;; Find the installed copy and load it; fail loudly if it is missing.
(let ((dirs (file-expand-wildcards "~/.emacs.d/elpa/htmlize-*" t)))
  (unless dirs
    (error "htmlize not found in ~/.emacs.d/elpa (M-x package-install htmlize)"))
  (add-to-list 'load-path (car (last (sort dirs #'string<)))))
(require 'htmlize)

;; Batch Emacs has no display, so faces carry no colours and the default
;; 'inline-css output would be colourless. Emit <span class="org-keyword">
;; etc. instead; the colours live in head-extra.html.
(setq org-html-htmlize-output-type 'css)
(setq org-html-htmlize-font-prefix "org-")

;; Basic HTML setup
(setq org-html-doctype "html5")
(setq org-html-html5-fancy t)

;; Explicitly disable table of contents
(setq org-html-with-toc nil)          ;; This disables TOC in HTML export
(setq org-export-with-toc nil)        ;; This disables TOC globally
(setq org-export-with-section-numbers nil)

;; Function to read file content
(defun my/read-file-content (filename)
  (with-temp-buffer
    (insert-file-contents filename)
    (buffer-string)))

;; Set title, author, and favicon
(setq org-html-head-include-default-style nil)  ; Remove default CSS
(setq org-html-head (my/read-file-content "head.html"))

;; Custom CSS for styling
(setq org-html-head-extra (my/read-file-content "head-extra.html"))

;; Custom header format / navbar
(setq org-html-preamble (my/read-file-content "preamble.html"))

;; Show just the modification date
(setq org-html-postamble t)
(setq org-html-postamble-format 
      '(("en" "<div class='post-meta'>
  <p>Last modified: %d</p>
</div>")))

;; Set time format to be more readable
(setq org-html-metadata-timestamp-format "%B %d, %Y")

;; Function to check if a file is private
(defun my/org-file-private-p (filename)
  (with-temp-buffer
    (insert-file-contents filename)
    (goto-char (point-min))
    (let ((first-heading (save-excursion 
                          (re-search-forward "^\\* " nil t))))
      (re-search-forward "^#\\+PRIVATE" first-heading t))))

;; Function to remove private blocks
(defun my/org-remove-private-blocks (backend)
  (while (re-search-forward "^[ \t]*#\\+BEGIN_PRIVATE\\>.*\n\\([^\000]*?\\)#\\+END_PRIVATE" nil t)
    (replace-match "" t t)))

;; Custom publishing function that checks for private files
(defun my/org-html-publish-to-html (plist filename pub-dir)
  (if (my/org-file-private-p filename)
      (message "Skipping private page: %s" filename)
    (org-html-publish-to-html plist filename pub-dir)))

;; Add hook for private blocks
(add-hook 'org-export-before-processing-hook
          (lambda (backend)
            (save-excursion
              (goto-char (point-min))
              (my/org-remove-private-blocks backend))))

;; Publishing configuration
(setq org-publish-project-alist
      '(("testblog"
         :base-directory "."
         :publishing-directory "."
         :publishing-function my/org-html-publish-to-html
         :recursive nil
         )))

;; Then you can publish with:
;; M-x org-publish-project

(message "Test init loaded")
