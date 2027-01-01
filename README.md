# Chinese Standard Template

用于起草国家标准、行业标准、地方标准、团体标准和企业标准的 LaTeX 模板。本项目提供 TeX Live 2026、XeLaTeX、latexmk、Biber、中文索引和 VSCode 构建配置。

## 快速上手

1. 打开 `Chinese-Standard-Template.tex`，使用 `\standardtype` 选择标准类型。
2. 填写 `\ICS`、`\CCS`、`\biaozhunhao`、`\name`、`\department` 和发布日期等封面参数。
3. 按发布机构要求设置 `\standardcovername{类别名称}` 和 `\standardlogo{图片文件名}`。团体和企业示例没有图片时排印文字代号。
4. 修改 `body/` 中的前言、正文和附录内容；`examples/` 提供各类标准的独立入口。
5. 运行 `make.bat`，或在 VSCode 中按 `Ctrl+Alt+B` 构建；`Ctrl+Alt+V` 打开 PDF。

## 规范依据

- [GB/T 1.1—2020《标准化工作导则 第1部分：标准化文件的结构和起草规则》](<references/GBT+1.1-2020 标准化工作导则 第1部分：标准化文件的结构和起草规则.pdf>)：文件结构、要素和编排格式。
- GB/T 7714—2025《信息与文献 参考文献著录规则》：参考文献著录，使用本机 biblatex 的 `gb7714-2025` 样式。

模板实现常用结构和版式，不替代对具体技术内容的审查，也不等同于官方出版认证。


## 环境要求

- TeX Live 2026，包含 `xelatex`、`latexmk`、`biber`、`biblatex-gb7714-2015`（其中提供 `gb7714-2025`）和 `zhmakeindex`。
- Python 3.10 或更高版本，仅使用标准库。
- Windows 宋体和黑体。其他操作系统需要根据本机字体调整 ctex 字体配置。
- 可选：VSCode 与 LaTeX Workshop。

可用环境变量 `ZHMAKEINDEX` 指向本机的中文索引程序。未指定时，Windows 优先使用仓库中的程序，其他系统从 PATH 查找。**构建不需要 `--shell-escape`。**

## 构建

### Windows 批处理

```bat
make.bat
```

也可指定标准类型示例：

```bat
make.bat examples/industry
make.bat examples/local
make.bat examples/association
make.bat examples/enterprise
```

清理生成文件：

```bat
make.bat clean
```

### 命令行

```bash
latexmk -xelatex -synctex=1 -interaction=nonstopmode -file-line-error Chinese-Standard-Template
```

清理生成文件：

```bash
latexmk -C Chinese-Standard-Template
```

`latexmkrc` 会自动完成 XeLaTeX、Biber、中文索引生成和索引后处理。`buildindex.py` 按顺序调用 `zhmakeindex` 与 `adjustind.py`，任一步骤失败都会中断构建。

主输出文件为 `Chinese-Standard-Template.pdf`。修改源文件后如遇到异常缓存或引用提示，先运行 `make.bat clean` 再重新构建。Windows 下如果 PDF 正被预览器占用，请先关闭预览，再运行构建，避免 `xdvipdfmx` 无法写入 PDF。

### VSCode

项目已包含 `.vscode/settings.json`。安装 LaTeX Workshop 后：

- `Ctrl+Alt+B`：构建；
- `Ctrl+Alt+V`：打开 PDF；
- 保存 `.tex` 文件时自动构建。

## 项目结构

```text
Chinese-Standard-Template.tex       示例主文档和封面参数
Chinese-Standard-Template.cls       文档类、版式与参考文献配置
body/                 前言、引言、正文和附录示例
examples/             行业、地方、团体、企业及旧类名兼容示例
figures/              图片资源
references/           GB/T 1.1—2020 规范文件
bibfile.bib           参考文献数据库
gb-idxstyle.mst       中文索引样式
latexmkrc             latexmk 索引规则
buildindex.py         索引构建入口
adjustind.py          UTF-8 索引后处理
make.bat              Windows 构建入口
```

## 排版回归

