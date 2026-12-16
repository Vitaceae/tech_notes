#!/bin/bash

test_dmesg() {
    systemctl is-active --quiet docker || { log "FAIL: Docker inactive"; exit 1; }
}