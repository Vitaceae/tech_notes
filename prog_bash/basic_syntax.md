---
title: "Bash Basic Syntax"
tags: [programming, bash]
draft: false
date = "2026-12-15"
---

# Bash Basic Syntax

一般 bash 命令。

----
## Pipe

使用 time 量測管線總處理時間。

+ `{ ... }`: Command Grouping，將多個指令群組化。

```bash
$ time ( foo.sh & bar.sh &; wait )

$ time cat foo.log | grep "error" | wc -l
# 回傳最後命令回傳值的 logic NOT
$ time ! cat foo.log | grep "error" | wc -l

# 分別儲存指令輸出與 time 命令輸出
$ { time grep "error" foo.log | wc -l > output.txt; } 2> time_output.txt
```

----
## Compound Command

### for

```bash
for item in item_1 item_2 item_3; do
    echo "item: $item"
done

for i in {1..5}; do
    echo "iter: $i"
done

for i in {0..10..2}; do
    echo "even number: $i"
done

for i in $(seq 1 2 9); do
    echo "odd number: $i"
done
```

C-style loop

```bash
for (( i = 0; i < 5; i++ )); do
    echo "i = $i"
done
```

batch processing

```bash
for file in *.log; do
    [ -e "$file" ] || continue
    echo "processing $file"
done
```

遞迴尋找檔案；使用 for f in $(find ...) 判斷時，若檔名包含空白會被拆開。

```bash
while IFS= read -r -d '' file; do
    echo "found $file"
done < <(find ./src -type f -name "*.sh" -print0)
```

迭代陣列

```bash
arr=("elm1" "elm2" "elm3")
for i in "${arr[@]}"; do
    echo "element: $i"
    # show index
    #echo "index=[$i], value=${arr[$i]}"
done
```

Command Substitution

```bash
for br in $(git branch --format='%(refname:short)'); do
    echo "branch=$br"
done
```

### case

```bash
case ${val} in
    *foo* | *bar* )
        ...
        ;;
esac
```

### select

少用

```bash
echo "choose option"
select my_opt in "A" "B" "C" "D"; do
    echo "Option selected: $my_opt"
    case $my_opt in
        "A" | "C" | "D")
            echo "Wrong"
            break
            ;;
        "B")
            echo "Correct"
            break
            ;;
        *)
            echo "bad input"
    esac
done
```

### ( command )

在 subshell 中執行 command，避免影響主 shell 環境變數。

### (( expr ))

求值。等價 `let "expr"`。

### [[ expr ]]

`[ ... ]` 等價 `test` 指令，`[[ ... ]]` 支援條件敘述以及轉譯 `>`, `<=`, `&&`, `||` 等符號。

```bash
[ -n ${val} -a ${val} -gt 4 ]
# 等價
[[ -n ${val} && ${val} > 4 ]]
```

----
## Array

```bash
arr=("foo" 3 bar)
arr[4]="foobar"

# foo 3 bar foobar
echo ${arr[@]}

# 3
echo ${arr[1]}

function split() {
    m1=$1
    m2=$2
    m3=$3
    m4=$4
}

# m1: foo 3 bar foobar
# m2:
# m3:
# m4:
split "${arr[*]}"

# m1: foo
# m2: 3
# m3: bar
# m4: foobar
split "${arr[@]}"

# arr[]: foo bar foobar
unset arr[1]

# delete the whole array
unset arr[@]
unset arr[*]
```

----
## expansion

|expansion              |description    |
|:----------------------|:--------------|
|${foo}                 |展開變數|
|${!foo}                |將變數值作為新變數再取其值|
|${!prefix*}            |回傳所有以 prefix 為開頭的變數名|
|${#foo}                |回傳變數值長度|
|${foo:-bar}            |foo 為 null 時回傳 bar|
|${foo:+bar}            |foo 非 null 時回傳 bar|
|${foo:=bar}            |foo 為 null 時回傳 bar 並賦值 foo 為 bar|
|${foo:?bar}            |foo 為 null 時輸出錯誤訊息 "bar"|
|${foo:offset}          |從 foo 變數值 offset 位置處回傳字串|
|${foo:offset:length}   |從 foo 變數值 offset 位置處回傳長度length的字串|
|${foo#bar}             |從頭首次匹配；e.g. foo=a.b.c; ${foo#*.} 刪除最先匹配到的 . 之前字元，即 b.c|
|${foo##bar}            |從頭最後匹配；e.g. foo=a.b.c; ${foo##*.} 刪除最後匹配到的 . 之前字元，即 c|
|${foo%bar}             |從尾首次匹配|
|${foo%%bar}            |從尾最後匹配|
|${foo/pattern/string}  |最短匹配 pattern 並替換為 string|
|${foo//pattern/string} |最長匹配 pattern 並替換為 string|

----
## Redirection

### Here Documents

讀取指定來源直到指定 delimiter 分隔符的前一行。不包含結尾空白。

```bash
$ cat <<EOF
> line 1
> line 2
> line 3
> EOF

line 1
line 2
line 3
```

動態建立檔案

```bash
$ text="hello world"
$ cat > ./foo.txt <<EOF
> ${text}
> EOF

$ cat ./foo.txt
hello world
```

### Here Strings

展開變數，做為後續命令的標準輸入。

```bash
$ printf -v foo "hello\nworld"
$ echo "$foo"
hello
world
$ grep "world" <<< ${foo}
world
```

----
## declare

等價 `typeset`(deprecated)。用於宣告變數、設定變數屬性和型態、檢視變數與函式。  
使用 `-` 啟用屬性，使用 `+` 取消屬性。

+ i: 整數。賦值時可算術運算: `declare -i sum=1+2*3`。
+ r: 唯讀。無法 unset，類似 `readonly`。
+ x: 匯出環境變數。等同 `export`。
+ a: 以數字索引存取的索引陣列。`declare -a arr=(a b c)`。
+ A: 以鍵值存取的關聯陣列。`declare -A dict=([key]="val")`。
+ l/u: 轉換大小寫。賦值時轉為小寫(l)或大寫(u)。
+ g: 全域作用域。在函式內部操作全域變數。
+ p: 顯示屬性與值。`declare -p PATH`。
+ f/F: 函式。f 顯示已定義的函式名與內容；F 只顯示函式名。