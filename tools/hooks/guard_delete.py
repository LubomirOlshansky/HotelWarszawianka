#!/usr/bin/env python3
"""A Claude Code PreToolUse hook for Bash: blocks deletes that could reach outside the project.

Why (2026-12-04): a scratch script ran shutil.rmtree on a computed path that came out as `../`
from a worktree (a zsh loop's `set -- $pair` did not split), and all of the Mac's Developer folder
was deleted. tools/safe_rm.py is the one way to clear a folder; this hook stops the rest.

Blocks (exit 2, the reason on stderr):
  - `rm -r` / `-rf` / `-R` / `--recursive`, `find ... -delete` / `-exec rm`, and rmtree('...') in
    inline Python, when a target resolves to $HOME or above it, a home folder, `/` or a top-level
    folder, a Developer folder, the project folder or any folder above it (or the working
    folder), or when it ends in `..`; a glob (`dir/*`) is judged by its folder;
  - running a scratch script (a .py, .sh or .zsh outside the project's tools/, which
    tools/check_safe_delete.py covers) that calls rmtree or `rm -r` without tools/safe_rm.py;
  - inline Python that calls rmtree on a computed path (use safe_rm.safe_rmtree).
  - `rm -r $var` (or `$var/x`, `$(...)`) whose value can't be seen in the command: an unchecked
    computed path is how the Developer folder went; clear it with
    `python3 -I tools/safe_rm.py --root DIR "$var"` instead (the root is the escape hatch);
Warns (exit 0, a note for Claude and the user):
  - `set -- $var` in a command or script: in zsh it does NOT split words (use ${=var} or an array).
`cd DIR` and `NAME=value` earlier in the same command are followed.
It FAILS OPEN: a command it can't parse (bad quoting, an exception in the hook) is let through
(exit 0), so a bug here never blocks unrelated work. The repo's own tools are covered by
tools/check_safe_delete.py instead, which does not fail open.

Enable it in .claude/settings.json next to guard_godot.py:
  {"hooks": {"PreToolUse": [{"matcher": "Bash", "hooks": [{"type": "command",
    "command": "python3 -I \\"$CLAUDE_PROJECT_DIR\\"/tools/hooks/guard_delete.py"}]}]}}
Self-test: python3 -I tools/check_safe_delete.py (step `safedelete` of tools/verify.sh).
"""
from __future__ import annotations

import json
import os
import re
import shlex
import sys

TOOLS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, TOOLS)
from safe_rm import protected  # noqa: E402

SEPARATORS = {";", "&&", "||", "|", "&", "(", ")", "\n"}
WRAPPERS = {"sudo", "time", "exec", "nohup", "env", "command", "builtin", "xargs", "run", "nice"}
SET_SPLIT = re.compile(r"\bset\s+--\s+\$(\{\w+\}|\w+)(?=\s|;|$|\))")
RMTREE_LITERAL = re.compile(r"(?<![\w.])(?:shutil\.)?rmtree\(\s*(?:r?)(['\"])([^'\"]*)\1")
RMTREE_ANY = re.compile(r"(?<!safe_)(?<![\w])(?:shutil\.)?rmtree\s*\(")
SCRIPT_RM = re.compile(r"^\s*[^#\n]*\brm\s+(-[a-zA-Z]*[rR][a-zA-Z]*|--recursive)\b", re.M)
GLOB = set("*?[")


def _expand(token: str, env: dict[str, str]) -> str | None:
    """The token with ~ and $VARS filled in, or None when a value can't be known."""
    if token.startswith("~"):
        token = env.get("HOME", "~") + token[1:]

    def var(m: re.Match) -> str:
        name = m.group(1) or m.group(2)
        return env[name] if name in env else "\0"
    out = re.sub(r"\$\{(\w+)\}|\$(\w+)", var, token)
    if "\0" in out or "$" in out or "`" in out:
        return None
    return out


def _judge(target: str, env: dict[str, str], cwd: str, project: str) -> tuple[str, str]:
    """(block reason, warning) for one delete target."""
    bare = target.rstrip("/")
    if bare.split("/")[-1] in ("..", ".") or target in ("..", "."):
        return f"`{target}` ends in `{bare.split('/')[-1] or target}`: it deletes a parent or this folder", ""
    path = _expand(target, env)
    if path is None:
        return (f"can't see what `{target}` holds (a computed path); clear it with "
                "`python3 -I tools/safe_rm.py --root DIR PATH`, which checks it first"), ""
    if any(c in GLOB for c in path):
        head = path
        while head and any(c in GLOB for c in head):
            head = os.path.dirname(head.rstrip("/")) if "/" in head else ""
        path = head or "."
        glob_note = f" (the glob `{target}` empties it)"
    else:
        glob_note = ""
    path = os.path.normpath(os.path.join(cwd, path))
    head, name = os.path.split(path)
    real = os.path.join(os.path.realpath(head), name) if name else "/"
    why = protected(real, home=env.get("HOME"), repo=project, cwd=cwd)
    if why:
        return f"`{target}`: {why}{glob_note}", ""
    if glob_note and os.path.realpath(real) == os.path.realpath(project):
        return f"`{target}` empties the project folder", ""
    return "", ""


