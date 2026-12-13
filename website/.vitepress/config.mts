import { defineConfig } from "vitepress";
import llmstxt from "vitepress-plugin-llms";
import { nav, sidebar } from "./sidebar.mjs";
import {
  ARCHIVED_VERSIONS,
  LATEST_VERSION,
  VERSION_PAGES,
  VERSION_SIDEBARS,
} from "./versions.mjs";

// https://vitepress.dev/reference/site-config

const siteUrl = "https://callout.beyondthecloud.dev";
const siteTitle = "Callout Lib";
const siteDescription = "Fluent API for HTTP callouts in Salesforce Apex";

// Archived versions live in website/versions/<version>/ (npm run docs:archive)
const isArchived = (filePath: string) => filePath.startsWith("versions/");

export default defineConfig({
  lang: "en-US",
  title: siteTitle,
  description: siteDescription,
  cleanUrls: true,
  // Serve website/versions/<version>/** at /<version>/**
  rewrites: { "versions/:version/:rest*": ":version/:rest*" },
  markdown: {
    languageAlias: { cls: "apex" },
  },
  head: [
    ["link", { rel: "icon", href: "/favicon.ico" }],
    // Bing Webmaster Tools site verification
    [
      "meta",
      { name: "msvalidate.01", content: "E86DF40B08FDAC5301E67AD10EFB3E28" },
    ],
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
    // Google Analytics (G-T8KYPFFX8B)
    [
      "script",
      {
        async: "",
        src: "https://www.googletagmanager.com/gtag/js?id=G-T8KYPFFX8B",
      },
    ],
    [
      "script",
      {},
      `window.dataLayer = window.dataLayer || [];
      function gtag(){dataLayer.push(arguments);}
      gtag('js', new Date());
      gtag('config', 'G-T8KYPFFX8B');`,
    ],
  ],
  sitemap: {
    hostname: siteUrl,
    // Archived versions carry noindex, so they stay out of the sitemap too
    transformItems: (items) =>
      items.filter(
        (item) =>
          !ARCHIVED_VERSIONS.some((version) =>
            item.url.startsWith(`${version}/`),
          ),
      ),
  },
  vite: {
    plugins: [llmstxt({ domain: siteUrl, ignoreFiles: ["versions/**/*"] })],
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
    // Markdown twin built by vitepress-plugin-llms (llms.txt for the home page; none for archived versions),
    // served by middleware.js on Accept: text/markdown
    const markdownPath =
      pageData.relativePath === "index.md"
        ? "llms.txt"
        : pageData.relativePath.replace(/\/index\.md$/, ".md");
    if (!isArchived(pageData.filePath)) {
      pageData.frontmatter.head.push([
        "link",
        {
          rel: "alternate",
          type: "text/markdown",
          href: `${siteUrl}/${markdownPath}`,
        },
      ]);
    }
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
    // Keep archived versions out of search engines; they stay reachable via the version switcher
    if (isArchived(pageData.filePath)) {
      pageData.frontmatter.head.push([
        "meta",
        { name: "robots", content: "noindex, follow" },
      ]);
    }
  },
  themeConfig: {
    // https://vitepress.dev/reference/default-theme-config
    logo: "/logo.png",
    outline: [2, 3],
    search: {
      provider: "local",
      options: {
        // Archived versions stay out of the index, so results never mix versions
        _render(src, env, md) {
          if (isArchived(env.relativePath)) return "";
          const html = md.render(src, env);
          return env.frontmatter?.search === false ? "" : html;
        },
      },
    },
    nav: [
      ...nav.map((item) => ({
        component: "VersionedNavLink",
        props: { ...item, versions: ARCHIVED_VERSIONS },
      })),
      {
        component: "VersionSwitcher",
        props: {
          latest: LATEST_VERSION,
          versions: ARCHIVED_VERSIONS,
          pages: VERSION_PAGES,
        },
      },
    ],
    sidebar: { ...VERSION_SIDEBARS, "/": sidebar },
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
