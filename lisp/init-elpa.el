;;; init-elpa.el --- ELPA package management -*- lexical-binding: t -*-
;;; Commentary:
;; ELPA/MELPA 包管理配置 - 包含 GPG 自动修复与镜像设置
;; (此文件替代 init-packages.el)

;;; Code:

(require 'package)

;; ============================================
;; 1. 包源设置 (Mirrors)
;; ============================================

(setq package-archives
      '(("melpa"  . "https://melpa.org/packages/")
        ("gnu"    . "https://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")))

;; [可选] 中国大陆用户推荐使用清华镜像以提升速度 (取消下方注释即可)
;; (setq package-archives
;;       '(("melpa"  . "https://mirrors.tuna.tsinghua.edu.cn/elpa/melpa/")
;;         ("gnu"    . "https://mirrors.tuna.tsinghua.edu.cn/elpa/gnu/")
;;         ("nongnu" . "https://mirrors.tuna.tsinghua.edu.cn/elpa/nongnu/")))

;; 设置优先级：MELPA > GNU > NonGNU
;; 确保安装的是最新版本的插件，而不是 Emacs 内置的旧版
(setq package-archive-priorities
      '(("melpa"  . 10)
        ("gnu"    . 5)
        ("nongnu" . 0)))

;; ============================================
;; 2. 初始化与 GPG 修复 (关键)
;; ============================================

(unless (bound-and-true-p package--initialized)
  (package-initialize))

;; 自动修复 GPG 签名错误 ("Failed to verify signature")
(unless (package-installed-p 'gnu-elpa-keyring-update)
  (message "⚠️ 检测到 keyring 缺失，正在尝试自动修复签名问题...")
  (setq package-check-signature nil)  ; 临时禁用检查
  (condition-case nil
      (progn
        (package-refresh-contents)
        (package-install 'gnu-elpa-keyring-update))
    (error (message "❌ Keyring 安装失败，请检查网络")))
  (setq package-check-signature 'allow-unsigned)) ; 恢复为较宽松的安全检查

;; ============================================
;; 3. Use-Package 安装与配置
;; ============================================

(unless (package-installed-p 'use-package)
  (package-refresh-contents)
  (package-install 'use-package))

(eval-when-compile
  (require 'use-package))

(setq use-package-always-ensure t      ; 也就是默认所有包都自动安装
      use-package-expand-minimally t   ; 加快启动速度
      use-package-verbose nil)

;; Native Compilation 优化 (Emacs 28+)
(when (boundp 'comp-deferred-compilation-deny-list)
  (setq package-native-compile t)
  (setq native-comp-async-report-warnings-errors nil))

;; ============================================
;; 4. 自动更新包 (Auto Update)
;; ============================================

(use-package auto-package-update
  :bind ("C-c u" . auto-package-update-now) ; 绑定快捷键手动更新
  :config
  (setq auto-package-update-delete-old-versions t
        auto-package-update-hide-results t
        auto-package-update-prompt-before-update t ; 更新前询问，防止启动时卡死
        auto-package-update-interval 7) ; 每7天提示一次

  ;; 不要在启动时强制运行，改为由用户决定或空闲时运行
  ;; (auto-package-update-maybe)
  )

;; ============================================
;; 5. 辅助工具
;; ============================================

;; Diminish: 隐藏 modeline 上烦人的 minor mode 名称 (如 "Ivy", "Undo-Tree" 等)
(use-package diminish
  :ensure t)

(provide 'init-elpa)
;;; init-elpa.el ends here
