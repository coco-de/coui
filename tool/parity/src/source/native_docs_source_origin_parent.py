"""Fixed Native source-origin parent entry; run with Python -m from repo root.

Uses the same kernel-admitted canonical parent and ordinary Native producer.
No entry override, verifier callback, offered proof flag or offline authority.
"""
from tool.parity.src.source.native_docs_live_source_parent import main_source_origin


if __name__ == "__main__":
    raise SystemExit(main_source_origin())
