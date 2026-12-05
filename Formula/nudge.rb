class Nudge < Formula
  desc "Sends messages to coding agents in Herdr, on a schedule or on demand"
  homepage "https://github.com/SeeThruHead/nudge"
  url "https://github.com/SeeThruHead/nudge/archive/refs/tags/v0.10.0.tar.gz"
  sha256 "921c5b0c6c4228bda82826cede76658f735428f2316aec09d27427abe6a763b5"
  license "MIT"

  depends_on "rust" => :build

  def install
    system "cargo", "install", "--locked", "--root", prefix, "--path", "."
  end

  service do
    run [opt_bin/"nudge", "run"]
    keep_alive true
    environment_variables PATH: std_service_path_env
    log_path var/"log/nudge.log"
    error_log_path var/"log/nudge.log"
  end

  def caveats
    <<~EOS
      Write jobs in ~/.config/nudge/config.toml (see the README), then:
        brew services start seethruhead/tap/nudge

      nudge check   shows the host it found, where each job goes and when it runs next.

      Targets by address ({ address = "machine/space/name" }) need reach:
        brew install seethruhead/tap/reach

      Orca bot targets ({ orca_bot = "name" }) need the Orca CLI: $ORCA_CLI_COMMAND,
      or orca (Orca.app installs it at /usr/local/bin/orca).
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nudge --version")
    (testpath/"config.toml").write <<~TOML
      [[job]]
      name = "standup"
      cron = "0 9 * * 1-5"
      target = { cwd = "#{testpath}" }
      message = "Summarise yesterday."

      [[job]]
      name = "triage"
      every = "1h"
      target = { orca_bot = "triage", chat = "c42" }
      message = "Triage the new issues."
    TOML
    (testpath/"orca").write <<~SH
      #!/bin/sh
      echo '{"ok":true,"result":{"bots":[{"id":"b1","name":"triage","paused":false}]}}'
    SH
    chmod 0755, testpath/"orca"
    ENV["NUDGE_CONFIG"] = testpath/"config.toml"
    ENV["ORCA_CLI_COMMAND"] = testpath/"orca"
    output = shell_output("#{bin}/nudge check")
    assert_match "standup: cron 0 9 * * 1-5", output
    assert_match "orca bot:triage chat c42 -> known to orca bot list (b1)", output
  end
end
