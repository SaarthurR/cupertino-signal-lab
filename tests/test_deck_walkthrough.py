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
            next_step, pointer = page.locator("#guide-next"), page.locator("#guide-pointer")
            expect(next_step).to_have_text("Point at the problem →")

            def press(key, label):
                page.keyboard.press(key)
                expect(next_step).to_have_text(label + " →")
                page.wait_for_function("!document.getAnimations().some(a => a.playState === 'running' && a.effect?.target?.id === 'guide-pointer')")

            press("ArrowRight", "See the fix")
            expect(pointer).to_be_visible()
            press("PageDown", "Point at the longer round")
            self.assertTrue(page.url.endswith("#/wolfe/fix"))
            expect(pointer).to_be_visible()  # the cursor stays put after a click
            press("ArrowLeft", "See the fix")
            self.assertTrue(page.url.endswith("#/wolfe/problem"))
            press("ArrowRight", "Point at the longer round")
            press("ArrowRight", "Point at the green time")
            press("ArrowRight", "See the proof")
            press("ArrowRight", "Run the simulation")
            press("ArrowRight", "Point at cars waiting")
            page.wait_for_function("player && player.frames.length && player.t > player.begin")
            page.keyboard.press("p")
            paused_at = page.evaluate("player.t")
            press("ArrowRight", "Approve")
            press("ArrowRight", "Open De Anza")
            expect(page.locator("#decision")).to_contain_text("Approved")
            self.assertEqual(page.evaluate("player.t"), paused_at)  # approving keeps the run where it was
            press("ArrowLeft", "Approve")
            expect(page.locator('[data-action="approve"]')).to_be_visible()
            press("ArrowRight", "Open De Anza")
            press("ArrowRight", "See the fix")
            self.assertTrue(page.url.endswith("#/deanza/problem"))
            press("ArrowRight", "See the proof")
            press("ArrowRight", "Keep current timing")
            press("ArrowRight", "Show results")
            page.mouse.click(5, 890)
            expect(pointer).to_be_hidden()  # a real mouse click hides the drawn cursor
            page.keyboard.press("ArrowRight")
            expect(page.locator(".slide.active")).to_have_attribute("data-label", "6")
            page.goto(base + "/console/#/wolfe/problem")
            expect(page.locator(".path-h a")).to_be_visible()
            expect(page.locator("#deck-guide")).to_be_hidden()
            page.keyboard.press("ArrowRight")
            self.assertTrue(page.url.endswith("#/wolfe/problem"))
            self.assertEqual(errors, [])
            browser.close()
