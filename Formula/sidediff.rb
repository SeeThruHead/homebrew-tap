class Sidediff < Formula
  desc "GitHub-style diff review in the browser, with a live notes column for humans and agents"
  homepage "https://github.com/SeeThruHead/sidediff"
  url "https://github.com/SeeThruHead/sidediff/releases/download/v0.10.0-beta.0/sidediff-0.10.0-beta.0.tgz"
  version "0.10.0-beta.0"
  sha256 "9ac9a156ac6b4eef7891cc94d98fee4750c3d072d1bfddf11b3df3d83a505b43"
  license "MIT"

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match "sidediff", shell_output("#{bin}/sidediff --help 2>&1")
    assert_match "review feed", shell_output("#{bin}/sidediff feed --help 2>&1")
  end
end
