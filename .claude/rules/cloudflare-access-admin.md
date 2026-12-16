# 管理者ページは、全部のアプリで共通の Cloudflare Access 1つで守る

記憶：全記憶

- どのアプリ・サイトも、管理者ページ（`/admin`）のログインはパスワードを作らず、Cloudflare Access にする（2026-12-16 オーナー「cloudflareのアクセス？のログインにしたい」）。
- Access のアプリは、アプリごとに作らない。全部のアプリで共通の1つ「hirameita-apps-admin」（宛先 `*.hirameita-from.tokyo/admin`）を使い回す。ログインできるのは、使い回せる決まり（reusable policy）「管理者ページ」に入っている人（@hirameita-from.tokyo のメールアドレスの人など）（2026-12-16 オーナー「毎回Accessの作らないといけないの？共通化できないの？」「あくまで @hirameita-from.tokyoのメアドのある人がログインできるという統一的な仕組み」）。
- Access のアプリを作る・直すときは、①名前を `hirameita-apps-admin` にする ②ログインの長さ（Session Duration）を初めの 24 hours から 1 month に変える ③決まり「管理者ページ」を付ける、の3つを必ず確かめる。作った直後は、名前が宛先の「*」、ログインの長さが 24 hours、決まりなしのまま保存されやすい（2026-12-16 オーナー「ああーログインの長さ変えようよ」「それも全記憶に入れといて、変えることを」）。
- 新しいアプリが `<名前>.hirameita-from.tokyo` にあれば、Access の画面での作業は要らない。サイト側（Worker）に下の作りを入れるだけにする。
- `*.hirameita-from.tokyo` に入らない所（会社のホームページ hirameita-from.tokyo そのもの、別のドメイン）だけは、共通のアプリに宛先を足すか、別のアプリにする。その前にオーナーに聞く（Claude が決めた）。
- Access の画面を案内するときは、開くページ https://dash.cloudflare.com/371cc77be05cae02844fbc38df3a3b09/one/access-controls/apps と、開けないときのメニューのたどり方（https://dash.cloudflare.com → アカウント「yuki@ひらめいたフロムTOKYO」 → 左のメニューの Zero Trust → Access controls → Applications）の両方を出す。Cloudflare の画面は場所が変わりやすいので、URL はオーナーの画面か公式の資料で今も開けると確かめてから出す。`one.dash.cloudflare.com/…/access/apps` と `dash.cloudflare.com/<アカウント>/one/access/apps` はもうない（2026-12-16 オーナー「そんなURLないんだが」「ちゃんとURLどういうものか、確認して更新しろよ、前回も同じミスしてたぞ」）。
- 管理者ページのあるアプリ・サイトは、Access で管理者としてログインしている間、どのページでも画面の一番上（上の帯のさらに上）に黒い帯を出す。帯には「管理者」・ログイン中のメールアドレス・管理者のページへのリンク・ログアウトを並べ、今開いている管理者のページは帯の中で白い札にする。ログアウトは、左の項目との間をほかより広く空ける（押し間違えないため。2026-12-16 オーナー「その左とはもうすこし間開けておいた方がいいね」）。ログアウトの文字は赤くせず、ほかのリンクと同じ色にする（2026-12-16 オーナー「ログアウトは赤文字じゃなくていいや」）。ログイン中のメールアドレスの左には、人の形のアイコンを付ける。アイコンは共通アイコン集 `@hirameita-from-tokyo/icons` の `person` を使う（`.claude/rules/account-mark.md` と同じ絵。2026-12-16 オーナー「誰でログインしているかの左に人アイコンつけて」）。ログインしていない人には出さない。見本は会社のホームページ（hirameita-from-tokyo/hirameita-from-tokyo-home の `src/admin.js` の `adminBar` と `public/styles.css` の `.admin-bar`）（2026-12-16 オーナー「ログイン中は、HPと同じで上に黒い帯出しておける？」「これも全記憶 + テンプレに入れておくことできる？」「管理者ログインがあるやつはね」）。
- 黒い帯の大きさは、ホームページの帯をそのまま踏襲する：文字 0.8rem（12.8px）・行の高さ 1.8・上下 6px・左右 16px で、帯の高さは約 35px（今のページの白い札があるときは約 37px）。人のアイコンは 14px、アイコンとメールの間は 4px、項目どうしの間は 16px、ログアウトの左はさらに 16px。帯を大きくしない。スマホのアプリ（React Native）で行の高さが詰まるときは、上下の余白で同じ約 35px にする。作ったら、ホームページと並べて高さを測って確かめる（2026-12-16 オーナー「黒い帯がHPと違って大きすぎない？」「踏襲できていない？テンプレも正しくなっていない？」）。
- 管理者のログインに成功したら、ホーム（`/`）へ自動で移す。ログインのためだけのページ（`/admin`）に止めない。`/admin` そのものが管理の画面（一覧など）になっているサイトは移さない（2026-12-16 オーナー「ログイン成功したら、ホームに自動遷移してくれる？」。移さない場合は Claude が決めた）。
- 管理者がログアウトしたときも、Cloudflare Access の「ログアウトしました」の画面（You successfully logged out）に止めず、ホーム（`/`）へ戻す。ログアウトのリンクは `/cdn-cgi/access/logout?returnTo=<そのサイトのホームの URL を URL エンコードしたもの>` にする（2026-12-16 オーナー「ログアウトしたときに、この画面に戻るのはどういうこと？これもホームに移動してほしいんだけど」「ログイン時もログアウト時も」。https://developers.cloudflare.com/cloudflare-one/access-controls/access-settings/session-management/#log-out-as-a-user ）。
- 手順はスキル `.claude/skills/cloudflare-access-admin/SKILL.md`（2026-12-16 オーナー「手順書作成しろよスキルでもなんでもいいけど」「全レポジトリにいれておけよ」）。

