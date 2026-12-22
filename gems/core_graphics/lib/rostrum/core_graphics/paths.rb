# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module CoreGraphics
    module Paths
      def box(rect)
        left, top, width, height = rect.to_a
        @step.const_get(:CGRect)[left, top, width, height]
      end

      def begin_path = @step.CGContextBeginPath(@context)

      def add_rect(rect) = @step.CGContextAddRect(@context, box(rect))

      def move(command)
        _, across, down = command
        @step.CGContextMoveToPoint(@context, across, down)
      end

      def line(command)
        _, across, down = command
        @step.CGContextAddLineToPoint(@context, across, down)
      end

      def cubic(command)
        _, first_across, first_down, second_across, second_down, across, down = command
        @step.CGContextAddCurveToPoint(@context, first_across, first_down, second_across, second_down, across, down)
      end

      def close(_command) = @step.CGContextClosePath(@context)

      def draw_path(mode) = @step.CGContextDrawPath(@context, mode)

      def clip = @step.CGContextClip(@context)
    end
  end
end
