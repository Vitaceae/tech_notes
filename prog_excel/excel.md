---
title: "Excel Programming"
tags: [programming, excel]
draft: false
date = "2026-12-27"
---

# Excel

+ Named Range: 選取範圍, 左上角名稱方塊(一般為 cell 名)輸入名稱
    + 公式::名稱管理員
    + 公式::定義名稱
+ 引用
    + INDIRECT(ADDRESS(ROW(),MATCH("類型",$A$1:$Z$1,0),4))
+ 型態轉換
    + 欄位索引值轉字母: CHAR(var_col+64+1)
    + 16 進制: HEX2DEC()
+ 陣列範圍參數
    + 假設 my_row=7, 選取 A7:J7
        + INDIRECT(ADDRESS(my_row,1,4)):INDIRECT(ADDRESS(my_row,10,4))
        + OFFSET(A1,my_row,,,10)
    + 從 my_row, my_col 選取相鄰兩欄
        + INDIRECT(ADDRESS(my_row, my_col, 4)):INDIRECT(ADDRESS(my_row+10, my_col+1, 4))
        + OFFSET(A1, my_row, my_col, 10, 2)

----
## 參照/引用

### 參考儲存格 OFFSET

Syntax

```vba
OFFSET(REF_CELLS, MOV_Y, MOV_X, EXPAND_Y, EXPAND_X)
```

範例

```vba
OFFSET(B2,,,3,4)        'result B2:E4
OFFSET(B2,0,0,3,4)      'result B2:E4
OFFSET(B2,2,3,,)        'result E4
OFFSET(B2,2,3,1,1)      'result E4
OFFSET(B2,2,3,3,4)      'result E4:H6, E4 為參照向右共四格向下共三格
OFFSET(B2:C2,2,3,3,4)   'result E4:H6, E4 為參照向右共四格向下共三格
```

### 擴展來源表格範圍

|     |A    |B      |
|:----|:----|:------|
|1    |NAME |SCORE  |
|2    |Alex |100    |
|3    |Bob  |50     |
|4    |Chris|70     |
|5    |David|       |

```vba
'匹配名字為 Alex 的儲存格並計算總分
'names: 名字儲存格陣列
'scores: 分數儲存格陣列
=LET(
    names,OFFSET($A$2,0,0,COUNTA(A:A)-1,1),
    scores,OFFSET($B$2,0,0,COUNTA(B:B)-1,1),
    SUMIF(names,"Alex",scores)
)
```

### 參考當前 CELL

```vba
'當前 cell 值
INDIRECT(ADDRESS(ROW(),COLUMN(),4))

'回傳當前 cell 欄寬: 以 A1 為起點，相對偏移量為 A1 到當前 cell，行列變化時可自動適應。
CELL("width",OFFSET($A$1,ROW()-1,COLUMN()-1))
```

### 跨表單引用

```vba
Sheet1!A1               '直接引用表單 Sheet1 中的儲存格 A1
INDIRECT("Sheet1!A1")   '間接引用表單 Sheet1 中的儲存格 A1
SUM(Sheet1:Sheet3!A1)   '加總表單 Sheet1 到 Sheet3 的三個 A1 儲存格
VLOOKUP("名稱",Sheet1!A1:B10,2,FALSE)     '在 A1:A10 中尋找欄位值為 "名稱" 的列索引, 回傳 B1:B10 中該列的欄位值
```

----
## 日期


```vba
'Basic formula
NOW()
TODAY()

'判斷今天日期是否超過 2025/01/01
IF(TEXT(TODAY()+14,"yyyy/dd/mm")>"2025/01/01","true","false"),
```

### 遞增日期

1. 第一個 cell 輸入日期
2. 左上角選取欄位範圍, e.g., A2:A100
3. 選取 常用::填滿::數列
    + 類型=日期
    + 日期單位=(opt)
    + 間距值=(opt), 終止值=(empty)

### 計算距離到期日剩餘月數

```vba
=LET(
    expired,"2031/11/04",
    DATEDIF(TODAY(),expired,"m"),
)
```

----
## 條件判斷

```vba
IF(COND, TRUE_ACT, FALSE_ACT)

'判斷 A1 是否為空儲存格
IF(A1<>"",B1+C1,"")     '若 A1 不為空, 則運算 B1+C1
IF(ISBLANK(A1),"true","false")
IF(LEN(A1)=0,"true","false")
```

----
## 查詢/匹配

+ HLOOKUP/VLOOKUP 使用遍歷法, 查詢到滿足條件的第一筆即停止
+ LOOKUP 使用二分法, 直到滿足條件的最後一個值才停止

### MATCH

```vba
MATCH("pattern",$A$1:$Z$1,0)    '在 A1:Z1 中匹配欄位值為 "pattern" 的儲存格, 回傳行索引
```

### LOOKUP

