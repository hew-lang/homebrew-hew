# The newest release or release candidate. Use hew for final releases only.
class HewNext < Formula
  desc "Statically-typed, actor-oriented programming language (release candidates)"
  homepage "https://hew.sh"
  version "0.15.0-rc1"
  license any_of: ["MIT", "Apache-2.0"]

  conflicts_with "hew-lang/hew/hew", because: "both install a `hew` binary"
  conflicts_with "hew-lang/hew/hew-stable", because: "both install a `hew` binary"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/hew-lang/hew/releases/download/v#{version}/hew-v#{version}-darwin-aarch64.tar.gz"
    sha256 "20be52a5fe895f5037884b7d225d9773b2f201adb4abf5d1c3ff42af40408728"
  end

  on_linux do
    if Hardware::CPU.intel?
      url "https://github.com/hew-lang/hew/releases/download/v#{version}/hew-v#{version}-linux-x86_64.tar.gz"
      sha256 "a4e511de7d561e0c59c94c56a70d53a0a8503f8f3214b37af84f7987e3054991"
    else
      url "https://github.com/hew-lang/hew/releases/download/v#{version}/hew-v#{version}-linux-aarch64.tar.gz"
      sha256 "ebb0442d1eb32e88aa82d2ac49e132927c201c3d314f4fa706e287171a43491c"
    end
  end

  def install
    bin.install Dir["bin/*"]
    lib.install Dir["lib/*"]
    include.install Dir["include/*"] if File.directory?("include")
    (share/"hew").install Dir["share/hew/*"] if File.directory?("share/hew")

    (share/"hew/std").mkpath
    (share/"hew/std").install Dir["std/*"]

    bash_completion.install "completions/hew.bash" => "hew"
    zsh_completion.install "completions/hew.zsh" => "_hew"
    fish_completion.install "completions/hew.fish"
  end

  test do
    system "#{bin}/hew", "version"
    system "#{bin}/hew", "lsp", "--version"
    system "#{bin}/hew", "observe", "--version"

    (testpath/"hello.hew").write <<~HEW
      import std.math;

      fn main() {
          println("hello from homebrew");
          println(math.clamp(10, 0, 5).expect("clamp bounds are valid"));
      }
    HEW
    output = shell_output("#{bin}/hew run #{testpath}/hello.hew")
    assert_match "hello from homebrew",
      output
    assert_match "5",
      output

    # The prompt keeps values between lines only with hew-live-host beside hew.
    assert_match "21", pipe_output("#{bin}/hew eval", "let x = 20\nx + 1\n", 0)
  end
end
