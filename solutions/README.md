# 从数字到数学·例题与习题解

本册为《从数字到数学》的配套解答，与讲义同为 1.0 候选版（rc.3，2026年12月7日）。各章按讲义题号收录例题、习题及部分思考任务，保留完整题面、各小问和选做标记。

| 章节 | 文件夹 | 解答单元 |
| --- | --- | ---: |
| 第零章：从数字到数学（原附录的量词与集合题） | `chapters/zero/` | 13 |
| 第一章：分析引论 | `chapters/analysis/` | 67 |
| 第二章：函数 | `chapters/functions/` | 54 |
| 第三章：向量代数 | `chapters/vector/` | 91 |
| 第四章：二次曲线 | `chapters/quadratic/` | 523 |
| 第五章：微积分 | `chapters/calculus/` | 436 |
| 第六章：概率论与数理统计 | `chapters/probability/` | 156 |
| 合计 | | 1340 |

解答首先采用讲义已经建立的目标方法，有价值的其他解法并列说明。正文已完整解答的迭代引入例子不重复收录；1.3未单列例题或习题，仅保留位置说明。第三章习题3.2的两小问共用图形，合为一个解答单元。

## 源码结构

`solutions.tex`是根目录的编译入口。`chapters/`下各章入口分别引入各章文件夹中的节文件；题面和解答放在同一节文件中，题号以讲义的 LaTeX 引用为准。`solutions-style.tex`定义解答册的排版，`media/`保存解答册单独使用的插图源码。修订时直接修改相应节文件。

## 题号维护

每道题使用不随位置改变的键。给例题加上 `\label{q:ellipse-chord}`，解答用 `\notesexample{ellipse-chord}`。多小题的习题组在各小题题首写 `\exerciseitem{ellipse-chord-length}`，对应解答用 `\notesexercise{ellipse-chord-length}`；整题选做使用 `\optionalexerciseitem{键}`。只有一个解答条目的整组习题直接在 `exercise` 环境开头写 `\label{q:键}`。原有键中的数字属于标识，不要在调序时修改。标题后缀（如星号）可用可选参数保留。

题组和小题分别使用计数器；小题引用含组号和组内序号。主线版导出时，略去的选做小题仍须推进一次 `expart` 计数器。跨册正文行文中需要引用题号时使用 `\ref*{notes-q:键}`。未编号的思考任务仍可用 `\solutionitem{键}{标题}`。

## 编译

使用与正文相同的TeX Live、XeLaTeX和字体环境。在仓库根目录执行：

```powershell
.\build.ps1
```

先编正文以生成最新的交叉引用，再编解答册。若不用脚本，依次对 `main.tex`、`solutions.tex` 运行 latexmk 即可。输出为根目录下的`solutions.pdf`。无需Python整合步骤，也不依赖本地编写记录。

第三章复用`media/vector-cube.pdf`，第六章复用`media/probability-histogram-exam.pdf`。首次构建前，按仓库根目录README的说明编译插图，或分别用XeLaTeX编译这两个同名`.tex`文件。其他解答图形随解答册一并编译。

编写任务、交接记录、审查材料及内部脚本留在本地，不纳入正式源码。PDF与中间编译产物也不提交。
