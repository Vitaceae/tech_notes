---
title: "Python Programming - Message Output"
tags: [programming, python]
draft: false
date = "2026-12-04"
---

# Message Output

訊息輸出相關

----
## print

Syntax

```
print(*objects, sep=' ', end='\n', file=sys.stdout, flush=False)
```


```python
message = "hello world"
val = 12.3

# 格式化輸出: f-string
# hello world, 12.3
print(f"message={message}, value={val:.1f}")

# 自定義分隔符號與結尾
# foo-bar~
print("foo", "bar", sep="-", end="~\n")

# 寫入檔案
with open("out.txt", "w", encoding="utf-8") as f:
    print("hello world", file=f)
```
