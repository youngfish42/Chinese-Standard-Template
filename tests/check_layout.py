"""Run from any directory with Python 3.10+ and pdfplumber 0.11.x."""
import argparse
import re
import subprocess
from pathlib import Path

import pdfplumber

ROOT = Path(__file__).resolve().parents[1]
MM = 72 / 25.4
MAIN = "Chinese-Standard-Template"
SOURCES = {
    MAIN: "中华人民共和国国家标准",
    "examples/industry": "中华人民共和国××行业标准",
    "examples/local": "××省地方标准",
    "examples/association": "团体标准",
    "examples/enterprise": "企业标准",
    "examples/legacy": "中华人民共和国国家标准",
    "tests/pagination": "中华人民共和国国家标准",
}


def near(actual, expected, label, tolerance=0.6):
    if abs(actual - expected) > tolerance:
        raise AssertionError(f"{label}: {actual:.2f} bp, expected {expected:.2f} bp")


def lines(page):
    rows = page.extract_text_lines()
    for row in rows:
        row["text"] = re.sub(r"\s+", "", row["text"])
    return rows


def text(rows):
    return "\n".join(row["text"] for row in rows)


def left(index):
    # Physical page index is zero-based. The verso of the cover is retained.
    return (20 if index % 2 else 25) * MM


def cover_rules(page):
    rules = sorted((r for r in page.lines if r["width"] > 160 * MM),
                   key=lambda r: r["top"])
    assert len(rules) == 2, "expected two cover rules"
    return rules


def check_cover(page, source, reference):
    cover = text(lines(page))
    assert SOURCES[source] in cover and "LOGO待替换" not in cover, cover
    assert ("备案号" in cover) == (source == "examples/industry")
    for rule, ref, y in zip(cover_rules(page), reference, (75, 257)):
        near(rule["top"], y * MM, "cover rule")
        for field in ("x0", "x1", "top"):
            near(rule[field], ref[field], f"GB/T 1.1 cover {field}", 1)
    if source in ("examples/association", "examples/enterprise"):
        assert not page.images
        assert ("\nT/CAS\n" if "association" in source else "\nQ/XX\n") in cover
    else:
        logo, = page.images
        width, height = logo["srcsize"]
        near(logo["width"], logo["height"] * width / height, "logo aspect ratio")
        near(logo["x1"], 184 * MM, "logo right")
        near(logo["height"], 20 * MM, "logo height")
    if source == "examples/local":
        assert "英文译名" not in cover and "一致性" not in cover


def check_lists(body):
    # Match the marker and first character of the item, not a fixed page number.
    for marker, item, indent, wraps in [
        ("——", "长列项", 4, True), ("•", "第二层次长列项", 6, True),
        ("a)", "编号列项甲", 4, False), ("10)", "第十项", 6, False),
        ("c)", "编号列项丙", 4, False), ("2)", "有序内层乙", 6, True),
        ("——", "无序外层乙", 4, False), ("•", "无序内层乙", 6, True),
        ("b)", "有序外层乙", 4, False),
    ]:
        matches = [(i, j) for i, rows in body.items() for j, row in enumerate(rows)
                   if row["text"].startswith(marker + item)]
        assert len(matches) == 1, (marker, item, matches)
        i, j = matches[0]
        row = body[i][j]
        chars = [c for c in row["chars"] if c["text"].strip()]
        first = chars[len(marker)]
        near(first["size"], 10.5, item + " font", .1)
        near(row["x0"], left(i) + (indent - 2) * 10.5, item + " marker")
        near(first["x0"], left(i) + indent * 10.5, item + " text")
        if wraps:
            page, line = (i, j + 1) if j + 1 < len(body[i]) else (i + 1, 0)
            near(body[page][line]["x0"] - left(page), indent * 10.5, item + " wrap")


