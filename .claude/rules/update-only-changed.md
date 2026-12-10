# 画面は部品に分け、データが変わったときは変わった部品だけを描き直す

記憶：全記憶

- 画面は部品（コンポーネント）に分け、データが変わったときは、変わった部品だけを描き直す。デザイン・作りの基本にする（2026-12-09 オーナー「コンポーネントにして、そこだけ更新するとか そういうことしてない？」「そういう効率の良い設計をすることを全記憶できてない？」、カードで「1. この文と場所で全記憶する」を選んだ）。
- 読み直し（下に引っぱる・アプリを前に出す・一定の間隔・ボタンを押したあと）で、次のことをしない。
  1. 画面全体を作り直す（ページ全体の読み込み直し、外枠や画面ごと `key` を変える、画面ごと出し直す）
  2. 読み込み中の表示（空の画面・回る印だけの画面）に戻す。前の中身を出したまま裏で読み、届いたら変わった所だけ入れ替える。読み込み中の表示を出すのは、出す中身がまだ1つもない最初の1回だけ
  3. 中身が同じなのに描き直す（届いたデータが前と同じなら、画面の状態を変えない）
- 画面を移るときの共通の部分（上の帯・ナビなど）は `.claude/rules/keep-shared-parts.md`。この文書は、同じ画面の中でデータが変わったときの決まり。
- 今そうなっていない画面は、次にその画面を直すときに直す。チカチカする・重いと言われたら、まずこの決まりに合っているかを見る（測り方は `.claude/rules/heat-check.md`）。

## いつ使うか（発火する時）

1. 画面を作る・直すとき。
2. データを読み直す処理（引っぱって読み直す・前に出したとき・一定の間隔・押したあと）を作る・直すとき。
3. 画面がチカチカする・ちらつく・一瞬消える・重いと言われたとき。

使わないとき：画面のないリポジトリ（文書・色の定義・配布の置き場など）。

## 作り方（詳細設計）

| # | 作り | 公式の資料 |
|---|---|---|
| U-1 | 1つの画面を、変わる単位（一覧の行・カード・帯・ボタンの列）ごとの部品に分ける。大きな1つの部品に全部を書かない | React「Render and Commit」https://react.dev/learn/render-and-commit （状態が変わった部品とその下だけが描き直される） |
| U-2 | 受け取る値が同じなら描き直さない部品は `memo` で包み、渡す関数は `useCallback`、作った値は `useMemo` で同じものを渡す | React「memo」https://react.dev/reference/react/memo （"lets you skip re-rendering a component when its props are unchanged"） |
| U-3 | 読み直して届いたデータは、前と同じなら前の値をそのまま使う（同じなら `setState` に前の値を返す。行ごとに比べ、変わらない行は前の物を使う） | 同上（`memo` は前の値と `Object.is` で比べるので、中身が同じでも新しい物を渡すと描き直す） |
| U-4 | 一覧の行の `key` は、データの ID にする。配列の番号や、読むたびに変わる値にしない。画面や外枠の `key` を読み直しのたびに変えない | React「Rendering Lists」https://react.dev/learn/rendering-lists |
| U-5 | 読み込み中の表示は、まだ中身がないときだけ出す。読み直しのあいだは前の中身を出し続ける（`isLoading` を読み直しのたびに true にしない。引っぱったときは回る印だけ） | React「Suspense」の "Showing stale content while fresh content is loading" https://react.dev/reference/react/Suspense |
| U-6 | ウェブ（Next.js）でサーバーの中身を読み直すときは `router.refresh()` を使い、`location.reload()` にしない。手元の状態を残したまま、変わった所だけを混ぜ込むため | Next.js「useRouter」https://nextjs.org/docs/app/api-reference/functions/use-router （"merge the updated React Server Component payload without losing unaffected client-side React"） |
| U-7 | 長い一覧は `FlatList` などの一覧の部品で描き、行の部品を `memo` にする | React Native「Optimizing FlatList Configuration」https://reactnative.dev/docs/optimizing-flatlist-configuration |
| U-8 | 一定の間隔の読み直しで、表示に関わらない値（時刻だけなど）を画面全体の状態に入れない。時刻で動く表示は、その表示の部品の中だけで進める | React「Render and Commit」（同上） |

- `location.reload()`（ページ全体の読み込み直し）は、データだけを読み直す仕組みがないページ（JavaScript でデータを読まない、書いたままの HTML のページ）だけに使う。

## 確かめ方

- 読み直しの前後で、描き直した部品を数える（React DevTools の Profiler の「Highlight updates」、または部品に `console.count` を一時的に入れる）。中身が変わっていないのに描き直した部品があれば直す。数えたら `console.count` は外す。
- 読み直しのあいだ、画面が一瞬でも空・読み込み中にならないことを、録画か連続のスクリーンショットで見る。
- 実機で見ていないときは、見ていないと書く。

## 守らせ方

- hook のあるリポジトリでは `.claude/hooks/update-only-changed.mjs`（UserPromptSubmit）が、頼みのたびにこの決まりを思い出させる。確かめるのは `test/update-only-changed.test.mjs`（`npm run check`）。テストは、`.claude/rules/pull-to-refresh.md` がデータだけを読み直す作りを先に書いていることも確かめる。
- 部品の分け方・描き直しの数・読み込み中に戻っていないかは、機械では見分けきれない。このルールとプロジェクトの記憶で思い出させる。
- プロジェクトのクラウドのスレッドでは、リポジトリの hook は動かない。この文書の決まりを自分で守る。

## 理由

2026-12-09、あるアプリのトップ画面が、一定の間隔で読み直すたびにチカチカした。画面が約500行の1つの部品で、読み直すたびに中身が同じでも新しいデータで全部を置き換えていたため、画面全体が描き直されていた。画面を移るときの決まり（keep-shared-parts）はあったが、同じ画面の中でデータが変わったときの決まりがなく、引っぱって読み直す決まり（pull-to-refresh）はウェブアプリでページ全体の読み込み直しを指定していた。
