# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "steep"

# Steep fails the gate on code it crashed on, couldn't parse, or doesn't
# type, and on a constant or a variable that holds a value of another type
# than its signature declares. By default, Steep reports each of them as a
# hint or as information, and steep check prints neither, so without the
# Steepfile's settings such code passes.
class SteepTest < Minitest::Test
  STEEPFILE = Pathname(File.expand_path("../../Steepfile", __dir__))

  SKIPPED_CODE = [Steep::Diagnostic::Ruby::UnexpectedError, Steep::Diagnostic::Ruby::SyntaxError, Steep::Diagnostic::Ruby::UnsupportedSyntax].freeze

  def test_code_that_steep_checks_nothing_more_of_is_an_error_in_every_target = targets.each do |target|
    SKIPPED_CODE.each { |diagnostic| assert_equal :error, target.code_diagnostics_config[diagnostic], "#{diagnostic} in the target #{target.name}" }
  end

  def test_a_value_of_another_type_than_declared_is_an_error_in_every_target = targets.each do |target|
    assert_equal :error, target.code_diagnostics_config[Steep::Diagnostic::Ruby::IncompatibleAssignment], "in the target #{target.name}"
  end

  def test_every_package_has_a_target_of_its_own = assert_equal Gate::Package.all(File.dirname(STEEPFILE)).map { it.name.to_sym }, targets.map(&:name)

  private def targets
    project = Steep::Project.new(steepfile_path: STEEPFILE)
    Steep::Project::DSL.parse(project, STEEPFILE.read, filename: STEEPFILE.to_s)
    project.targets
  end
end
