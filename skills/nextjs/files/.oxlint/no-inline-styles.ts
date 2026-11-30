import { defineRule } from "@oxlint/plugins";

const noInlineStyles = defineRule({
  create(context) {
    return {
      JSXAttribute(node) {
        if (node.name.type === "JSXIdentifier" && node.name.name === "style") {
          context.report({ messageId: "noInlineStyles", node });
        }
      },
    };
  },
  meta: {
    docs: {
      description: "Disallow inline style attributes on JSX elements",
    },
    messages: {
      noInlineStyles: "Inline styles are not allowed. Use CSS modules instead.",
    },
    schema: [],
    type: "suggestion",
  },
});

export default noInlineStyles;
