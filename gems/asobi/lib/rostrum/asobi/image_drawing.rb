# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "image"

module Asobi
  class Image
    module Draw
      def draw(node, painter) = (Image === node) ? painter.image(node) : super
    end

    module BuildCanvas
      def image(node) = sized(node.frame.map { num(it) }) { draw(["image", *it, node.src]) }

      private def sized(frame) = frame.last(2).all?(&:positive?) ? yield(frame) : nothing

      private def fade(node, alpha)
        # asobi 0.4.0 fades a shape by making its color transparent, and an image has none.
        kind, shape = node
        (kind == "draw" && @shapes[shape][0] == "image") ? nil : super
      end
    end
  end

  module Drawing
    module Recorder
      module_function def image(node) = { "shape" => "image", "src" => node.src, **%w[x y width height].zip(node.frame).to_h }
    end
  end

  module SVG
    module Writer
      module_function def image(node)
        left, top, width, height = node.frame.map { Asobi.fmt(it) }
        %(<image x="#{left}" y="#{top}" width="#{width}" height="#{height}" preserveAspectRatio="none" href="#{node.src}"/>)
      end
    end
  end

  # The check.js in asobi 0.4.0 refuses a reel with a shape it doesn't list.
  Edits.add("check.js", {
    # A reel can come from a stranger's link, and the server at an image's
    # address sees who loads it.
    "    W: word(/./su, api.MAX_TEXT)," => <<~'JS'.chomp,
      W: word(/./su, api.MAX_TEXT),
      $: word(/^data:image\/png;base64,[A-Za-z0-9+\/]+={0,2}$/, api.MAX_CHARS),
    JS
    "text:WpfOnn" => "text:WpfOnn image:nnpp$",
  })

  Edits.add("paint.js", {
    "  p.paths = []; p.words = [];" => <<~JS.chomp,
      p.images = reel.shapes.map((s) => (s[0] === "image" ? loadImage(s[5]) : null));
      p.paths = []; p.words = [];
    JS
    # asobi 0.4.0 draws a still picture once. Firefox 162 and WebKit 27.2
    # haven't decoded a 1500 x 1500 PNG of noise by then, and draw nothing.
    "  p.hits = p.reacts.some(" => "  redrawWhenLoaded(p);\n  p.hits = p.reacts.some(",
    "function corners(r) {" => <<~JS.chomp,
      var IMAGES = new Map();
      function loadImage(src) {
        var img = IMAGES.get(src);
        if (!img) { IMAGES.set(src, img = new Image()); img.src = src; }
        return img;
      }

      function redrawWhenLoaded(p) {
        var loading = p.images.filter((i) => i && !i.complete), left = loading.length;
        if (!left || p.moving) return;
        p.moving = true;
        var done = () => { if (!--left) requestAnimationFrame(() => requestAnimationFrame(() => { p.moving = false; })); };
        loading.forEach((i) => { i.addEventListener("load", done); i.addEventListener("error", done); });
      }

      function corners(r) {
    JS
    "!!l && p.shapes[n.s][0] !== \"text\"" => "!!l && !/^(text|image)$/.test(p.shapes[n.s][0])",
    "else if (sh[0] === \"rect\") q =" => "else if (sh[0] === \"rect\" || sh[0] === \"image\") q =",
    "  if (kind === \"text\") return words(" => <<~JS.chomp,
      if (kind === "image") { if (p.images[n.s].naturalWidth) ctx.drawImage(p.images[n.s], r, sh[2], sh[3], sh[4]); return; }
      if (kind === "text") return words(
    JS
    "else if (kind === \"rect\") { // how far" => "else if (kind === \"rect\" || kind === \"image\") { // how far",
    "x[1].k === DRAW && p.shapes[x[1].s][0] !== \"text\"" => "x[1].k === DRAW && !/^(text|image)$/.test(p.shapes[x[1].s][0])",
  })

  Drawing.singleton_class.prepend(Image::Draw)
  Canvas::Builder.prepend(Image::BuildCanvas)
end
