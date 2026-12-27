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
  const requestPath = request.url === "/" ? "/index.html" : request.url;
  const filePath = path.join(__dirname, decodeURIComponent(requestPath));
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
  if (await page.locator("canvas").count() !== 1) throw new Error("Canvas missing");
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
  const canvas = await page.locator("canvas").evaluate((element) => ({
    width: element.width,
    height: element.height,
    mechanicsLoaded: Boolean(window.FrightFlightMechanics),
  }));
  if (canvas.width !== 960 || canvas.height !== 720) throw new Error("Canvas size changed");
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
