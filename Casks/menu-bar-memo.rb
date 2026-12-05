# メニューバーメモの Homebrew の入れ口（Cask）のひな形。release.sh が 0.0.1・bf6ea9047358b1bf6c85c0f0e67d2a34ce4d11dd89f04c4a741603428a90195e を埋めて
# 公開のリポジトリ hirameita-from-tokyo/homebrew-tap の Casks/ に置く。
# 入れ方：brew install --cask hirameita-from-tokyo/tap/menu-bar-memo
# https://docs.brew.sh/Cask-Cookbook
cask "menu-bar-memo" do
  version "0.0.1"
  sha256 "bf6ea9047358b1bf6c85c0f0e67d2a34ce4d11dd89f04c4a741603428a90195e"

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
