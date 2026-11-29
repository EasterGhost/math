"""Build the mainline edition, preserving the numbering of the full edition.

The first TeX pass records live counter values at headings and theorem
environments. The filtered document restores those counters and advances the
subproblem counter across omitted optional questions. No solutions are
generated here; the companion reads the full lecture notes' native labels.
"""
from pathlib import Path
import re
import shutil
import sys
root = Path(__file__).resolve().parents[1]
out = root / 'tmp/mainline-build'
out.mkdir(parents=True, exist_ok=True)
if len(sys.argv) == 1:
    import subprocess
    for mode in ('scan', 'export'):
        subprocess.run([sys.executable, __file__, mode], check=True)
        subprocess.run(['latexmk', '-xelatex', '-interaction=nonstopmode', '-halt-on-error', '-file-line-error', 'main.tex'], cwd=out, check=True)
    shutil.copyfile(out / 'main.pdf', root / '从数字到数学-主线版.pdf')
    sys.exit(0)
phase = sys.argv[1]
if phase not in ('scan', 'export'):
    raise SystemExit('Expected scan or export')
ctr = 'section subsection example exercise theorem definition lemma proposition corollary remark equation figure table'.split()
if phase == 'scan':
    shutil.copytree(root / 'media', out / 'media', dirs_exist_ok=True)
    shutil.copy(root / 'mathnotes.cls', out)
else:
    data = {int(z.split(':')[0]): z.split(':')[1].strip().split(',') for z in (out / 'marks.dat').read_text().splitlines()}
full = (root / 'main.tex').read_text(encoding='utf8')
if phase == 'scan':
    macro = '\\newwrite\\markers\\immediate\\openout\\markers=marks.dat' + '\n' + '\\newcommand{\\recmark}[1]{\\immediate\\write\\markers{#1:' + ','.join(('\\arabic{' + c + '}' for c in ctr)) + '}}'
    full = full.replace('\\begin{document}', macro + '\n' + '\\begin{document}')
(out / 'main.tex').write_text(full, encoding='utf8')
idx = 0
for f in sorted((root / 'chapters').rglob('*.tex')):
    dst = out / f.relative_to(root)
    dst.parent.mkdir(exist_ok=True, parents=True)
    raw = f.read_text(encoding='utf-8-sig')
    lines = []
    stars = [False] * 3
    skipgroup = False
    keepgroup = False
    for l in raw.splitlines():
        u = l.lstrip()
        h = re.match('\\\\(section|subsection|paragraph)\\{', u)
        if h:
            at = ['section', 'subsection', 'paragraph'].index(h[1])
            stars[at:] = [bool(re.search('\\*\\}', u.split('%')[0]))] + [False] * (2 - at)
        if '\\begin{exercise}' in u and (not u.startswith('%')):
            skipgroup = '[选做]' in u
            keepgroup = '[本节习题]' in u
        keep = (not any(stars) or keepgroup) and (not skipgroup)
        marker = h or (u.startswith('\\begin{exercise}') or u.startswith('\\begin{example}'))
        if marker:
            idx += 1
            if phase == 'scan':
                lines.append('\\recmark{' + str(idx) + '}')
            elif keep:
                lines.append(''.join(('\\setcounter{' + c + '}{' + v + '}' for c, v in zip(ctr, data[idx]))))
        if phase == 'scan':
            lines.append(l)
        elif keep:
            if u.startswith('\\optionalexerciseitem'):
                lines.append('\\stepcounter{expart}')
            else:
                lines.append(l.split('\\optionalexercisepart')[0])
        elif u in ('\\begingroup', '\\endgroup'):
            lines.append(l)
        if '\\end{exercise}' in u:
            skipgroup = keepgroup = False
    s = '\n'.join(lines) + '\n'
    if phase != 'scan':
        if f.parent.name in ['analysis', 'functions', 'vector', 'quadratic', 'calculus', 'probability'] and re.search('(?m)^\\\\section\\{[^\\n]+\\*\\}', raw):
            s = '% 全节选讲\n'
        if f.name == 'titlepage.tex':
            s = s.replace('{\\normalsize\\@author', '{\\normalsize 主线版\\par}\\vspace{5mm}' + '\n' + '{\\normalsize\\@author')
        if f.name == 'preface.tex':
            s = re.sub('星号标记选讲范围.*', '本版保留六章主线，略去星号内容与选做题。章节、例题和习题沿用完整版编号，便于对照阅读及查阅配套解答。', s)
    dst.write_text(s, encoding='utf8')
