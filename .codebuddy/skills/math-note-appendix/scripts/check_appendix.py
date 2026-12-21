#!/usr/bin/env python3
"""结构校验：front matter、式号、环境配对、公式定界符、习题背景/符号计数、post_url 与异常字符。

用法:
  python check_appendix.py <file.md> [file2.md ...]

多文件会把公式标签合并检查（例如主文 1–13 与附录 14–16 合并为 1–16）。
不替代 Tools/PackPDF/check_math.py 与 check_posts.py，只补齐结构/跨文件校验。
"""
from __future__ import annotations

import re
import sys
from collections import Counter
from pathlib import Path


def find_repo_root() -> Path | None:
    candidates = [Path.cwd().resolve()]
    here = Path(__file__).resolve()
    candidates.extend(here.parents)
    for p in candidates:
        if (p / "_posts").is_dir():
            return p
    return None


def split_front_matter(text: str) -> tuple[str | None, str]:
    if not text.startswith("---"):
        return None, text
    lines = text.splitlines()
    if lines[0].strip() != "---":
        return None, text
    for i in range(1, len(lines)):
        if lines[i].strip() == "---":
            return "\n".join(lines[1:i]), "\n".join(lines[i + 1 :])
    return None, text


def strip_code(text: str) -> str:
    """把围栏代码块与行内代码替换为空白，保留行号。"""
    out = []
    in_fence = False
    fence_char = ""
    for line in text.splitlines():
        stripped = line.lstrip()
        if not in_fence and (stripped.startswith("```") or stripped.startswith("~~~")):
            in_fence = True
            fence_char = stripped[:3]
            out.append("")
            continue
        if in_fence:
            if stripped.startswith(fence_char):
                in_fence = False
            out.append("")
            continue
        out.append(re.sub(r"`[^`\n]*`", "", line))
    return "\n".join(out)


def unquote(line: str) -> str:
    """去掉 Markdown 块引用前缀（> > ...），保留其余内容。"""
    s = line.lstrip()
    while s.startswith(">"):
        s = s[1:]
        if s.startswith(" "):
            s = s[1:]
    return s


def check_math_and_env(text: str, label: str) -> list[str]:
    errors: list[str] = []
    clean = strip_code(text)
    lines = clean.splitlines()

    # $$ 定界符：必须单独成行（允许位于 > 块引用内）；检查混合行与配对
    delim = 0
    in_display = False
    mixed = []
    for i, line in enumerate(lines, 1):
        s = unquote(line).strip()
        if "$$" in s:
            if s == "$$":
                delim += 1
                in_display = not in_display
            else:
                mixed.append(i)
    if mixed:
        errors.append(f"{label}: $$ 与其他内容混写于行 {mixed[:8]}")
    if delim % 2 != 0 or in_display:
        errors.append(f"{label}: $$ 未配对（共 {delim} 个定界行）")

    # 单 $ 行内奇偶性（排除显示公式内部）
    in_display = False
    bad_inline = []
    for i, line in enumerate(lines, 1):
        s = unquote(line).strip()
        if s == "$$":
            in_display = not in_display
            continue
        if in_display:
            continue
        body = unquote(line).replace("\\$", "")
        if body.count("$") % 2 != 0:
            bad_inline.append(i)
    if bad_inline:
        errors.append(f"{label}: 行内 $ 不成对，行 {bad_inline[:8]}")

    # \begin/\end 类型计数与嵌套顺序
    begin = Counter(re.findall(r"\\begin\{([^{}]+)\}", clean))
    end = Counter(re.findall(r"\\end\{([^{}]+)\}", clean))
    if begin != end:
        errors.append(f"{label}: \\begin/\\end 类型不匹配: begin={dict(begin)} end={dict(end)}")
    stack: list[str] = []
    order_bad = None
    for m in re.finditer(r"\\(begin|end)\{([^{}]+)\}", clean):
        kind, env = m.groups()
        if kind == "begin":
            stack.append(env)
        else:
            if not stack or stack.pop() != env:
                order_bad = env
                break
    if order_bad is not None:
        errors.append(f"{label}: 环境嵌套顺序异常（\\end{{{order_bad}}}）")

    # 异常字符：控制字符与数学中的 //
    for i, line in enumerate(text.splitlines(), 1):
        for ch in line:
            if ord(ch) < 32 and ch != "\t":
                errors.append(f"{label}: 第 {i} 行含控制字符 U+{ord(ch):04X}")
                break
        no_url = re.sub(r"https?://\S+", "", line)
        if "//" in no_url and ("$" in line or "\\frac" in line):
            errors.append(f"{label}: 第 {i} 行公式内出现可疑 '//'（应为 LaTeX 命令反斜杠）")

    return errors


