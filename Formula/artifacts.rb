class Artifacts < Formula
  desc "Publish static pages and sites to the homelab artifacts server"
  homepage "https://gitea.sthloc.vip/sth/artifacts"
  url "https://gitea.sthloc.vip/sth/artifacts/archive/v0.1.0.tar.gz"
  version "0.1.0"
  sha256 "96be600aa80f35853e63a4684e2d4e0890eb64d1ef37f0df9cfaf1f3ea5bec52"

  on_macos do
    depends_on "oven-sh/bun/bun" => :build
  end

  on_linux do
    depends_on "bun" => :build
  end

  def install
    system "bun", "install", "--frozen-lockfile", "--ignore-scripts"
    cd "apps/cli" do
      system "bun", "build", "--compile", "src/main.ts", "--outfile", "artifacts"
      bin.install "artifacts"
    end
  end

  def caveats
    <<~EOS
      artifacts reads its publish token when a command talks to the server, from the file
      ARTIFACTS_TOKEN_FILE names, else ~/.config/artifacts/token when it exists (mode 600),
      else with `sth-bao get shared/artifacts/publish-token value`. ARTIFACTS_URL overrides
      the server (default https://artifacts.sthloc.vip).
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/artifacts --version")
  end
end
