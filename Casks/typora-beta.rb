cask "typora-beta" do
  version "0.11.18"
  sha256 "cc8c9b07f4584f81b214d4a2cbc270cb1171d7262f0f7ffdd466f8b74b2da38e"

  url "https://download.typora.io/mac/Typora-#{version}.dmg"
  name "Typora beta"
  desc "A truly minimal markdown editor."
  homepage "https://typora.io/"

  app "Typora.app"
end
