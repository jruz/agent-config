import { expect } from "@playwright/test";
import { test } from "../fixtures.ts";

test("serves HTML at the root", async ({ request }) => {
  const response = await request.get("/");
  const status = response.status();
  expect(status).toBe(200);
  expect(response.headers()["content-type"]).toContain("text/html");
});
