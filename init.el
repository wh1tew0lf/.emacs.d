;; Настройки конкретной машины (путь к zettelkasten, шрифт) лежат в local.el и не находятся в git.
;; Шаблон — local.el.example. При первом запуске Emacs предложит создать local.el
;; (или M-x my/local-file-create). Настройки из Customize пишутся в custom.el.
(add-to-list 'load-path (expand-file-name "lisp" user-emacs-directory))
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))

(defconst my/local-file (expand-file-name "local.el" user-emacs-directory))
(defconst my/local-template (expand-file-name "local.el.example" user-emacs-directory))

(defvar my-zettel-dir (expand-file-name "~/Documents/zettelkasten/")
  "Путь до папки с zettelkasten.")

(defvar my-font "Ubuntu Mono"
  "Шрифт по умолчанию.")
(defvar my-font-height 160
  "Высота шрифта по умолчанию.")

;; Что спрашивать при создании local.el: (ЗАГЛУШКА-В-ШАБЛОНЕ "приглашение" переменная-со-значением-по-умолчанию тип)
(defconst my/local-prompts
  '(("MY-ZETTEL-DIR" "Каталог с zettelkasten" my-zettel-dir directory)))

(defun my/local-file-create ()
  "Создать `my/local-file' из `my/local-template', спросив значения переменных."
  (interactive)
  (when (or (not (file-exists-p my/local-file))
            (y-or-n-p (format "%s уже существует. Перезаписать? " my/local-file)))
    (let ((content (with-temp-buffer
                     (insert-file-contents my/local-template)
                     (buffer-string))))
      (dolist (spec my/local-prompts)
        (let* ((prompt (format "%s: " (nth 1 spec)))
               (default (symbol-value (nth 2 spec)))
               (input (if (eq (nth 3 spec) 'directory)
                          (read-directory-name prompt default default)
                        (read-string prompt default)))
               (value (cond ((string-empty-p input) default)
                            ((eq (nth 3 spec) 'directory) (expand-file-name input))
                            (t input))))
          (setq content
                (replace-regexp-in-string
                 (regexp-quote (format "%%%%%s%%%%" (nth 0 spec)))
                 (substring (prin1-to-string value) 1 -1)
                 content t t))))
      (with-temp-file my/local-file (insert content))
      (message "Создан %s" my/local-file))))

(defun my/local-file-ensure ()
  "Предложить создать `my/local-file', если его ещё нет."
  (unless (or noninteractive (daemonp) (file-exists-p my/local-file))
    (when (and (file-exists-p my/local-template)
               (y-or-n-p (format "Файл %s не найден. Создать его? " my/local-file)))
      (my/local-file-create))))

(my/local-file-ensure)
(load my/local-file 'noerror 'nomessage)

;; Пакеты: только встроенный package.el (GNU ELPA + MELPA). el-get больше не используется.
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
;; Свежий magit-section (зависимость org-roam) требует transient новее встроенного в Emacs 29.
(setq package-install-upgrade-built-in t)
(setq package-enable-at-startup nil)
(package-initialize)

;; На новой машине при первом запуске доставить всё нужное (нужна сеть), дальше сеть не нужна.
(defvar my/packages
  '(use-package corfu helm tabbar sr-speedbar multiple-cursors highlight dedicated
    markdown-mode org-roam))
;; Свежий corfu требует Emacs 29.1, а старых версий в MELPA/GNU ELPA нет:
;; на более старых Emacs ставим последнюю совместимую одним файлом из репозитория.
(defconst my/corfu-pinned-version "2.2")

(defun my/package-install-corfu-pinned ()
  "Установить corfu версии `my/corfu-pinned-version' из репозитория."
  (let ((file (expand-file-name (format "corfu-%s.el" my/corfu-pinned-version) temporary-file-directory)))
    (url-copy-file (format "https://raw.githubusercontent.com/minad/corfu/%s/corfu.el" my/corfu-pinned-version)
                   file t)
    (package-install-file file)))

(let (missing)
  (dolist (pkg my/packages)
    (unless (package-installed-p pkg)
      (push pkg missing)))
  (when missing
    (package-refresh-contents)
    (dolist (pkg (reverse missing))
      (if (not (and (eq pkg 'corfu) (version< emacs-version "29.1")))
          (package-install pkg)
        ;; Если не получилось -- конфиг работает и без corfu (дополнение в *Completions*)
        (condition-case err
            (my/package-install-corfu-pinned)
          (error (display-warning 'my (format "corfu не установлен: %S" err))))))
    ;; Зависимости свежего org-roam (только при его первой установке):
    ;; magit-section требует transient новее встроенного (по имени built-in не обновляется,
    ;; нужен package-desc из архива), а на Emacs < 29.1 (без встроенного sqlite)
    ;; emacsql работает только через модуль sqlite3.
    (when (memq 'org-roam missing)
      (unless (package-installed-p 'transient '(0 13))
        (package-install (cadr (assq 'transient package-archive-contents))))
      (when (and (version< emacs-version "29.1")
                 (not (package-installed-p 'sqlite3)))
        (package-install 'sqlite3)))))

;; Тема: lisp/themes/my-theme.el. Другая тема -- M-x load-theme, затем заменить строку ниже.
(add-to-list 'custom-theme-load-path (expand-file-name "lisp/themes" user-emacs-directory))
(load-theme 'my t)
(put 'narrow-to-region 'disabled nil)
(column-number-mode 1)
(display-time-mode 1)



(set-language-environment 'utf-8)
(setq default-input-method "russian-computer") ; set-language-environment сбрасывает его в rfc1345
;(setq slime-net-coding-system 'utf-8-unix)
(setq lisp-lambda-list-keyword-parameter-alignment t)
(setq lisp-lambda-list-keyword-alignment t)
(setq common-lisp-style-default 'modern)
(cua-mode t)
(setq x-select-enable-clipboard t) ;;Общий с ОС буфер обмена:
(tooltip-mode      -1)
(menu-bar-mode     -1)				;; отключаем графическое меню
(tool-bar-mode     -1)				;; отключаем tool-bar
;(scroll-bar-mode   -1)				;; отключаем полосу прокрутки
(blink-cursor-mode -1)				;; курсор не мигает
(setq use-dialog-box     nil)		;; никаких графических диалогов и окон - все через минибуфер
(setq redisplay-dont-pause t)		;; лучшая отрисовка буфера
(setq ring-bell-function 'ignore)	;; отключить звуковой сигнал
(delete-selection-mode t)			;; возможность удалить выделенный текст при вводе поверх
(electric-pair-mode    1)			;; автозакрытие {},[],() с переводом курсора внутрь скобок
(electric-indent-mode -1)			;; отключить индентацию  electric-indent-mod'ом
(setq inhibit-startup-message t)
(fset 'yes-or-no-p 'y-or-n-p)
(setq default-tab-width 4)
(setq make-backup-files nil)

;; Чтобы отлаживать если что-то не так работает
(setq debug-on-quit t)
(setq debug-on-error t)

(set-default 'truncate-lines t)

(setq ns-pop-up-frames nil)

(fringe-mode 4)						;; make the fringe thinner (default is 8 in pixels)
(show-paren-mode 1)
(setq show-paren-style 'expression)
(global-hl-line-mode t)
(setq search-highlight        t)
(setq query-replace-highlight t)

;; Require my functions file
(if (not (file-exists-p (expand-file-name "~/.emacs.d/lisp/my-functions.elc")))
    (byte-compile-file (expand-file-name "~/.emacs.d/lisp/my-functions.el")))
(load-file (expand-file-name "~/.emacs.d/lisp/my-functions.elc"))

(global-set-key (kbd "C-S-<down>") 'my-duplicate-block-after)
(global-set-key (kbd "C-S-<up>") 'my-duplicate-block-before)
(global-unset-key (kbd "C-d"))
(global-set-key (kbd "C-d") 'my-duplicate-block-before)
(global-set-key (kbd "M-<down>") 'my-move-block-down)
(global-set-key (kbd "M-<up>") 'my-move-block-up)
(global-set-key (kbd "M-d") 'my-kill-region)
(global-set-key (kbd "C-S-d") 'my-kill-region)

(add-to-list 'write-file-functions 'untabify-current-buffer)
(add-to-list 'write-file-functions 'delete-trailing-whitespace)

;;Движение по окнам
(global-set-key (kbd "M-s-<up>") 'windmove-up)
(global-set-key (kbd "M-s-<right>") 'windmove-right)
(global-set-key (kbd "M-s-<down>") 'windmove-down)
(global-set-key (kbd "M-s-<left>") 'windmove-left)

(global-set-key (kbd "C-}") 'enlarge-window-horizontally)
(global-set-key (kbd "C-{") 'shrink-window-horizontally)
(global-unset-key (kbd "M-A"))
(global-set-key (kbd "M-A") 'shrink-window)
(global-unset-key (kbd "C-<next>"))
(global-unset-key (kbd "M-V"))
(global-set-key (kbd "M-V") 'enlarge-window)
(global-unset-key (kbd "C-s"))
(global-set-key (kbd "C-s") 'save-buffer)

(define-key global-map (kbd "<S-down-mouse-1>") 'mouse-save-then-kill)

(when (and (display-graphic-p) (find-font (font-spec :name my-font)))
  (set-face-attribute 'default nil :font my-font :height my-font-height))

;; TlwgTypewriter
;; Ubuntu Mono
;; Liberation Mono
;; helv

;;Горячие клавиши
(global-set-key (kbd "M-s") 'term)
(global-set-key (kbd "M-g") 'goto-line)
(global-set-key (kbd "M-k") 'calculator)

(global-set-key (kbd "C-<mouse-4>") 'text-scale-increase)
(global-set-key (kbd "C-+") 'text-scale-increase)
(global-set-key (kbd "C-=") 'text-scale-increase)
(global-set-key (kbd "C-<mouse-5>") 'text-scale-decrease)
(global-set-key (kbd "C--") 'text-scale-decrease)
(global-set-key (kbd "C-0") (lambda()
			      (interactive)
			      (text-scale-increase 0)))

(global-set-key (kbd "C-x r") 'revert-buffer-with-coding-system)

(global-set-key (kbd "s-x") 'kill-rectangle)
(global-set-key (kbd "s-c") (lambda(start end)
			      (interactive "r")
			      (kill-rectangle start end)
			      (goto-char start)
			      (yank-rectangle)))
(global-set-key (kbd "s-v") 'yank-rectangle)

(global-unset-key (kbd "<escape>"))
(global-set-key (kbd "<escape>") 'keyboard-escape-quit)

(global-unset-key (kbd "C-t"))
(global-set-key (kbd "C-t") 'hlt-highlight-regexp-region)
(global-unset-key (kbd "M-t"))
(global-set-key (kbd "M-t") 'hlt-unhighlight-regexp-region)

(global-unset-key (kbd "C-x t"))
(global-set-key (kbd "C-x t") 'hlt-highlight-regexp-to-end)
(global-unset-key (kbd "C-x T"))
(global-set-key (kbd "C-x T") 'hlt-unhighlight-regexp-to-end)
(global-unset-key (kbd "C-x C-t"))
(global-set-key (kbd "C-x C-t") 'hlt-highlight-symbol)
(global-unset-key (kbd "C-x C-S-t"))
(global-set-key (kbd "C-x C-S-t") 'hlt-unhighlight-symbol)

(setq tab-stop-list (number-sequence 4 120 4))

;;Поиск и замена
(global-unset-key (kbd "M-f"))
(global-unset-key (kbd "C-r"))

(global-unset-key (kbd "M-d"))
(global-unset-key (kbd "C-S-d"))

(global-set-key (kbd "<f3>") 'isearch-forward)
(global-set-key (kbd "C-f") 'isearch-forward)
(global-set-key (kbd "<S-f3>") 'isearch-backward)

(define-key isearch-mode-map (kbd "<f3>") 'isearch-repeat-forward)
(define-key isearch-mode-map (kbd "<S-f3>") 'isearch-repeat-backward)

(global-set-key (kbd "M-f") 'isearch-forward-regexp)

(global-unset-key (kbd "C-h"))
(global-unset-key (kbd "M-h"))

(global-set-key (kbd "C-h") 'replace-string)
(global-set-key (kbd "M-h") 'replace-regexp)

(global-set-key (kbd "C-a") 'mark-whole-buffer)

(add-hook 'dired-mode-hook
	  (lambda()
	    (set (make-local-variable 'mouse-1-click-follows-link) nil)
	    (define-key dired-mode-map [mouse-1] 'dired-find-file)))

(defun find-current-tag()
  "Search for current tag at cursor position"
  (interactive)
  (let
      ((start 0)
       (end 0))
    (save-excursion
      (left-word 1)
      (setf start (point))
      (right-word 1)
      (setf end (point))
      (message (buffer-substring start end)))
    (find-tag (buffer-substring start end))))

(global-unset-key (kbd "M-."))
(global-set-key (kbd "M-.") 'find-current-tag)

(global-unset-key (kbd "C-$"))
(require 'dedicated)
(global-set-key (kbd "C-$") 'dedicated-mode)

(global-unset-key (kbd "C-b"))
(global-set-key (kbd "C-b") 'list-bookmarks)
(global-unset-key (kbd "C-,"))
(global-set-key (kbd "C-,") 'bookmark-set)
(global-unset-key (kbd "C-."))
(global-set-key (kbd "C-.") 'bookmark-jump)

;;‘a’ – show annotation for the current bookmark
;;‘A’ – show all annotations for your bookmarks
;;‘d’ – mark various entries for deletion (‘x’ – to delete them)
;;‘e’ – edit the annotation for the current bookmark
;;‘m’ – mark various entries for display and other operations, (‘v’ – to visit)
;;‘o’ – visit the current bookmark in another window, keeping the bookmark list open
;;‘C-o’ – switch to the current bookmark in another window
;;‘r’ – rename the current bookmark

(defun revert-buffer-no-confirm ()
  "Revert buffer without confirmation."
  (interactive) (revert-buffer t t))

(global-set-key (kbd "C-r") 'revert-buffer-no-confirm)

;; little help ;;
;; C-x <RET> r CHARSET - кодировку буфера изменить

;;русские буквы автоматически транслируются в соответствующие английские.
;; TODO это багует в helm-find-file, после нажатия на backspace заменяет одну букву на латиницу
(defun reverse-input-method (input-method)
  "Build the reverse mapping of single letters from INPUT-METHOD."
  (interactive
   (list (read-input-method-name "Use input method (default current): ")))
  (if (and input-method (symbolp input-method))
      (setq input-method (symbol-name input-method)))
  (let ((current current-input-method)
        (modifiers '(nil (control) (super) (meta) (control meta))))
    (when input-method
      (activate-input-method input-method))
    (when (and current-input-method quail-keyboard-layout)
      (dolist (map (cdr (quail-map)))
        (let* ((to (car map))
               (from (quail-get-translation
                      (cadr map) (char-to-string to) 1)))
          (when (and (characterp from) (characterp to))
            (dolist (mod modifiers)
              (define-key local-function-key-map
                (vector (append mod (list from)))
                (vector (append mod (list to)))))))))
    (when input-method
      (activate-input-method current))))

(reverse-input-method 'russian-computer)

(global-unset-key (kbd "C-x w"))
(global-set-key (kbd "C-x w") (lambda()
			      (interactive)
			      (kill-buffer)))

(setq default-major-mode 'text-mode)

(global-set-key (kbd "<f9>") 'compile)
(global-set-key [f11] 'toggle-fullscreen)

(add-hook 'ediff-load-hook
	  (lambda ()
	    (set-face-foreground ediff-current-diff-face-B "blue")
	    (set-face-background ediff-current-diff-face-B "red")
	    (make-face-italic ediff-current-diff-face-B)))

;; /remotehost:filename  RET (or /method:user@remotehost:filename)
;; tramp грузится только когда он реально понадобится
(with-eval-after-load 'tramp
  (setq tramp-default-method "ssh"))
(setq password-cache-expiry nil)

(require 'multiple-cursors)
(global-unset-key (kbd "M-m"))
(global-set-key (kbd "M-m") 'mc/edit-lines)
(global-set-key (kbd "C->") 'mc/mark-next-like-this)
(global-set-key (kbd "C-<") 'mc/mark-previous-like-this)
(global-set-key (kbd "C-c C-a") 'mc/mark-all-like-this)

;; Дополнение через completion-at-point (org-roam: внутри [[...; M-/ -- слова из открытых буферов)
;; с выпадающим списком corfu. auto-complete удалён.
(when (package-installed-p 'corfu)
  (use-package corfu
    :ensure t
    :custom
    (corfu-auto t)
    (corfu-auto-delay 0.15)
    :init
    (setq completion-styles '(basic substring))
    (global-corfu-mode 1)))

(global-unset-key (kbd "C-/"))
(global-set-key (kbd "C-/") 'comment-line)

(global-unset-key (kbd "C-e"))
(global-set-key (kbd "C-e") 'uncomment-region)

(global-set-key (kbd "<backtab>") 'un-indent-by-removing-4-spaces)

(add-hook 'shell-mode-hook 'my-shell-mode-hook)
(defun my-shell-mode-hook ()
  (setq comint-input-ring-file-name "~/.zsh_history")  ;; or bash_history
  (comint-read-input-ring t))

(put 'smart-beginning-of-line 'CUA 'move)

(global-set-key [home] 'smart-beginning-of-line)


(setq jit-lock-defer-time 0.1)
(setq mouse-wheel-scroll-amount '(2 ((shift) . 2)))
(setq mouse-wheel-progressive-speed nil)
(setq mouse-wheel-follow-mouse 't)
(setq scroll-conservatively 10000)
(setq scroll-margin 1)

(load-file (expand-file-name "~/.emacs.d/lisp/my-org-config.el"))
(load-file (expand-file-name "~/.emacs.d/lisp/my-tabbar-config.el"))
(load-file (expand-file-name "~/.emacs.d/lisp/my-speedbar-config.el"))
(load-file (expand-file-name "~/.emacs.d/lisp/my-helm-config.el"))

;; Настройки, сохранённые через Customize, перекрывают всё написанное выше.
(when (file-exists-p custom-file)
  (load custom-file 'noerror 'nomessage))
