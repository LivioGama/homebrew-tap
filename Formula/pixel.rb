class Pixel < Formula
  desc "Local control layer for coding agents — deterministic retrieval + git engine"
  homepage "https://pixel-cli.dev/"
  # Homebrew validates a URL for every simulated OS/arch at tap
  # time; the per-target URLs in the on_* blocks are the ones
  # actually used. This top-level URL satisfies the check.
  url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.7/pixel-v0.12.7-aarch64-apple-darwin.tar.gz"
  sha256 "c90cf26117f18df61191cf2a60f6225457b4213941d93a1946253bc5b17ec5c0"
  license "MIT"

  # Linux only: the static musl binary laid out as a keg, poured without
  # the C compiler a build from source would require. macOS installs from
  # its archive below.
  bottle do
    root_url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.7"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "2e9acfc5341661e275b9f7f086da708e761e087676b707c15db3a2675ead0944"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "d7c3536bf651d1fec7fd1b0882218b422c301ebdbd139705d30a367712e80846"
  end

  on_macos do
    on_intel do
      # No prebuilt Intel binary; refuse rather than install the
      # arm64 tarball. Build from source: cargo build --release -p pixel-cli
      depends_on arch: :arm64
    end

    on_arm do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.7/pixel-v0.12.7-aarch64-apple-darwin.tar.gz"
      sha256 "c90cf26117f18df61191cf2a60f6225457b4213941d93a1946253bc5b17ec5c0"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.7/pixel-v0.12.7-aarch64-unknown-linux-musl.tar.gz"
      sha256 "79659ff2c5d3daf75847b7363478f566995b521a4d5e177a12fc920eb41e0c6d"
    end
    on_intel do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.7/pixel-v0.12.7-x86_64-unknown-linux-musl.tar.gz"
      sha256 "46c274ca3bdafea6a94210c7811ce1b668a005fd7e7b79db68b0312c06cafaa1"
    end
  end

  def install
    bin.install "bin/pixel"
  end

  # An upgrade replaces the binary only; the agent wiring it
  # deployed lives in the user's home and is refreshed by
  # running pixel setup.
  def caveats
    <<~EOS
      Homebrew upgrades replace the binary only. The agent prompt, shell
      wrapper and per-agent config keys are written by "pixel setup"
      into your home, not by Homebrew, so they keep the old release's
      text until refreshed:

        pixel setup
        pixel doctor .

      "pixel doctor" reports missing or stale wiring.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pixel --version")
  end
end
