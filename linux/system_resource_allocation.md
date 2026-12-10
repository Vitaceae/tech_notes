---
title: "Linux System Resource Allocation"
tags: [linux]
draft: false
date = "2026-12-10"
---

# Linux System Resource Allocation

----
## CPU Resource

+ CPUWeight, CPUQuota
    + cgroups v2
    + Operation level 作用層級: process group
    + 對象是 systemd unit 或整個 control group，無論 fork 多少子行程或執行緒，都共享額度和權重。
+ nice
    + traditional scheduling priority
    + Operation level 作用層級: individual process/thread
    + 控制同一個服務內部不同執行緒間的優先權
    + 例如讓寫入執行緒優先權高於備份執行緒

|特性		|CPUWeight					|CPUQuota				|nice								|
|:----------|:--------------------------|:----------------------|:----------------------------------|
|本質		|相對權重(1~10000, 預設 100)	|絕對上限(如 50%, 200%)	|相對排程優先級(-20 ~ +19)			|
|系統閒置	|允許使用 100% CPU			|不允許超過設定上限		|允許使用 100% CPU					|
|系統滿載	|依權重比例分配				|依上限限制				|依優先權執行；低優先權可能被大幅延遲	|
|影響子行程	|群組分攤額度				|群組共享上限			|子行程繼承設定，建立多行程可變相搶佔	|