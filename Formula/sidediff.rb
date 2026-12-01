class Sidediff < Formula
  desc "GitHub-style diff review in the browser, with a live notes column for humans and agents"
  homepage "https://github.com/SeeThruHead/sidediff"
  url "https://github.com/SeeThruHead/sidediff/releases/download/v0.9.2/sidediff-0.9.2.tgz"
  sha256 "80b3ac1047ed889a9f1617605e414c2fe953ca7e1632dbaa8bcbc70e6f605e4f"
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