```vba
'列查詢; 需先排序(升序)
LOOKUP(VALUE, AREA)
LOOKUP(H2,C2:D19)       '查詢 C2:C19 中欄位值等同 H2 的列索引, 回傳 D2:D19 中該列的欄位值

'精確列查詢, 不須排序; 回傳不大於查詢值的最後一組數字
'   TRUE: 欄位相符, 0/1=0
'   FALSE: 欄位不符; 0/0=NAN
LOOKUP(1,0/(AREA=VALUE), RESULT_AREA)
'   TRUE: 欄位相符(非空), 1/1=1
'   FALSE: 欄位不符(空); 1/0=NAN
LOOKUP(2,1/($C$5:C9<>""),$C$5:C9)

'多條件匹配查詢; 不需排序
LOOKUP(1, 0/(AREA_1=VALUE_1)*(AREA_2=VALUE_2)..., RESULT_AREA)

'反向查詢; 需排序
LOOKUP(VALUE, SOURCE_ROW, RESULT_ROW)

'反向精確查詢, 不需排序
LOOKUP(1,0/(C2:C19=H8),B2:B19)

'   G2: 分數值
'   {;}: 常數組, 分號左邊是下限值, 右邊是映射值, 區間下限值需升序排列
LOOKUP(G2,{0,50,100,150,200,250;"L0","L1","L2","L3","L4","L5"})

' ROW(1:9) 即 {1;2;3;4;5;6;7;8;9}
' -LEFT 負號: 將數字字串轉換為數值, 將文字字串轉換成錯誤值
        + -LEFT(N1,ROW(1:9)) e.g. -{"1";"0";"a";"b";"c";"d;"e";"f";"g"} 即 {-1;-10;#VALUE!;#VALUE!;#VALUE!;#VALUE!;#VALUE!;#VALUE!;#VALUE!;}
        + -LOOKUP 負號: 將負數值轉正
        + 此例也可將 1 改為 0, 因 0 比任一負數值大
-LOOKUP(1,-LEFT(N1,ROW(1:9)))

從列/欄索引值定義範圍: VLOOKUP(""&val_lookup&"",ADDRESS(my_row+1,my_col):ADDRESS(my_row+10,my_col+1),2,FALSE)
```

```vba
=LET(
    stock_symbol,INDIRECT(ADDRESS(ROW(),1,4)),
    listed,VLOOKUP(""&stock_symbol&"",stock_price!$A:$B,2,FALSE),
    otc,VLOOKUP(stock_symbol,otc_price!$A:$B,2,FALSE),
    IF(stock_symbol="","N/A",IF(ISNA(listed),otc,listed))
)
```

----
## 字串處理

|   |A      |
|:--|:------|
|1  |2025   |

```vba
CONCAT($A$1,"/01/01")   '合併字串為 "2025/01/01"
```

----
## 製表

### Stacked Bar Chart 堆疊直條圖

1. 選取資料範圍
2. Tab-Insert::Insert Column or Bar Chart::Stacked Column

![create_stacked_bar_chart](inc/create_stacked_bar_chart.jpg)

若堆疊欄位行列錯置，先轉置資料:  
1. 選取待轉置的資料範圍
2. 在新位置貼上轉置數據

![create_transposed_data](inc/create_transposed_data.jpg)

ref: [Microsoft: Transpose (rotate) data from rows to columns or vice versa](https://support.microsoft.com/en-us/office/transpose-rotate-data-from-rows-to-columns-or-vice-versa-3419f2e3-beab-4318-aae5-d0f862209744)

----
## Stock

Example: [retrive stock data](inc/stock.xlsx)

指定儲存格儲存美股標的資料

![Convert to stock data](inc/stock_cell.png)

指定工作表匯入台股上市/上櫃資料  
+ 上市: https://histock.tw/stock/rank.aspx?m=0&d=0&p=all
+ 匯率: https://www.cathaybk.com.tw/cathaybk/personal/product/deposit/currency-billboard/
+ 櫃買: https://www.tpex.org.tw/zh-tw/esb/trading/info/pricing.html

![Import stock data](inc/tai_stock_data.png)

----
## Examples

右欄為查詢值, 查詢 (my_row, my_col) 開始的 n x 2 表格

```vba
=LET(
    val_lookup, INDIRECT(ADDRESS(ROW(),COLUMN()+1,4)),
    my_row, MATCH("標題列",A:A),
    my_col, MATCH("標題2",INDIRECT(ADDRESS(my_row,1,4)):INDIRECT(ADDRESS(my_row,20,4))),
    VLOOKUP(""&val_lookup&"",INDIRECT(ADDRESS(my_row+1,my_col,4)):INDIRECT(ADDRESS(my_row+10,my_col+1,4)),2,FALSE)
)
```

|sheet1 |       |       |       |
|:-----:|:-----:|:-----:|:------|
|       |A      |B      |C      |
|1      |       |       |       |
|2      |       |title2 |title  |
|3      |       |       |       |
|4      |symbol |total2 |current|
|5      |       |       |       |

|sheet2 |       |       |       |
|:------|:------|:------|:------|
|       |A      |B      |C      |
|1      |symbol |filter |10     |
|2      |symbol |       |20     |
|3      |       |       |30     |
|4      |symbol |filter |40     |

1. 於相對單元格位置 (row=r_current, col=1) 取值為 symbol
2. 在 sheet2 中匹配 col=A 值為 symbol, col=B 值為 "filter", 加總 col=C 處之值 (10+40)
3. 從當前 col 往上尋找值為 "title" 的單元格 row 值 r_title=2
4. 從 r_title 所在處往左尋找值為 "title2" 的單元格 col 值 c_title2=B
5. 從 (row=r_current, col=c_title2) 取值 total2
6. 計算 total2 - total