require_relative "../lib/git_subtree_download_strategy"

class Gengenlib < Formula
  desc "Perl generation utilities, bundled with CodeSets and TextDomain"
  homepage "https://foss.rapidcow.org/project/siteconf/"
  url "https://github.com/rapidcow/siteconf.git",
      using:   GitSubtreeDownloadStrategy,
      tag:     "gengenlib/v0.01_00",
      subtree: "gengenlib"
  version "0.01.00"
  sha256 "1d55a483726f53e704db1cd528b7503c8bdfdad42cd6d4f388a1dce2e735689d"
  license "GPL-3.0-only"

  depends_on "gettext"
  depends_on "perl"

  # codesets and textdomain are plumbing: they are installed with gengenlib
  # (on the default @INC, so that ./configure finds them) and not on their own.
  resource "Encode-Locale" do
    url "https://cpan.metacpan.org/authors/id/G/GA/GAAS/Encode-Locale-1.05.tar.gz"
    sha256 "176fa02771f542a4efb1dbc2a4c928e8f4391bf4078473bd6040d8f11adb0ec1"
  end

  resource "libintl-perl" do
    url "https://cpan.metacpan.org/authors/id/G/GU/GUIDO/libintl-perl-1.37.tar.gz"
    sha256 "a49b08d56813789e5f03289a3f949459eafe9e40a1a9fc066c42c90009a322cf"
  end

  resource "codesets" do
    url "https://github.com/rapidcow/siteconf.git",
        using:   GitSubtreeDownloadStrategy,
        tag:     "codesets/v0.00_00",
        subtree: "codesets"
    version "0.00.00"
    sha256 "cd644b0882a1655c73e32cefd7e2899eae8f635522f76ac2a3db23f7c0317fdf"
  end

  resource "textdomain" do
    url "https://github.com/rapidcow/siteconf.git",
        using:   GitSubtreeDownloadStrategy,
        tag:     "textdomain/v0.00_00",
        subtree: "textdomain"
    version "0.00.00"
    sha256 "f81aee21141fb99cf3c9154658d92c7a8e69e78e9352bb81fc9f7e828a52b9ca"
  end

  def install
    ENV.delete "PERL_MM_OPT"
    ENV.delete "PERL_MB_OPT"
    ENV["PERL_MM_USE_DEFAULT"] = "1"

    # Make freshly installed resources visible before Homebrew links the keg.
    perl_version = Formula["perl"].version.major_minor
    ENV.prepend_path "PERL5LIB", lib/"perl5/vendor_perl"/perl_version

    %w[Encode-Locale libintl-perl].each do |name|
      resource(name).stage do
        system "perl", "Makefile.PL", "INSTALLDIRS=vendor", "PREFIX=#{prefix}"
        system "make", "install"
      end
    end

    %w[codesets textdomain].each do |name|
      resource(name).stage do
        system "perl", "Makefile.PL", "INSTALLDIRS=vendor", "PREFIX=#{prefix}"
        system "make"
        system "make", "test"
        system "make", "install"
      end
    end

    system "perl", "Makefile.PL", "INSTALLDIRS=vendor", "PREFIX=#{prefix}"
    system "make"
    system "make", "test"
    system "make", "install"
  end

  test do
    system formula_opt_bin("perl")/"perl", "-MRdKw::I18N::CodeSets", "-MRdKw::L10N::TextDomain",
           "-MRdKw::WwW::GenGenLib=read_make", "-e", "1"
  end
end
