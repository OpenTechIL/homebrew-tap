# Homebrew formula for agentry.
#
# Intended for a tap (e.g. `OpenTechIL/homebrew-tap`): `brew install OpenTechIL/tap/agentry`.
# `version` and the per-asset `sha256` values are release-specific — release automation
# fills them from SHA256SUMS.txt (see packaging/README.md). The 64-zero shas below are
# placeholders so the structure is reviewable before the first tagged release.
class Agentry < Formula
  desc "Dependency manager for AI coding agents"
  homepage "https://github.com/OpenTechIL/agentry"
  version "0.5.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/OpenTechIL/agentry/releases/download/v#{version}/agentry-#{version}-macos-arm64.tar.gz"
      sha256 "d11bc6a97f7496b823f875caeff002c7f002affd73ee5ffc1117b241d7a62c34"
    end
    on_intel do
      url "https://github.com/OpenTechIL/agentry/releases/download/v#{version}/agentry-#{version}-macos-x86_64.tar.gz"
      sha256 "a691fa2a8064159757d2bde62c3b3fda45a5dcc7b4774b7473f75e78e9707dd3"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/OpenTechIL/agentry/releases/download/v#{version}/agentry-#{version}-linux-x86_64.tar.gz"
      sha256 "b9ef8c8ddc8b9187a3af29c9a9f73cd5958797da77c7b37d3475ad8e968af873"
    end
    # linux-arm64 has no prebuilt binary yet (see install.sh); use `uv tool install`.
  end

  def install
    # The release asset is a one-folder build: an agentry/ folder holding the `agentry`
    # executable and its `_internal/` libraries. Homebrew unpacks it and enters agentry/,
    # so the folder's contents go to libexec and bin/ only gets symlinks. The executable
    # finds `_internal/` through the symlink. A one-folder build starts in ~0.2s, where
    # the one-file build unpacked itself on every run (~5s on macOS).
    libexec.install Dir["*"]
    bin.install_symlink libexec/"agentry"
    # Short aliases. `agy` is kept for back-compat, but Google's Antigravity CLI also
    # claims that name — `agyx` is the short name that cannot collide. Homebrew prints its
    # own caveat when a linked binary is shadowed on PATH.
    bin.install_symlink libexec/"agentry" => "agy"
    bin.install_symlink libexec/"agentry" => "agyx"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/agentry version")
  end
end
