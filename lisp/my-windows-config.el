;; "Убрать всё лишнее": закрыть остальные окна и служебные буферы (*Help*, *Warnings*,
;; *Compile-Log* и т.п.). Несохранённые буферы и буферы с живыми процессами не трогаются.
(defconst my/keep-buffers '("*scratch*" "*Messages*" "*org-roam*")
  "Служебные буферы, которые my/cleanup-frame не закрывает.")

(defun my/cleanup-frame ()
  "Оставить окно редактора (и панель файлов), закрыть остальные окна и буферы *...*."
  (interactive)
  (let ((keep (if (string-prefix-p "*" (buffer-name (window-buffer (selected-window))))
                 (or (get-mru-window nil nil t) (selected-window))
               (selected-window))))
    (dolist (window (window-list))
      (unless (or (eq window keep)
                  (string-prefix-p " SPEEDBAR" (buffer-name (window-buffer window))))
        (delete-window window)))
    (select-window keep))
  (dolist (buffer (buffer-list))
    (let ((name (buffer-name buffer)))
      (when (and (string-prefix-p "*" name)
                 (not (member name my/keep-buffers))
                 (not (get-buffer-process buffer))
                 (not (buffer-modified-p buffer)))
        (kill-buffer buffer))))
  (message "Лишние окна и буферы закрыты"))

;; Uppercase рядом с C-x w (kill-buffer)
(global-set-key (kbd "C-x W") #'my/cleanup-frame)

;; Не выскакивал буфер нативной компиляции после установки пакетов.
(when (boundp 'native-comp-async-report-warnings-errors)
  (setq native-comp-async-report-warnings-errors nil))
