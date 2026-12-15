class Pixel < Formula
  desc "Local control layer for coding agents — deterministic retrieval + git engine"
  homepage "https://pixel-cli.dev/"
  # Homebrew validates a URL for every simulated OS/arch at tap
  # time; the per-target URLs in the on_* blocks are the ones
  # actually used. This top-level URL satisfies the check.
  url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.6/pixel-v0.12.6-aarch64-apple-darwin.tar.gz"
  sha256 "1f7206d6859400bfaf5a03629d6536d44466975beb49bec42159710838cb507e"
  license "MIT"

  # Linux only: the static musl binary laid out as a keg, poured without
  # the C compiler a build from source would require. macOS installs from
  # its archive below.
  bottle do
    root_url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.6"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "450ebe784c045ecfe610b25ad5a94a8a903d080a4b78b7721d111c063946cec4"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "e3f0faf1a63963affb033ca446c02b58d407a4ee4a0e5c735b8a3f8835d175fe"
  end

  on_macos do
    on_intel do
      # No prebuilt Intel binary; refuse rather than install the
      # arm64 tarball. Build from source: cargo build --release -p pixel-cli
      depends_on arch: :arm64
    end

    on_arm do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.6/pixel-v0.12.6-aarch64-apple-darwin.tar.gz"
      sha256 "1f7206d6859400bfaf5a03629d6536d44466975beb49bec42159710838cb507e"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.6/pixel-v0.12.6-aarch64-unknown-linux-musl.tar.gz"
      sha256 "4c9e8139b46402cb8a44ec5c46a8d3a144d87354b1f7cfc38f36975ced47b6c1"
    end
    on_intel do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.6/pixel-v0.12.6-x86_64-unknown-linux-musl.tar.gz"
      sha256 "27d866207a7359daa230c174c89658c241381b46a25de85d37e1694893c9de0b"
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
