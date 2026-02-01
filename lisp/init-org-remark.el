;;; init-org-remark.el --- UI Configuration -*- lexical-binding: t -*-
;;; Commentary:

(use-package org-remark
  :ensure t
  :bind (;; 绑定快捷键：选中文字后按 C-c o h 进行高亮
         ("C-c o h" . org-remark-mark)
         ;; 移除高亮
         ("C-c o r" . org-remark-remove))
  :config
  (org-remark-global-tracking-mode +1) ; 全局开启，自动保存高亮
  ;; 自定义高亮颜色：极其鲜艳的黄色
  (set-face-attribute 'org-remark-highlighter nil
                      :background "#f1fa8c" :foreground "#282c34"))

(provide 'init-org-remark)
;;; init-org-remark.el ends here
