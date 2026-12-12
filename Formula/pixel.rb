class Pixel < Formula
  desc "Local control layer for coding agents — deterministic retrieval + git engine"
  homepage "https://pixel-cli.dev/"
  # Homebrew validates a URL for every simulated OS/arch at tap
  # time; the per-target URLs in the on_* blocks are the ones
  # actually used. This top-level URL satisfies the check.
  url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.3/pixel-v0.12.3-aarch64-apple-darwin.tar.gz"
  sha256 "dad8e6aa23cb077bebeb4fa899a56c98d5c2a3a2f1c59ef6aba43757b6866265"
  license "MIT"

  # Linux only: the static musl binary laid out as a keg, poured without
  # the C compiler a build from source would require. macOS installs from
  # its archive below.
  bottle do
    root_url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.3"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "32bdbb77633227b198f17a1efed1f2c6651002af681c8ec1947eef5cfd7b4657"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "ffc876f744be850d7b3cde742be25f6b578ffe5168e20aa11eceaf6202da31d0"
  end

  on_macos do
    on_intel do
      # No prebuilt Intel binary; refuse rather than install the
      # arm64 tarball. Build from source: cargo build --release -p pixel-cli
      depends_on arch: :arm64
    end

    on_arm do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.3/pixel-v0.12.3-aarch64-apple-darwin.tar.gz"
      sha256 "dad8e6aa23cb077bebeb4fa899a56c98d5c2a3a2f1c59ef6aba43757b6866265"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.3/pixel-v0.12.3-aarch64-unknown-linux-musl.tar.gz"
      sha256 "ea387918f5ddeb73b7bc4cc82c7d3f2f8b9bd3faeaab11f4047aa16492f04d74"
    end
    on_intel do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.3/pixel-v0.12.3-x86_64-unknown-linux-musl.tar.gz"
      sha256 "af3352359288aef429dc41d4ee3e7fa940b2d04448c28d8bd29e87b55ce31f1d"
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
