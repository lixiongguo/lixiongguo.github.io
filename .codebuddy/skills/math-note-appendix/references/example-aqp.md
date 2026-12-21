# 校准案例：加速二次代理（AQP）附录

本文件记录一次完整执行的结果与踩坑，作为后续任务的参照，不复制文章全文。

## 涉及文件

- 主文：`_posts/1.Parameterization/2.几何优化方法/2018-01-03-加速二次代理.md`
- 抽取后的附录：`_posts/1.Parameterization/2.几何优化方法/2018-01-04-加速二次代理-附录.md`
- 习题源：`_posts/1.Parameterization/6.凸优化/Nocedal-Wright-数值优化-课后习题1.md`
- 对应表：`_posts/1.Parameterization/6.凸优化/Nocedal-Wright-数值优化-课后习题对应.md`

## 关键结果

- 对应表只保留 front matter 与 `## 按解读文章反查习题` 表格，不嵌入习题全文。
- 附录共 11 题：A.1–A.4（能量恒等式与梯度推导）、B.1（QP 与 global-local 等价）、C.1–C.2（Lemma 1/2 证明）、D 四题（Nocedal–Wright 习题 2.3、2.12、7.1、7.5）。
- 每题结构：背景 → 符号 → 题目/英文原题 → 证明/与主文的关系；其中背景与符号说明用 `>` 块引用弱化显示。
- 公式编号：主文保留 `\tag{1}`–`\tag{13}`，附录承接 `\tag{14}`–`\tag{16}`；合并检查为 1–16 连续。
- 拆分后独立文中“与本文的关系”等 7 处表述改为“主文”；主文末尾保留 `## 附录` 指引小节与论文引用。
- 公式排版：75 个 display 块全部独立成行；长推导用 `aligned`；18 个 `bmatrix` 加 `\\[4pt]`；11 处背景、11 处符号说明、7 处题目/证明、4 处关系。

## 踩坑与修正

1. **习题源文件名带后缀**：实际文件是 `Nocedal-Wright-数值优化-课后习题1.md`，旧的 `...课后习题.md` 已不存在；先查目录再引用。
2. **不要恢复用户删除的章节**：主文 §5–§7 与对应表中的附录章节是用户明确要求删除的，不得回填。
3. **编辑脚本的转义陷阱**：用 Python 字符串写 `\to` 时曾误变成 `//`（如 `$f://mathbb{R}^2//to//mathbb{R}$`），需扫描 `//`（排除 DOI 的 `https://`）和控制字符并修复。
4. **规范化后再校验**：对 `$$` 做整文件拆分/规范化后，必须重新检查 `\tag` 是否齐全、`\begin`/`\end` 是否配对、单 `$` 是否偶数，不能沿用修改前的结论。
5. **独立成章日期**：附录文件用主文次日（`2018-01-04`），与同仓库 `HGP注记` 相对主文用次日的先例一致，保证排在主文之后。
6. **指代清理**：独立文章中“本文”会变成指附录自身，涉及主文的表述统一改为“主文”。

## 验证命令

```bash
python Tools/PackPDF/check_math.py "_posts/1.Parameterization/2.几何优化方法/2018-01-04-加速二次代理-附录.md"
python Tools/PackPDF/check_posts.py "_posts/1.Parameterization/2.几何优化方法/2018-01-03-加速二次代理.md"
python .codebuddy/skills/math-note-appendix/scripts/check_appendix.py \
  "_posts/1.Parameterization/2.几何优化方法/2018-01-03-加速二次代理.md" \
  "_posts/1.Parameterization/2.几何优化方法/2018-01-04-加速二次代理-附录.md"
```
