class IrsyncBeta < Formula
  desc "irsync is a one-way directory synchroniser in the mould of rsync, rebuilt for today's networks."
  homepage "https://irsync.org"
  version "0.1.0-beta.12"
  if OS.mac? && Hardware::CPU.arm?
    url "https://github.com/irsync-dev/irsync/releases/download/v0.1.0-beta.12/irsync-aarch64-apple-darwin.tar.xz"
    sha256 "dda7fc76e17b3ec087ac491c36e00cf521a61beebd46dc82abde35bf99f00fe6"
  end
  if OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/irsync-dev/irsync/releases/download/v0.1.0-beta.12/irsync-aarch64-unknown-linux-musl.tar.xz"
      sha256 "272d2de2ceacc7a537e3e0d72cf8034a2d858d8f5cf2d1c48cf83267c78aad26"
    end
    if Hardware::CPU.intel?
      url "https://github.com/irsync-dev/irsync/releases/download/v0.1.0-beta.12/irsync-x86_64-unknown-linux-musl.tar.xz"
      sha256 "c2d3e3cc822f5a0498d91f8e1f0c2631a975567d9913ff6b02c0f9a018dc8a72"
    end
  end
  license "MIT"
  conflicts_with "irsync-dev/tap/irsync", because: "both install irsync and fileset"
  conflicts_with "irsync-dev/tap/irsync-alpha", because: "both install irsync and fileset"

  BINARY_ALIASES = {
    "aarch64-apple-darwin":               {},
    "aarch64-pc-windows-gnu":             {},
    "aarch64-unknown-linux-gnu":          {},
    "aarch64-unknown-linux-musl-dynamic": {},
    "aarch64-unknown-linux-musl-static":  {},
    "x86_64-pc-windows-gnu":              {},
    "x86_64-unknown-linux-gnu":           {},
    "x86_64-unknown-linux-musl-dynamic":  {},
    "x86_64-unknown-linux-musl-static":   {},
  }.freeze

  def target_triple
    cpu = Hardware::CPU.arm? ? "aarch64" : "x86_64"
    os = OS.mac? ? "apple-darwin" : "unknown-linux-gnu"

    "#{cpu}-#{os}"
  end

  def install_binary_aliases!
    BINARY_ALIASES[target_triple.to_sym].each do |source, dests|
      dests.each do |dest|
        bin.install_symlink bin/source.to_s => dest
      end
    end
  end

  def install
    if OS.mac? && Hardware::CPU.arm?
      bin.install "irsync", "fileset"
    end
    if OS.linux? && Hardware::CPU.arm?
      bin.install "irsync", "fileset"
    end
    if OS.linux? && Hardware::CPU.intel?
      bin.install "irsync", "fileset"
    end

    install_binary_aliases!

    # Homebrew will automatically install these, so we don't need to do that
    doc_files = Dir["README.*", "readme.*", "LICENSE", "LICENSE.*", "CHANGELOG.*"]
    man1.install Dir["man/man1/*.1"]
    man5.install Dir["man/man5/*.5"]
    doc.install "doc/book"
    generate_completions_from_executable(bin/"irsync", "completions")
    generate_completions_from_executable(bin/"fileset", "completions")
    leftover_contents = Dir["*"] - doc_files

    # Install any leftover files in pkgshare; these are probably config or
    # sample files.
    pkgshare.install(*leftover_contents) unless leftover_contents.empty?
  end
end
