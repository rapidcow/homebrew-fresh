class Pbimg < Formula
  desc "Save the macOS clipboard image to a file or stdout, like pbpaste for images"
  homepage "https://github.com/paulsmith/pbimg"
  url "https://github.com/paulsmith/pbimg/archive/refs/tags/v0.2.1.tar.gz"
  sha256 "46719b66005228e4a72272c7fa58e72747821ceebc5c6feaaf80a91a4b747b11"
  license "MIT-0"
  head "https://github.com/paulsmith/pbimg.git", branch: "main"

  depends_on xcode: ["14.0", :build]
  depends_on :macos

  def install
    # Homebrew builds against Xcode.app's SDK, but `swift` can resolve to the
    # (possibly older) Command Line Tools toolchain via xcode-select, which
    # cannot read a newer SDK.  Use Xcode's toolchain to match the SDK.
    ENV["DEVELOPER_DIR"] = MacOS::Xcode.prefix.to_s
    system "swift", "build", "--disable-sandbox", "-c", "release"
    bin.install ".build/release/pbimg"
  end

  test do
    # Either the clipboard has no image, or the output path is unwritable;
    # both make pbimg report an error and exit 1.
    output = shell_output("#{bin}/pbimg #{testpath}/nonexistent/out.png 2>&1", 1)
    assert_match "Error:", output
  end
end