def check_front_matter(fm: str | None, label: str) -> list[str]:
    if fm is None:
        return [f"{label}: 缺少 YAML front matter"]
    errors = []
    title = re.search(r"(?m)^title\s*:\s*(.+?)\s*$", fm)
    if not title or not title.group(1).strip("\"'"):
        errors.append(f"{label}: front matter 缺少 title")
    if not re.search(r"(?m)^(categories?)\s*:\s*\S", fm):
        errors.append(f"{label}: front matter 缺少 category/categories")
    if not re.search(r"(?m)^mathjax\s*:\s*true\s*$", fm, re.I):
        errors.append(f"{label}: front matter 未设置 mathjax: true")
    return errors


def check_markers(text: str, label: str) -> tuple[list[str], str]:
    errors = []
    clean = strip_code(text)
    bg = clean.count("**背景**：")
    sym = clean.count("**符号**：")
    q = clean.count("**题目**：")
    proof = clean.count("**证明**：")
    rel_self = clean.count("**与本文的关系**：")
    rel_main = clean.count("**与主文的关系**：")
    if bg != sym:
        errors.append(f"{label}: **背景**({bg}) 与 **符号**({sym}) 数量不一致")
    summary = (
        f"背景={bg}, 符号={sym}, 题目={q}, 证明={proof}, "
        f"与本文关系={rel_self}, 与主文关系={rel_main}"
    )
    return errors, summary


def check_post_urls(text: str, label: str, root: Path | None) -> list[str]:
    if root is None:
        return [f"{label}: 未找到仓库根目录（_posts），跳过 post_url 检查"]
    errors = []
    for m in re.finditer(r"\{%\s*post_url\s+([^\s%]+)\s*%\}", text):
        slug = m.group(1)
        target = root / "_posts" / (slug if slug.endswith(".md") else slug + ".md")
        if not target.is_file():
            errors.append(f"{label}: post_url 目标不存在: {slug}")
    return errors


def main() -> int:
    args = [a for a in sys.argv[1:] if a not in ("-h", "--help")]
    if not args:
        print("用法: python check_appendix.py <file.md> [file2.md ...]")
        return 1
    root = find_repo_root()
    all_errors: list[str] = []
    all_tags: list[tuple[str, str]] = []
    for arg in args:
        p = Path(arg)
        label = p.name
        if not p.is_file():
            all_errors.append(f"{label}: 文件不存在")
            continue
        text = p.read_text(encoding="utf-8")
        fm, body = split_front_matter(text)
        errs = []
        errs += check_front_matter(fm, label)
        errs += check_math_and_env(text, label)
        marker_errs, summary = check_markers(text, label)
        errs += marker_errs
        errs += check_post_urls(text, label, root)
        print(f"== {p}")
        print(f"   {summary}")
        for tag in re.findall(r"\\tag\{([^{}]+)\}", strip_code(text)):
            all_tags.append((label, tag))
        if errs:
            for e in errs:
                print(f"   [失败] {e}")
            all_errors += errs
        else:
            print("   [通过] 结构检查")

    # 合并式号检查
    global_errors: list[str] = []
    values = [t for _, t in all_tags]
    if not values:
        print("== 式号: 未发现 \\tag")
    else:
        dup = sorted({v for v in values if values.count(v) > 1})
        if dup:
            global_errors.append(f"式号重复: {', '.join(dup)}")
        if all(v.isdigit() for v in values):
            nums = [int(v) for v in values]
            if nums != sorted(nums):
                global_errors.append(f"式号非升序: {nums}")
            if sorted(set(nums)) != list(range(min(nums), max(nums) + 1)):
                missing = sorted(set(range(min(nums), max(nums) + 1)) - set(nums))
                global_errors.append(f"式号不连续，缺少: {missing}")
            if len(set(nums)) == len(nums) and len(nums) == max(nums) - min(nums) + 1:
                print(f"== 式号: {min(nums)}–{max(nums)} 连续且唯一")
            if len(args) > 1 and min(nums) != 1:
                global_errors.append(f"多文件合并式号未从 1 开始: 最小为 {min(nums)}")
        else:
            nonnum = [v for v in values if not v.isdigit()]
            if len({v for v in values}) == len(values):
                print(f"== 式号: 非纯数字标签 {nonnum}（已检查唯一性）")
            else:
                global_errors.append("式号存在重复")

    for e in global_errors:
        print(f"[失败] {e}")
    if all_errors or global_errors:
        print("\n结果: 失败")
        return 1
    print("\n结果: 全部通过")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
