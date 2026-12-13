import process from "node:process";
import { defineConfig } from "@playwright/test";

const { APP_HOSTNAME: appHostname, APP_PORT: appPort } = process.env;
if (!appHostname) {
  throw new Error("APP_HOSTNAME is required");
}
if (!appPort) {
  throw new Error("APP_PORT is required");
}
const appUrl = `http://${appHostname}:${appPort}`;

export default defineConfig({
  expect: {
    timeout: 2_000,
    toHaveScreenshot: {
      maxDiffPixels: 0,
      stylePath: "./playwright/screenshot.css",
      threshold: 0,
    },
  },
  forbidOnly: true,
  fullyParallel: true,
  projects: [
    {
      name: "server",
      testMatch: "**/server/**/*.spec.ts",
    },
    {
      name: "mobile-small",
      testMatch: "**/client/**/*.spec.ts",
      use: {
        browserName: "chromium",
        viewport: { height: 635, width: 375 },
      },
    },
    {
      name: "mobile-medium",
      testMatch: "**/client/**/*.spec.ts",
      use: {
        browserName: "chromium",
        viewport: { height: 700, width: 402 },
      },
    },
    {
      name: "mobile-large",
      testMatch: "**/client/**/*.spec.ts",
      use: {
        browserName: "chromium",
        viewport: { height: 780, width: 440 },
      },
    },
    {
      name: "desktop-small",
      testMatch: "**/client/**/*.spec.ts",
      use: {
        browserName: "chromium",
        viewport: { height: 1080, width: 1920 },
      },
    },
    {
      name: "desktop-large",
      testMatch: "**/client/**/*.spec.ts",
      use: {
        browserName: "chromium",
        viewport: { height: 1440, width: 2560 },
      },
    },
  ],
  reporter: "list",
  retries: 0,
  snapshotPathTemplate: "{testDir}/screenshots/{arg}--{projectName}{ext}",
  testDir: "./playwright",
  testMatch: "**/*.spec.ts",
  timeout: 5_000,
  use: {
    actionTimeout: 2_000,
    baseURL: appUrl,
    screenshot: "only-on-failure",
    trace: "retain-on-failure",
  },
});
