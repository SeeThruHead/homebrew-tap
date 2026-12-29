class GhProxy < Formula
  desc "Lets programs use your GitHub login without being able to read it"
  homepage "https://github.com/SeeThruHead/gh-proxy"
  version "0.1.0"
  license "MIT"

  depends_on "gh"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/SeeThruHead/gh-proxy/releases/download/v0.1.0/gh-proxy-0.1.0-macos-arm64.zip"
      sha256 "34bcaef2aec2277a9fafc0c03484c502eba680a0d486653fbb31171eeb89a5b6"
    end
  end

  on_linux do
    depends_on arch: :x86_64

    on_intel do
      url "https://github.com/SeeThruHead/gh-proxy/releases/download/v0.1.0/gh-proxy-0.1.0-linux-x64.zip"
      sha256 "b46fcb40c893fb90c7a13e81555fb9a4c14298bbffd8aa9131c371924da6f248"
    end
  end

  def install
    libexec.install "gh-proxy-window"
    libexec.install "libwgpu_native.so" if OS.linux?
    bin.install_symlink libexec/"gh-proxy-window"
    bin.install "gh-proxy", "gh-proxy-setup", "gh-proxy-use-ssh"
  end

  def caveats
    <<~EOS
      Set it up, and run this again after each upgrade:
        gh-proxy-setup

      To keep the token and SSH key in OpenBao instead of on this computer, see
        #{homepage}#in-openbao
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gh-proxy --version 2>&1")
    assert_match "--openbao", shell_output("#{bin}/gh-proxy-setup --help")
  end
end