## 場所

| # | 何 | 値 |
|---|---|---|
| ① | Cloudflare のアカウント | acct_yuki@ひらめいたフロムTOKYO（`371cc77be05cae02844fbc38df3a3b09`） |
| ② | Access のチームのドメイン | `green-snowflake-46c2.cloudflareaccess.com` |
| ③ | 共通の Access のアプリ | `hirameita-apps-admin`（宛先 `*.hirameita-from.tokyo/admin`） |
| ④ | 入れる人の決まり | 使い回せる決まり「管理者ページ」 |
| ⑤ | aud（Application Audience タグ） | `a03654d8b14ee7785894a81dfce93e4e7c9b812dfde59e7e91c36b032e0cc2f7`（秘密ではない。アプリの id は `61e7ace5-6b96-4673-a40d-5b31c947b3e6`。変わったかは API `GET /accounts/371cc77be05cae02844fbc38df3a3b09/access/apps` で読む） |
| ⑥ | ログインの長さ（Session Duration） | 1 month（初めの 24 hours から変える） |

## 作り方（詳細設計）

| # | 作り |
|---|---|
| A-1 | Worker は、どのページでも `Cf-Access-Jwt-Assertion` のヘッダー（なければ `CF_Authorization` のクッキー）の JWT を確かめて、管理者かを見分ける。署名を `https://<チームのドメイン>/cdn-cgi/access/certs` の公開鍵で確かめ、`aud`・`iss`・`exp` も確かめる（https://developers.cloudflare.com/cloudflare-one/identity/authorization-cookie/validating-json/ ）。ヘッダーがあるだけで管理者と見なさない |
| A-2 | `ACCESS_TEAM_DOMAIN` と `ACCESS_AUD` は wrangler の `vars` に置く（秘密ではない） |
| A-3 | `/admin` は Access が守るので、Worker の `/admin` は、JWT が正しければ `/` へ移す（302）。`/admin` が管理の画面のサイトだけはその画面を出す。ログアウトは `/cdn-cgi/access/logout?returnTo=https%3A%2F%2F<そのサイトのホスト>%2F` へのリンクにし、ログアウトしたらホームへ戻す（返す先は同じ Access のアカウントのアプリのドメインにする。ほかのドメインは 400 の Invalid redirect URL になる） |
| A-4 | 管理者のパスワード・パスワードのハッシュの secret は作らない |
| A-5 | 管理者の黒い帯は、A-1 で管理者と確かめられたときだけ、サーバーで HTML に入れる（ウェブ）か、管理者かを返す API の答えで画面の一番上に出す（アプリ）。色はデザインの段階の一番濃い文字の色（地）と面の色（文字）を使い、数字で書かない（`.claude/rules/design.md`）。スマホの幅では1行に収め、メールアドレスは縮めて「…」にする |

## いつ使うか

- 管理者ページ・管理者のログインを作る・直すとき。新しいアプリをテンプレートから作り、管理者ページが要るとき。
- オーナーが「管理者」「admin」「Access」「管理画面」のログインのことを言ったとき。
- 使わないとき：一般の利用者のログイン（Apple・Google・パスキー。`.claude/rules/login-setup-ready.md`）。

## 守らせ方

- このリポジトリには hook の仕組みがないので、hook・テストは入れていない。このルールとスキル、プロジェクトの記憶で思い出させる（テンプレートのリポジトリでは `.claude/hooks/cloudflare-access-admin.mjs` と `test/cloudflare-access-admin.test.mjs` が確かめる）。
- 本当に共通のアプリを使ったか、Worker が JWT を確かめているかは、機械では見分けきれない。このルールとスキル、プロジェクトの記憶で思い出させる。
- Claude のクラウドの鍵では Access のアプリを読めるが、作る・変えることはできない。画面での作業が要るときは、スキルの表でオーナーに頼む。
- プロジェクトのクラウドのスレッドでは、リポジトリの hook は動かない。テストは動く。

## 理由

2026-12-16、あるアプリの管理者ページを Access にしたとき、Access のアプリの作り方がどこにも書かれておらず、何度も同じ画面の作業をオーナーにしてもらっていた。アプリごとに Access のアプリを作ると、アプリが増えるたびに同じ作業が要り、入れる人の決まりもばらばらになるため。
