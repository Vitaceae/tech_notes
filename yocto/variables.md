---
title: "Yocto Variables"
tags: [yocto]
draft: false
date = "2026-12-04"
---

# Yocto Variables

各種變數使用情境

----
## striplevel

和 SRC_URI 變數並用。控制 do_patch 任務時 .patch 或 .diff 需要忽略幾層前置目錄。對應 Linux 原生 patch 指令  
的 `-p<num>` 選項(例如 patch -p1)。假設 foo.patch 的程式碼路徑為:  

```bash
--- root/foo/bar.c
+++ root/foo/bar.c
```

但工作區檔案路徑 不包含前置目錄 root，即 foo/bar.c，必須在打補丁時截斷第一層目錄:

```python
SRC_URI += "file://foo.patch;striplevel=1"
```