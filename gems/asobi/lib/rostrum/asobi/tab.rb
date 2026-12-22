# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module Rostrum
  module Asobi
    class Tab
      CLOCK = <<~JS
        let now = 0, queue = [];
        performance.now = () => now;
        window.requestAnimationFrame = (f) => queue.push(f);
        window.cancelAnimationFrame = () => {};
        window.drawAt = (ms) => { now = ms; const q = queue; queue = []; q.forEach((f) => f(now)); };
      JS
      SETTLING = "new Promise((settled) => setTimeout(settled, 500))"

      def self.time(frame) = (frame * 1000.0 / Page::FPS) + 1

      def initialize(chrome, width, height)
        @chrome = chrome
        @session = chrome.call("Target.attachToTarget", targetId: chrome.call("Target.createTarget", url: "about:blank").fetch("targetId"), flatten: true).fetch("sessionId")
        command("Emulation.setDeviceMetricsOverride", width:, height:, deviceScaleFactor: 1, mobile: false)
        command("Page.enable")
        command("Page.addScriptToEvaluateOnNewDocument", source: CLOCK)
      end

      def show(pages, &) = pages.each { showing(it, &) }

      def load(path)
        navigate(path)
        command("Runtime.evaluate", expression: SETTLING, awaitPromise: true)
        shoot(0)
      end

      def measure(specimen) = specimen.saved { |path| navigate(path) && command("Runtime.evaluate", expression: "window.measured", returnByValue: true).dig("result", "value") }

      private def navigate(path)
        command("Page.navigate", url: "file://#{File.expand_path(path)}")
        @chrome.until_message { it["method"] == "Page.loadEventFired" }
      end

      def shoot(frame)
        command("Runtime.evaluate", expression: "window.drawAt(#{Tab.time(frame)})")
        command("Page.captureScreenshot", format: "png").fetch("data").unpack1("m0")
      end

      private def showing(page)
        page.saved { load(it) }
        page.frames.times { yield frame_of(page, it) }
      end

      private def frame_of(page, index) = page.frame(shoot(index))

      private def command(method, **) = @chrome.call(method, @session, **)
    end
  end
end
