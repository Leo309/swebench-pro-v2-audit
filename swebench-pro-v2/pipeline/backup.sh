#!/bin/bash
# copy code + results (without bulky raw stdout) to the shared project folder
cd "$(dirname "$0")/.." && tar -cf - --exclude='run-script-stdout.txt' --exclude='*.pyc' pipeline prompts runs | tar -xf - -C /mnt/project-files/swebench-pro-audit/
