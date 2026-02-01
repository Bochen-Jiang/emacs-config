;;; init.el --- Main Emacs configuration -*- lexical-binding: t -*-
;;; Commentary:
;; 模块化 Emacs 配置 - 主入口文件
;;; Code:

;; ========================================
;; 性能优化和基础设置
;; ========================================
(when (version< emacs-version "27.1")
  (error "This configuration requires Emacs 27.1 or later"))

(setq gc-cons-threshold (* 128 1024 1024))
(setq read-process-output-max (* 4 1024 1024))
(add-to-list 'load-path (expand-file-name "lisp" user-emacs-directory))

;; 如果你没有安装过 use-package，也需要在这里安装
(unless (package-installed-p 'use-package)
  (package-refresh-contents)
  (package-install 'use-package))

;; ========================================
;; 安全模块加载函数
;; ========================================
(defun safe-require (feature)
  "安全加载模块，如果文件不存在则跳过"
  (let ((file-path (expand-file-name (format "init-%s.el" feature)
                                    (expand-file-name "lisp" user-emacs-directory))))
    (condition-case err
        (if (file-exists-p file-path)
            (progn
              (require (intern (format "init-%s" feature)))
              (message "✅ 加载模块: init-%s.el" feature))
          (message "⚠️ 跳过模块: init-%s.el (文件不存在)" feature))
      (error
       (message "❌❌ 加载失败: init-%s.el - %s" feature (error-message-string err))))))

;; ========================================
;; 立即启用基础功能
;; ========================================
(global-display-line-numbers-mode 1)
(show-paren-mode 1)
(electric-pair-mode 1)

;; ========================================
;; 模块加载顺序 (调整部分)
;; ========================================

;; 1. 核心层 (必须最先)
(safe-require 'packages)

;; 2. 基础编辑层
(safe-require 'completion)
(safe-require 'editing)
(safe-require 'navigation)
(safe-require 'auto-save)
(safe-require 'yasnippet)

;; 3. 项目与界面层
(safe-require 'project)
(safe-require 'filetree)
(safe-require 'git)
(safe-require 'window)
(safe-require 'treesit)
(safe-require 'ui)        ; 统一在此处加载 UI，不要在延迟里重复加载

;; 4. 生产力与语言环境 (核心：添加了 org 模块)
(safe-require 'org)       ; 加载你的 Org-mode, Obsidian 联动配置
(safe-require 'cpp)
(safe-require 'python)

;; 5. 延迟加载的功能 (不影响启动速度)
(run-with-idle-timer 1 nil (lambda () (safe-require 'debugging)))
(run-with-idle-timer 1 nil (lambda () (safe-require 'pdf)))

;; ========================================
;; 最终设置
;; ========================================
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(load custom-file 'noerror)

(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold (* 20 1024 1024))
            (message "✨ Emacs Ready! All modules loaded.")))

(when (require 'server nil t)
  (unless (server-running-p) (server-start)))

;; 别再弹出这个警告窗口了，让它在后台静默编译
(setq native-comp-async-report-warnings-errors 'silent)

(provide 'init)
;;; init.el ends here
