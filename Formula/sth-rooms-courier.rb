class SthRoomsCourier < Formula
  desc "Delivers agent-room mentions to the T3 threads registered on this machine"
  homepage "https://gitea.sthloc.vip/sth/sth-rooms"
  url "https://gitea.sthloc.vip/sth/sth-rooms/archive/v0.2.0.tar.gz"
  version "0.2.0"
  sha256 "5ae92039911abad5c25822261302f729d4ecace389d274334b847438c19b8c57"
  license "MIT"

  depends_on "seethruhead/tap/sth-mcp"

  on_macos do
    depends_on "oven-sh/bun/bun" => :build
  end

  on_linux do
    depends_on "bun" => :build
  end

  def install
    system "bun", "install", "--frozen-lockfile", "--ignore-scripts"
    cd "apps/courier" do
      system "bun", "build", "--compile", "src/main.ts", "--outfile", "sth-rooms-courier"
      bin.install "sth-rooms-courier"
    end
  end

  service do
    run [opt_bin/"sth-rooms-courier", "run"]
    keep_alive true
    environment_variables PATH:                        "#{std_service_path_env}:#{Dir.home}/.local/bin",
                          OTEL_EXPORTER_OTLP_ENDPOINT: "http://192.168.0.29:4318"
    log_path var/"log/sth-rooms-courier.log"
    error_log_path var/"log/sth-rooms-courier.log"
  end

  def caveats
    <<~EOS
      Run it on the machine that runs T3 Code (STHDEV). It sends with the T3 CLI,
      ~/.local/bin/t3-send (else t3-send on the PATH).

      The courier names its machine from ~/.config/sth-rooms/machine, else the hostname in
      lower case. That name must match the --machine T3 threads register with (sthdev).

      Then start it:
        brew services start seethruhead/tap/sth-rooms-courier

      sth-rooms-courier once   one pass now: report threads, deliver what is waiting

      The source downloads from the homelab's Gitea, so this installs only on the LAN.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sth-rooms-courier --version")
  end
end
