class Periphery < Formula
  desc "Tool to identify unused Swift code"
  homepage "https://github.com/agoodkind/periphery"
  url "https://github.com/agoodkind/periphery/releases/download/3.9.12-agoodkind.1/periphery-3.9.12-agoodkind.1-macos-arm64.zip"
  version "3.9.12-agoodkind.1"
  sha256 "5ac86b08e6535ab8b6ef7f48b161949f9ce6cd3b3101f71fa233ec0d234e5445"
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
