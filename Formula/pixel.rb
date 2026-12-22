class Pixel < Formula
  desc "Local control layer for coding agents — deterministic retrieval + git engine"
  homepage "https://pixel-cli.dev/"
  # Homebrew validates a URL for every simulated OS/arch at tap
  # time; the per-target URLs in the on_* blocks are the ones
  # actually used. This top-level URL satisfies the check.
  url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.8/pixel-v0.12.8-aarch64-apple-darwin.tar.gz"
  sha256 "c185447c7d173e194a3e84e4f4cb5b328bcb0bc3dd4ce04fddc6ea10a12957c3"
  license "MIT"

  # Linux only: the static musl binary laid out as a keg, poured without
  # the C compiler a build from source would require. macOS installs from
  # its archive below.
  bottle do
    root_url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.8"
    sha256 cellar: :any_skip_relocation, arm64_linux:  "4a128fcc258f50111234cccf8114e4b6503b9cabe82c8ed7691221a740034a2b"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "5554dee4a30aaed607feca64f5130ea9b73c68a1cd191681fb8c280c838b54f6"
  end

  on_macos do
    on_intel do
      # No prebuilt Intel binary; refuse rather than install the
      # arm64 tarball. Build from source: cargo build --release -p pixel-cli
      depends_on arch: :arm64
    end

    on_arm do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.8/pixel-v0.12.8-aarch64-apple-darwin.tar.gz"
      sha256 "c185447c7d173e194a3e84e4f4cb5b328bcb0bc3dd4ce04fddc6ea10a12957c3"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.8/pixel-v0.12.8-aarch64-unknown-linux-musl.tar.gz"
      sha256 "2321303161011fcb1664be8302d62589f6b59bf0354b437e8eb5482c1a380117"
    end
    on_intel do
      url "https://github.com/Pixel-CLI/pixel/releases/download/v0.12.8/pixel-v0.12.8-x86_64-unknown-linux-musl.tar.gz"
      sha256 "b1a486fac16a3cf64f7d39e31618cb7c4211bbd8c39904887045986c41c0f24e"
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