def check_frame(page, width, min_rules):
    rules = [r for r in page.lines if abs(r["width"] - width * MM) < 1]
    levels = sorted({round(r["top"], 1) for r in rules})
    assert len(levels) >= min_rules, (page.page_number, "missing frame or header rule")
    x0 = left(page.page_number - 1) + (165 - width) / 2 * MM
    for rule in rules:
        near(rule["linewidth"], 1, "table rule thickness", .02)
        near(rule["x0"], x0, "table left")
    verticals = [r for r in page.lines if r["height"] > 2
                 and levels[0] < r["top"] < levels[-1]]
    assert any(abs(r["linewidth"] - .5) < .02 for r in verticals), "inner rule"
    for x in (x0 + .5, x0 + width * MM - .5):
        segments = sorted((r["top"], r["bottom"]) for r in verticals
                          if abs(r["x0"] - x) < .1 and abs(r["linewidth"] - 1) < .02)
        end = levels[0]
        for top, bottom in segments:
            near(top, end, "break in vertical rule", 1.1)
            end = bottom
        near(end, levels[-1], "open side of frame")
    return levels[0], x0 + width * MM


def check_tables(pages, body):
    found = []
    for i, rows in body.items():
        content = text(rows)
        if "表1多列数字表题示例" in content:
            check_frame(pages[i], 135, 5)
            j = next(k for k, r in enumerate(rows) if "注2：这是表" in r["text"])
            start = next(c["x0"] for c in rows[j]["chars"] if c["text"] == "这")
            near(rows[j + 1]["x0"], start, "table note continuation")
        if "序号内容数值备注" not in content:
            continue
        title = "表2（续）" if found else "表2跨三页表题示例"
        assert title in content, (i + 1, title)
        start = content.index(title)
        assert start < content.index("单位为毫米", start) < content.index("序号内容数值备注")
        top, right = check_frame(pages[i], 120, 5 if "最后一行" in content else 3)
        units = next(r for r in rows if r["text"] == "单位为毫米" and
                     0 < top - r["top"] < 20)
        near(units["x1"], right, "table units")

        numbers = [int(r["text"].split("内容")[0]) for r in rows
                   if re.match(r"^\d+内容\d", r["text"])]
        assert numbers, f"page {i + 1}: continuation with no data"
        assert ("跨页表结束时" in content) == (100 in numbers)
        found.extend(numbers)
    assert found == list(range(1, 101)), "missing or duplicated longtable rows"
    assert any(re.search(r"单位为毫米.*注：这是图中的注.*a这是图脚注.*图1图题示例",
                         text(rows), re.S) for rows in body.values())
    assert any(re.search(r"表1多列数字表题示例.*单位为毫米.*注1：这是表.*a这是第一个表脚注",
                         text(rows), re.S) for rows in body.values())


def check_stress(body):
    def page_of(token):
        matches = [i for i, rows in body.items() if token in text(rows)]
        assert len(matches) == 1, (token, matches)
        return matches[0]

    term = text(body[page_of("边界术语")])
    assert re.search(r"^1\.1\n边界术语\n定义起点.*\n示例：\n术语示例。\n注：术语注释。\n\[来源", term, re.M)
    assert page_of("临界标题") == page_of("标题后第一段")
    for a, b in [("内层开头", "内层结尾"), ("长注开始", "长注结束"), ("示例开始", "示例结束")]:
        assert page_of(a) < page_of(b), (a, "must cross a page")
    resumed = page_of("内层开头") + 1
    near(body[resumed][0]["x0"], left(resumed) + 6 * 10.5, "list continuation")
    note = next(r for r in body[page_of("长注开始")] if "长注开始" in r["text"])
    x = next(c["x0"] for c in note["chars"] if c["text"] == "长")
    resumed = page_of("长注开始") + 1
    near(body[resumed][0]["x0"] - left(resumed), x - left(resumed - 1), "note continuation")
    resumed = page_of("示例开始") + 1
    near(body[resumed][0]["x0"], left(resumed), "example continuation")
    last = page_of("末项结果")
    assert last == page_of("末项脚注") == page_of("页底表注第一条")
    assert "表1（续）" in text(body[last]) and "检验项目检验结果" in text(body[last])


