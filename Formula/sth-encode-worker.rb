class SthEncodeWorker < Formula
  desc "Worker for sth-encode: encodes and checks homelab media, with a tray switch"
  homepage "https://gitea.sthloc.vip/sth/sth-encode"
  url "https://gitea.sthloc.vip/api/packages/sth/generic/sth-encode-worker/0.2.2/sth-encode-worker"
  version "0.2.2"
  sha256 "b168c5c063862b7f966d96f83349ff2c99c3c963542def664655368061656405"
  license "MIT"

  depends_on :linux

  resource "tray" do
    url "https://gitea.sthloc.vip/api/packages/sth/generic/sth-encode-worker/0.2.2/sth-encode-worker-tray"
    sha256 "7f3fed295e4c85c4ed6a8256b65e196b163140becc8e548d352691429b55bc60"
  end

  def install
    bin.install "sth-encode-worker"
    resource("tray").stage { bin.install "sth-encode-worker-tray" }
  end

  def caveats
    <<~EOS
      The binaries download from the homelab's Gitea, so this installs only on the LAN.
      Run the worker and the tray as systemd user units with
        ExecStart=#{opt_bin}/sth-encode-worker
        ExecStart=#{opt_bin}/sth-encode-worker-tray tray
      (docs/worker.md in sth-encode has both units). The tray needs GTK 3 and
      libayatana-appindicator from the system. After `brew upgrade sth-encode-worker`,
      restart sth-encode-worker only when it holds no job.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sth-encode-worker --version")
    assert_match version.to_s, shell_output("#{bin}/sth-encode-worker-tray --version")
  end
end
