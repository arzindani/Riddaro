"use strict";

const { chromium } = require("playwright");
const http = require("node:http");
const fs = require("node:fs");
const path = require("node:path");

async function waitForServer(url, timeoutMs = 5000) {
  const start = Date.now();
  while (Date.now() - start < timeoutMs) {
    try {
      await new Promise((resolve, reject) => {
        http.get(url, (response) => {
          response.resume();
          response.statusCode === 200 ? resolve() : reject();
        }).on("error", reject);
      });
      return;
    } catch {
      await new Promise((resolve) => setTimeout(resolve, 100));
    }

  }
  throw new Error(`Server did not become ready: ${url}`);
}

const server = http.createServer((request, response) => {
  const requestPath = request.url === "/" ? "/index.html" : request.url.split("?")[0];
  const filePath = path.resolve(__dirname, `.${decodeURIComponent(requestPath)}`);
  fs.readFile(filePath, (error, data) => {
    if (error) {
      response.statusCode = 404;
      response.end("Not found");
      return;
    }
    const extension = path.extname(filePath);
    const contentType = extension === ".svg"
      ? "image/svg+xml"
      : extension === ".js"
        ? "text/javascript"
        : extension === ".css"
          ? "text/css"
          : "text/html";
    response.setHeader("Content-Type", contentType);
    response.end(data);
  });
});

(async () => {
  await new Promise((resolve) => server.listen(8123, "127.0.0.1", resolve));
  await waitForServer("http://127.0.0.1:8123/");

  const browser = await chromium.launch({ headless: true });
  const page = await browser.newPage({ viewport: { width: 1280, height: 720 } });
  const consoleErrors = [];
  page.on("console", (message) => {
    if (message.type() === "error") consoleErrors.push(message.text());
  });
  page.on("pageerror", (error) => consoleErrors.push(error.message));

  await page.goto("http://127.0.0.1:8123/", { waitUntil: "networkidle" });
  if (await page.locator("#game").count() !== 1) {
    throw new Error(`Canvas missing; title=${await page.title()}; url=${page.url()}; body=${await page.locator("body").innerText()}`);
  }
  if (await page.locator("[data-key]").count() !== 8) throw new Error("Touch controls missing");

  await page.keyboard.press("Enter");
  await page.keyboard.down("ArrowRight");
  await page.keyboard.down("ArrowDown");
  await page.waitForTimeout(700);
  await page.keyboard.up("ArrowDown");
  await page.keyboard.up("ArrowRight");

  await page.keyboard.press("KeyZ");
  await page.keyboard.press("KeyX");
  await page.keyboard.press("KeyC");
  await page.keyboard.down("Space");
  await page.waitForTimeout(300);
  await page.keyboard.up("Space");

  await page.waitForTimeout(1200);
  const playingState = await page.evaluate(() => window.FrightFlightDebug.getState());
  if (playingState.mode !== "playing") throw new Error("Game did not enter playing state");
  if (playingState.player.health !== 100) throw new Error("Unexpected starting health");
  await page.locator("#open-builder").click();
  if (!(await page.locator("#builder").isVisible())) throw new Error("Builder did not open");
  await page.getByRole("button", { name: "Lyra" }).click();
  await page.locator("#wing-options").getByRole("button", { name: "Razor" }).click();
  await page.locator("#save-builder").click();
  if (await page.locator("#builder").isVisible()) throw new Error("Builder did not close after save");
  const loadout = await page.evaluate(() => JSON.parse(localStorage.getItem("riddaroDuelwingLoadout")));
  if (loadout.pilot !== "lyra" || loadout.wing !== "wing-2") {
    throw new Error("Loadout did not persist");
  }
  const canvas = await page.locator("#game").evaluate((element) => ({
    width: element.width,
    height: element.height,
    mechanicsLoaded: Boolean(window.FrightFlightMechanics),
  }));
  if (canvas.width !== 540 || canvas.height !== 400) throw new Error("Canvas size changed");
  if (!canvas.mechanicsLoaded) throw new Error("Mechanics module did not load");
  if (consoleErrors.length) throw new Error(`Browser console errors: ${consoleErrors.join("; ")}`);

  await browser.close();
  await new Promise((resolve) => server.close(resolve));
  console.log("Fright Flight browser test passed");
})().catch((error) => {
  console.error(error);
  server.close();
  process.exitCode = 1;
});
