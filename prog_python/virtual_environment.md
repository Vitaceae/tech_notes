---
title: "Python Programming - Virtual Environment"
tags: [programming, python]
draft: false
date = "2026-12-04"
---

# Virtual Environment

虛擬工作環境

```bash
# 建立虛擬環境資料夾 venv
$ python3 -m venv venv

# 啟用虛擬環境。套件會安裝到 venv 目錄。
$ source venv/bin/activate

# 查看指令路徑，確認已啟用虛擬環境
(venv) $ which python
```

建立虛擬環境後欲使用本機環境套件，加上 `--system-site-packages`

----
## Problems

>   (venv) $ pip install -r requirements.txt --no-index --find-links venv_packages >> setup.log  
>   ERROR: Could not find a version that satisfies the requirement lxml>=4.6.0 ...  
>   ERROR: No matching distribution found for lxml>=4.6.0  

```bash
(venv) $ pip install lxml
```

或改用指定解釋器: python -m 將指定模組視為腳本來執行；加入目前工作目錄至搜尋路徑，以模組方式載入。

```bash
(venv) $ python -m pip install lxml
```

>   (venv) $ pip install -r requirements.txt --no-index --find-links venv_packages >> setup.log  
>   ...  
>   ERROR: Could not find a version that satisfies the requirement Pillow (from versions: none)  
>   ERROR: No matching distribution found for Pillow

```bash
# good
(venv) $ python -m pip install Pillow
```

>   WARNING: Retrying ... [SSL: CERTIFICATE_VERIFY_FAILED] certificate verify failed ...

```bash
$ python -m pip install --upgrade pip --trusted-host pypi.org --trusted-host files.pythonhosted.org
```