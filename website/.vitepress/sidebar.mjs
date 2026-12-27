// Navigation of the latest version. npm run docs:archive reads this file at the archived git ref,
// so every archived version keeps the sidebar it was released with.

export const nav = [
  { text: "Home", link: "/" },
  { text: "Documentation", link: "/introduction" },
];

export const sidebar = [
  {
    text: "Docs",
    items: [
      { text: "Introduction", link: "/introduction" },
      { text: "Installation", link: "/installation" },
      { text: "Getting Started", link: "/getting-started" },
      { text: "Examples", link: "/examples" },
      { text: "Changelog", link: "/release" },
    ],
  },
  {
    text: "Guide",
    collapsed: false,
    items: [
      { text: "API", link: "/guide/api" },
      { text: "Endpoint", link: "/guide/endpoint" },
      { text: "Endpoint Config", link: "/guide/endpoint-config" },
      { text: "Request Params", link: "/guide/params" },
      { text: "Send & Response", link: "/guide/send" },
      { text: "Logging", link: "/guide/logging" },
      { text: "Org Mocks", link: "/guide/org-mocks" },
      { text: "Unit Tests", link: "/guide/unit-tests" },
    ],
  },
  {
    text: "Reference",
    collapsed: false,
    items: [{ text: "API Reference", link: "/api/reference" }],
  },
];