def check_document(source, reference):
    name = Path(source).stem
    log = (ROOT / f"{name}.log").read_text(encoding="utf-8", errors="replace")
    errors = re.findall(r"^.*(?:Overfull \\[hv]box|Missing character:|undefined references|"
                        r"undefined citations|Label\(s\) may have changed|Table widths have changed|"
                        r"Please \(re\)run Biber|LaTeX Error:|LaTeX Font Warning).*$", log, re.M | re.I)
    assert not errors, errors
    with pdfplumber.open(ROOT / f"{name}.pdf") as doc:
        pages = doc.pages
        check_cover(pages[0], source, reference)
        rows = [lines(p) for p in pages]
        first = next(i for i, rs in enumerate(rows) if rs and
                     rs[-1]["text"] == "1" and rs[-1]["top"] > 780)
        assert first % 2 == 0, "main matter must begin on a recto"
        last = max(i for i in range(first, len(pages) - 1) if rows[i])
        body = {}
        for i in range(first, last + 1):
            near(pages[i].width, 210 * MM, "paper width")
            near(pages[i].height, 297 * MM, "paper height")
            assert rows[i][-1]["text"] == str(i - first + 1), f"page {i + 1}: wrong footer"
            body[i] = [r for r in rows[i] if 77 < r["top"] < 780]
            assert body[i], f"page {i + 1}: only a running head and footer"
        assert any(abs(r["width"] - 165 * MM / 4) < 1 and abs(r["linewidth"] - 1) < .02
                   for r in pages[last].lines), "end rule must follow the last element"
        if name == "pagination":
            title = [r for r in rows[0] if 300 < r["top"] < 650]
            assert len(title) >= 4, "long Chinese and English titles must wrap"
            for a, b in zip(title, title[1:]):
                assert a["bottom"] < b["top"], "overlapping title lines"
            for r in title:
                assert r["x0"] >= 25 * MM - 1 and r["x1"] <= 195 * MM + 1
            banner = [c for c in pages[0].chars
                      if 40 * MM < c["top"] < 52 * MM and c["text"].strip()]
            assert banner and all("SimHei" in c["fontname"] for c in banner), (
                "custom cover font was not applied")
            check_stress(body)
        else:
            check_lists(body)
            check_tables(pages, body)
            toc = "\n".join(map(text, rows[2:first]))
            for title in ("参考文献", "索引"):
                i = next(i for i, rs in body.items() if rs[0]["text"] == title)
                assert re.search(rf"^{title}·+{i - first + 1}$", toc, re.M), title
            assert any("3.3.6\n陈述statement\n阐述事实" in text(rs)
                       and "[来源：GB/T20000.1—2014，9.2，有修改]" in text(rs)
                       for rs in body.values()), "orphaned term or source"
            aux = (ROOT / f"{name}.aux").read_text(encoding="utf-8", errors="replace")
            for label, heading in (("term:standard", "基础标准"),
                                   ("term:provision", "通用标准")):
                match = re.search(rf"\\newlabel\{{{label}\}}\{{\{{([^}}]+)\}}", aux)
                assert match, f"missing label {label}"
                assert any(heading in text(rs) and f"（{match.group(1)}）" in text(rs)
                           for rs in body.values()), f"wrong reference to {label}"
        print(f"PASS {name}: {len(pages)} pages")


def check_required_english():
    for standard_type in ("national", "industry"):
        source = f"tests/missing-english-{standard_type}"
        result = subprocess.run(
            ["latexmk", "-xelatex", "-no-shell-escape", "-halt-on-error",
             "-interaction=nonstopmode", "-file-line-error", f"{source}.tex"],
            cwd=ROOT, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        assert result.returncode != 0, f"{standard_type}: missing English title was accepted"
        log = (ROOT / f"missing-english-{standard_type}.log").read_text(
            encoding="utf-8", errors="replace")
        (ROOT / f"missing-english-{standard_type}.bcf-SAVE-ERROR").unlink(missing_ok=True)
        assert "English title is required for national and industry standards" in log
        print(f"PASS missing-english-{standard_type}: rejected as required")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--build", action="store_true", help="compile the examples first")
    args = parser.parse_args()
    with pdfplumber.open(next((ROOT / "references").glob("GBT+1.1-2020*.pdf"))) as standard:
        reference = cover_rules(standard.pages[0])
    for source in SOURCES:
        if args.build:
            subprocess.run(["latexmk", "-xelatex", "-no-shell-escape", "-halt-on-error",
                            "-interaction=nonstopmode", "-file-line-error", f"{source}.tex"],
                           cwd=ROOT, check=True)
        check_document(source, reference)
    check_required_english()


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Remove -O to enable layout assertions.")
    main()
