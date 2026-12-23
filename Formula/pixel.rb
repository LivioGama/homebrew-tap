class Pixel < Formula
  desc "Local control layer for coding agents — deterministic retrieval + git engine"
  homepage "https://pixel-cli.dev/"
  # Homebrew validates a URL for every simulated OS/arch at tap
  # time; the per-target URLs in the on_* blocks are the ones
  # actually used. This top-level URL satisfies the check.
  url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.9/pixel-v0.12.9-aarch64-apple-darwin.tar.gz"
  sha256 "6c85e4b08576801419f4f2b9f6a993c5b79d9244e987c8b52a6545b588a3109d"
  license "MIT"

  # Linux only: the static musl binary laid out as a keg, poured without
  # the C compiler a build from source would require. macOS installs from
  # its archive below.
  bottle do
    root_url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.9"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "c64e6a58bf668dc090b275de88eb695ff83f364560708516db09586e61c31de0"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "deee2ad42376388bbe1055e0cb729c9d2762c2d4d23027ea374b8310c1408ad5"
  end

  on_macos do
    on_intel do
      # No prebuilt Intel binary; refuse rather than install the
      # arm64 tarball. Build from source: cargo build --release -p pixel-cli
      depends_on arch: :arm64
    end

    on_arm do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.9/pixel-v0.12.9-aarch64-apple-darwin.tar.gz"
      sha256 "6c85e4b08576801419f4f2b9f6a993c5b79d9244e987c8b52a6545b588a3109d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.9/pixel-v0.12.9-aarch64-unknown-linux-musl.tar.gz"
      sha256 "45c4066a09621d704b26486cf1376c456b7d58277aafa604374d4c564618d5c4"
    end
    on_intel do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.9/pixel-v0.12.9-x86_64-unknown-linux-musl.tar.gz"
      sha256 "36241729a8536020c6872397b4cf3bdcaeedb784f428c2dd7cb44f1b198f8f70"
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
