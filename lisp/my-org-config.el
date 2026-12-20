(defun my-org-file (name)
  "Вернуть полный путь к файлу NAME в `my-zettel-dir`."
  (expand-file-name name my-zettel-dir))
  
(defvar my-org-inbox-file (my-org-file "20240103192239-список_входящего.org"))
(defvar my-org-tasks-file (my-org-file "20240103192301-список_задач.org"))
(defvar my-org-someday-file (my-org-file "20261220165752-когда_нибудь.org"))
(setq org-archive-location (my-org-file "20261220170825-архив_задач.org::datetree/"))

(setq org-agenda-files (list my-org-tasks-file my-org-inbox-file))
                             
(setq org-refile-targets `((org-agenda-files :maxlevel . 2)
        (,my-org-someday-file :maxlevel . 1))
      org-refile-use-outline-path 'file
      org-outline-path-complete-in-steps nil
      org-refile-allow-creating-parent-nodes 'confirm)
      
(defun my-org-archive-safe ()
  "Архивировать поддерево, только если внутри нет незакрытых задач."
  (interactive)
  (let ((current-prefix-arg '(4)))
    (call-interactively #'org-archive-subtree)))

(defun my-org-archive-done ()
  "Архивировать все DONE в текущем файле."
  (interactive)
  (org-map-entries
   (lambda ()
     (org-archive-subtree)
     (setq org-map-continue-from
           (org-element-property :begin (org-element-at-point))))
   "/DONE" 'file))

(with-eval-after-load 'org
  (define-key org-mode-map (kbd "C-c A") #'my-org-archive-safe)
  (define-key org-mode-map (kbd "C-c D") #'my-org-archive-done))

(org-babel-do-load-languages
 'org-babel-load-languages
 '((python . t)
   (js . t)
   (emacs-lisp . t)))

(when (memq window-system '(mac ns x))
  (exec-path-from-shell-initialize))

(setq org-agenda-start-on-weekday 1) ;; Start from Monday
(setq calendar-week-start-day 1) ;; Start from Monday
(setq org-log-done 'time) ;; use TODO="DONE"&CLOSED>="<-1w>"
(setq org-fontify-done-headline t)
(setq org-export-with-toc nil)
(set-face-attribute 'org-agenda-done nil :strike-through t)
(set-face-attribute 'org-done nil :strike-through t)
(set-face-attribute 'org-headline-done nil
                    :strike-through t
                    :foreground "light gray")
  
(use-package
 org-roam
 :ensure t
 :init
 (setq org-roam-v2-ack t)
 :custom
 (org-roam-directory my-zettel-dir)
 (org-roam-complete-everywhere)
 :bind (("C-c n l" . org-roam-buffer-toggle)
	("C-c n f" . org-roam-node-find)
	("C-c n i" . org-roam-node-insert)
	:map org-mode-map
	("C-M-i" . completion-at-point))
 :config
 (org-roam-setup)
 (setq org-roam-mode-section-functions
       (list #'org-roam-backlinks-section
	     #'org-roam-reflinks-section
	     #'org-roam-unlinked-references-section
	     ))
 (org-roam-db-autosync-mode))

(global-unset-key (kbd "C-x C-a"))
(global-set-key (kbd "C-x C-a") 'org-agenda)

;; отключить переносы строк
(add-hook 'org-mode-hook (lambda ()
			   (progn
			     (visual-line-mode t)
			     (setq org-image-actual-width nil)
			     (setq
			      org-enable-priority-comands t
			      org-highest-priority ?A
			      org-default-priority ?E
			      org-lowest-priority ?F)
			     (setq org-priority-faces '((?A . (:foreground "red"))
							(?B . (:foreground "#eccc87"))
							(?C . (:foreground "#dab893"))
							(?D . (:foreground "#c6a1a2"))
							(?E . (:foreground "#b58dae"))))
			     (auto-fill-mode -1))))

;; TODO
(add-hook 'org-latex-ook (lambda ()
			   (custom-set-variables
			    ;; чтобы при экспорте файлов в PDF всё остальное удалялось
			    (setq org-latex-logfiles-extensions
				  (quote
				   ("lof" "lot" "tex~" "aux" "idx" "log" "out"
				    "toc" "nav" "snm" "vrb" "dvi" "fdb_latexmk"
				    "blg" "brf" "fls" "entoc" "ps" "spl" "bbl")))
			    ;; подключение доп пакетов, чтобы в pdf можно было экспортировать.
			    ;; + установи пакеты: apt-get install texlive-latex-base texlive-fonts-recommended texlive-fonts-extra texlive-latex-extra texlive-lang-cyrillic
			    (add-to-list 'org-export-latex-packages-alist '("" "cmap" t))
			    (add-to-list 'org-export-latex-packages-alist '("english,russian" "babel" t))
			    )))

(defun my/org-roam-insert-missing-nodes ()
  "Находит все узлы org-roam, которых нет в текущем буфере, и вставляет их списком.
Функция использует базу данных org-roam для поиска ID, отсутствующих в тексте."
  (interactive)
  (unless (fboundp 'org-roam-node-list)
    (error "Org-roam не загружен. Пожалуйста, убедитесь, что (require 'org-roam) выполнен."))
  
  (let* ((current-buffer-text (buffer-string))
         ;; Получаем список всех узлов из базы данных org-roam
         (all-nodes (org-roam-node-list))
         ;; Фильтруем узлы, ID которых не встречается в тексте текущего буфера
         (missing-nodes (seq-filter 
                         (lambda (node) 
                           (let ((id (org-roam-node-id node)))
                             (not (string-match-p (concat "id:" id) current-buffer-text))))
                         all-nodes))
         ;; Форматируем результат в виде списка ссылок org-roam
         (formatted-list (mapconcat 
                          (lambda (node) 
                            (format "- [[id:%s][%s]]" 
                                    (org-roam-node-id node) 
                                    (org-roam-node-title node)))
                          missing-nodes 
                          "\n")))
    (if (not missing-nodes)
        (message "✅ Все заметки уже есть в индексе!")
      (progn
        (insert "\n** Пропущенные заметки\n")
        (insert formatted-list)
        (insert "\n")
        (message "📝 Вставлено %d пропущенных заметок." (length missing-nodes))))))

(global-set-key (kbd "C-c n m") 'my/org-roam-insert-missing-nodes)

(defun my/org-roam-delete-current-node ()
  "Delete the current org-roam node."
  (interactive)
  (let ((node (org-roam-node-at-point)))
    (if (not node)
        (message "No org-roam node found at point.")
      (if (yes-or-no-p (format "Delete node '%s'? " (org-roam-node-title node)))
          (progn
            (delete-file (org-roam-node-file node))
            (org-roam-db-sync)
            (message "Node '%s' deleted." (org-roam-node-title node)))
        (message "Deletion cancelled.")))))

(defun my/org-roam-delete-any-node ()
  "Select and delete an org-roam node."
  (interactive)
  (let* ((nodes (org-roam-node-list))
         (node-titles (mapcar (lambda (n) (org-roam-node-title n)) nodes))
         (selected-title (completing-read "Select node to delete: " node-titles))
         (node (seq-find (lambda (n) (string= (org-roam-node-title n) selected-title)) nodes)))
    (if (not node)
        (message "Node not found.")
      (if (yes-or-no-p (format "Delete node '%s'? " (org-roam-node-title node)))
          (progn
            (delete-file (org-roam-node-file node))
            (org-roam-db-sync)
            (message "Node '%s' deleted." (org-roam-node-title node)))
        (message "Deletion cancelled.")))))

(global-set-key (kbd "C-c n d") 'my/org-roam-delete-current-node)
(global-set-key (kbd "C-c n D") 'my/org-roam-delete-any-node)

(defun my/capture-inbox ()
  "Сразу открыть захват задачи во Входящие."
  (interactive)
  (org-capture nil "i"))

(global-set-key (kbd "C-c c") #'my/capture-inbox)

(setq org-capture-templates
      '(("i" "Входящие" entry
         (file+headline (lambda ()
                          (seq-find (lambda (f) (string-match-p "список_входящего" f))
                                    org-agenda-files))
                        "Список входящего")
         "* TODO %?\n")))
         
(setq org-todo-keywords
      '((sequence "TODO(t)" "NEXT(n)" "WAITING(w@/!)" "SOMEDAY(s)"
                  "|" "DONE(d!)" "CANCELLED(c@)")))

(setq org-stuck-projects '("+project/-DONE-CANCELLED-SOMEDAY" ("NEXT") nil ""))

(setq org-agenda-custom-commands
      '(("n" "Сейчас"
         ((agenda "" ((org-agenda-span 1)))
          (todo "NEXT")
          (stuck ""))
         ((org-use-tag-inheritance nil)))))

