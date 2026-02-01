;;; init-pdf.el --- PDF 夜间模式完美配置 -*- lexical-binding: t -*-

;; 1. macOS 环境变量修复 (确保能找到编译工具和 LibreOffice)
(let ((path-helper (if (file-exists-p "/opt/homebrew/bin") "/opt/homebrew" "/usr/local")))
  (setenv "PATH" (concat path-helper "/bin:" (getenv "PATH")))
  (add-to-list 'exec-path (concat path-helper "/bin")))

;; 2. PDF-Tools 核心配置
(use-package pdf-tools
  :ensure t
  :init
  ;; 启动加载器 (如果编译好了就直接用，没编译好会提示)
  (pdf-loader-install)

  :config
  (require 'pdf-view) ;; 防止加载报错

  ;; ============================================================
  ;; 🎨 核心设置：夜间模式颜色配置
  ;; ============================================================
  ;; car (左边) 是文字颜色，cdr (右边) 是背景颜色
  ;; 推荐配色：深灰背景 + 浅灰文字 (保护眼睛，不刺眼)
  (setq pdf-view-midnight-colors '("#dcdcdc" . "#1e1e1e")))


;; ============================================================
;; ⚡️ 自动化：打开 PDF 时要做的事情 (放在最外层以确保绝对生效)
;; ============================================================

;; 定义一个启动设置函数
(defun my/pdf-view-setup ()
  "当进入 PDF 模式时自动运行的设置"
  (display-line-numbers-mode -1) ;; 1. 关掉行号
  (pdf-view-midnight-mode 1))    ;; 2. 强制开启夜间模式 (1=开启)

;; 将该函数挂载到钩子上 (无论插件何时加载，只要打开 PDF 就执行)
(add-hook 'pdf-view-mode-hook 'my/pdf-view-setup)

;; 强制关联 pdf 后缀
(add-to-list 'auto-mode-alist '("\\.pdf\\'" . pdf-view-mode))


;; 3. 记住阅读位置 (下次打开自动跳转到上次看的地方)
(use-package pdf-view-restore
  :ensure t
  :after pdf-tools
  :hook (pdf-view-mode . pdf-view-restore-mode))

;; 4. Word/PPT 自动转 PDF 功能
(defvar my/soffice-path "/Applications/LibreOffice.app/Contents/MacOS/soffice")
(defun my/autoview-doc-as-pdf ()
  (let* ((filename (buffer-file-name))
         (pdf-name (concat (file-name-sans-extension filename) ".pdf")))
    (when (and (file-exists-p my/soffice-path)
               (or (not (file-exists-p pdf-name))
                   (file-newer-than-file-p filename pdf-name)))
      (message "正在转换文档...")
      (call-process my/soffice-path nil nil nil "--headless" "--convert-to" "pdf" filename "--outdir" (file-name-directory filename)))
    (if (file-exists-p pdf-name)
        (progn (kill-buffer) (find-file pdf-name))
      (message "转换失败"))))

(add-to-list 'auto-mode-alist '("\\.pptx?\\'" . my/autoview-doc-as-pdf))
(add-to-list 'auto-mode-alist '("\\.docx?\\'" . my/autoview-doc-as-pdf))

(use-package openwith
  :ensure t
  :config
  (openwith-mode t)

  ;; 这里改成了 "open -a Skim"
  (setq openwith-associations '(("\\.pdf\\'" "open -a Skim" (file)))))

(provide 'init-pdf)
