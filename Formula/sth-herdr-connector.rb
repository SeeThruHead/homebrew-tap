class SthHerdrConnector < Formula
  desc "Connects this machine's agents (Herdr TUI, Herdr app, Claude Code, Codex, Pi) to a hub, outbound only"
  homepage "https://github.com/SeeThruHead/sth-herdr-connector"
  version "0.4.3"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/SeeThruHead/sth-herdr-connector/releases/download/v0.4.3/sth-herdr-connector-darwin-arm64"
      sha256 "2c413dc00a482b5761f78d8a223405bb194599a5634b0d72ebc073395c03e8c5"
    end
    on_intel do
      url "https://github.com/SeeThruHead/sth-herdr-connector/releases/download/v0.4.3/sth-herdr-connector-darwin-x64"
      sha256 "283d06dd522a693f1d89052cce84db28b6d269acffa139572741e6061af3a2d8"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/SeeThruHead/sth-herdr-connector/releases/download/v0.4.3/sth-herdr-connector-linux-arm64"
      sha256 "0392b8bafeecc594c19bca824541c3bb1340992c29acda31aa8cdbb776c2bfe3"
    end
    on_intel do
      url "https://github.com/SeeThruHead/sth-herdr-connector/releases/download/v0.4.3/sth-herdr-connector-linux-x64"
      sha256 "3b2387c7dfa82e160351ba0ab43325f408a948a144b62132f15ecd87c52d9b81"
    end
  end

  def install
    binary = Dir["sth-herdr-connector-*"].first
    if OS.mac?
      system "codesign", "--remove-signature", binary
      system "codesign", "--force", "--sign", "-", binary
    end
    bin.install binary => "sth-herdr-connector"
  end

  service do
    run [opt_bin/"sth-herdr-connector"]
    keep_alive true
    environment_variables PATH: "#{std_service_path_env}:#{Dir.home}/.local/bin"
    log_path var/"log/sth-herdr-connector.log"
    error_log_path var/"log/sth-herdr-connector.log"
  end

  def caveats
    <<~EOS
      Before starting it, write the hub's connector address and this machine's token:
        ~/.config/sth-herdr/hub     wss://<hub>/connector
        ~/.config/sth-herdr/token   a token made on this machine (mode 600); the hub gets only its hash
      The README at https://github.com/SeeThruHead/sth-herdr-connector has the commands.
      Check it reaches the hub, then start it:
        HERDR_CONNECTOR_PROBE=1 sth-herdr-connector
        brew services start sth-herdr-connector
      It finds herdr and hc on the service PATH. `brew upgrade sth-herdr-connector` and
      `brew services restart sth-herdr-connector` bring a new release.
    EOS
  end

  test do
    assert_predicate bin/"sth-herdr-connector", :executable?
  end
end
