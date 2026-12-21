;; speedbar грузится при первом обращении (C-c s), а не на старте.
(defun my/speedbar-toggle ()
  "Показать/спрятать панель файлов слева."
  (interactive)
  (require 'sr-speedbar)
  (sr-speedbar-toggle))

(defun my/speedbar-refresh-off ()
  "Выключить автообновление панели файлов."
  (interactive)
  (require 'sr-speedbar)
  (setq speedbar-update-flag nil)
  (sr-speedbar-refresh-turn-off))

(global-set-key (kbd "C-c s") #'my/speedbar-toggle)
(global-set-key (kbd "C-x C-l") #'my/speedbar-refresh-off)

(setq sr-speedbar-right-side nil
      speedbar-show-unknown-files t
      speedbar-directory-unshown-regexp "^\\(CVS\\|RCS\\|SCCS\\|\\.\\.*$\\)\\'"
      speedbar-mode-hook (lambda ()
                           (sr-speedbar-refresh-turn-off)
                           (setq speedbar-update-flag nil)))

(with-eval-after-load 'speedbar
  (dolist (extension '(".c" ".cc" ".c++" ".h" ".sh"
                       ".py" ".pl" ".ruby" ".xml"
                       ".htm" ".html" ".css" ".php"
                       ".txt" ".md" ".org"))
    (speedbar-add-supported-extension extension)))
