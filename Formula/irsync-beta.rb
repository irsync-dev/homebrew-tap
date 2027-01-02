class IrsyncBeta < Formula
  desc "irsync is a one-way directory synchroniser in the mould of rsync, rebuilt for today's networks."
  homepage "https://irsync.org"
  version "0.1.0-beta.13"
  if OS.mac? && Hardware::CPU.arm?
    url "https://github.com/irsync-dev/irsync/releases/download/v0.1.0-beta.13/irsync-aarch64-apple-darwin.tar.xz"
    sha256 "972fb06258c24fd8bd23554d773af8d63c113a9db42d4ededc1a57fa5c51baf6"
  end
  if OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/irsync-dev/irsync/releases/download/v0.1.0-beta.13/irsync-aarch64-unknown-linux-musl.tar.xz"
      sha256 "c0a52a197dc7c61deb00fd3ec46bd283666b0e042824610646e0880bc634e9c7"
    end
    if Hardware::CPU.intel?
      url "https://github.com/irsync-dev/irsync/releases/download/v0.1.0-beta.13/irsync-x86_64-unknown-linux-musl.tar.xz"
      sha256 "39b894e3cb582257278c97ebef871c934e9ce5a618551aeec1a809ac1e355897"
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
