;; Вкладки открытых буферов: встроенный tab-line вместо пакета tabbar.
;; В подписи -- имя без таймстампа org-roam и без .org:
;; 20240103192239-список_входящего.org -> список_входящего; изменённые помечаются "+".
(global-tab-line-mode 1)

(defconst my/tab-line-max-width 24)

(defun my/tab-line-tab-name (buffer &optional _buffers)
  "Подпись вкладки BUFFER."
  (let ((name (buffer-name buffer)))
    (setq name (replace-regexp-in-string "\\`[0-9]\\{14\\}-" "" name))
    (setq name (replace-regexp-in-string "\\.org\\'" "" name))
    (when (buffer-modified-p buffer)
      (setq name (concat "+" name)))
    (when (> (string-width name) my/tab-line-max-width)
      (setq name (concat (truncate-string-to-width name (1- my/tab-line-max-width)) "…")))
    name))

(setq tab-line-tab-name-function #'my/tab-line-tab-name
      tab-line-close-button-show nil
      tab-line-separator " ")
(when (boundp 'tab-line-new-button-show)
  (setq tab-line-new-button-show nil))

(global-set-key (kbd "<C-tab>") 'tab-next)
(global-set-key (kbd "<C-S-tab>") 'tab-previous)
(global-set-key (kbd "<C-S-iso-lefttab>") 'tab-previous)
