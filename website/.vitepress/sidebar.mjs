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
      { text: "AI Skills", link: "/ai-skills" },
      { text: "Examples", link: "/examples" },
      { text: "Changelog", link: "/release" },
    ],
  },
  {
    text: "Callouts",
    collapsed: false,
    items: [
      { text: "API", link: "/callout/api" },
      { text: "Endpoint", link: "/callout/endpoint" },
      { text: "Get", link: "/callout/get" },
      { text: "Post", link: "/callout/post" },
      { text: "Put", link: "/callout/put" },
      { text: "Patch", link: "/callout/patch" },
      { text: "Delete", link: "/callout/delete" },
      { text: "Request Params", link: "/callout/params" },
      { text: "Response", link: "/callout/response" },
    ],
  },
  {
    text: "Mocking",
    collapsed: true,
    items: [
      { text: "Unit Tests", link: "/mocking/unit-tests" },
      { text: "Org Mocks", link: "/mocking/org-mocks" },
    ],
  },
  {
    text: "Configuration",
    collapsed: true,
    items: [
      { text: "Named Credential", link: "/configuration/named-credential" },
      { text: "Method and Path", link: "/configuration/method-and-path" },
      { text: "Headers", link: "/configuration/headers" },
      { text: "Query Parameters", link: "/configuration/query-parameters" },
      { text: "Timeout", link: "/configuration/timeout" },
      { text: "Status Codes", link: "/configuration/status-codes" },
      { text: "Response Types", link: "/configuration/response-types" },
      { text: "Compression", link: "/configuration/compression" },
      { text: "Client Certificate", link: "/configuration/client-certificate" },
    ],
  },
  {
    text: "Advanced",
    collapsed: true,
    items: [
      { text: "Logger", link: "/advanced/logger" },
      { text: "Mute Exceptions", link: "/advanced/mute-exceptions" },
    ],
  },
  {
    text: "Architecture",
    collapsed: true,
    items: [
      { text: "Execution", link: "/architecture/execution" },
    ],
  },
];
