%!TEX root = Chinese-Standard-Template.tex
\NeedsTeXFormat{LaTeX2e}[2020/10/01]
\ProvidesClass{Chinese-Standard-Template}[2026/11/03 v2.0.0 Chinese Standard Template document class]
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{ctexbook}}
\ProcessOptions
\LoadClass[UTF8,openany]{ctexbook}[2020/01/01]

% ----- Loading packages
\RequirePackage{geometry}
\RequirePackage{tikz}
\RequirePackage{graphicx}
\RequirePackage{lmodern}
\RequirePackage{calc}
\RequirePackage{etoolbox}
\RequirePackage{caption}
\RequirePackage{enumitem}
\RequirePackage{longtable}
\RequirePackage{placeins}
\RequirePackage{needspace}
\RequirePackage{array}
\RequirePackage{amsmath}
\RequirePackage{titlesec}
\RequirePackage{titletoc}
\RequirePackage{hologo}
\RequirePackage[noautomatic]{imakeidx}
\RequirePackage[backend = biber, style = gb7714-2025]{biblatex}
\RequirePackage{fancyhdr}
\RequirePackage{hyperref}
\addbibresource{bibfile.bib}
\newcommand*{\GB@indexheading}[1]{%
    \chapter*{#1}\addcontentsline{toc}{chapter}{索引}}
\indexsetup{firstpagestyle = fancy, level = \GB@indexheading}
\defbibheading{GBbib}{%
    \chapter*{\bibname}\addcontentsline{toc}{chapter}{参考文献}}
\newif\ifGB@hasbib
\newif\ifGB@hasindex
\AtDataInput{\global\GB@hasbibtrue}

\renewbibmacro*{title+issuetitle}{%
    \usebibmacro{periodical}%
    \newunit
    \iffieldundef{series}{}{\newunit\printfield{series}}%
    \usebibmacro{periodical+issue}%
    \iffieldundef{number}{}{\multinumberparser{\thefield{number}}}%
    \iffieldundef{volume}
        {\printfield{year}%
            \iffieldundef{number}{}{\printtext{\mkbibparens{\multinumberfirst}}}%
            \bibrangedash
            \iffieldundef{endyear}{}{%
                \printfield{endyear}%
                \iffieldundef{number}{}{\printtext{\mkbibparens{\multinumbersecond}}}%
            }%
        }
        {\multivolparser{\thefield{volume}}%
            \printfield{year}%
            \setunit{\periodicaldatevoldelim}%
            \printtext{\multivolfirst}%
            \iffieldundef{number}{}{\printtext{\mkbibparens{\multinumberfirst}}}%
            \bibrangedash
            \iffieldundef{endyear}{}{%
                \printfield{endyear}%
                \setunit{\periodicaldatevoldelim}%
                \printtext{\multivolsecond}%
                \iffieldundef{number}{}{\printtext{\mkbibparens{\multinumbersecond}}}%
            }%
        }%
    \usebibmacro{issue}%
    \newunit
}

% ----- Paper Layout
\geometry{papersize = {210mm, 297mm}}
\geometry{left = {25mm}, top = {10mm}, bottom = {20mm}, right = {15mm}, headheight = {13pt}, footskip = {8mm}}

% ----- Header and Footer
\fancyhf{}
\renewcommand{\headrulewidth}{0pt}
\fancyhead[LE,RO]{\zihao{5}\heiti\usebiaozhunhao}
\fancyfoot[LE]{\makebox[4mm][r]{\makebox[0pt][l]{\zihao{-5}\songti\thepage}}}
\fancyfoot[RO]{\makebox[4mm][l]{\makebox[0pt][r]{\zihao{-5}\songti\thepage}}}


% Sectioning
\ctexset{
    chapter = {
        pagestyle = {fancy},
        format = {\centering},
        nameformat = {\zihao{3}\heiti},
        titleformat = {\zihao{3}\heiti},
        beforeskip = {8mm},
        afterskip = {10mm}
    },
    contentsname = {目\qquad{}次},
    bibname = {参~考~文~献},
    indexname = {索\qquad\quad{}引}
}
\patchcmd{\listoffigures}{\chapter *{\listfigurename }\@mkboth {\MakeUppercase \listfigurename }{\MakeUppercase \listfigurename }}{\vskip 1.2ex}{}{}
\patchcmd{\listoftables}{\chapter *{\listtablename }\@mkboth {\MakeUppercase \listtablename }{\MakeUppercase \listtablename }}{\vskip 1.2ex}{}{}
\newcommand*{\autoclearpage}{\if@openright\cleardoublepage\else\clearpage\fi}
\newcommand*{\clearevenpage}{%
    \clearpage\pagestyle{empty}%
    \if@twoside\ifodd\c@page \hbox{}\newpage \fi\fi}
\let\LiamOldMainmatter\mainmatter
% 10.1.4“正文首页”：只有正文首页需要从奇数页开始。补白页不印书眉、页码。
\renewcommand{\mainmatter}{%
    \clearpage
    \pagestyle{empty}\LiamOldMainmatter\pagestyle{fancy}%
    \chapter*{\usename}%
    \ctexset{
        chapter = {
            break = {\par\Needspace{4\baselineskip}},
            name = {,},
            number = {\thechapter},
            format = {\zihao{5}\heiti},
            nameformat = {},
            aftername = {\quad},
            titleformat = {},
            beforeskip = {\baselineskip},
            afterskip = {\baselineskip},
            indent = {0pt}
        },
        section = {
            name = {,},
            number = {\thechapter.\arabic{section}},
            format = {\zihao{5}\heiti},
            nameformat = {},
            aftername = {\quad},
            titleformat = {},
            beforeskip = {.5\baselineskip},
            afterskip = {.5\baselineskip},
            indent = {0pt}
        },
        subsection = {
            name = {,},
            number = {\thechapter.\arabic{section}.\arabic{subsection}},
            format = {\zihao{5}\heiti},
            nameformat = {},
            aftername = {\quad},
            titleformat = {},
            beforeskip = {.5\baselineskip},
            afterskip = {.5\baselineskip},
            indent = {0pt}
        },
        subsubsection = {
            name = {,},
            number = {\thechapter.\arabic{section}.\arabic{subsection}.\arabic{subsubsection}},
            format = {\zihao{5}\heiti},
            nameformat = {},
            aftername = {\quad},
            titleformat = {},
            beforeskip = {.5\baselineskip},
            afterskip = {.5\baselineskip},
            indent = {0pt}
        }
    }
    \counterwithout{figure}{chapter}
    \counterwithout{table}{chapter}
    \counterwithout{equation}{chapter}
    \renewcommand{\thefigure}{图~\arabic{figure}}
    \renewcommand{\thetable}{表~\arabic{table}}
    \renewcommand{\theequation}{\arabic{equation}}
    \setlength{\parindent}{2\ccwd}
    \setlength{\parskip}{0pt}
    \raggedbottom
    \setcounter{secnumdepth}{3}
}
\let\LiamOldAppendix\appendix
\renewcommand{\appendix}{%
    \LiamOldAppendix%
    \counterwithin{figure}{chapter}
    \counterwithin{table}{chapter}
    \counterwithin{equation}{chapter}
    \renewcommand{\thefigure}{图~\thechapter.\arabic{figure}}
    \renewcommand{\thetable}{表~\thechapter.\arabic{table}}
    \renewcommand{\theequation}{\thechapter.\arabic{equation}}
    \appendixsectioning
    \titlecontents{chapter}[4.5em]{}{\contentslabel{4.5em}}{\hspace*{-4.5em}}{\titlerule*[.7pc]{$\cdot$}\contentspage}
}
\newcommand{\appendixsectioning}{%
    \ctexset{chapter = {
        break = {\if@openright\cleardoublepage\else\clearpage\fi},
        name = {附\quad 录,},
        format = {\centering},
        nameformat = {\zihao{5}\heiti},
        titleformat = {\zihao{5}\heiti},
        beforeskip = {9mm},
        afterskip = {5mm},
        aftername = {\endgraf}
    }}
}
\newcommand{\gchapter}[1]{\chapter[（规范性）#1]{（规范性）\\#1}}
\newcommand{\zchapter}[1]{\chapter[（资料性）#1]{（资料性）\\#1}}

% ----- Title Page
\newcommand*{\GB@coverlogo}{%
    \ifx\usestandardlogo\@empty
        {\zihao{1}\sffamily\bfseries\usestandardcode}%
    \else
        \includegraphics[width=\GB@logowidth,height=20mm,keepaspectratio]{\usestandardlogo}%
    \fi
}
% 优先拉开字距，避免把较短的地方名称横向压扁或拉宽。
\newcommand*{\GB@coverbanner}{%
    \titlefont\GB@coverfontweight
    \ifGB@stretchcover
        \zihao{1}%
        \xeCJKsetup{CJKglue={\hskip 0pt plus 1fill},CJKecglue={\hskip 0pt plus 1fill}}%
        \resizebox*{170mm}{8mm}{%
            \makebox[\maxof{\width}{170mm}][s]{\usestandardcovername}}%
    \else
        \zihao{2}\usestandardcovername
    \fi
}
\newcommand*{\GB@covertitles}{%
    \parbox{170mm}{\centering
        {\zihao{1}\heiti\setlength{\baselineskip}{26bp+3mm}\usename\par}%
        \ifdefempty{\useenname}{}{%
            \vskip 10mm{\zihao{4}\heiti\useenname\par}}%
        \ifdefempty{\useconformity}{}{%
            \vskip 15mm{\zihao{4}\heiti\useconformity\par}}%
    }%
}
\newcommand{\maketitlepage}{%
    \pagestyle{empty}
    \ifGB@englishrequired
        \ifdefempty{\useenname}{%
            \PackageError{Chinese-Standard-Template}%
                {English title is required for national and industry standards}%
                {Set \string\enname{...} before \string\begin{document}.}}{}%
    \fi
    % GB/T 1.1—2020 图 E.5–E.7 的国家、行业和地方标准封面格式，坐标从纸张左上角向右、向下计（mm）。
    % 标题区随实际行数排版，横线、日期和页底发布单位不参与正文断页。
    \noindent\begin{tikzpicture}[remember picture,overlay,inner sep=0pt,outer sep=0pt]
    \begin{scope}[shift={(current page.north west)},x=1mm,y=-1mm]
        \node[anchor=north west,align=left,font=\zihao{5}\heiti] at (25,10)
            {ICS \useICS\\CCS \useCCS%
             \ifdefstring{\usestandardtype}{industry}{\\备案号 \userecordnumber}{}};
        \node[anchor=east] at (184,23) {\GB@coverlogo};
        \node at (110,46) {\GB@coverbanner};

        \node[anchor=north east,font=\zihao{4}\heiti] at (195,59) {\usebiaozhunhao};
        \ifdefempty{\usedaitibiaozhunhao}{}{%
            \node[anchor=north east,font=\zihao{5}\heiti] at (195,67) {\usedaitibiaozhunhao};}
        \draw[line width=.8bp] (25,75) -- (195,75);
        \node[anchor=north] at (110,115) {\GB@covertitles};
        \node[anchor=south west,font=\zihao{4}\heiti] at (25,256) {\usefabudate{} 发布};
        \node[anchor=south east,font=\zihao{4}\heiti] at (195,256) {\useshishidate{} 实施};
        \draw[line width=.8bp] (25,257) -- (195,257);
        \node[anchor=south,font=\zihao{4}] at (110,277) {%
            {\titlefont\GB@coverfontweight\shortstack[c]{\usedepartment}}%
            \hskip\GB@departmentgap\heiti 发\hskip 3mm布};
    \end{scope}
    \end{tikzpicture}\par
    \cleardoublepage
    \hypersetup{pageanchor=true}%
    \setcounter{page}{1}
    \newgeometry{left=25mm,top=30mm,bottom=24mm,right=20mm,headsep=5mm,headheight=13pt,footskip=8mm}
    \pagestyle{fancy}
}

% ----- Preamble(s)
\newenvironment{preamble}[1]{\chapter{#1}}{\clearpage}

% ----- Parameters
\newif\ifGB@stretchcover
\newif\ifGB@englishrequired
\newcommand{\GB@type@national}{%
    \GB@stretchcovertrue
    \GB@englishrequiredtrue
    \def\usestandardcovername{中华人民共和国国家标准}%
    \def\usestandardcode{GB}%
    \def\usestandardlogo{GB-LOGO.jpg}%
}
\newcommand{\GB@type@industry}{%
    \GB@stretchcovertrue
    \GB@englishrequiredtrue
    \def\usestandardcovername{中华人民共和国××行业标准}%
    \def\GB@departmentgap{10mm}%
    \def\usestandardcode{XX}%
    \def\usestandardlogo{XX-LOGO.png}%
}
\newcommand{\GB@type@local}{%
    \GB@stretchcovertrue
    \def\usestandardcovername{××省地方标准}%
    \def\GB@departmentgap{10mm}%
    \def\GB@logowidth{85mm}%
    \def\usestandardcode{DBXX}%
    \def\usestandardlogo{DBXX-LOGO.png}%
}
\newcommand{\GB@type@association}{%
    \GB@stretchcoverfalse
    \def\usestandardcovername{团体标准}%
    \def\usestandardcode{T}%
}
\newcommand{\GB@type@enterprise}{%
    \GB@stretchcoverfalse
    \def\usestandardcovername{企业标准}%
    \def\usestandardcode{Q}%
}
\newcommand*{\standardtype}[1]{%
    \def\usestandardtype{#1}%
    \GB@englishrequiredfalse
    \def\GB@logowidth{40mm}%
    \def\GB@departmentgap{5mm}%
    \def\usestandardlogo{}%
    \ifcsname GB@type@#1\endcsname
        \csname GB@type@#1\endcsname
    \else
        \PackageError{Chinese-Standard-Template}{Unknown standard type `#1'}{Use national, industry, local, association or enterprise.}%
    \fi
}
\newcommand*{\standardcode}[1]{\def\usestandardcode{#1}}
\newcommand*{\standardlogo}[1]{\def\usestandardlogo{#1}}
\newcommand*{\standardcovername}[1]{\def\usestandardcovername{#1}}
\newcommand*{\recordnumber}[1]{\def\userecordnumber{#1}}
\newcommand*{\ICS}[1]{\newcommand*{\useICS}{#1}}
\newcommand*{\CCS}[1]{\newcommand*{\useCCS}{#1}}
\newcommand*{\fenlei}[1]{\CCS{#1}}
\newcommand*{\biaozhunhao}[1]{\newcommand*{\usebiaozhunhao}{#1}}
\newcommand*{\daitibiaozhunhao}[1]{\def\usedaitibiaozhunhao{#1}}
\newcommand*{\name}[1]{\newcommand*{\usename}{#1}}
\newcommand*{\enname}[1]{\def\useenname{#1}}
\newcommand*{\conformity}[1]{\def\useconformity{#1}}
\newcommand*{\department}[1]{\newcommand*{\usedepartment}{#1}}
\newcommand*{\fabudate}[1]{\newcommand*{\usefabudate}{#1}}
\newcommand*{\shishidate}[1]{\newcommand*{\useshishidate}{#1}}
\daitibiaozhunhao{}
\enname{}
\conformity{}
\recordnumber{XXXX-XXXX}
\standardtype{national}

% ----- Caption Style of Figure and Table
\renewcommand{\thefigure}{图~\arabic{figure}}
\renewcommand{\thetable}{表~\arabic{table}}
\renewcommand{\figurename}{\relax}
\renewcommand{\tablename}{\relax}
\DeclareCaptionFont{GBcaption}{\zihao{5}\heiti}
\captionsetup{font=GBcaption,labelsep=quad,skip=.5\baselineskip}
\captionsetup[figure]{position=bottom}
\captionsetup[table]{position=top}
\captionsetup[longtable]{position=top}
\setlength{\intextsep}{\baselineskip + 0pt plus 2pt minus 2pt}
\setlength{\textfloatsep}{\baselineskip + 0pt plus 2pt minus 2pt}

% 9.8“表”和 10.4.2“图和表”：示例中的等宽表。| 用于外框，V 为较细的内竖线。
% 表宽含列间距和竖线，通栏注释只扣去两侧外框。
\newlength{\stdtablewidth}
\newlength{\stdcolwidth}
\newcommand*{\stdtablelayout}[2]{%
    \zihao{-5}\songti
    \setlength{\arrayrulewidth}{1bp}%
    \setlength{\stdtablewidth}{#1}%
    \setlength{\stdcolwidth}{(\stdtablewidth-2\arrayrulewidth+.5bp)/#2-2\tabcolsep-.5bp}%
}
\newcolumntype{G}{>{\centering\arraybackslash}m{\stdcolwidth}}
\newcolumntype{V}{!{\vrule width .5bp}}
\newcommand*{\stdtableunits}[2]{%
    \multicolumn{#1}{@{}r@{}}{\zihao{-5}\songti#2}}
\newcommand{\stdtablenotes}[2]{%
    \multicolumn{#1}{|@{}l@{}|}{%
        \parbox{\dimexpr\stdtablewidth-2\arrayrulewidth-.5\ccwd\relax}{%
            \vskip 2.5bp #2\par\vskip 2.5bp}\hspace{.5\ccwd}}}
% 配合最后一条数据的 \\* 使用，避免 longtable 在表注前单独分页。
\newcommand*{\stdtabledivider}[1]{%
    \noalign{\nobreak}%
    \multispan{#1}\leaders\hrule height \arrayrulewidth\hfill\cr
    \noalign{\nobreak}}
\newcommand*{\stdcontinuedcaption}{%
    \caption*{\thetable{\songti （续）}}}

% ----- Clauses and Lists
\NewDocumentCommand{\stdclause}{m}{%
    \par\addvspace{.5\baselineskip}
    \refstepcounter{section}
    \noindent{\zihao{5}\heiti\thesection\quad}{\zihao{5}\songti#1}\par
    \addvspace{.5\baselineskip}
}

% 7.5“列项”和 10.2.2“列项”：两种列项共用同一个 enumitem 层级。第 5/7 字位
% 之前有 4/6 个字，内层的边距相对于外层正文计算。
\newcommand*{\GBsecondbullet}{\textbullet}
\newcommand*{\GB@listmark}{——}
\newlist{stdenum}{enumerate}{2}
\setlist[stdenum]{
    align = left, labelwidth = 2\ccwd, labelsep = 0pt,
    itemindent = 0pt, listparindent = 0pt,
    nosep, beginpenalty = 10000
}
\setlist[stdenum,1]{
    label = {\alph*)}, labelindent = 2\ccwd, leftmargin = 4\ccwd
}
\setlist[stdenum,2]{
    label = {\arabic*)}, labelindent = 0pt, leftmargin = 2\ccwd,
    first = {\let\GB@listmark\GBsecondbullet}
}
\newenvironment{stdlist}[1][]
    {\begin{stdenum}[label={\protect\GB@listmark},ref={},#1]}
    {\end{stdenum}}

\newlist{stdsymbols}{itemize}{1}
\setlist[stdsymbols]{
    align = left,
    widest = {$a_i$——},
    labelwidth = 3\ccwd,
    left = 2\ccwd .. 5\ccwd,
    itemindent = 0pt,
    listparindent = 0pt,
    parsep = 0pt,
    itemsep = 0pt,
    topsep = 0pt
}

% ----- Terms and Provision Presentation

% 10.3.5“术语和定义”：仅把编号、术语和定义的第一行连在一起，长定义仍然可以分页。
\newenvironment{term}[3][section]{%
    \par\refstepcounter{#1}%
    \noindent{\zihao{5}\heiti\csname the#1\endcsname}\par\nobreak
    \noindent\hspace*{2\ccwd}{\zihao{5}\heiti#2%
        \ifblank{#3}{}{\hspace{1\ccwd}\textbf{#3}}}\par\nobreak
    \parindent=2\ccwd\ignorespaces
}{\par}
\NewDocumentCommand{\termsource}{m}{%
    \par\nobreak\noindent\hspace*{2\ccwd}[来源：#1]\par
}

% 图内可能继承 \centering，表内可能继承列格式。在小五号下量取字宽。
\newcommand*{\GB@smalltext}{%
    \zihao{-5}\songti
    \leftskip=2\ccwd \rightskip=0pt \parfillskip=0pt plus 1fil
    \parindent=0pt
}
\NewDocumentCommand{\stdnote}{o +m}{%
    \par\nobreak\begingroup
    \GB@smalltext
    \@hangfrom{{\heiti 注\IfNoValueTF{#1}{：}{#1：}}}#2\par
    \endgroup
}
\newcommand*{\GB@examplelabel}[1]{%
    \par\noindent\hspace*{2\ccwd}{\heiti 示例\IfNoValueTF{#1}{：}{#1：}}\par\nobreak
}
\NewDocumentCommand{\stdexample}{o +m}{%
    \par\begingroup
    \GB@smalltext\leftskip=0pt
    \GB@examplelabel{#1}%
    \parindent=2\ccwd\indent#2\par
    \endgroup
}

\NewDocumentCommand{\stdexampleframe}{o +m}{%
    \par\begingroup
    \GB@smalltext\leftskip=0pt
    \GB@examplelabel{#1}%
    \noindent\framebox{%
        \parbox{\linewidth - 2\fboxsep - 2\fboxrule}{\zihao{-5}\songti#2}%
    }\par
    \endgroup
}
\NewDocumentCommand{\stdunits}{m}{%
    \par\begingroup
    \zihao{-5}\songti\raggedleft#1\par\nobreak
    \endgroup
}
\NewDocumentCommand{\stdfootnotetext}{m +m}{%
    \par\begingroup
    \GB@smalltext
    \@hangfrom{\makebox[1\ccwd][l]{\textsuperscript{#1}}}#2\par
    \endgroup
}

\NewDocumentCommand{\importantnotice}{m m}{%
    \par\noindent\hspace*{2\ccwd}{\zihao{5}\heiti#1：#2}\par
}

% ----- Footnote Style
\renewcommand{\thefootnote}{\arabic{footnote})}
\renewcommand\@makefntext[1]{%
    \GB@smalltext
    \@hangfrom{\makebox[2\ccwd][l]{\@thefnmark}}#1\par
}

\renewcommand{\footnoterule}{%
    \par\noindent\rule{0.25\linewidth}{0.4pt}\par\vspace{2pt}%
}

% ----- Index and Bib
\newcommand*{\GBindexlocation}{%
    \thechapter%
    \ifnum\arabic{section}>0 90\arabic{section}\fi
    \ifnum\arabic{subsection}>0 90\arabic{subsection}\fi
}
\renewcommand{\imki@wrindexentrysplit}[3]{%
\global\GB@hasindextrue
\expandafter\protected@write\csname#1@idxfile\endcsname{}%
    {\string\indexentry{#2}{\GBindexlocation}}%
}

\AtBeginDocument{%
    \makeindex[options=-s gb-idxstyle.mst, columns = 1]%
    \frontmatter%
    \hypersetup{pageanchor=false}%
    \renewcommand{\thepage}{\Roman{page}}%
    \maketitlepage%
    \tableofcontents\listoffigures\listoftables%
}


% ----- Back Cover
\newcommand{\makeendline}{%
    \par\nobreak\vskip\baselineskip\nobreak
    \hbox to \linewidth{\hfil\rule{0.25\linewidth}{1bp}\hfil}%
}

\newcommand{\makecoverpage}{%
    \clearevenpage
    \newgeometry{scale = 1}
    \begin{tikzpicture}[remember picture, overlay]
        \node[rotate = 90, anchor = south east, inner sep = 0, outer sep = 0] at ([xshift = -5mm, yshift = -25mm]current page.north east) {\zihao{4}\heiti\usebiaozhunhao};
    \end{tikzpicture}
}
\AtEndDocument{%
    % 目录记录在对应标题换页之后写入，避免索引指向参考文献末页。
    \ctexset{chapter={break={\clearpage},format={\centering},
        titleformat={\zihao{5}\heiti},beforeskip=8mm,afterskip=10mm}}%
    \ifGB@hasbib
        \backmatter
        \printbibliography[heading=GBbib]%
    \fi
    \ifGB@hasindex\printindex\fi
    \makeendline
    \makecoverpage
}

% ----- Style of Table of Contents
\hypersetup{hidelinks}
\contentsmargin{2em}
\titlecontents{chapter}[1.8em]{}{\contentslabel{1.8em}}{\hspace*{-1.8em}}{\titlerule*[.7pc]{$\cdot$}\contentspage}
\titlecontents{section}[3.8em]{}{\contentslabel{2.3em}}{\hspace*{-2.3em}}{\titlerule*[.7pc]{$\cdot$}\contentspage}
\titlecontents{subsection}[6.1em]{}{\contentslabel{3.2em}}{\hspace*{-3.2em}}{\titlerule*[.7pc]{$\cdot$}\contentspage}
\titlecontents{figure}[3.0em]{}{\contentslabel{3.0em}}{\hspace*{-3.0em}}{\titlerule*[.7pc]{$\cdot$}\contentspage}
\titlecontents{table}[3.0em]{}{\contentslabel{3.0em}}{\hspace*{-3.0em}}{\titlerule*[.7pc]{$\cdot$}\contentspage}

% ----- Title Font
\newcommand*{\titlefont}{\songti}
\newcommand*{\GB@coverfontweight}{\bfseries}
\newcommand*{\standardcoverfont}[2][]{%
    \IfFontExistsTF{#2}
        {\renewcommand*{\titlefont}{\CJKfontspec[#1]{#2}}%
         \renewcommand*{\GB@coverfontweight}{}}
        {\PackageError{Chinese-Standard-Template}%
            {Cover font `#2' not found}%
            {Install the dedicated cover font or choose an installed font.}}}
\IfFontExistsTF{SimSun}
    {\renewcommand*{\titlefont}{\CJKfontspec[AutoFakeBold=2]{SimSun}}}
    {\renewcommand*{\GB@coverfontweight}{}}

% ----- Logo
\newcommand*{\BibTeX}{\hologo{BibTeX}}

% ----- Paths
\graphicspath{{./figures/}}
\providecommand*\input@path{}
\newcommand\addinputpath[1]{
  \expandafter\def\expandafter\input@path
  \expandafter{\input@path{#1}}}
\addinputpath{body/}
