class Periphery < Formula
  desc "Tool to identify unused Swift code"
  homepage "https://github.com/agoodkind/periphery"
  url "https://github.com/agoodkind/periphery/releases/download/3.10.0-agoodkind.1/periphery-3.10.0-agoodkind.1-macos-arm64.zip"
  version "3.10.0-agoodkind.1"
  sha256 "251eb7aa36589f871b1dbb6cb03e7ffb7def4a1d3b03b14165ee4e749812ab19"
  license "MIT"

  depends_on arch: :arm64
  depends_on :macos

  def install
    libexec.install "periphery", "libIndexStore.dylib"
    bin.install_symlink libexec/"periphery"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/periphery version")
  end
end
