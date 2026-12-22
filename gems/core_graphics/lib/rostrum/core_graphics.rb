# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "rostrum"
%w[paths paints canvas brush outline face fonts type line picture layer umbra painter sheet camera].each { require_relative "core_graphics/#{it}" }
