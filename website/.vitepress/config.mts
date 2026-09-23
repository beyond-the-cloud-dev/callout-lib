import { defineConfig } from "vitepress";

// https://vitepress.dev/reference/site-config

const siteUrl = "https://callout.beyondthecloud.dev";
const siteTitle = "Callout Lib";
const siteDescription = "Fluent API for HTTP callouts in Salesforce Apex";

export default defineConfig({
  lang: "en-US",
  title: siteTitle,
  description: siteDescription,
  cleanUrls: true,
  head: [
    ["link", { rel: "icon", href: "/favicon.ico" }],
    ["meta", { name: "author", content: "Beyond The Cloud" }],
    ["meta", { property: "og:image", content: `${siteUrl}/logo.png` }],
    // TODO: Configure Google Tag Manager
    // [
    //   'script',
    //   { async: '', src: 'https://www.googletagmanager.com/gtag/js?id=YOUR-GTM-ID' }
    // ],
    // [
    //   'script',
    //   {},
    //   `window.dataLayer = window.dataLayer || [];
    //   function gtag(){dataLayer.push(arguments);}
    //   gtag('js', new Date());
    //   gtag('config', 'YOUR-GTM-ID');`
    // ]
  ],
  sitemap: {
    hostname: siteUrl,
  },
  themeConfig: {
    // https://vitepress.dev/reference/default-theme-config
    logo: "/logo.png",
    search: {
      provider: "local",
    },
    nav: [
      { text: "Home", link: "/" },
      { text: "Documentation", link: "/introduction" },
    ],

    sidebar: [
      {
        text: "Getting Started",
        items: [
          { text: "Introduction", link: "/introduction" },
          { text: "Quick Start", link: "/guide/getting-started" },
        ],
      },
      {
        text: "Guide",
        collapsed: false,
        items: [
          { text: "Development", link: "/guide/development" },
          { text: "Testing", link: "/guide/testing" },
          { text: "Deployment", link: "/guide/deployment" },
        ],
      },
      {
        text: "API Reference",
        collapsed: true,
        items: [
          { text: "LWC Components", link: "/api/lwc" },
          { text: "Apex Classes", link: "/api/apex" },
        ],
      },
      {
        text: "Examples",
        collapsed: true,
        items: [
          { text: "LWC Examples", link: "/examples/lwc-examples" },
          { text: "Apex Examples", link: "/examples/apex-examples" },
          { text: "Best Practices", link: "/examples/best-practices" },
        ],
      },
    ],
    footer: {
      message: "Released under the MIT License.",
      copyright: "Copyright © 2025-present Beyond The Cloud Sp. z o.o.",
    },
    socialLinks: [
      {
        icon: "github",
        link: "https://github.com/beyond-the-cloud-dev/callout-lib",
      },
      {
        icon: "linkedin",
        link: "https://www.linkedin.com/company/beyondtheclouddev",
      },
    ],
  },
});
