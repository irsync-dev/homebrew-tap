class IrsyncBeta < Formula
  desc "irsync is a one-way directory synchroniser in the mould of rsync, rebuilt for today's networks."
  homepage "https://irsync.org"
  version "0.1.0-beta.11"
  if OS.mac? && Hardware::CPU.arm?
    url "https://github.com/irsync-dev/irsync/releases/download/v0.1.0-beta.11/irsync-aarch64-apple-darwin.tar.xz"
    sha256 "3f7159b8d977cdeac7aa0a2bc116210e8f00afe30003705267b06e94488cf0d9"
  end
  if OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/irsync-dev/irsync/releases/download/v0.1.0-beta.11/irsync-aarch64-unknown-linux-musl.tar.xz"
      sha256 "c8ab5e17bde87ca82874f88c567e8b675caed87c63f3c7fe6bce05c34dbb6f40"
    end
    if Hardware::CPU.intel?
      url "https://github.com/irsync-dev/irsync/releases/download/v0.1.0-beta.11/irsync-x86_64-unknown-linux-musl.tar.xz"
      sha256 "db27145c9b8d22567d01ad86746c105752315cd5438f132b85c40d72c57f7ac5"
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
    doc.install Dir["doc/*.html"]
    leftover_contents = Dir["*"] - doc_files

    # Install any leftover files in pkgshare; these are probably config or
    # sample files.
    pkgshare.install(*leftover_contents) unless leftover_contents.empty?
  end
end
