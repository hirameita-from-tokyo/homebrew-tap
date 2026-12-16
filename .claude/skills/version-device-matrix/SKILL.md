---
name: version-device-matrix
description: README の「版と端末の対応表」を作る・直す手順です。版や対応端末が変わる PR を出すとき、新しいリポジトリを作るとき、README に対応表がない・マスが抜けているのに気づいたときに使います。「対応表」「マトリックス」「どの端末で使える」といった依頼にも使います。
---

# README の版と端末の対応表を作る・直す

決まりの正は `.claude/rules/version-device-matrix.md`。

## 手順

1. README に「## 版と端末の対応表」があるかを見る。なければ、README の初めのほう（説明のすぐ後）に置く。
2. 見出しは「版 / 状態 / iPhone / Android スマホ / iPad / Android タブレット / ガラケー / ガラホ / Mac / Windows / Linux・Chromebook」。行は7つの版（ガラケーJS無ブラウザ版・通常JS有ブラウザ版・Mac版・Windows版・iPhone版・Android版・iPad版）を、この順で全部書く。
3. 状態は あり・設計中・未着手・テストのみ・なし。（あり）などを版の名前に付けない。
4. 全マスに ◎○△？－ を付ける。コード・ストアの対応端末・issue から実際の対応を読み、確かめていないものは「？」にする。ない版は状態「なし」で、自分の端末だけ ◎、ほかは－。
5. 版や対応端末が変わる PR では、同じ PR で表も直す。
6. `npm run check`（`test/version-device-matrix.test.mjs`）を通す。
7. PR とチャットに、直したマスを書く（md の報告ファイルは作らない）。
