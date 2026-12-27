#!/usr/bin/env python3
import re
import subprocess
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
INIT_FILE = REPO_ROOT / "sql" / "00_setup" / "01_session_settings.hql"


def clean_sql(text: str) -> str:
    text = text.replace("\r\n", "\n").replace("\r", "\n")
    lines = [line for line in text.split("\n") if not re.match(r"^\s*--", line)]
    return "\n".join(lines).strip()


def read_hql(path_str: str) -> str:
    p = Path(path_str)
    if p.is_file():
        return p.read_text(encoding="utf-8")
    if path_str.startswith("/sql/") or path_str.startswith("/data/"):
        mapped = REPO_ROOT / path_str.lstrip("/")
        if mapped.is_file():
            return mapped.read_text(encoding="utf-8")
    res = subprocess.run(
        ["docker", "exec", "hive4", "cat", path_str],
        capture_output=True,
        text=True,
        check=True,
    )
    return res.stdout


def main() -> int:
    args = sys.argv[1:]
    extra_args = []
    sql_parts = []
    use_init = True

    i = 0
    while i < len(args):
        arg = args[i]
        if arg == "-e" and i + 1 < len(args):
            sql_parts.append(args[i + 1])
            i += 2
        elif arg.startswith("-e="):
            sql_parts.append(arg[3:])
            i += 1
        elif arg == "-f" and i + 1 < len(args):
            sql_parts.append(read_hql(args[i + 1]))
            i += 2
        elif arg.startswith("-f="):
            sql_parts.append(read_hql(arg[3:]))
            i += 1
        elif arg == "--no-init":
            use_init = False
            i += 1
        else:
            extra_args.append(arg)
            i += 1

    if not sql_parts and not sys.stdin.isatty():
        piped = sys.stdin.read()
        if piped.strip():
            sql_parts.append(piped)

    if not sql_parts:
        print("Usage: ./scripts/hq.sh [-e 'SQL' | -f /sql/file.hql] [beeline options]", file=sys.stderr)
        return 1

    chunks = []
    if use_init and INIT_FILE.is_file():
        init_sql = clean_sql(INIT_FILE.read_text(encoding="utf-8"))
        if init_sql:
            chunks.append(init_sql if init_sql.endswith(";") else init_sql + "\n;")

    for part in sql_parts:
        cleaned = clean_sql(part)
        if cleaned:
            chunks.append(cleaned if cleaned.endswith(";") else cleaned + "\n;")

    cmd = [
        "docker", "exec",
        "-e", "TERM=dumb",
        "-e", "JAVA_TOOL_OPTIONS=-Dorg.jline.terminal.provider=dumb -Dorg.jline.terminal.dumb=true",
        "hive4",
        "beeline",
        "-u", "jdbc:hive2://localhost:10000/default",
        "-n", "hive",
        "--silent=true",
        *extra_args,
        "-e", "\n".join(chunks),
    ]
    return subprocess.run(cmd, stdin=subprocess.DEVNULL).returncode


if __name__ == "__main__":
    sys.exit(main())
