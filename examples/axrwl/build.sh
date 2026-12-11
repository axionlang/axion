#!/usr/bin/env bash

cd examples/axrwl/core && nix build -o result && cd ../../..
LIBRARY_PATH=$PWD/examples/axrwl/core/result/lib   axionc/target/release/axionc -o axrwl examples/axrwl/axrwl.axi