普通写作无需安装测试依赖。维护者在项目根目录运行以下命令，即可编译主示例、四个类型示例、旧类名示例和临界分页用例，再检查日志与 PDF，并验证国标和行标缺少英文译名时按预期构建失败。已有编译结果时，去掉 `--build` 会跳过七个正向样例的编译，仅检查现有 PDF；两个英文译名负向用例仍会执行。

```powershell
python -m pip install "pdfplumber>=0.11.5,<0.12"
python tests/check_layout.py --build
```

## 模板使用

### 标准类型

先使用 `\standardtype` 选择类型，再按需覆盖代号、Logo 或封面名称：

```tex
\standardtype{national} % 国家标准，默认
% 可选：industry、local、association、enterprise
\standardcode{GB/T}
\standardlogo{GB-LOGO.jpg}
\standardcovername{中华人民共和国国家标准}
```

- 行业标准用 `\recordnumber{备案号}` 设置备案号，并按行业替换封面中的“××”。
- 地方标准用 `\standardcovername{某某省地方标准}` 填写实际名称。示例参照 GB/T 1.1—2020 图 E.7“地方标准封面格式”省略英文译名和一致性标识，需要时可显式添加。
- 团体和企业标准用 `\standardcode{T/CAS}`、`\standardcode{Q/XX}` 等设置文字代号。GB/T 1.1—2020 图 E.5–E.7 的国家、行业和地方标准封面格式未规定团标、企标的封面，实际格式以发布机构的要求为准。
- `\standardlogo{图片文件名}` 等比缩放图片。国标和行标的标志区为 40 mm × 20 mm，地标预留 85 mm × 20 mm。`\standardlogo{}` 改用文字代号。示例中的 XX、DBXX 需要换成实际标志。
- `\name{...}` 与 `\enname{...}` 可自动折行。按 GB/T 1.1—2020 的 8.1“封面”要求，国标和行标必须设置 `\enname{英文译名}`，缺失时构建会报错；地标、团标和企标可留空。代替文件编号和一致性标识留空或未填写时省略对应行。`\daitibiaozhunhao{...}` 填写整行，包含“代替”二字。多个发布单位可用 `\department{第一单位\\第二单位}` 分行。
- `\standardcoverfont[字体特性]{字体名}` 设置封面类别名称和发布机构使用的专用字，自定义字体按自身字重排印。默认使用宋体伪粗体作为便于起草的近似字体；正式出版时应按 GB/T 1.1—2020 表 F.1“文件中使用的字号和字体”及发布机构要求配置实际专用字，例如 `\standardcoverfont{实际专用字}`。字体不存在时构建会报错。

`examples/` 提供四类独立示例。`examples/legacy.tex` 验证旧类名的兼容性。所有示例的 PDF 均输出到项目根目录。

封面参数在 `Chinese-Standard-Template.tex` 中设置：

```tex
\ICS{ICS 号}
\CCS{CCS 号}
\biaozhunhao{GB/T XXXXX—XXXX}
\daitibiaozhunhao{代替文件编号}
\name{文件名称}
\enname{英文名称}
\conformity{与国际标准一致性程度的标识}
\department{发布部门}
\fabudate{XXXX-XX-XX}
\shishidate{XXXX-XX-XX}
```

旧命令 `\fenlei` 仍可作为 `\CCS` 的兼容别名。

正文结构示例：

```tex
\begin{document}
\input{preamble.tex}  % 前言和可选的引言
\mainmatter
\input{basic-use.tex} % 范围、规范性引用文件和术语条目
\input{structure.tex} % 层次、列项和其他结构要素
\input{elements.tex}  % 图、表、公式、注、示例和引用
\appendix\autoclearpage
\input{appendix.tex}
\end{document}
```

- `\begin{preamble}{前言}...\end{preamble}`：编写前言；将参数改为 `引言` 可编写引言。
- `\gchapter{标题}`：规范性附录。
- `\zchapter{标题}`：资料性附录。
- `\index{词语}`：加入索引。
- 图、表和公式在正文中连续编号，附录中按附录编号重新编号。

### 章、条、段和列项

正文有标题章的编号和标题上下各空一行；有标题条上下各空半行。段首缩进两个汉字，段间不额外增加空白。前言、引言、目次和附录使用各自的版式。

