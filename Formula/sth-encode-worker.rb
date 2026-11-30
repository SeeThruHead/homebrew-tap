class SthEncodeWorker < Formula
  desc "Worker for sth-encode: encodes and checks homelab media, with a tray switch"
  homepage "https://gitea.sthloc.vip/sth/sth-encode"
  url "https://gitea.sthloc.vip/api/packages/sth/generic/sth-encode-worker/0.2.1/sth-encode-worker"
  version "0.2.1"
  sha256 "8fd2a072d5a79a7bd3a8306ac518f764f6576a059b1cd6716746f107f7e1a09b"
  license "MIT"

  depends_on :linux

  resource "tray" do
    url "https://gitea.sthloc.vip/api/packages/sth/generic/sth-encode-worker/0.2.1/sth-encode-worker-tray"
    sha256 "8d0adf01bb5669d3db5d38027d5ffe3bbd33070ac4eb132f4c1e186fc63e5c7a"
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
