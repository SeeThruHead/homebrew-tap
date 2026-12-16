class SearchGuard < Formula
  desc "Stop research agents from searching for their own guessed answer (search smuggling)"
  homepage "https://gitea.sthloc.vip/sth/search-guard"
  url "https://gitea.sthloc.vip/sth/search-guard/archive/v0.1.0.tar.gz"
  version "0.1.0"
  sha256 "ef653802a3c08b4229b25acb44bc2f53cd55639519d0f93f83c443300c3bceed"
  license "MIT"

  on_macos do
    depends_on "oven-sh/bun/bun" => :build
  end

  on_linux do
    depends_on "bun" => :build
  end

  def install
    system "bun", "install", "--frozen-lockfile", "--ignore-scripts"
    system "bun", "build", "--compile", "src/cli/main.ts", "--outfile", "search-guard"
    bin.install "search-guard"
  end

  def caveats
    <<~EOS
      Claude Code runs `search-guard hook` before web searches through Shane's dotfiles
      (~/.claude/hooks/search-guard.sh). Audit a past session with:
        search-guard audit <session>
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/search-guard --version")
    output = shell_output("#{bin}/search-guard check --question 'What do Seattle therapists charge?' --query 'Seattle therapist $250 per session' 2>&1", 1)
    assert_match "Search smuggling", output
  end
end
