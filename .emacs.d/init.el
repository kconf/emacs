;;; init.el --- Minimalist Modern Emacs Config -*- lexical-binding: t; -*-

;;; 1. 包管理初始化
(require 'package)
(setq package-archives
      '(("gnu"    . "https://mirrors.tuna.tsinghua.edu.cn/elpa/gnu/")
        ("nongnu" . "https://mirrors.tuna.tsinghua.edu.cn/elpa/nongnu/")
        ("melpa"  . "https://mirrors.tuna.tsinghua.edu.cn/elpa/melpa/")))
(package-initialize)
(unless package-archive-contents
  (package-refresh-contents))

(require 'use-package)
(setq use-package-always-ensure t)

;;; 2. 基础手感与内置功能（零依赖）
(use-package emacs
  :ensure nil
  :config
  (load-theme 'modus-vivendi-tinted t) ; 内置高质量暗色主题（亮色可用 modus-operandi）
  (global-display-line-numbers-mode 1)
  (setq display-line-numbers-type 'relative) ; Vim 党标配相对行号
  (global-hl-line-mode 1)
  (electric-pair-mode 1)               ; 自动括号配对
  (save-place-mode 1)                  ; 记住上次光标位置
  (recentf-mode 1)                     ; 记录最近打开的文件

  ;; 关键：当外部 Terminal 中的 AI Agent 修改文件时，自动静默刷新 Buffer
  (global-auto-revert-mode 1)
  (setq global-auto-revert-non-file-buffers t)

  ;; 保持目录整洁，不在项目里生成 ~ 和 # 备份文件
  (setq make-backup-files nil
        auto-save-default nil
        create-lockfiles nil)

  ;; 缩进习惯
  (setq-default indent-tabs-mode nil
                tab-width 4)

  ;; Emacs 30+ 内置按键提示
  (which-key-mode 1)
  (setq which-key-idle-delay 0.4)

  ;; 启动完成后恢复正常的 GC 阈值
  (add-hook 'emacs-startup-hook
            (lambda () (setq gc-cons-threshold (* 2 1000 1000)))))

;; 终端剪贴板由 xclip 自动选择系统后端。
(use-package xclip
  :config
  (xclip-mode 1))

;; 跨会话保存文件缓冲区的撤销历史。
(use-package undo-fu-session
  :pin nongnu
  :config
  (undo-fu-session-global-mode 1))

;;; 3. Vim 键位体系 (Evil + SPC 空格引导 + jj 退出)
(use-package evil
  :init
  (setq evil-want-integration t
        evil-want-keybinding nil
        evil-want-C-u-scroll t
        evil-undo-system 'undo-redo) ; 使用 Emacs 28+ 原生撤销系统
  :config
  (evil-mode 1)
  ;; 让 ESC 键在各种提示框下都能干净退出
  (define-key evil-normal-state-map [escape] 'keyboard-quit))

(use-package evil-escape
  :after evil
  :pin nongnu
  :custom
  (evil-escape-key-sequence "jj")
  (evil-escape-delay 0.25)
  (evil-escape-lighter nil)
  :config
  (add-hook 'evil-escape-inhibit-functions
            (lambda () (not (evil-insert-state-p))))
  (evil-escape-mode 1))

(use-package evil-surround
  :after evil
  :config
  (global-evil-surround-mode 1))

(use-package evil-collection
  :after evil
  :config
  (evil-collection-init))

;;; Tree-sitter 文本对象（基于内置 treesit）
(use-package evil-textobj-tree-sitter
  :after evil
  :config
  ;; 函数: vaf / yaf / daf / cif ... 与 vif / yif / dif ...
  (define-key evil-outer-text-objects-map "f"
              (evil-textobj-tree-sitter-get-textobj "function.outer"))
  (define-key evil-inner-text-objects-map "f"
              (evil-textobj-tree-sitter-get-textobj "function.inner"))
  ;; 参数/实参: vaa / yaa / daa ... 与 via / yia / dia ...
  (define-key evil-outer-text-objects-map "a"
              (evil-textobj-tree-sitter-get-textobj "parameter.outer"))
  (define-key evil-inner-text-objects-map "a"
              (evil-textobj-tree-sitter-get-textobj "parameter.inner"))
  ;; 类/结构体: vac / yac ... 与 vic / yic ...
  (define-key evil-outer-text-objects-map "c"
              (evil-textobj-tree-sitter-get-textobj "class.outer"))
  (define-key evil-inner-text-objects-map "c"
              (evil-textobj-tree-sitter-get-textobj "class.inner"))
  ;; 在函数之间跳转: ]f / [f 到下一个/上一个函数开头, ]F / [F 到结尾
  (define-key evil-normal-state-map (kbd "]f")
              (lambda () (interactive)
                (evil-textobj-tree-sitter-goto-textobj "function.outer")))
  (define-key evil-normal-state-map (kbd "[f")
              (lambda () (interactive)
                (evil-textobj-tree-sitter-goto-textobj "function.outer" t)))
  (define-key evil-normal-state-map (kbd "]F")
              (lambda () (interactive)
                (evil-textobj-tree-sitter-goto-textobj "function.outer" nil t)))
  (define-key evil-normal-state-map (kbd "[F")
              (lambda () (interactive)
                (evil-textobj-tree-sitter-goto-textobj "function.outer" t t))))

(use-package general
  :after evil
  :config
  (general-create-definer my/leader-keys
    :states '(normal visual motion)
    :keymaps 'override
    :prefix "SPC")

  (my/leader-keys
    "SPC" '(execute-extended-command :which-key "M-x")
    "b b" '(consult-buffer :which-key "切换 Buffer")
    "b d" '(kill-current-buffer :which-key "关闭当前 Buffer")
    "/"   '(consult-ripgrep :which-key "全局搜索 (rg)")
    "q q" '(save-buffers-kill-terminal :which-key "退出 Emacs")
    ;; 文件与窗口
    "f f" '(affe-find :which-key "模糊查找文件")
    "f s" '(save-buffer :which-key "保存文件")
    "f r" '(consult-recent-file :which-key "最近文件")
    "w v" '(split-window-right :which-key "左右分屏")
    "w s" '(split-window-below :which-key "上下分屏")
    "w d" '(delete-window :which-key "关闭窗口")
    "w o" '(delete-other-windows :which-key "最大化当前窗口")
    ;; 项目 (内置 project.el)
    "p p" '(project-switch-project :which-key "切换项目")
    "p f" '(project-find-file :which-key "项目内找文件")
    ;; Git
    "g g" '(magit-status :which-key "Magit 状态")
    ;; 代码与 LSP (内置 eglot)
    "c a" '(eglot-code-actions :which-key "Code Actions")
    "c r" '(eglot-rename :which-key "重命名符号")
    "c f" '(eglot-format :which-key "格式化代码")
    "c d" '(eldoc-doc-buffer :which-key "查看文档")
    ;; 终端
    "t t" '(my/toggle-terminal :which-key "显示或隐藏终端")
    "z z" '(suspend-frame :which-key "挂起")))

;;; 4. 现代极简补全套件 (Vertico + Orderless + Marginalia + Consult + Corfu)
(use-package vertico
  :init (vertico-mode 1))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

(use-package marginalia
  :init (marginalia-mode 1))

(use-package consult)

(use-package affe
  :commands affe-find)

(use-package corfu
  :custom
  (corfu-auto t)                 ; 输入时自动弹出补全
  (corfu-auto-delay 0.15)
  (corfu-auto-prefix 2)
  (corfu-cycle t)
  :init
  (global-corfu-mode 1))

;;; 5. 编程环境 (内置 Tree-sitter + 内置 Eglot)
(use-package treesit
  :ensure nil
  :custom
  ;; Emacs 31 支持遇到缺失的语法时自动下载编译，并自动切换到 *-ts-mode
  (treesit-auto-install-grammar 'always)
  (treesit-enabled-modes t))

(use-package zig-mode
  :mode ("\\.\\(?:zig\\|zon\\)\\'" . zig-mode))

(use-package eglot
  :ensure nil
  :hook ((python-base-mode
          c-mode c++-mode c-ts-mode c++-ts-mode
          js-base-mode typescript-ts-base-mode
          rust-mode rust-ts-mode
          go-mode go-ts-mode
          zig-mode) . eglot-ensure)
  :custom
  (eglot-autoshutdown t)         ; 关闭最后一个相关文件时自动关闭 LSP
  (eglot-events-buffer-size 0))  ; 禁用事件日志以提升性能

;;; 6. 写作与文档 (Markdown + Quarto)
(use-package markdown-mode
  :mode ("\\.md\\'" . gfm-mode)
  :custom
  (markdown-command "pandoc"))

(use-package quarto-mode
  :mode ("\\.qmd\\'" . poly-quarto-mode))

;;; 7. Git 与终端
(use-package magit
  :commands magit-status)

(use-package eat
  :commands eat eat-other-window
  :bind (("<f12>" . my/toggle-terminal)
         :map eat-char-mode-map
         ("<f12>" . my/toggle-terminal))
  :custom
  (eat-kill-buffer-on-exit t)
  :init
  (defun my/toggle-terminal ()
    "Show or hide Eat in a bottom window of the current frame."
    (interactive)
    (require 'eat)
    (if-let* ((window (get-buffer-window eat-buffer-name)))
        (quit-window nil window)
      (let ((display-buffer-overriding-action
             '((display-buffer-in-side-window)
               (side . bottom)
               (window-height . 0.3))))
        (eat-other-window)))))
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages
   '(affe consult corfu eat evil evil-collection evil-escape evil-surround
             evil-textobj-tree-sitter general magit marginalia markdown-mode
             orderless quarto-mode undo-fu-session vertico xclip zig-mode)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
