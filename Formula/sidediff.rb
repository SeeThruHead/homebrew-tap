class Sidediff < Formula
  desc "GitHub-style diff review in the browser, with a live notes column for humans and agents"
  homepage "https://github.com/SeeThruHead/sidediff"
  url "https://github.com/SeeThruHead/sidediff/releases/download/v0.9.3/sidediff-0.9.3.tgz"
  sha256 "b1b9da9470ec1b6e551487564f1cf60800dc1f71f69cac4d30bbdab428502fb1"
  license "MIT"

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match "sidediff", shell_output("#{bin}/sidediff --help 2>&1")
  end
end
