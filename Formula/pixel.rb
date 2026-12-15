class Pixel < Formula
  desc "Local control layer for coding agents — deterministic retrieval + git engine"
  homepage "https://pixel-cli.dev/"
  # Homebrew validates a URL for every simulated OS/arch at tap
  # time; the per-target URLs in the on_* blocks are the ones
  # actually used. This top-level URL satisfies the check.
  url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.5/pixel-v0.12.5-aarch64-apple-darwin.tar.gz"
  sha256 "5d3330319fc48437d125a938ed35c8d3e8cc78d4b63bf338826a647b4442073f"
  license "MIT"

  # Linux only: the static musl binary laid out as a keg, poured without
  # the C compiler a build from source would require. macOS installs from
  # its archive below.
  bottle do
    root_url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.5"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "038669fac7872d31af5cffa07449440d2fb6a0d56366523bfadbfe194ce18717"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "3d9196ad86e7032a4bfe1c768cfef908e04592530d44a0d6a07c601f2fa1157a"
  end

  on_macos do
    on_intel do
      # No prebuilt Intel binary; refuse rather than install the
      # arm64 tarball. Build from source: cargo build --release -p pixel-cli
      depends_on arch: :arm64
    end

    on_arm do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.5/pixel-v0.12.5-aarch64-apple-darwin.tar.gz"
      sha256 "5d3330319fc48437d125a938ed35c8d3e8cc78d4b63bf338826a647b4442073f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.5/pixel-v0.12.5-aarch64-unknown-linux-musl.tar.gz"
      sha256 "a2cfee804791ecaebd923fc4f85eda04138cdabb6e5ef73e1bec02b65bae6159"
    end
    on_intel do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.5/pixel-v0.12.5-x86_64-unknown-linux-musl.tar.gz"
      sha256 "fea4cb9572080e4dec6d664cd5be92916b1abf136e859054473ac453a1c6ca9e"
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
