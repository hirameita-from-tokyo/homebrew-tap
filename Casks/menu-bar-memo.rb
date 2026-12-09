# メニューバーメモの Homebrew の入れ口（Cask）のひな形。release.sh が 0.0.7・4ba40a6718e892bafdd23cd1e0249d86ee6fda9111ec1856c3b92319328a313b を埋めて
# 公開のリポジトリ hirameita-from-tokyo/homebrew-tap の Casks/ に置く。
# 入れ方：brew install --cask hirameita-from-tokyo/tap/menu-bar-memo
# https://docs.brew.sh/Cask-Cookbook
cask "menu-bar-memo" do
  version "0.0.7"
  sha256 "4ba40a6718e892bafdd23cd1e0249d86ee6fda9111ec1856c3b92319328a313b"

  url "https://github.com/hirameita-from-tokyo/homebrew-tap/releases/download/menu-bar-memo/MenuBarMemo-#{version}.dmg"
  name "メニューバーメモ"
  desc "Menu bar memo for what you are working on now"
  homepage "https://github.com/hirameita-from-tokyo/homebrew-tap"

  # アプリが Sparkle で自分を更新するので、brew upgrade では入れ替えない
  auto_updates true
  depends_on macos: ">= :ventura"

  app "MenuBarMemo.app"

  zap trash: [
    "~/Library/Application Support/MenuBarMemo",
    "~/Library/Preferences/tokyo.hirameita-from.menubarmemo.plist",
  ]
end
