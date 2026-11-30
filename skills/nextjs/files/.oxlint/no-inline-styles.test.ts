import { it } from "node:test";
import { RuleTester } from "oxlint/plugins-dev";
import noInlineStyles from "./no-inline-styles.ts";

const tester = new RuleTester({
  languageOptions: { parserOptions: { lang: "tsx" } },
});

await it("rejects style attributes on JSX elements", () => {
  tester.run("no-inline-styles", noInlineStyles, {
    invalid: [
      {
        code: '<div style={{ width: "50%" }} />;',
        errors: [{ messageId: "noInlineStyles" }],
      },
      {
        code: '<div style="width: 50%" />;',
        errors: [{ messageId: "noInlineStyles" }],
      },
      {
        code: "<Component style={styles} />;",
        errors: [{ messageId: "noInlineStyles" }],
      },
    ],
    valid: [
      "<div className={styles.track} />;",
      '<progress aria-label="Doses used" value={50} max={100} />;',
      '<div data-style="track" />;',
    ],
  });
});
