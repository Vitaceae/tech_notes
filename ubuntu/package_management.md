---
title: "Ubuntu Package Management"
tags: [ubuntu, linux]
draft: false
date = "2026-12-04"
---

# Package Management

套件管理、安裝相關。

----
## 指定安裝特定套件版本

透過 deadsnakes PPA 套件庫安裝舊版 Python 3.11

```bash
$ sudo apt update
$ sudo apt install -y software-properties-common
$ sudo add-apt-repository -y ppa:deadsnakes/ppa
$ sudo apt update
$ sudo apt install -y python3.11 python3.11-venv python3.11-dev
```