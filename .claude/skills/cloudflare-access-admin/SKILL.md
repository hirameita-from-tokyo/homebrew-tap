---
name: cloudflare-access-admin
description: ヒラメイタのアプリ・サイトの管理者ページ（/admin）を Cloudflare Access のログインで守る・作る・直すとき、新しいアプリに管理者ページを作るとき、Access の画面の手順を案内するときに使う手順。オーナーが「管理者」「admin」「Access」「管理画面のログイン」と言ったときに使います。
---

# 管理者ページを、共通の Cloudflare Access で守る

決まりの正は `.claude/rules/cloudflare-access-admin.md`。このスキルは、その決まりを守る手順。

## 1. 共通のアプリがあるかを確かめる（読むだけ）

- API `GET https://api.cloudflare.com/client/v4/accounts/371cc77be05cae02844fbc38df3a3b09/access/apps` で、名前が `hirameita-apps-admin` のアプリを探し、`aud` を読む。
- 名前が `hirameita-apps-admin`、`session_duration` が `730h`（1 month）、`policies` に「管理者ページ」があるかも確かめる。違えば 2. の「作ったあとに直す」表でオーナーに直してもらう。
- 宛先 `*.hirameita-from.tokyo/admin` に、そのアプリの URL（`<名前>.hirameita-from.tokyo`）が入るかを確かめる。入るなら、画面の作業は要らない。3. へ進む。

## 2. 画面での作業（共通のアプリがまだないとき、宛先を足すときだけ）

Claude の鍵には Access のアプリを作る権限がないので、オーナーに画面で頼む。公式の手順：https://developers.cloudflare.com/cloudflare-one/access-controls/applications/http-apps/self-hosted-public-app/ 。開くページは https://dash.cloudflare.com/371cc77be05cae02844fbc38df3a3b09/one/access-controls/apps（2026-12-16 オーナーの画面で開けると確かめた）。`one.dash.cloudflare.com/…/access/apps` と `dash.cloudflare.com/<アカウント>/one/access/apps` はもうない。Cloudflare の画面は場所が変わりやすいので、URL は確かめてから出し、メニューのたどり方も必ず添える。

| # | 画面の項目 | 入れるもの |
|---|---|---|
| ① | 開くページ | https://dash.cloudflare.com/371cc77be05cae02844fbc38df3a3b09/one/access-controls/apps |
| ② | 開けないときのたどり方 | https://dash.cloudflare.com → アカウント「yuki@ひらめいたフロムTOKYO」 → 左のメニューの Zero Trust → Access controls → Applications |
| ③ | 「Create new application」のボタン | 押す |
| ④ | 種類 | Self-hosted and private の Public DNS →「Continue with Self-hosted …」 |
| ⑤ | 「Add public hostname」の Subdomain | `*` |
| ⑥ | Domain | hirameita-from.tokyo |
| ⑦ | Path | `admin` |
| ⑧ | Access policies | 「Add current policies」で今ある「管理者ページ」を選ぶ（Create new policy は押さない） |
| ⑨ | Authentication | そのまま（Accept all available identity providers がオン） |
| ⑩ | Application name | `hirameita-apps-admin` |
| ⑪ | Session Duration | 1 month |
| ⑫ | 「Create」のボタン | 押す |

作った直後は、名前が宛先の「*」、Session Duration が 24 hours、決まりなしのまま保存されやすい。作ったら必ず API で読み直し、違えば次の表で直してもらう。

| # | 画面の項目 | 入れるもの |
|---|---|---|
| ① | 開くページ | https://dash.cloudflare.com/371cc77be05cae02844fbc38df3a3b09/one/access-controls/apps（開けないときは https://dash.cloudflare.com → アカウント「yuki@ひらめいたフロムTOKYO」 → 左のメニューの Zero Trust → Access controls → Applications） |
| ② | そのアプリの「Configure」（または名前を押す） | 押す |
| ③ | Application name | `hirameita-apps-admin` |
| ④ | Session Duration | 1 month |
| ⑤ | Policies | 「管理者ページ」が付いている |
| ⑥ | 「Save」のボタン | 押す |

貼る値はコードブロックでも出す（`.claude/rules/input-values-table.md`）。

## 3. Worker に入れる

