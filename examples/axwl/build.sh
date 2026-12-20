#!/bin/sh

LIBRARY_PATH=/nix/store/fs0cbcpvy8ab6ihvqcsmzv39dpgxfxyf-libxkbcommon-1.13.2/lib:/nix/store/m52ljil72k8v41v2sjyzxnszrxr1s1s5-libdrm-2.4.134/lib \
  axionc --release -o axwl examples/axwl/axwl.axi
