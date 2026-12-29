# Rendered by packaging/render.py into Formula/canopy-code.rb of nathanaelguitar/homebrew-canopy.
class CanopyCode < Formula
  desc "Terminal coding agent with remote control from the CanopyChat app"
  homepage "https://canopychat.app"
  version "2026.12.29"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/nathanaelguitar/canopy-code-releases/releases/download/v2026.12.29/canopy-code-2026.12.29-darwin-arm64.tar.gz"
    sha256 "cd012d5b0e56d2f4238a28ae5b67f75350c3dab17f5162afd8d8241666b4c844"
  end

  on_linux do
    on_arm do
      url "https://github.com/nathanaelguitar/canopy-code-releases/releases/download/v2026.12.29/canopy-code-2026.12.29-linux-arm64.tar.gz"
      sha256 "cf8b2cb99436824ac6ec628bb2ae169a541a58c583e1699fdcaccd522fd18029"
    end
    on_intel do
      url "https://github.com/nathanaelguitar/canopy-code-releases/releases/download/v2026.12.29/canopy-code-2026.12.29-linux-x64.tar.gz"
      sha256 "c8b7572d6ae81c785bca9503c3e92e1885cfeb623477d186488370253a5765a0"
    end
  end

  def install
    # The archive's layout goes to libexec as is, so canopy finds its helpers beside its real
    # binary (and the gateway its Web Shell in ../share, the Linux sandbox its bubblewrap in
    # ../codex-resources). Only the commands people run go on the PATH, as small exec wrappers.
    # The helpers stay off it: canopy starts `canopy-code-mode-host` itself. (Under its old name,
    # `codex-code-mode-host`, it collided with the one OpenAI's `codex` cask puts in the same bin
    # directory, which kept `brew link` from linking canopy.)
    libexec.install "bin", "share"
    libexec.install "codex-resources" if OS.linux?
    bin.write_exec_script %w[canopy canopy-gateway canopy-channels].map { |name| libexec/"bin"/name }
  end

  def caveats
    <<~EOS
      Start with:
        canopy

      Sign in to a model provider inside Canopy with /auth:
        - ChatGPT: "Sign in with ChatGPT" (Plus/Pro/Business plans)
        - Claude: "Sign in with Anthropic" uses your Claude subscription through
          Claude Code, which must be installed first:
            brew install --cask claude-code   (macOS)
            npm install -g @anthropic-ai/claude-code
        - Or any API key / OpenAI-compatible endpoint.

      Voice (macOS): run /voice setup, then hold Space to talk (on-device).

      Remote control from the CanopyChat app needs a Canopy account:
        https://canopychat.app/signup
    EOS
  end

  test do
    assert_match "Canopy Code", shell_output("#{bin}/canopy --version")
    assert_predicate libexec/"bin/canopy-code-mode-host", :executable?
    refute_predicate bin/"canopy-code-mode-host", :exist?
  end
end
