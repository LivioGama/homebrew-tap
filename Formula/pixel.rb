class Pixel < Formula
  desc "Local control layer for coding agents — deterministic retrieval + git engine"
  homepage "https://pixel-cli.dev/"
  # Homebrew validates a URL for every simulated OS/arch at tap
  # time; the per-target URLs in the on_* blocks are the ones
  # actually used. This top-level URL satisfies the check.
  url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.4/pixel-v0.12.4-aarch64-apple-darwin.tar.gz"
  sha256 "d7f2ee755a08a03cf3cb7c8678fd0ac7f5b3bcdbbf18f5853c31ecddd419a97d"
  license "MIT"

  # Linux only: the static musl binary laid out as a keg, poured without
  # the C compiler a build from source would require. macOS installs from
  # its archive below.
  bottle do
    root_url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.4"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "9f97c47a059a1471dccc3b441ab20035a983d4221117fbfd9afc30f0403e704f"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "d178773ec1ea962b169a5006b934c8bf5b2d4db5b8e074ca15de5db231523972"
  end

  on_macos do
    on_intel do
      # No prebuilt Intel binary; refuse rather than install the
      # arm64 tarball. Build from source: cargo build --release -p pixel-cli
      depends_on arch: :arm64
    end

    on_arm do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.4/pixel-v0.12.4-aarch64-apple-darwin.tar.gz"
      sha256 "d7f2ee755a08a03cf3cb7c8678fd0ac7f5b3bcdbbf18f5853c31ecddd419a97d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.4/pixel-v0.12.4-aarch64-unknown-linux-musl.tar.gz"
      sha256 "9bf81bddd207bd36ceb977aa1d45ebe1d7c6c619dea89bbc496cbc9b58b96777"
    end
    on_intel do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.4/pixel-v0.12.4-x86_64-unknown-linux-musl.tar.gz"
      sha256 "1f6cf71a436612544f08554a57d1d96b44521a8dcd2eba720eb454bd93800f8f"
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
