;;; init-python.el --- Python development configuration -*- lexical-binding: t -*-
;;; Commentary:
;; Python 开发环境配置

;;; Code:

;; ========================================
;; Python 模式基础配置
;; ========================================

(use-package python
  :mode (("\\.py\\'" . python-mode)
         ("\\.pyx\\'" . python-mode)
         ("SConstruct\\'" . python-mode)
         ("SConscript\\'" . python-mode))
  :hook ((python-mode . (lambda () 
                          (setq indent-tabs-mode nil)
                          (my/python-setup-keybindings)))
         (python-mode . lsp-deferred))
  :config
  ;; Python 解释器设置
  (setq python-shell-interpreter "python3"
        python-shell-interpreter-args "-i"
        python-shell-prompt-regexp "In \\[[0-9]+\\]: "
        python-shell-prompt-output-regexp "Out\\[[0-9]+\\]: "
        python-indent-offset 4
        python-fill-column 79)

  ;; IPython 补全设置（如果可用）
  (setq python-shell-completion-setup-code
        "from IPython.core.completerlib import module_completion")
  (setq python-shell-completion-string-code
        "';'.join(get_ipython().Completer.all_completions('''%s'''))\n"))

;; ========================================
;; LSP Python 支持
;; ========================================

(use-package lsp-python-ms
  :after (lsp-mode python)
  :hook (python-mode . (lambda ()
                         (require 'lsp-python-ms)
                         (lsp-deferred)))
  :config
  (setq lsp-python-ms-auto-install-server t
        lsp-python-ms-python-executable-cmd "python3"))

;; ========================================
;; 虚拟环境支持
;; ========================================

(use-package pyvenv
  :after python
  :config
  (setq pyvenv-mode-line-indicator '(pyvenv-virtual-env-name (" [venv:" pyvenv-virtual-env-name "] ")))
  (pyvenv-mode 1)

  (defun my/pyvenv-auto-activate ()
    "自动激活项目虚拟环境"
    (when (and (projectile-project-p)
               (file-exists-p (expand-file-name "pyvenv.cfg" (projectile-project-root))))
      (pyvenv-workon (file-name-nondirectory (directory-file-name (projectile-project-root))))))
  
  (add-hook 'projectile-switch-project-hook 'my/pyvenv-auto-activate))

;; ========================================
;; 测试框架
;; ========================================

(use-package python-pytest
  :after python
  :config
  (setq python-pytest-executable "python3 -m pytest"
        python-pytest-verbose t))

;; ========================================
;; 代码质量工具
;; ========================================

(use-package py-isort
  :after python
  :config
  (setq py-isort-options '("--profile" "black")))

(use-package python-black
  :after python
  :config
  (setq python-black-command "black"
        python-black-extra-args '("--line-length=88")))

;; ========================================
;; 快捷键绑定（安全版本）
;; ========================================

(defun my/python-setup-keybindings ()
  "安全设置 Python 模式快捷键"
  (when (boundp 'python-mode-map)
    ;; 代码执行
    (define-key python-mode-map (kbd "C-c C-c") 'python-shell-send-buffer)
    (define-key python-mode-map (kbd "C-c C-r") 'python-shell-send-region)
    (define-key python-mode-map (kbd "C-c C-z") 'python-shell-switch-to-shell)
    (define-key python-mode-map (kbd "C-c C-l") 'python-shell-send-file)
    
    ;; 代码导航
    (define-key python-mode-map (kbd "M-.") 'lsp-find-definition)
    (define-key python-mode-map (kbd "M-,") 'lsp-find-references)
    
    ;; 测试
    (define-key python-mode-map (kbd "C-c t f") 'python-pytest-function)
    (define-key python-mode-map (kbd "C-c t c") 'python-pytest-class)
    (define-key python-mode-map (kbd "C-c t m") 'python-pytest-method)
    (define-key python-mode-map (kbd "C-c t p") 'python-pytest-project)
    
    ;; 代码质量
    (define-key python-mode-map (kbd "C-c i") 'py-isort-buffer)
    (define-key python-mode-map (kbd "C-c f") 'python-black-buffer)))

;; ========================================
;; 调试配置
;; ========================================

(defun my/python-debug-setup ()
  "Python 调试设置"
  (setq-local dap-python-executable "python3"
              dap-python-default-debug-port 5678))

(add-hook 'python-mode-hook 'my/python-debug-setup)

;; ========================================
;; 项目配置
;; ========================================

(defun my/python-project-setup ()
  "Python 项目设置"
  (when (projectile-project-p)
    (let ((project-root (projectile-project-root)))
      (setq-local python-shell-virtualenv-path project-root)
      (setq-local python-shell-extra-pythonpaths (list project-root)))))

(add-hook 'python-mode-hook 'my/python-project-setup)

;; ========================================
;; 辅助函数
;; ========================================

(defun my/python-run-file ()
  "运行当前 Python 文件"
  (interactive)
  (python-shell-send-buffer))

(defun my/python-open-repl ()
  "打开 Python REPL"
  (interactive)
  (python-shell-switch-to-shell))

(defun my/python-setup-venv (venv-name)
  "设置虚拟环境"
  (interactive "sVirtual environment name: ")
  (pyvenv-workon venv-name))

;; ========================================
;; 与 projectile 集成
;; ========================================

(defun my/python-project-find-venv ()
  "查找项目虚拟环境"
  (when (projectile-project-p)
    (let ((project-root (projectile-project-root)))
      (when (file-exists-p (expand-file-name "pyvenv.cfg" project-root))
        (file-name-nondirectory (directory-file-name project-root))))))

;; 自动激活项目虚拟环境
(add-hook 'projectile-after-switch-project-hook
          (lambda ()
            (when-let ((venv (my/python-project-find-venv)))
              (pyvenv-workon venv))))

;; ========================================
;; 最终设置
;; ========================================

(defun my/python-final-setup ()
  "Python 模式最终设置"
  (setq-local comment-auto-fill-only-comments t)
  (setq-local fill-column 79)
  (setq-local tab-width 4))

(add-hook 'python-mode-hook 'my/python-final-setup)

(provide 'init-python)
;;; init-python.el ends here

