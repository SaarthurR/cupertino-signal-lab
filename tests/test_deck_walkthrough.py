"""Run the clicker path against the packaged demo with Playwright Chromium installed."""
import tempfile
import threading
import unittest

from tools import demo

try:
    from playwright.sync_api import expect, sync_playwright
except ImportError:
    sync_playwright = None


@unittest.skipUnless(sync_playwright, "requires Playwright Chromium")
class DeckWalkthroughTest(unittest.TestCase):
    def test_presenter_can_reverse_pause_and_take_over(self):
        with tempfile.TemporaryDirectory() as folder, sync_playwright() as pw:
            demo.prepare(folder)
            server = demo.server(folder)
            self.addCleanup(server.server_close)
            threading.Thread(target=server.serve_forever, daemon=True).start()
            self.addCleanup(server.shutdown)
            base = f"http://127.0.0.1:{server.server_port}"
            browser = pw.chromium.launch()
            page = browser.new_page(viewport={"width": 1440, "height": 900})
            errors = []
            page.on("pageerror", lambda error: errors.append(str(error)))
            page.goto(base + "/#5")
            page.get_by_text("Watch recording", exact=True).click()
            video = page.locator("video")
            page.wait_for_function("document.querySelector('video').currentTime > 0")
            page.keyboard.press("ArrowRight")
            self.assertTrue(page.url.endswith("#5"))
            page.get_by_text("Back to slide", exact=True).click()
            expect(video).to_have_js_property("paused", True)
            page.get_by_role("link", name="Skip to results").click()
            expect(page.locator(".slide.active")).to_have_attribute("data-label", "6")
            page.keyboard.press("ArrowLeft")
            page.keyboard.press("ArrowRight")
            next_step = page.locator("#guide-next")
            expect(next_step).to_have_text("See the fix →")
            page.keyboard.press("PageDown")
            expect(page.locator("#guide-pointer")).to_be_visible()
            expect(next_step).to_have_text("See the proof →")
            page.keyboard.press("PageUp")
            expect(next_step).to_have_text("See the fix →")
            page.locator(".path-h a").click()
            expect(next_step).to_have_text("See the proof →")
            next_step.click()
            expect(next_step).to_have_text("Run the simulation →")
            page.keyboard.press("ArrowRight")
            expect(next_step).to_have_text("Review the decision →")
            page.wait_for_function("player && player.frames.length && player.t > player.begin")
            page.locator("#play").click()
            paused_at = page.evaluate("player.t")
            next_step.click()
            expect(next_step).to_have_text("Show results →")
            page.locator("#guide-back").click()
            expect(next_step).to_have_text("Review the decision →")
            self.assertEqual(page.evaluate("player.t"), paused_at)
            page.locator("#play").click()
            page.wait_for_function("t => player.t > t", arg=paused_at)
            page.keyboard.press("ArrowLeft")
            expect(next_step).to_have_text("Run the simulation →")
            page.keyboard.press("ArrowLeft")
            expect(next_step).to_have_text("See the proof →")
            page.locator("#back-deck").click()
            expect(page.locator(".slide.active")).to_have_attribute("data-label", "6")
            page.goto(base + "/console/#/wolfe/problem")
            expect(page.locator(".path-h a")).to_be_visible()
            expect(page.locator("#deck-guide")).to_be_hidden()
            page.keyboard.press("ArrowRight")
            self.assertTrue(page.url.endswith("#/wolfe/problem"))
            self.assertEqual(errors, [])
            browser.close()
