class SthHerdrConnector < Formula
  desc "Connects this machine's agents (Herdr TUI, Herdr app, Claude Code, Codex, Pi) to a hub, outbound only"
  homepage "https://github.com/SeeThruHead/sth-herdr-connector"
  version "0.4.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/SeeThruHead/sth-herdr-connector/releases/download/v0.4.0/sth-herdr-connector-darwin-arm64"
      sha256 "9e200be8871205ab61ec4288e6e3ca5dde511cec62df3421b406bb61bd9a82ec"
    end
    on_intel do
      url "https://github.com/SeeThruHead/sth-herdr-connector/releases/download/v0.4.0/sth-herdr-connector-darwin-x64"
      sha256 "ce3c5b62d730750e8fabdadd3a4af1b9a54c232d491abf11b655f264bf1487fc"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/SeeThruHead/sth-herdr-connector/releases/download/v0.4.0/sth-herdr-connector-linux-arm64"
      sha256 "97fe5bf314c999fdc32ff415a9368b7d86ad12fa51198536ac2ce6e45ced1382"
    end
    on_intel do
      url "https://github.com/SeeThruHead/sth-herdr-connector/releases/download/v0.4.0/sth-herdr-connector-linux-x64"
      sha256 "0061acc5a5ffcb990ce1d517637fdc6530856900b890a9af9ceacb4b0398effd"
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
