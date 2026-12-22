# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "asobi"
require "rostrum"
%w[image_drawing font_tags paints font_names shapes images texts matrices effects looks reader writer loop saved page inheritance pipes chrome tab specimen ruler camera film_song screening].each { require_relative "asobi/#{it}" }
