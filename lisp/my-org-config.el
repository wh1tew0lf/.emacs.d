(defun my-org-file (name)
  "Вернуть полный путь к файлу NAME в `my-zettel-dir`."
  (expand-file-name name my-zettel-dir))
  
(defvar my-org-inbox-file (my-org-file "20240103192239-список_входящего.org"))
(defvar my-org-tasks-file (my-org-file "20240103192301-список_задач.org"))
(defvar my-org-recurring-file (my-org-file "20261223183837-повторяющиеся_задачи.org"))
(defvar my-org-books-file (my-org-file "20261223183752-список_книг.org"))
(defvar my-org-someday-file (my-org-file "20261220165752-когда_нибудь.org"))
(setq org-archive-location (my-org-file "20261220170825-архив_задач.org::datetree/"))

;; Файлы списков: agenda показывает их задачи, C-c C-w предлагает их как цели,
;; C-c D и C-u C-; обрабатывают их все сразу.
;; Файл может ещё не приехать по Syncthing на другую машину -- тогда он молча пропускается.
(setq org-agenda-files
      (list my-org-tasks-file my-org-inbox-file my-org-recurring-file my-org-books-file)
      org-agenda-skip-unavailable-files t)

(setq org-refile-targets `((org-agenda-files :maxlevel . 2)
         (,my-org-someday-file :maxlevel . 1))
      org-refile-use-outline-path 'file
      org-outline-path-complete-in-steps nil
      org-refile-allow-creating-parent-nodes 'confirm)

(defun my-org-list-files ()
  "Файлы списков; плюс текущий файл, если это org-файл вне списков."
  (let ((files (seq-filter #'file-exists-p org-agenda-files))
        (current (and (derived-mode-p 'org-mode) (buffer-file-name))))
    (if (and current
             (not (member (file-truename current)
                          (mapcar #'file-truename files))))
        (append files (list current))
      files)))

(defun my-org-archive-safe ()
  "Архивировать поддерево, только если внутри нет незакрытых задач."
  (interactive)
  (let ((current-prefix-arg '(4)))
    (call-interactively #'org-archive-subtree)))

(defun my-org-archive-done ()
  "Архивировать все DONE во всех файлах списков (и в текущем org-файле)."
  (interactive)
  (let ((total 0)
        ;; не трогать буфер обмена и историю kill-ring
        (kill-ring (list ""))
        (kill-ring-yank-pointer nil)
        (interprogram-cut-function nil)
        (interprogram-paste-function nil))
    (setq kill-ring-yank-pointer kill-ring)
    (dolist (file (my-org-list-files))
      (with-current-buffer (find-file-noselect file)
        (let ((n 0))
          (org-map-entries
           (lambda ()
             (org-archive-subtree)
             (setq n (1+ n))
             (setq org-map-continue-from
                   (org-element-property :begin (org-element-at-point))))
           "/DONE" 'file)
          (when (> n 0)
            (save-buffer))
          (setq total (+ total n)))))
    (message "Заархивировано: %d" total)))

(defconst my-org-someday-heading "Когда-нибудь"
  "Заголовок в файле «когда_нибудь», под которым лежат отложенные задачи.")

(defun my/org-todo-someday (state)
  "Перевести задачу в состояние STATE (или обратно в TODO, если оно уже такое)."
  (org-todo (if (equal (org-get-todo-state) state) "TODO" state)))

(defun my-org-paste-someday (target)
  "Вставить вырезанное поддерево в буфер TARGET под заголовок `my-org-someday-heading'."
  (with-current-buffer target
    (goto-char (point-min))
    (if (re-search-forward
         (concat "^\\*[ \t]+" (regexp-quote my-org-someday-heading) "[ \t]*$") nil t)
        (org-end-of-subtree t t)
      (goto-char (point-max)))
    (org-paste-subtree 2)))

(defun my-org-move-someday ()
  "Перенести все SOMEDAY из файлов списков (и текущего org-файла) в «когда_нибудь»."
  (interactive)
  (unless (file-exists-p my-org-someday-file)
    (error "Нет файла %s" my-org-someday-file))
  (let ((moved 0)
        (target (find-file-noselect my-org-someday-file))
        ;; не трогать буфер обмена и историю kill-ring
        (kill-ring (list ""))
        (kill-ring-yank-pointer nil)
        (interprogram-cut-function nil)
        (interprogram-paste-function nil))
    (setq kill-ring-yank-pointer kill-ring)
    (dolist (file (my-org-list-files))
      ;; сам «когда_нибудь» не обрабатываем, иначе перенос зациклится
      (unless (equal (and (file-exists-p file) (file-truename file))
                     (file-truename my-org-someday-file))
        (with-current-buffer (find-file-noselect file)
          (let ((n 0))
            (org-map-entries
             (lambda ()
               (org-cut-subtree)
               ;; строки съехали вверх: продолжать поиск с текущей точки, иначе каждая
               ;; вторая подряд идущая задача пропускается
               (setq org-map-continue-from (point))
               (my-org-paste-someday target)
               (setq n (1+ n)))
             ;; соответствие -- только статус, а не слово SOMEDAY в тексте заголовка
             "TODO=\"SOMEDAY\"" 'file)
            (when (> n 0)
              (save-buffer)
              (setq moved (+ moved n)))))))
    (when (> moved 0)
      (with-current-buffer target (save-buffer)))
    (message "Перенесено в «когда_нибудь»: %d" moved)))

(defun my/org-toggle-someday ()
  "Перевести задачу в SOMEDAY (повторно -- обратно в TODO).
С C-u -- перенести все SOMEDAY из файлов списков в «когда_нибудь»."
  (interactive)
  (if current-prefix-arg
      (my-org-move-someday)
    (my/org-todo-someday "SOMEDAY")))

(defun my/org-agenda-toggle-someday ()
  "В agenda: перевести задачу в SOMEDAY (повторно -- обратно в TODO)."
  (interactive)
  (let ((marker (org-get-at-bol 'org-marker)))
    (unless (and marker (marker-buffer marker))
      (user-error "В этой строке нет задачи"))
    (org-with-remote-undo (marker-buffer marker)
      (with-current-buffer (marker-buffer marker)
        (goto-char marker)
        (my/org-todo-someday "SOMEDAY"))
      (org-agenda-redo t))))

(with-eval-after-load 'org
  (define-key org-mode-map (kbd "C-c A") #'my-org-archive-safe)
  (define-key org-mode-map (kbd "C-c D") #'my-org-archive-done)
  ;; C-; -- на русской раскладке Ctrl+ж (перекладывается через reverse-input-method)
  (define-key org-mode-map (kbd "C-;") #'my/org-toggle-someday))

;; S в agenda была занята восходом/закатом (M-x org-agenda-sunrise-sunset)
(with-eval-after-load 'org-agenda
  (define-key org-agenda-mode-map "S" #'my/org-agenda-toggle-someday))

(org-babel-do-load-languages
 'org-babel-load-languages
 '((emacs-lisp . t)))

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
  :bind (("C-c n l" . org-roam-buffer-toggle)
	("C-c n f" . org-roam-node-find)
	("C-c n i" . org-roam-node-insert)
	:map org-mode-map
	("C-M-i" . completion-at-point))
 :config
  (org-roam-setup)
  ;; Секция unlinked-references работает только с ripgrep (rg): без него она молча
  ;; не показывается. Поставить: M-x my/install-ripgrep (мастер предлагает при первом запуске).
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