- `\stdclause{条文}`：无标题条，编号后接排条文。
- `stdlist`：破折号列项，嵌套时使用间隔号。
- `stdenum`：字母编号列项，嵌套时使用数字编号；编号均带半圆括号，并支持多位数字。
- `stdsymbols`：符号、缩略语和公式释文清单。

按 GB/T 1.1—2020 的 10.2.2“列项”编排要求，第一层标记前空两个汉字，正文和回行从第 5 字位起排。第二层标记前空四个汉字，正文和回行从第 7 字位起排。两种环境共用层级，混排时第二层仍用数字或间隔号。7.5.2“列项”建议细分不超过两个层次，本模板提供两层。`body/structure.tex` 包含长列项、多层嵌套、多位编号以及有序/无序混编示例。

### 术语条目

```tex
\begin{term}{中文术语}{English equivalent}
定义正文。
\stdexample{术语条目中的示例。}
\stdnote{术语条目中的注，置于示例之后。}
\termsource{GB/T XXXXX—XXXX，条目编号，有修改}
\end{term}
```

`term` 自动生成条目编号。编号、术语和定义首行保持同页，定义回行顶格。没有英文对应词时保留空参数 `\begin{term}{中文术语}{}`。来源按“定义—示例—注—来源”的顺序放置；无修改时省略“有修改”。

默认使用 `\section` 级编号。分组术语可指定其他级别，例如 `\begin{term}[subsection]{标准化文件}{standardizing document}` 会生成与所选层级对应的编号。需要引用其他术语时，在条目后设置 `\label{...}` 并使用 `\ref{...}`，避免手写条目编号。`body/basic-use.tex` 按 GB/T 1.1—2020 第 3 章“术语和定义”给出了完整示例。

### 注、示例及其他表述

- `\stdnote{内容}`：单个注；`\stdnote[1]{内容}`：带编号注。
- `\stdexample{内容}`：单个示例；`\stdexample[1]{内容}`：带编号示例。
- `\stdexampleframe{内容}`：置于线框内的示例。
- `\stdunits{单位为毫米}`：图或表的单位陈述。
- `\stdfootnotetext{a}{内容}`：图脚注或表脚注。
- `\importantnotice{注意}{内容}`：重要提示，也可使用“危险”“警告”等等级词。
- 普通正文继续使用 `\footnote{内容}`、`\label`、`\ref`、`\eqref` 和 `\cite`。

长注按注释正文悬挂缩进。普通示例的标签单独占一行，内容另起一行，回行顶格。长注和普通示例均可跨页。带框示例应控制在一页内。图注、图脚注和图题按此顺序排列。文档最后一个要素之后自动生成居中的 1 磅终结线，长度为版心宽度的四分之一。

### 普通表与跨页表

示例的外框、表头下框线、表注和脚注区域使用 1 bp 实线，内竖线用 0.5 bp。`\stdtablelayout{表宽}{列数}` 在局部分组内计算等宽列。列格式中 `|` 表示外框，`G` 是居中的等宽列，`V` 是内竖线。普通表中的通栏表注可按下例使用。

```tex
\begin{table}[htbp]
    \centering
    \caption{长度示例}
    \stdtablelayout{100mm}{2}
    \begin{tabular}{|GVG|}
        \stdtableunits{2}{单位为毫米}\\
        \hline
        项目 & 长度 \\
        \hline
        试样 & 10 \\
        \hline
        \stdtablenotes{2}{\stdnote{按标称长度填写。}}\\
        \hline
    \end{tabular}
\end{table}
```

跨页写法见 [100 行长表示例](body/elements.tex)。`\stdcontinuedcaption` 复用原表号，首表和续表调用同一份单位与表头。每页的底框放在 `\endfoot` 中。最后一条数据以 `\\*` 收尾，再用 `\stdtabledivider{列数}` 分隔通栏注和脚注，防止最后一页只剩表注。最后一条数据和相连的注释应能在一页内放下。

## 参考文献

文档类使用 biblatex 和 Biber，并加载项目根目录的 `bibfile.bib`。正式写作时使用 `\cite{条目键}` 引用文献。

示例主文档末尾保留了 `\nocite{*}`，用于展示数据库中的全部条目；正式文件可删除该行，仅输出实际引用的文献。修改 `.bib` 文件后直接重新运行上述构建命令即可。

## 许可证

见 [LICENSE](LICENSE)。
