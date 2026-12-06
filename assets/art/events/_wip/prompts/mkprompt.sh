#!/bin/bash
# Prints the full image prompt for one event vignette (art bible Appendix B order):
# style block, the event's subject, the act's light and colour, the negatives.
# Usage: prompts/mkprompt.sh <event_id> <act file without .txt>
# The act file per event is listed in prompts/act_of.txt (smiths_mark and
# grooms_toast used act2_warm; brides_ring used act1 with its fire written into
# the subject; full_*.txt keep the first, v1, prompts as sent).
P="$(cd "$(dirname "$0")" && pwd)"
echo "$(cat "$P/style_block.txt") $(cat "$P/$1.txt") $(cat "$P/$2.txt") $(cat "$P/negatives.txt")" | tr '\n' ' ' | sed 's/  */ /g'
