class SthBao < Formula
  desc "Secrets, database logins and SSH certificates from the homelab's OpenBao"
  homepage "https://gitea.sthloc.vip/sth/sth-bao"
  url "https://gitea.sthloc.vip/sth/sth-bao/archive/v0.3.0.tar.gz"
  version "0.3.0"
  sha256 "80f8f70d503e866856738cb7e6b726a5872a4e38c6761f4e386736ae59fa20f7"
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
