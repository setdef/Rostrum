# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module CoreGraphics
    class Canvas
      include Paths
      include Paints

      attr_reader :step, :context

      def initialize(step, context)
        @step = step
        @context = context
        @step.CGContextSetLineJoin(context, @step.const_get(:KCGLineJoinRound))
        @step.CGContextSetLineCap(context, @step.const_get(:KCGLineCapRound))
        @step.CGContextSetInterpolationQuality(context, @step.const_get(:KCGInterpolationHigh))
      end

      def inside
        @step.CGContextSaveGState(@context)
        yield
      ensure
        @step.CGContextRestoreGState(@context)
      end

      def under(matrix) = inside do
        concat(matrix)
        yield
      end

      def concat(matrix)
        across_x, across_y, down_x, down_y, right, down = matrix.to_a
        @step.CGContextConcatCTM(@context, @step.const_get(:CGAffineTransform)[across_x, across_y, down_x, down_y, right, down])
      end

      def upright(left, bottom, &) = under(Rostrum::Matrix.new(1.0, 0.0, 0.0, -1.0, left, bottom), &)

      def scale = Canvas.matrix(@step.CGContextGetCTM(@context)).stretch

      def self.matrix(transform) = Rostrum::Matrix.new(a: transform.a, b: transform.b, c: transform.c, d: transform.d, e: transform.tx, f: transform.ty)

      def transparent(alpha)
        @step.CGContextSetAlpha(@context, alpha)
        @step.CGContextBeginTransparencyLayer(@context, nil)
        yield
      ensure
        @step.CGContextEndTransparencyLayer(@context)
      end
    end
  end
end
