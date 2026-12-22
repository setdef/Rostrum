# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

%w[color matrix font metrics look shapes arrangements stage film encoder print].each { require_relative "rostrum/#{it}" }
