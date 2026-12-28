---
title: "Linux Device Driver: GPIO"
tags: [linux, device_driver, gpio]
draft: false
date = "2026-12-28"
---

# GPIO

----
## cansleep

若 GPIO 無法以原子操作取值，則必須使用 gpiod_get_value_cansleep()。例如接在 IO Expander 之後。

+ 若 desc->gdev->can_sleep 被設置則 atomic 類型的 gpiod_get_value() 會拋出警告。
+ gpiod_get_value_cansleep() 中 might_sleep() 依賴 CONFIG_PREEMPT_VOLUNTARY。

drivers/gpio/gpiolib.c

```c
int gpiod_get_value(const struct gpio_desc *desc)
{
    ...
    WARN_ON(desc->gdev->can_sleep);
    ...
}

int gpiod_get_value_cansleep(const struct gpio_desc *desc)
{
    ...
    might_sleep();
    ...
}
```