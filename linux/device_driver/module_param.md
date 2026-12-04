---
title: "Linux Device Driver: module_param"
tags: [linux, device_driver]
draft: false
date = "2026-12-04"
---

# module_param

傳遞參數給模組的框架。

Syntax

```c
//name: parameter name
//type: data type: byte, short, ushort, int, uint, long, ulong, charp, bool, invbool
//perm: access permissions of the corresponding sysfs files
//      - 0644
//      - macro like S_IRUSR, S_IRUGO, S_IWUSR ... in stat.h
module_param(name, type, perm)

//nump: a pointer to an int variable (&count) or NULL; number of elements in para array
module_param_array(para, type, nump, perm) 
```

Example

```c
static unsigned int foo = 0;
module_param(foo, uint, S_IRUGO);

static int bar[3];
static int n_bar;
module_param_array(bar, int, &n_bar, S_IRUGO);
```

Usage

```bash
$ insmod demo.ko foo="10" bar=3,5,7
```