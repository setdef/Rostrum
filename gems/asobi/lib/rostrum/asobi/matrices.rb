# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    module Matrices
      module_function def read(affine) = Rostrum::Matrix.new(*affine.to_h.values.map(&:to_f))

      module_function def write(matrix) = ::Asobi::Affine.new(*matrix.deconstruct)
    end
  end
end
