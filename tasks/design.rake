# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "tmpdir"
require_relative "lib/gate/ratings"

# Flog, Flay, Reek, and RubyCritic read the code that the packages run: each
# Ruby file under a package's lib/. They read every package at once, so Flay
# finds code that two gems repeat.
DESIGN_SOURCES = PACKAGES.flat_map(&:lib_files).freeze

# The highest Flog score a method may have, and the smallest mass of code that
# Flay compares: RDoculous's limits, from which setdef's Ruby starts. Lower
# either whenever the code allows it; never raise it.
FLOG_LIMIT = 9.1
FLAY_MASS = 16

desc "Fail when Flog scores a method above #{FLOG_LIMIT}"
task :flog do
  require "flog"
  # RubyCritic 5.0.0 also passes continue: true, with which Flog skips a
  # file it can't parse, and so checks nothing there. Without it, Flog
  # raises.
  flog = Flog.new(methods: true)
  flog.flog(*DESIGN_SOURCES)
  scores = flog.totals.sort_by { |_, score| -score }
  complex = scores.select { |_, score| score.round(1) > FLOG_LIMIT }
  complex.each { |method, score| puts format("%.1f: %s %s", score, method, flog.method_locations[method]) }
  abort "Flog scores #{complex.size} method(s) above #{FLOG_LIMIT}" unless complex.empty?
  puts format("The most complex method, %s, scores %.1f", *scores.first)
end

desc "Fail when Flay finds the same code twice, at a mass of #{FLAY_MASS} or more"
task :flay do
  require "flay"
  flay = Flay.new(mass: FLAY_MASS)
  flay.process(*DESIGN_SOURCES)
  flay.report
  abort "Flay found duplicated code" unless flay.total.zero?
end

desc "Fail on every code smell Reek finds (.reek.yml)"
task :reek do
  require "reek"
  # Reek's command line skips a file whose name doesn't end in .rb, even
  # one named on it, so the task hands each file to Reek's examiner, as
  # RubyCritic does. The examiner raises on a file it can't read.
  configuration = Reek::Configuration::AppConfiguration.from_path(Pathname(".reek.yml"))
  location = Reek::Report::SingleLineLocationFormatter
  report = Reek::Report::TextReport.new(warning_formatter: Reek::Report::SimpleWarningFormatter.new(location_formatter: location))
  DESIGN_SOURCES.each { report.add_examiner(Reek::Examiner.new(Pathname(it), configuration:)) }
  report.show
  abort "Reek found code smells" if report.smells?
end

# RubyCritic rates each file from A to F by the cost of its complexity and
# smells, and its score is the average of those costs. The gate holds each
# file to A, the highest rating, rather than the average to a score, which
# more files of trivial code would raise. RubyCritic reads no .rbs file, so
# sig/ isn't named, and it runs in a shell, which keeps it from exiting the
# rake process. It writes its report outside the repository.
desc "Fail when RubyCritic rates a file of a package's lib/ below A"
task :rubycritic do
  Dir.mktmpdir("rostrum-rubycritic-") do |report|
    sh "bundle", "exec", "rubycritic", "--no-browser", "--format", "json", "--path", report, *PACKAGES.map(&:lib)
    below_a = Gate::Ratings.new(File.read(File.join(report, "report.json"))).below_a
    puts below_a
    abort "RubyCritic rates #{below_a.size} file(s) below A" unless below_a.empty?
  end
end
