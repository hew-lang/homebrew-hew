# The same releases as hew, for installs made when hew followed candidates.
class HewStable < Formula
  desc "Statically-typed, actor-oriented programming language"
  homepage "https://hew.sh"
  version "0.15.0"
  license any_of: ["MIT", "Apache-2.0"]

  conflicts_with "hew-lang/hew/hew", because: "both install a `hew` binary"
  conflicts_with "hew-lang/hew/hew-next", because: "both install a `hew` binary"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/hew-lang/hew/releases/download/v#{version}/hew-v#{version}-darwin-aarch64.tar.gz"
    sha256 "6baef2daa69991fa66fa0c19658add2f507b2d47e04574921bca946148ed36aa"
  end

  on_linux do
    if Hardware::CPU.intel?
      url "https://github.com/hew-lang/hew/releases/download/v#{version}/hew-v#{version}-linux-x86_64.tar.gz"
      sha256 "de11ee8fb38e69d3bc9a73d485d334db596d71df5a59537fe4fc405ee70188e0"
    else
      url "https://github.com/hew-lang/hew/releases/download/v#{version}/hew-v#{version}-linux-aarch64.tar.gz"
      sha256 "85196490f41304fffda73376b3c0dd50949003226a835672e67f94a8c0ce6c84"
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
    if version >= "0.15.0"
      assert_match "21", pipe_output("#{bin}/hew eval", "let x = 20\nx + 1\n", 0)
    end
  end
end
