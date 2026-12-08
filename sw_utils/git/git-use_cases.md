---
title: "Git Use Cases"
tags: [git]
draft: false
date = "2026-12-08"
---

# Git Use Cases

記錄各種情境使用範例

----
## Searching

```bash
# 列出最後作者為本人的分支
$ git for-each-ref \
    --sort=-committerdate refs/remotes/ \
    --format='%(committerdate:short) | %(authorname) | %(refname:short)' | \
    grep "$(git config user.name)"
```