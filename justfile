default: check

nixopts := ""

update:
    nix {{nixopts}} flake update

build:
    nix {{nixopts}} build

format:
    shopt -s globstar && nix {{nixopts}} fmt *.nix

check: format
    nix {{nixopts}} flake check

run:
    nix {{nixopts}} run

import:
    rm -rf local/mystore
    nix run .#import-joplin -- local/2026-11-14.jex
