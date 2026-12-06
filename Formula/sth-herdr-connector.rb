class SthHerdrConnector < Formula
  desc "Connects this machine's agents (Herdr TUI, Herdr app, Claude Code, Codex, Pi) to a hub, outbound only"
  homepage "https://github.com/SeeThruHead/sth-herdr-connector"
  version "0.4.2"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/SeeThruHead/sth-herdr-connector/releases/download/v0.4.2/sth-herdr-connector-darwin-arm64"
      sha256 "887c18e457f813c07c86342a090cfd4371fd3a6f62a40cdc9428c1307d9d36ba"
    end
    on_intel do
      url "https://github.com/SeeThruHead/sth-herdr-connector/releases/download/v0.4.2/sth-herdr-connector-darwin-x64"
      sha256 "7dca6baea9f5021fd633c25823a6d1cb468a57ce7391ff23f5653cd2b14f0ed1"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/SeeThruHead/sth-herdr-connector/releases/download/v0.4.2/sth-herdr-connector-linux-arm64"
      sha256 "5f71061273429f1e659ac9ebcafd08db1ac8b1eb040e2d3c16eddb3c6ffa02d6"
    end
    on_intel do
      url "https://github.com/SeeThruHead/sth-herdr-connector/releases/download/v0.4.2/sth-herdr-connector-linux-x64"
      sha256 "5916dbfc1c25a8d87be49706d37837ed5f0a641e2204a937454ecbc7fcef623d"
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
