;;; init-all-the-icons.el --- All-the-icons configuration -*- lexical-binding: t -*-
;;; Commentary:
;; 纯 all-the-icons 核心库配置
;; 注意：首次在新机器上使用，请手动运行 M-x all-the-icons-install-fonts
;;; Code:

(message "🎨 配置 all-the-icons...")

(use-package all-the-icons
  :ensure t
  :if (display-graphic-p) ; 只有在图形界面 (GUI) 下才加载，终端下加载会导致乱码
  :config
  ;; -------------------------------------------------------------------------
  ;; 字体安装检测
  ;; -------------------------------------------------------------------------
  ;; 我们不自动安装，因为下载会阻塞启动且需要交互。
  ;; 这里只做检查，如果缺字体，会在 *Messages* 中提示。
  (unless (find-font (font-spec :name "all-the-icons"))
    (display-warning 'all-the-icons
                     "⚠️ 图标字体未安装！图标将无法显示。
请运行命令: M-x all-the-icons-install-fonts"
                     :warning))

  (message "✅ all-the-icons 加载完成"))

;; -------------------------------------------------------------------------
;; Dired 图标支持 (可选)
;; -------------------------------------------------------------------------
;; 如果你想让 Dired (文件管理器) 也显示图标，请取消下面这段的注释。
;; 注意：如果你在 init-filetree.el 中使用了 treemacs-icons-dired，这里就不需要了，
;; 否则可能会出现双重图标。

;; (use-package all-the-icons-dired
;;   :ensure t
;;   :if (display-graphic-p)
;;   :hook (dired-mode . all-the-icons-dired-mode))

(provide 'init-all-the-icons)
;;; init-all-the-icons.el ends here
