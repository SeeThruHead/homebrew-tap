class ScreenHop < Formula
  desc "Show one machine's screen on another, steer between them and wake each other up"
  homepage "https://gitea.sthloc.vip/sth/screen-hop"
  url "https://gitea.sthloc.vip/sth/screen-hop/archive/v0.1.8.tar.gz"
  version "0.1.8"
  sha256 "7ce0d599bc0426794465ec9751fdfdd2b0cbb9fc488bb7e00b6a48477d067f6a"
  license "MIT"

  depends_on "rust" => :build

  def install
    ENV.append_to_rustflags "--cfg curve25519_dalek_backend=\"serial\""
    if OS.mac?
      ENV["CARGO_PROFILE_RELEASE_STRIP"] = "false"
      ENV["CARGO_PROFILE_RELEASE_BUILD_OVERRIDE_STRIP"] = "false"
    end
    system "cargo", "install", *std_cargo_args(path: "crates/hop"), "--bin", "hop", "--bin", "hopd"

    if OS.mac?
      system "macos/Scripts/bundle.sh", buildpath/"app"
      prefix.install "app/ScreenHop.app"
      cd "macos/Install" do
        pkgshare.install "install.sh", "uninstall.sh", "policy.work-mac.yaml", "INSTALL.md"
        (pkgshare/"launchd").install "hopd.plist", "app.plist"
      end
    else
      system "cargo", "install", *std_cargo_args(path: "crates/linux"),
             "--bin", "hop-viewer", "--bin", "hop-host", "--bin", "hop-idle"
      units = Dir["deploy/systemd/*.service"]
      inreplace units, "/home/linuxbrew/.linuxbrew/bin/", "#{HOMEBREW_PREFIX}/bin/"
      (share/"systemd/user").install units
    end
  end

  def caveats
    if OS.mac?
      <<~EOS
        Sign the build and start hopd and ScreenHop.app as user agents that run the brew paths:
          #{opt_pkgshare}/install.sh --name <machine> --home --brew
        Homebrew's build sandbox cannot reach the keychain, so ScreenHop.app, hop and hopd are
        built signed ad hoc; install.sh re-signs them with your Apple Development identity when
        the keychain has one, so Screen Recording and Accessibility grants survive upgrades.
        Run it again after every upgrade (sth-update can, with a [restart] command).
      EOS
    else
      <<~EOS
        Run hopd and the viewer launcher as systemd user units (and hop-host on a machine that shows its screen):
          install -m 644 #{opt_share}/systemd/user/*.service ~/.config/systemd/user/
          systemctl --user daemon-reload
          systemctl --user enable --now hopd hop-viewer
        The units run #{HOMEBREW_PREFIX}/bin, so after an upgrade a restart is all they need.
      EOS
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hop --version")
    assert_match version.to_s, shell_output("#{bin}/hopd --version")
  end
end