1. `wrangler` の設定の `vars` に `ACCESS_TEAM_DOMAIN = "green-snowflake-46c2.cloudflareaccess.com"` と `ACCESS_AUD = "<1. で読んだ aud>"` を足す。
2. 下の関数を Worker に入れ、管理者だけのデータ・ページは `await isAdmin(request, env)` が true のときだけ返す。
3. `/admin` は、JWT が正しければホーム（`/`）へ移す（302。ログインに成功したら自動でホームへ。2026-12-16 オーナー）。`/admin` そのものが管理の画面のサイトだけは、その画面を出す。ログアウトは `/cdn-cgi/access/logout?returnTo=https%3A%2F%2F<そのサイトのホスト>%2F` へのリンクにし、ログアウトしたらホームへ戻す（返す先は同じ Access のアカウントのアプリのドメインにする。ほかのドメインは 400 の Invalid redirect URL になる）（2026-12-16 オーナー「ログアウトしたときに、この画面に戻るのはどういうこと？これもホームに移動してほしいんだけど」「ログイン時もログアウト時も」。https://developers.cloudflare.com/cloudflare-one/access-controls/access-settings/session-management/#log-out-as-a-user ）。パスワードのログイン・パスワードの secret は消す。

```ts
// 管理者の見分け（Cloudflare Access の JWT）
// https://developers.cloudflare.com/cloudflare-one/identity/authorization-cookie/validating-json/
type AccessEnv = { ACCESS_TEAM_DOMAIN: string; ACCESS_AUD: string };
const readCookie = (request: Request, name: string) => {
  for (const part of (request.headers.get("Cookie") ?? "").split(";")) {
    const [key, ...rest] = part.trim().split("=");
    if (key === name) return rest.join("=");
  }
  return null;
};
const b64urlBytes = (t: string) =>
  Uint8Array.from(atob(t.replace(/-/g, "+").replace(/_/g, "/") + "===".slice((t.length + 3) % 4)), (c) => c.charCodeAt(0));
const b64urlJson = (t: string) => JSON.parse(new TextDecoder().decode(b64urlBytes(t)));
// 公開鍵は入れ替わることがあるので1時間ごと、知らない kid のときも取り直す
let certs: { domain: string; at: number; keys: Map<string, CryptoKey> } | null = null;
const loadKeys = async (domain: string, force = false) => {
  if (!force && certs && certs.domain === domain && Date.now() - certs.at < 3600_000) return certs.keys;
  const res = await fetch(`https://${domain}/cdn-cgi/access/certs`);
  if (!res.ok) throw new Error(`certs ${res.status}`);
  const { keys } = (await res.json()) as { keys: (JsonWebKey & { kid?: string })[] };
  const map = new Map<string, CryptoKey>();
  for (const jwk of keys) {
    if (jwk.kid) map.set(jwk.kid, await crypto.subtle.importKey("jwk", jwk, { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" }, false, ["verify"]));
  }
  certs = { domain, at: Date.now(), keys: map };
  return map;
};
const verifyAccessJwt = async (token: string, env: AccessEnv) => {
  const parts = token.split(".");
  if (parts.length !== 3) return false;
  const header = b64urlJson(parts[0]);
  if (header.alg !== "RS256" || typeof header.kid !== "string") return false;
  let keys = await loadKeys(env.ACCESS_TEAM_DOMAIN);
  if (!keys.has(header.kid)) keys = await loadKeys(env.ACCESS_TEAM_DOMAIN, true);
  const key = keys.get(header.kid);
  if (!key) return false;
  const ok = await crypto.subtle.verify("RSASSA-PKCS1-v1_5", key, b64urlBytes(parts[2]), new TextEncoder().encode(`${parts[0]}.${parts[1]}`));
  if (!ok) return false;
  const c = b64urlJson(parts[1]);
  const now = Math.floor(Date.now() / 1000);
  const aud: string[] = Array.isArray(c.aud) ? c.aud : [c.aud];
  return aud.includes(env.ACCESS_AUD) && c.iss === `https://${env.ACCESS_TEAM_DOMAIN}` &&
    typeof c.exp === "number" && c.exp > now && !(typeof c.nbf === "number" && c.nbf > now + 60);
};
export const isAdmin = async (request: Request, env: AccessEnv) => {
  if (!env.ACCESS_TEAM_DOMAIN || !env.ACCESS_AUD) return false;
  const token = request.headers.get("Cf-Access-Jwt-Assertion") ?? readCookie(request, "CF_Authorization");
  if (!token) return false;
  try { return await verifyAccessJwt(token, env); } catch { return false; }
};
```

## 3.5 管理者の黒い帯を出す（管理者ページのあるアプリ・サイトだけ）

- `isAdmin` が true のときだけ、どのページでも上の帯のさらに上に入れる。ログインしていない人の HTML・画面には入れない。
- 中身：「管理者」・メールアドレス（JWT の `email`）・管理者のページへのリンク・ログアウト（`/cdn-cgi/access/logout?returnTo=<そのサイトのホームの URL を URL エンコードしたもの>`。ログアウトしたらホームへ戻す）。今開いている管理者のページは白い札（`is-current`）。ログアウトは左の項目との間を広く空ける（`admin-bar-logout`）。赤くはしない。メールアドレスの左に人の形のアイコン（`@hirameita-from-tokyo/icons` の `person`。JavaScript を使わない HTML では `iconSvg("person", { size: 14 })` の文字列、スマホのアプリでは `HftIcon`）を付ける（`admin-bar-user`）。
- 大きさはホームページの帯をそのまま踏襲する：文字 0.8rem（12.8px）・行の高さ 1.8・上下 6px・左右 16px で、帯の高さは約 35px（今のページの白い札があるときは約 37px）。人のアイコンは 14px、アイコンとメールの間は 4px、項目どうしの間は 16px、ログアウトの左はさらに 16px。スマホのアプリでは行の高さが詰まるので、上下の余白を 8px にして同じ約 35px にする（見本：hirameita-from-tokyo/setsumei の `mobile/src/AdminBar.tsx`）。作ったら、ホームページと並べて帯の高さを測る（Playwright で `getBoundingClientRect().height`）（2026-12-16 オーナー「黒い帯がHPと違って大きすぎない？」「踏襲できていない？テンプレも正しくなっていない？」）。
- 見本：hirameita-from-tokyo/hirameita-from-tokyo-home の `src/admin.js` の `adminBar` と `public/styles.css` の `.admin-bar`（HTMLRewriter で `header` の先頭に入れている）。

```html
<div class="admin-bar"><div class="admin-bar-inner">
  <span class="admin-bar-label">管理者</span>
  <span class="admin-bar-user">（iconSvg("person", { size: 14 }) の svg）<span class="admin-bar-email">（メールアドレス）</span></span>
  <a href="/admin" class="is-current" aria-current="page">管理</a>
  <a href="/cdn-cgi/access/logout?returnTo=https%3A%2F%2F（サイトのホスト）%2F" class="admin-bar-logout">ログアウト</a>
</div></div>
```

```css
/* 色は段階の変数だけを使う（例：--color-ink が一番濃い文字の色、--color-surface が面の色） */
.admin-bar { background: var(--color-ink); color: var(--color-surface); font-size: 0.8rem; line-height: 1.8; } /* 帯の高さは約 35px（ホームページと同じ） */
.admin-bar-inner { display: flex; flex-wrap: wrap; align-items: center; justify-content: flex-end; gap: 4px 16px; padding: 6px 16px; }
.admin-bar-label { margin-right: auto; font-weight: 900; letter-spacing: 0.1em; }
.admin-bar a { color: inherit; font-weight: 700; }
.admin-bar a.admin-bar-logout { margin-left: 16px; } /* ログアウトは左との間を広く。色はほかのリンクと同じ（赤くしない） */
.admin-bar-user { display: inline-flex; align-items: center; gap: 4px; min-width: 14px; } /* 狭い幅でメールが消えてもアイコンは残す */
.admin-bar-user svg { flex-shrink: 0; }
.admin-bar a.is-current { padding: 1px 10px; background: var(--color-surface); color: var(--color-ink); text-decoration: none; border-radius: 999px; }
.admin-bar-email { min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
@media (max-width: 400px) { .admin-bar-inner { flex-wrap: nowrap; gap: 8px; } .admin-bar-email { display: none; } .admin-bar-inner a, .admin-bar-label { flex-shrink: 0; white-space: nowrap; } }
```

- 文字の大きさ・余白・角の丸みも、そのアプリのデザインの段階から選ぶ。
- 確かめ方：ログインしていない状態で帯が出ないこと（curl で HTML に `admin-bar` がない）。ログインした状態の帯は、オーナーの画面か、テスト用の JWT で確かめる。試していないときはそう書く。

## 4. 確かめる

- 本番の `https://<アプリ>.hirameita-from.tokyo/admin` を開くと、Access のログイン画面に移ること（curl なら 302 で `cloudflareaccess.com` へ）。
- ログインしたあと、管理者だけのページ・データが見えること。ログインのコードはオーナーのメールに届くので、Claude だけでは最後まで試せない。試していないときは、試していないと書く。
