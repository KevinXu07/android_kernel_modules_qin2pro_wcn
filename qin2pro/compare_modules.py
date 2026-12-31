#!/usr/bin/env python3
"""compare_modules.py <reference.ko> <new.ko>: list what the new module lost.

Shows device table entries (modinfo alias), parameters and message texts that
are only in the reference. Symbol CRCs do not reveal such differences. Exits 1
if an alias or a parameter is missing.
"""
import subprocess
import sys


def info(path, field):
    out = subprocess.run(["modinfo", "-F", field, path], capture_output=True, text=True, check=True)
    return set(out.stdout.split("\n")) - {""}


ref, new = sys.argv[1:3]
bad = 0
for field in ("alias", "parm"):
    for item in sorted(info(ref, field) - info(new, field)):
        print(f"MISSING {field}: {item}")
        bad = 1
data = open(new, "rb").read()
texts = subprocess.run(["strings", "-n", "8", "-d", ref], capture_output=True, text=True).stdout
for text in sorted(set(texts.split("\n"))):
    letters = sum(c.isalpha() or c in " _:%=" for c in text)
    if len(text) > 7 and letters > len(text) * 0.8 and text.encode() not in data:
        print(f"text only in the reference: {text}")
print("FAILED" if bad else "OK")
sys.exit(bad)
