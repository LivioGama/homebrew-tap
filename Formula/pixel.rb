class Pixel < Formula
  desc "Local control layer for coding agents — deterministic retrieval + git engine"
  homepage "https://pixel-cli.dev/"
  # Homebrew validates a URL for every simulated OS/arch at tap
  # time; the per-target URLs in the on_* blocks are the ones
  # actually used. This top-level URL satisfies the check.
  url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.1/pixel-v0.12.1-aarch64-apple-darwin.tar.gz"
  sha256 "5a0b01b9866f409c27f5d4b8ff5db1d8e0226284adb2e76c73850919ffb8609d"
  license "MIT"

  # Linux only: the static musl binary laid out as a keg, poured without
  # the C compiler a build from source would require. macOS installs from
  # its archive below.
  bottle do
    root_url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.1"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "c9f7b6729e2d8dc2d3a6a8533da5c8865bb0289f048e3c2fbafe6e018ce9e90b"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "6908c9fb4d2ef1701beb55e4a0241a19ca0183646142937478b2cbc163275d7c"
  end

  on_macos do
    on_intel do
      # No prebuilt Intel binary; refuse rather than install the
      # arm64 tarball. Build from source: cargo build --release -p pixel-cli
      depends_on arch: :arm64
    end

    on_arm do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.1/pixel-v0.12.1-aarch64-apple-darwin.tar.gz"
      sha256 "5a0b01b9866f409c27f5d4b8ff5db1d8e0226284adb2e76c73850919ffb8609d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.1/pixel-v0.12.1-aarch64-unknown-linux-musl.tar.gz"
      sha256 "6b5b235499d413b6b1e099102ae74b321c854cf7dcf919b6a3c2faed1cdb4386"
    end
    on_intel do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.1/pixel-v0.12.1-x86_64-unknown-linux-musl.tar.gz"
      sha256 "4baccadf8cb1d5b2fcdf6a3ff56d1dbf47296f8d341c0da747f05cd898663ff9"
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
