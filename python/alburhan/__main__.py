import sys

from .cli import main

raise SystemExit(main(["alburhan", *sys.argv[1:]]))
