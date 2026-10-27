import { defineConfig } from "vitepress";
import llmstxt from "vitepress-plugin-llms";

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
    // Bing Webmaster Tools site verification
    ["meta", { name: "msvalidate.01", content: "E86DF40B08FDAC5301E67AD10EFB3E28" }],
    ["meta", { name: "author", content: "Beyond The Cloud" }],
    ["meta", { property: "og:type", content: "website" }],
    ["meta", { property: "og:site_name", content: siteTitle }],
    ["meta", { property: "og:image", content: `${siteUrl}/og-image.png` }],
    ["meta", { name: "twitter:card", content: "summary_large_image" }],
    ["meta", { name: "twitter:image", content: `${siteUrl}/og-image.png` }],
    [
      "script",
      { type: "application/ld+json" },
      JSON.stringify({
        "@context": "https://schema.org",
        "@type": "SoftwareApplication",
        name: siteTitle,
        description: siteDescription,
        url: siteUrl,
        applicationCategory: "DeveloperApplication",
        operatingSystem: "Salesforce",
        license: "https://opensource.org/licenses/MIT",
        codeRepository: "https://github.com/beyond-the-cloud-dev/callout-lib",
        isPartOf: {
          "@type": "SoftwareApplication",
          name: "Apex Fluently",
          url: "https://apexfluently.beyondthecloud.dev",
        },
        offers: { "@type": "Offer", price: "0", priceCurrency: "USD" },
        author: {
          "@type": "Organization",
          name: "Beyond The Cloud",
          url: "https://beyondthecloud.dev",
          sameAs: [
            "https://github.com/beyond-the-cloud-dev",
            "https://www.linkedin.com/company/beyondtheclouddev",
          ],
        },
      }),
    ],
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
  vite: {
    plugins: [llmstxt({ domain: siteUrl })],
  },
  transformPageData(pageData) {
    const canonicalUrl = `${siteUrl}/${pageData.relativePath}`
      .replace(/index\.md$/, "")
      .replace(/\.md$/, "")
      .replace(/\/$/, "");
    pageData.frontmatter.head ??= [];
    pageData.frontmatter.head.push(
      ["link", { rel: "canonical", href: canonicalUrl || siteUrl }],
      ["meta", { property: "og:url", content: canonicalUrl || siteUrl }],
    );
    // Markdown twin built by vitepress-plugin-llms (llms.txt for the home page),
    // served by middleware.js on Accept: text/markdown
    const markdownPath =
      pageData.relativePath === "index.md"
        ? "llms.txt"
        : pageData.relativePath.replace(/\/index\.md$/, ".md");
    pageData.frontmatter.head.push([
      "link",
      {
        rel: "alternate",
        type: "text/markdown",
        href: `${siteUrl}/${markdownPath}`,
      },
    ]);
    const pageTitle = pageData.frontmatter.title || pageData.title;
    pageData.frontmatter.head.push(
      [
        "meta",
        {
          property: "og:title",
          content:
            pageTitle && pageTitle !== siteTitle
              ? `${pageTitle} | ${siteTitle}`
              : siteTitle,
        },
      ],
      [
        "meta",
        {
          property: "og:description",
          content:
            pageData.frontmatter.description ||
            pageData.description ||
            siteDescription,
        },
      ],
    );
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
