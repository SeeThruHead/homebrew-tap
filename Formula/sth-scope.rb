class SthScope < Formula
  desc "Run agent work in scopes so nothing it makes is ever left behind"
  homepage "https://gitea.sthloc.vip/sth/sth-scope"
  url "https://gitea.sthloc.vip/sth/sth-scope/archive/v0.1.0.tar.gz"
  version "0.1.0"
  sha256 "2189572c03349e1a8a83cbbf726aa2bf65fadbef1c4c6a8e782b1e8a2f4eb7b0"
  license "MIT"

  on_macos do
    depends_on "oven-sh/bun/bun" => :build
  end

  on_linux do
    depends_on "bun" => :build
  end

  def install
    system "bun", "install", "--frozen-lockfile", "--ignore-scripts"
    cd "apps/cli" do
      system "bun", "build", "--compile", "src/main.ts", "--outfile", "sth-scope"
      bin.install "sth-scope"
    end
  end

  service do
    run [opt_bin/"sth-scope", "reap", "--watch"]
    keep_alive true
    environment_variables PATH: "#{std_service_path_env}:#{Dir.home}/.local/bin"
    log_path var/"log/sth-scope.log"
    error_log_path var/"log/sth-scope.log"
  end

  def caveats
    <<~EOS
      Start the reaper with `brew services start sth-scope`. Run work with
      `sth-scope run --label '<what>' -- <command>`; `sth-scope --help` has the rest.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sth-scope --version")
  end
end
