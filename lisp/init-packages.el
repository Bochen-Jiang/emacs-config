;;; init-packages.el --- Package management -*- lexical-binding: t -*-
;;; Commentary:
;; 包管理器配置 - 自动修复签名错误版
;;; Code:

(require 'package)

;; ============================================
;; 1. 软件源设置
;; ============================================

(setq package-archives
      '(("melpa"  . "https://melpa.org/packages/")
        ("gnu"    . "https://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")))

;; 优先使用 MELPA (新版本)
(setq package-archive-priorities
      '(("melpa"  . 10)
        ("gnu"    . 5)
        ("nongnu" . 0)))

;; ============================================
;; 2. 初始化包系统
;; ============================================

(unless (bound-and-true-p package--initialized)
  (package-initialize))

;; ============================================
;; 3. 自动修复 GPG 签名错误 (关键修复)
;; ============================================

;; 如果没有安装 keyring 更新包，先临时禁用签名检查来安装它
(unless (package-installed-p 'gnu-elpa-keyring-update)
  (message "⚠️ 正在处理 GPG 签名问题，临时禁用检查...")

  ;; 1. 临时禁用签名检查
  (setq package-check-signature nil)

  ;; 2. 刷新并安装
  (condition-case nil
      (progn
        (package-refresh-contents)
        (package-install 'gnu-elpa-keyring-update))
    (error (message "❌ 自动安装 keyring 失败，请稍后手动重试")))

  ;; 3. 恢复稍微宽松的检查 (允许无签名，但检查有的签名)
  (setq package-check-signature 'allow-unsigned))

;; 确保加载 keyring
(with-eval-after-load 'package
  (require 'gnu-elpa-keyring-update nil t))

;; ============================================
;; 4. 引导安装 use-package
;; ============================================

(unless (package-installed-p 'use-package)
  (message "正在安装 use-package...")
  (package-refresh-contents)
  (package-install 'use-package))

(eval-when-compile
  (require 'use-package))

;; use-package 全局配置
(setq use-package-always-ensure t
      use-package-expand-minimally t)

;; ============================================
;; 5. Native Compilation (提升性能)
;; ============================================

(when (boundp 'comp-deferred-compilation-deny-list)
  (setq package-native-compile t)
  (setq native-comp-async-report-warnings-errors nil))

(provide 'init-packages)
;;; init-packages.el ends here
