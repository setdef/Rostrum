# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "tasks/lib/gate/package"

# The folders whose Ruby the gate checks one by one: the tooling in tasks/,
# and each gem in gems/.
PACKAGES = Gate::Package.all(__dir__)

Dir.glob("tasks/*.rake").each { import it }

# Default runs gates only, never fixers.
task default: %w[gate]
