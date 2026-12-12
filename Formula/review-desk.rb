class ReviewDesk < Formula
  desc "Agents do the first review rounds; you get a queue of what needs a person"
  homepage "https://github.com/SeeThruHead/review-desk"
  version "0.6.7"
  license "MIT"

  depends_on "gh"

  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/SeeThruHead/review-desk/releases/download/v0.6.7/review-desk-0.6.7-macos-arm64.zip"
      sha256 "f80918104d0b3d6d44f3593ed1b1f9cda9166f74c4117f188e42d83f4f46e95e"
    end
  end

  on_linux do
    depends_on arch: :x86_64

    on_intel do
      url "https://github.com/SeeThruHead/review-desk/releases/download/v0.6.7/review-desk-0.6.7-linux-x64.zip"
      sha256 "510c9157a6ca19983edbd3648ac5b642bc78989971600100c84e4a73bb54ba82"
    end
  end

  def install
    bin.install "review-desk"
    bin.install "review-desk-tray" if OS.mac?
    pkgshare.install "config.example.json"
  end

  service do
    if OS.mac?
      run opt_bin/"review-desk-tray"
      environment_variables(
        REVIEW_DESK_SERVER: opt_bin/"review-desk",
        PATH:               "#{HOMEBREW_PREFIX}/bin:#{Dir.home}/.local/bin:/usr/bin:/bin:/usr/sbin:/sbin",
      )
    else
      run [opt_bin/"review-desk", "serve"]
      environment_variables(
        PATH: "#{HOMEBREW_PREFIX}/bin:#{Dir.home}/.local/bin:/usr/local/bin:/usr/bin:/bin",
      )
    end
    keep_alive true
    log_path var/"log/review-desk.log"
    error_log_path var/"log/review-desk.log"
  end

  def caveats
    <<~EOS
      Configure it first (repositories, your logins, Gitea if you use it):
        mkdir -p ~/.review-desk
        cp #{opt_pkgshare}/config.example.json ~/.review-desk/config.json

      Then start it:
        brew services start review-desk
      On macOS the service is the menu bar tray, which runs the server. On
      Linux it is a systemd user service running `review-desk serve`.

      The page is at http://127.0.0.1:4790. GitHub is read through gh, so log it in:
        gh auth status

      Agents are reached in the Herdr TUI, the Herdr app, tmux, cmux, Orca,
      Rex or Claude Code, whichever are on the PATH above.
      `review-desk agents` lists what the desk can reach. Other hosts are
      plugins: an executable in ~/.review-desk/plugins (see docs/host-plugins.md).
    EOS
  end

  test do
    assert_match "review-desk", shell_output("#{bin}/review-desk --help")
    assert_predicate bin/"review-desk-tray", :executable? if OS.mac?
  end
end
