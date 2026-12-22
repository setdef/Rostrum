# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "tasks/lib/gate/package"

# One target for each package, so that each package's code is checked against
# the signatures in its sig/, those of the repository's gems its manifest lists,
# and the libraries it lists, and no package leans on another's signatures by
# accident.
Gate::Package.all(__dir__).each do |package|
  target package.name.to_sym do
    dependencies = package.dependencies
    signature(*dependencies.signatures)
    check package.lib
    library(*dependencies.libraries) unless dependencies.libraries.empty?

    # Steep reports a crash inside a file (UnexpectedError) as a hint, a file
    # it can't parse (SyntaxError) as information, and syntax it doesn't type
    # (UnsupportedSyntax), such as case/in or an anonymous * passed on, as a
    # hint: all below warning, the lowest severity that steep check fails on.
    # It checks nothing more of code it crashed on or couldn't parse, and
    # nothing inside a case/in. steep check fails on all three as errors, so
    # that no such code passes unchecked.
    configure_code_diagnostics(Steep::Diagnostic::Ruby::UnexpectedError => :error, Steep::Diagnostic::Ruby::SyntaxError => :error, Steep::Diagnostic::Ruby::UnsupportedSyntax => :error)

    # Steep reports a constant or a variable that holds a value of another type
    # than its signature declares (IncompatibleAssignment) as a hint, so such a
    # constant passed. steep check fails on it as an error.
    configure_code_diagnostics(Steep::Diagnostic::Ruby::IncompatibleAssignment => :error)
  end
end
