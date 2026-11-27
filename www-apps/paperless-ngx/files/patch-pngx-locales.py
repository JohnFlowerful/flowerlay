#!/usr/bin/env python3
# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2
import argparse
import re
import sys
from collections import defaultdict
from pathlib import Path


# hard-code these here rather than dealing with bash quoting and regex
OPERATIONS = {
    "django": {
        "content_regex": r'(^LANGUAGES = \[)(.*?)(^\])',
        "block_regex": r'^\s+\("[^"]+", _\("[^"]+"\)\),\s*?.*',
        "tag_regex": r'^\s+\("([^"]+)"',
    },
    "typescript": {
        "content_regex": r'(^const LANGUAGE_OPTIONS = \[)(.*?)(\])',
        "block_regex": r'^\s*\{[^{}]*\},?',
        "tag_regex": r"code: '([^']+)'",
    },
    "regdata": {
        "import_regex": r"^import (locale[A-Za-z]+) from '(@angular/common/locales/[^']+)'$",
        "regdata_regex": r"^registerLocaleData\((locale[A-Za-z]+)(?:, *'([^']*)')?\)$",
    },
}


def comma_separated_list(value: str) -> list[str]:
    items = [item.strip() for item in value.split(",") if item.strip()]
    if not items:
        raise argparse.ArgumentTypeError(
            "must contain at least one value"
        )

    return items


def parse_args():
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--op",
        choices=OPERATIONS,
        required=True,
        help="Kind of replacement to perform",
    )
    parser.add_argument("--tags", type=comma_separated_list, required=True)
    parser.add_argument("target_file",)
    return parser.parse_args()


def main():
    args = parse_args()
    op = OPERATIONS[args.op]

    if args.op in ("django", "typescript"):
        patch_variable(tags=args.tags, target_file=args.target_file, var=op)
    elif args.op == "regdata":
        patch_regdata(tags=args.tags, target_file=args.target_file, var=op)
    else:
        sys.exit(f"unhandled operation: {args.op}")


def load_text(path_str: str) -> tuple[Path, str]:
    path = Path(path_str)
    return path, path.read_text(encoding="utf-8")


def save_text(path: Path, text: str) -> None:
    path.write_text(text, encoding="utf-8")


def replace_match_span(text: str, matches: list[re.Match], repl: str) -> str:
    if not matches:
        raise ValueError("no matches to replace")
    return text[: matches[0].start()] + repl + text[matches[-1].end():]


def search_or_die(pattern, text, where, *, flags=0):
    m = re.search(pattern, text, flags)
    if not m:
        sys.exit(f"no match for {pattern!r} in {where}")
    return m


def patch_variable(tags: list[str], target_file: str, var: dict):
    path, text = load_text(target_file)

    content = search_or_die(var["content_regex"], text, path,
                            flags=re.M | re.S)

    head, body, tail = content.groups()
    m = re.match(r'^(\w+)', head)
    if not m:
        sys.exit(f"could not determine variable name from {head!r}")
    varname = m.group(1)

    # split into object into blocks
    blocks = re.findall(var["block_regex"], body, re.M)
    if not blocks:
        sys.exit(f"could not split variable using regex: '{var["block_regex"]}'")

    # keep only the requested tags
    keep_blocks = []
    found_tags = []
    for b in blocks:
        m = re.search(var["tag_regex"], b)

        if m and m.group(1) in tags:
            keep_blocks.append(b)
            found_tags.append(m.group(1))

    if not keep_blocks:
        sys.exit(
            "no match found for tags: "
            + ", ".join(tags)
        )

    # check the tags we were provided. ensure we have a corresponding entry in
    # target_file
    missing = [t for t in tags if t not in found_tags]
    if missing:
        sys.exit(
            f"the following language tags are not present in '{varname!r}': "
            + ", ".join(missing)
        )

    new_text = replace_match_span(
        text, [content], head + "\n".join(keep_blocks) + "\n" + tail
    )

    save_text(path, new_text)


def patch_regdata(tags: list[str], target_file: str, var: dict):
    path, text = load_text(target_file)

    # make a dict:
    # {"af": {"af-ZA"}, "pt": {"pt-BR","pt-PT"}}
    user_langs = defaultdict(set)
    for t in tags:
        user_langs[t.split("-", 1)[0]].add(t)

    content = list(re.finditer(var["import_regex"], text, re.M))
    if not content:
        sys.exit("no locale imports found")

    keep_blocks = []
    found_tags = {}
    for m in content:
        locale = m.group(1)
        lang_code = m.group(2).rsplit("/", 1)[-1]

        if lang_code in user_langs:
            satisfied = user_langs[lang_code]
        # some imports have regionalised tags e.g. en-GB
        elif lang_code in tags:
            satisfied = {lang_code}
        else:
            continue

        keep_blocks.append(m.group(0))

        for tag in satisfied:
            found_tags[tag] = locale

    # user_langs contains sets, so we need to flatten it
    all_tags = {t for ts in user_langs.values() for t in ts}
    missing = [t for t in all_tags if t not in found_tags]
    if missing:
        sys.exit(
            f"the following language tags are not present in '{path!r}': "
            + ", ".join(missing)
        )

    new_text = replace_match_span(
        text, content, "\n".join(keep_blocks)
    )

    content = list(re.finditer(var["regdata_regex"], new_text, re.M))
    if not content:
        sys.exit("no regdata found")

    keep_blocks = []
    for m in content:
        locale = m.group(1)
        tag = m.group(2)

        # `tag in tags` carve-out for cases like pt-BR and pt-PT
        if locale in found_tags.values() and (tag is None or tag in tags):
            keep_blocks.append(m.group(0))

    final_text = replace_match_span(
        new_text, content, "\n".join(keep_blocks)
    )

    save_text(path, final_text)


if __name__ == "__main__":
    main()
