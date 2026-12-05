class Pixel < Formula
  desc "Local control layer for coding agents — deterministic retrieval + git engine"
  homepage "https://pixel-cli.dev/"
  # Homebrew validates a URL for every simulated OS/arch at tap
  # time; the per-target URLs in the on_* blocks are the ones
  # actually used. This top-level URL satisfies the check.
  url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.2/pixel-v0.12.2-aarch64-apple-darwin.tar.gz"
  sha256 "e94092b3ab0e25c8b547ac79fd6b346fbe50b8e412a96e11f9b168a2f18418cb"
  license "MIT"

  # Linux only: the static musl binary laid out as a keg, poured without
  # the C compiler a build from source would require. macOS installs from
  # its archive below.
  bottle do
    root_url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.2"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "b422291d631e3461cee4ec9ca7423afd40fad0ea9ab0ad5c96822e3065b1e304"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "69d7303026ba64907338ec517bd063aab7df5bff14996d966b267f9dce064274"
  end

  on_macos do
    on_intel do
      # No prebuilt Intel binary; refuse rather than install the
      # arm64 tarball. Build from source: cargo build --release -p pixel-cli
      depends_on arch: :arm64
    end

    on_arm do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.2/pixel-v0.12.2-aarch64-apple-darwin.tar.gz"
      sha256 "e94092b3ab0e25c8b547ac79fd6b346fbe50b8e412a96e11f9b168a2f18418cb"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.2/pixel-v0.12.2-aarch64-unknown-linux-musl.tar.gz"
      sha256 "2e4b9703b42b893cff558978c89f0aa65ce2cdcc68531c408fd41d71e7f9b2c3"
    end
    on_intel do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.2/pixel-v0.12.2-x86_64-unknown-linux-musl.tar.gz"
      sha256 "3ea76cc30114e944c8754423e4c3a82b10ed2ebbd7cf2dca3ea207f482917978"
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
