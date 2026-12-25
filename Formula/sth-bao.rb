class SthBao < Formula
  desc "Secrets, database logins and SSH certificates from the homelab's OpenBao"
  homepage "https://gitea.sthloc.vip/sth/sth-bao"
  url "https://gitea.sthloc.vip/sth/sth-bao/archive/v0.4.0.tar.gz"
  version "0.4.0"
  sha256 "d386e5481bca1e70fccdb578bab7d257e59784fcc1f9015e063a849c5173e1ed"
  license "MIT"

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args
  end

  def caveats
    <<~EOS
      sth-bao signs in with this machine's AppRole, read from ~/.config/openbao/role-id and
      secret-id (mode 600). The source is on the homelab's Gitea, so it installs only on the LAN.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sth-bao --version")
  end
end