def _script_problems(path: str, project: str) -> tuple[str, list[str]]:
    """A scratch script's bare deletes (block) and zsh split traps (warn)."""
    real = os.path.realpath(path)
    if real.startswith(os.path.realpath(os.path.join(project, "tools")) + os.sep):
        return "", []
    try:
        if os.path.getsize(real) > 2_000_000:
            return "", []
        with open(real, encoding="utf-8", errors="replace") as f:
            text = f.read()
    except OSError:
        return "", []
    warns = [f"{path}: `set -- ${m.group(1)}` does not split words in zsh (use ${{={m.group(1).strip('{}')}}} or an array)"
             for m in SET_SPLIT.finditer(text)]
    if "safe_rm" not in text:
        if real.endswith(".py") and RMTREE_ANY.search(text):
            return (f"{path} calls shutil.rmtree directly. Scratch scripts clear folders only with "
                    "safe_rm.safe_rmtree(path, allowed_root) from tools/safe_rm.py (CLAUDE.md, Hard rules)"), warns
        if real.endswith((".sh", ".zsh", ".bash")) and SCRIPT_RM.search(text):
            return (f"{path} runs `rm -r`. Scratch scripts clear folders only with "
                    "`python3 -I tools/safe_rm.py --root DIR PATH` (CLAUDE.md, Hard rules)"), warns
    return "", warns


def _segments(line: str):
    lexer = shlex.shlex(line, posix=True, punctuation_chars=";&|()")
    lexer.whitespace_split = True
    seg: list[str] = []
    for tok in list(lexer) + [";"]:
        if tok in SEPARATORS or set(tok) <= set(";&|()"):
            if seg:
                yield seg
            seg = []
        else:
            seg.append(tok)


def check(command: str, cwd: str, project: str, env: dict[str, str]) -> tuple[list[str], list[str]]:
    """(block reasons, warnings) for one Bash command."""
    blocks: list[str] = []
    warns: list[str] = []
    env = dict(env)
    for m in SET_SPLIT.finditer(command):
        warns.append(f"`set -- ${m.group(1)}` does not split words in zsh: use ${{={m.group(1).strip('{}')}}} or an array")
    # Inline Python (python -c, heredocs): rmtree on a literal is judged, on anything else refused.
    inline = bool(re.search(r"\bpython[0-9.]*\b", command)) and bool(re.search(r"\s-c\b|<<", command))
    for m in (RMTREE_LITERAL.finditer(command) if inline else ()):
        why, _ = _judge(m.group(2), env, cwd, project)
        if why:
            blocks.append(f"rmtree {why}")
    literal_spans = [m.span() for m in RMTREE_LITERAL.finditer(command)]
    for m in RMTREE_ANY.finditer(command):
        if inline and not any(a <= m.start() < b for a, b in literal_spans) and "safe_rm" not in command:
            blocks.append("inline code calls rmtree on a computed path: use safe_rmtree(path, allowed_root) "
                          "from tools/safe_rm.py (CLAUDE.md, Hard rules)")
            break
    for line in command.splitlines() or [command]:
        try:
            segments = list(_segments(line))
        except ValueError:  # a quote spanning lines (a heredoc body): judged above by the regexes
            continue
        for seg in segments:
            words = list(seg)
            assigns = []
            while words and re.match(r"^\w+=", words[0]):
                assigns.append(words.pop(0))
            if not words:
                for a in assigns:  # NAME=value on its own: remembered for later words
                    k, v = a.split("=", 1)
                    val = _expand(v, env)
                    if val is not None:
                        env[k] = val
                    else:
                        env.pop(k, None)
                continue
            while words and (words[0] in WRAPPERS or words[0].startswith("-") and words[0] != "-"):
                words.pop(0)
            if not words:
                continue
            cmd = os.path.basename(words[0])
            args = words[1:]
            if cmd == "cd":
                target = _expand(args[0], env) if args else env.get("HOME")
                if target and target != "-":
                    cwd = os.path.normpath(os.path.join(cwd, target))
                continue
            if cmd == "rm":
                flags = [a for a in args if a.startswith("-") and a != "--"]
                if not any(f == "--recursive" or (not f.startswith("--") and set(f[1:]) & {"r", "R"}) for f in flags):
                    continue
                after = args.index("--") + 1 if "--" in args else None
                targets = args[after:] if after is not None else [a for a in args if not a.startswith("-")]
                for t in targets:
                    why, warn = _judge(t, env, cwd, project)
                    if why:
                        blocks.append(f"rm -r {why}")
                    if warn:
                        warns.append(warn)
                continue
            if cmd == "find" and ("-delete" in args or ("-exec" in args and "rm" in args)):
                starts = []
                for a in args:
                    if a.startswith(("-", "(", "!")):
                        break
                    starts.append(a)
                for t in starts or ["."]:
                    why, _ = _judge(t, env, cwd, project)
                    if why:
                        blocks.append(f"find -delete {why}")
                continue
            script = None
            if re.match(r"^(python3?(\.\d+)?|bash|zsh|sh)$", cmd):
                rest = [a for a in args if not a.startswith("-")]
                if rest and rest[0].endswith((".py", ".sh", ".zsh", ".bash")):
                    script = rest[0]
            elif words[0].endswith((".py", ".sh", ".zsh", ".bash")):
                script = words[0]
            if script:
                p = _expand(script, env)
                if p:
                    why, sw = _script_problems(os.path.join(cwd, p), project)
                    if why:
                        blocks.append(why)
                    warns.extend(sw)
    return blocks, warns


def main() -> int:
    try:
        data = json.load(sys.stdin)
        command = data.get("tool_input", {}).get("command", "")
        cwd = data.get("cwd") or os.getcwd()
        project = os.environ.get("CLAUDE_PROJECT_DIR") or os.path.dirname(TOOLS)
        blocks, warns = check(command, cwd, project, dict(os.environ))
    except Exception:  # never get in the way of a command it can't read
        return 0
    if blocks:
        print("guard_delete: blocked. " + " | ".join(dict.fromkeys(blocks)), file=sys.stderr)
        return 2
    if warns:
        note = "guard_delete: " + " | ".join(dict.fromkeys(warns))
        print(json.dumps({"systemMessage": note,
                          "hookSpecificOutput": {"hookEventName": "PreToolUse", "additionalContext": note}}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
