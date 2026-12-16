#!/bin/bash

test_systemd_service() {
    systemctl is-active --quiet docker || { echo "Failed(${FUNCNAME[0]})"; exit 1; }
}