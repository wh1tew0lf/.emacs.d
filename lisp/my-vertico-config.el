;; Минибуфер: vertico показывает кандидатов, consult даёт буферы/файлы/kill-ring,
;; orderless ищет по словам в любом порядке, marginalia добавляет пояснения к кандидатам.
;; На Emacs < 29.1 стоят последние совместимые версии (my/package-pins в init.el).

;; <f2> -- только открытые файлы (без служебных буферов), с предпросмотром;
;; <S-f2> и C-x C-b -- всё: буферы + последние файлы + закладки.
(defvar my/consult-source-file-buffer
  `(:name "Файл"
    :narrow ?f
    :category buffer
    :face consult-buffer
    :history buffer-name-history
    :state ,#'consult--buffer-state
    :default t
    :items ,(lambda ()
              (delq nil (mapcar (lambda (b) (when (buffer-file-name b) (buffer-name b))) (buffer-list)))))
  "Источник consult: открытые файлы.")

(defun my/file-buffers ()
  "Переключиться на один из открытых файлов."
  (interactive)
  (consult-buffer '(my/consult-source-file-buffer)))

(when (package-installed-p 'vertico)
  (use-package vertico
    :ensure t
    :custom
    (vertico-cycle t)
    :init
    (setq enable-recursive-minibuffers t)
    (vertico-mode 1)))

(when (package-installed-p 'orderless)
  (use-package orderless
    :ensure t
    :custom
    ;; слова в любом порядке; flex пропускает буквы ("спз" -> список_задач);
    ;; для файлов -- как в обычном Emacs (~/x/*.org и т.п.)
    (completion-styles '(orderless flex basic))
    (completion-category-overrides '((file (styles basic partial-completion))))
    ;; всегда без учёта регистра: "Финансовая" находит "финансовая_дисциплина"
    (orderless-smart-case nil)
    (completion-ignore-case t)
    (read-buffer-completion-ignore-case t)
    (read-file-name-completion-ignore-case t)))

(when (package-installed-p 'marginalia)
  (use-package marginalia
    :ensure t
    :init
    (marginalia-mode 1)))

(when (package-installed-p 'consult)
  (use-package consult
    :ensure t
    :bind (("C-x C-b" . consult-buffer)
           ([f2] . my/file-buffers)
           ([S-f2] . consult-buffer)
           ("C-S-v" . consult-yank-pop))))
