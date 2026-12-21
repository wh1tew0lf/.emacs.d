;;; my-theme.el --- личная тёмная тема (load-theme 'my) (перенесена с color-theme-my-test) -*- lexical-binding: t; -*-

(deftheme my
  "Тёмная тема: фон #2b303b, сиренево-серый текст #b58dae.
Подкрутить отдельное лицо: M-x customize-face -> сохранить в тему,
либо (custom-theme-set-faces 'my ...) в init.el.")

(custom-theme-set-faces
 'my
 ;; Базовые
 '(default ((t (:background "#2b303b" :foreground "#b58dae"))))
 '(cursor ((t (:background "black"))))
 '(fringe ((t (:background "#2b303b"))))
 '(region ((t (:background "#424a53"))))
 '(secondary-selection ((t (:background "#584b88"))))
 '(highlight ((t (:background "#3b404b"))))
 '(isearch ((t (:background "#323a43" :foreground "brown4"))))
  '(show-paren-match ((t (:background "#323a43"))))
 '(show-paren-mismatch ((t (:background "purple" :foreground "white"))))
 '(mode-line ((t (:background "#323a43" :foreground "black" :box (:line-width -1 :style nil)))))
 '(mode-line-inactive ((t (:background "#2b303b" :foreground "grey80"
                            :box (:line-width -1 :color "grey40" :style nil) :weight light))))
 '(header-line ((t (:box nil :background "#232830" :foreground "grey90"))))
 '(minibuffer-prompt ((t (:foreground "cyan"))))
 '(trailing-whitespace ((t (:background "red"))))
 '(tooltip ((t (:background "lightyellow" :foreground "black"))))
 ;; Блоки кода и таблицы в org (как в старой теме; удалить строку, чтобы был общий моноширинный шрифт)
 '(fixed-pitch ((t (:family "courier"))))
 ;; Код (emacs-lisp в конфиге)
 '(font-lock-builtin-face ((t (:foreground "LightSkyBlue"))))
 '(font-lock-comment-face ((t (:foreground "#65737f"))))
 '(font-lock-constant-face ((t (:foreground "Aquamarine"))))
 '(font-lock-function-name-face ((t (:weight bold :foreground "#eccc87"))))
 '(font-lock-keyword-face ((t (:weight bold :foreground "#b58dae"))))
 '(font-lock-string-face ((t (:foreground "LightSalmon"))))
 '(font-lock-type-face ((t (:weight bold :foreground "#a2bf8a"))))
 '(font-lock-variable-name-face ((t (:foreground "#c0c5ce"))))
 '(font-lock-warning-face ((t (:weight bold :foreground "Pink"))))
 '(font-lock-preprocessor-face ((t (:foreground "gold"))))
 '(comint-highlight-input ((t (:weight bold))))
 '(comint-highlight-prompt ((t (:foreground "cyan"))))
 ;; Org
 '(org-level-1 ((t (:weight bold :underline nil :foreground "#eccc87"
                    :box (:line-width 1 :color "#eccc87" :style nil)))))
 '(org-level-2 ((t (:weight bold :underline t :foreground "#eccc87"))))
 '(org-level-3 ((t (:weight bold :underline nil :foreground "#eccc87"))))
 '(org-level-4 ((t (:weight normal :foreground "light gray"))))
 '(org-level-5 ((t (:weight normal :foreground "#b58dae"))))
 '(org-level-6 ((t (:weight normal :foreground "dim gray"))))
 '(org-level-7 ((t (:weight normal :foreground "DarkGray"))))
 '(org-level-8 ((t (:weight normal :foreground "DarkGray"))))
 ;; Speedbar
 '(speedbar-button-face ((t (:foreground "green3"))))
 '(speedbar-directory-face ((t (:foreground "#65737f"))))
 '(speedbar-file-face ((t (:foreground "#65737f"))))
 '(speedbar-highlight-face ((t (:background "#323a43"))))
 '(speedbar-selected-face ((t (:weight bold :background "#343d46" :foreground "#d1e1e8" :underline nil))))
 '(speedbar-tag-face ((t (:foreground "yellow"))))
  ;; Tab line (вкладки открытых буферов)
  '(tab-line ((t (:background "#1c1f26" :foreground "#65737f" :height 0.9))))
  '(tab-line-tab ((t (:background "#1c1f26" :foreground "#65737f"))))
  '(tab-line-tab-inactive ((t (:background "#1c1f26" :foreground "#65737f"
                            :box (:line-width 2 :color "#1c1f26" :style nil)))))
  '(tab-line-tab-inactive-alternate ((t (:background "#1c1f26" :foreground "#65737f"
                                       :box (:line-width 2 :color "#1c1f26" :style nil)))))
  '(tab-line-tab-current ((t (:background "#2b303b" :foreground "#dfe1e8"
                          :box (:line-width 2 :color "#2b303b" :style nil)))))
  '(tab-line-highlight ((t (:background "#323a43" :foreground "#dfe1e8"))))
  '(tab-line-tab-modified ((t (:background "#1c1f26" :foreground "#c6a1a2"
                            :box (:line-width 2 :color "#1c1f26" :style nil))))))

(provide-theme 'my)

;;; my-theme.el ends here
