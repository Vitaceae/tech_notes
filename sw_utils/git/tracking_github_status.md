---
title: "Tracking Github Status"
tags: [git]
draft: false
date = "2026-12-08"
---

# Tracking Github Status

追蹤 Github 服務是否異常

+ [GitHub Status API](https://www.githubstatus.com/api/v2)

```bash
# 檢查目前服務狀態
$ curl -s https://www.githubstatus.com/api/v2/summary.json | \
    jq '.status | "\(.indicator): \(.description)"'

# 檢查歷史異常紀錄
$ curl -s https://www.githubstatus.com/api/v2/incidents.json | \
    jq '.incidents[] | {impact, created_at}'
```