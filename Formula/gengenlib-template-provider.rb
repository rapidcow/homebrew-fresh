require_relative "../lib/git_subtree_download_strategy"

class GengenlibTemplateProvider < Formula
  desc "Template Toolkit dependency provider for gengenlib"
  homepage "https://foss.rapidcow.org/project/siteconf/"
  url "https://github.com/rapidcow/siteconf.git",
      using:   GitSubtreeDownloadStrategy,
      tag:     "template-provider/v0.00_00",
      subtree: "template-provider"
  version "0.00.00"
  sha256 "da0ad853dd1c3ce93c02a799862280a38452b8a42e4b8327a614674878d20605"
  license "GPL-3.0-only"

  depends_on "perl"
  depends_on "rapidcow/fresh/gengenlib"

  def install
    ENV.delete "PERL_MM_OPT"
    ENV.delete "PERL_MB_OPT"

    # Template Toolkit is deliberately not installed here: choose your own
    # (e.g. with cpan and local::lib).  The tests skip when it is missing.
    system "perl", "Makefile.PL", "INSTALLDIRS=vendor", "PREFIX=#{prefix}"
    system "make"
    system "make", "test"
    system "make", "install"
  end

  def caveats
    <<~EOS
      Template Toolkit is not installed by this formula.  Install it yourself
      (for example with cpan and local::lib) before using the provider.
    EOS
  end

  test do
    perl_version = Formula["perl"].version.major_minor
    assert_path_exists lib/"perl5/vendor_perl"/perl_version/"RdKw/WwW/GenGenLib/Template/Provider.pm"
  end
end
