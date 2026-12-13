import { execFileSync } from "node:child_process";
import {
  existsSync,
  mkdirSync,
  mkdtempSync,
  readFileSync,
  readdirSync,
  realpathSync,
  rmSync,
  statSync,
  writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join, relative, resolve, sep } from "node:path";
import { pathToFileURL } from "node:url";
import {
  LATEST_VERSION,
  SIDEBAR_FILE,
  SKIPPED_DIRECTORIES,
  VERSIONS_DIR,
  VERSION_PATTERN,
  WEBSITE_DIR,
} from "../versions.mjs";

const REPO_ROOT = resolve(WEBSITE_DIR, "..");
const REPOSITORY = "beyond-the-cloud-dev/callout-lib";

const FENCE_OPEN_PATTERN = /^\s*(`{3,}|~{3,})/;
const INLINE_CODE_PATTERN = /(`+)(?:.*?[^`])?\1(?!`)/g;
const INLINE_LINK_PATTERN = /(\]\()(\/(?!\/)[^)\s]*)/g;
const REFERENCE_LINK_PATTERN = /^(\s{0,3}\[[^\]]+\]:\s*)(\/(?!\/)\S*)/;
const HTML_LINK_PATTERN = /(\s(?:href|src)=["'])(\/(?!\/)[^"']*)/g;
const FRONTMATTER_LINK_PATTERN =
  /^(\s*(?:-\s+)?link:\s*)(['"]?)(\/(?!\/)[^'"\s]*)\2(\s*)$/;
const GITHUB_FILE_PATTERN = new RegExp(
  `(https://github\\.com/${REPOSITORY}/(?:blob|tree|raw)/)main(?=/)`,
  "g",
);
const GITHUB_RAW_PATTERN = new RegExp(
  `(https://raw\\.githubusercontent\\.com/${REPOSITORY}/)main(?=/)`,
  "g",
);

const USAGE = `Usage: npm run docs:archive -- <version> [git-ref]

Freezes the docs as they are at <git-ref> (default: the tag v<version>) into
website/versions/<version>/, served at /<version>/ with the sidebar of that ref, a banner,
and no place in search, llms.txt or the sitemap. Internal links get the /<version> prefix;
links to files on GitHub point at the tag v<version> when it exists.

When a release starts documenting the next version:
  1. raise LATEST_VERSION in website/.vitepress/versions.mjs to the next version
  2. npm run docs:archive -- <previous version>
  3. add the release notes of the next version to website/release.md`;

const toPosix = (path) => path.split(sep).join("/");

function git(...args) {
  return execFileSync("git", ["-C", REPO_ROOT, ...args], {
    encoding: "utf8",
    stdio: ["ignore", "pipe", "pipe"],
  }).trim();
}

function commitOf(ref) {
  try {
    return git("rev-parse", "--verify", "--quiet", `${ref}^{commit}`);
  } catch {
    return null;
  }
}

function walk(directory, skipped) {
  const files = [];
  for (const name of readdirSync(directory)) {
    const full = join(directory, name);
    if (statSync(full).isDirectory()) {
      if (!skipped.has(name)) files.push(...walk(full, skipped));
    } else {
      files.push(full);
    }
  }
  return files;
}

/** Extracts website/ of the commit into the work folder; the working tree is never touched. */
function checkout(commit, workDir) {
  const tarball = join(workDir, "ref.tar");
  const tree = join(workDir, "tree");
  mkdirSync(tree);
  git("archive", "--format=tar", "-o", tarball, commit, "website");
  execFileSync("tar", ["-xf", tarball, "-C", tree]);
  return join(tree, "website");
}

async function loadSidebar(siteDir, ref) {
  const file = join(siteDir, ".vitepress", "sidebar.mjs");
  if (!existsSync(file)) {
    throw new Error(
      `archive: website/.vitepress/sidebar.mjs does not exist at ${ref}`,
    );
  }
  const module = await import(pathToFileURL(file).href);
  if (!Array.isArray(module.sidebar)) {
    throw new Error(
      `archive: website/.vitepress/sidebar.mjs at ${ref} exports no sidebar array`,
    );
  }
  return module.sidebar;
}

/** Maps a site-absolute URL to its archived URL: pages get the version prefix, public files stay. */
function createResolver(siteDir, pages, version) {
  const publicDir = join(siteDir, "public");
  const assets = new Set(
    existsSync(publicDir)
      ? walk(publicDir, new Set()).map((file) =>
          toPosix(relative(publicDir, file)),
        )
      : [],
  );

  return (url) => {
    const [, path, suffix] = url.match(/^([^#?]*)(.*)$/);
    const bare = path.replace(/\.(?:md|html)$/, "");
    const candidates = bare.endsWith("/")
      ? [`${bare}index.md`]
      : [`${bare}.md`, `${bare}/index.md`];
    if (candidates.some((candidate) => pages.has(candidate.slice(1)))) {
      return `/${version}${path}${suffix}`;
    }
    if (assets.has(path.slice(1))) return url;
    return null;
  };
}

function rewriteLinks(text, page, context) {
  const lines = text.split("\n");
  const frontmatterEnd = lines[0] === "---" ? lines.indexOf("---", 1) : -1;
  let fence = null;

  const prefix = (url) => {
    const target = context.resolveLink(url);
    if (target === null) {
      context.problems.push(`${page}: ${url}`);
      return url;
    }
    if (target !== url) context.counts.links++;
    return target;
  };

  return lines
    .map((line, index) => {
      if (index > 0 && index < frontmatterEnd) {
        return line.replace(
          FRONTMATTER_LINK_PATTERN,
          (match, key, quote, url, rest) =>
            `${key}${quote}${prefix(url)}${quote}${rest}`,
        );
      }
      if (fence) {
        const close = line.match(/^\s*(`{3,}|~{3,})\s*$/);
        if (
          close &&
          close[1][0] === fence[0] &&
          close[1].length >= fence.length
        ) {
          fence = null;
        }
        return line;
      }
      const open = line.match(FENCE_OPEN_PATTERN);
      if (open) {
        fence = open[1];
        return line;
      }

      // Links inside inline code are examples, not links
      const spans = [];
      const masked = line.replace(INLINE_CODE_PATTERN, (span) => {
        spans.push(span);
        return `\u0000${spans.length - 1}\u0000`;
      });
      return masked
        .replace(
          INLINE_LINK_PATTERN,
          (match, open, url) => `${open}${prefix(url)}`,
        )
        .replace(
          REFERENCE_LINK_PATTERN,
          (match, label, url) => `${label}${prefix(url)}`,
        )
        .replace(
          HTML_LINK_PATTERN,
          (match, attribute, url) => `${attribute}${prefix(url)}`,
        )
        .replace(/\u0000(\d+)\u0000/g, (match, index) => spans[Number(index)]);
    })
    .join("\n");
}

function pinRepositoryLinks(text, tag, context) {
  const pin = (match, base) => {
    context.counts.pinned++;
    return `${base}${tag}`;
  };
  return text
    .replace(GITHUB_FILE_PATTERN, pin)
    .replace(GITHUB_RAW_PATTERN, pin);
}

function prefixSidebar(items, context) {
  return items.map((item) => {
    const copy = { ...item };
    if (typeof item.link === "string" && item.link.startsWith("/")) {
      const target = context.resolveLink(item.link);
      if (target === null) {
        context.problems.push(`sidebar › ${item.text}: ${item.link}`);
      } else {
        copy.link = target;
      }
    }
    if (Array.isArray(item.items))
      copy.items = prefixSidebar(item.items, context);
    return copy;
  });
}

export async function archive(version, ref = `v${version}`) {
  if (!VERSION_PATTERN.test(version)) {
    throw new Error(`archive: ${version} is not a version like 1.0.0`);
  }
  if (version === LATEST_VERSION) {
    throw new Error(
      `archive: ${version} is LATEST_VERSION in website/.vitepress/versions.mjs; raise it to the next version first`,
    );
  }
  const target = join(VERSIONS_DIR, version);
  if (existsSync(target)) {
    throw new Error(
      `archive: website/versions/${version} already exists; delete it to archive ${version} again`,
    );
  }
  const commit = commitOf(ref);
  if (!commit) {
    throw new Error(
      `archive: ${ref} is not a commit in this repository; tag the release v${version} or pass the git ref to archive`,
    );
  }
  const tag = commitOf(`refs/tags/v${version}`) ? `v${version}` : null;

  const workDir = realpathSync(
    mkdtempSync(join(tmpdir(), "callout-lib-docs-")),
  );
  try {
    const siteDir = checkout(commit, workDir);
    const sidebar = await loadSidebar(siteDir, ref);

    const pageFiles = walk(siteDir, SKIPPED_DIRECTORIES).filter((file) =>
      file.endsWith(".md"),
    );
    const pages = new Set(
      pageFiles.map((file) => toPosix(relative(siteDir, file))),
    );
    const context = {
      resolveLink: createResolver(siteDir, pages, version),
      counts: { links: 0, pinned: 0 },
      problems: [],
    };

    const outputs = new Map();
    for (const file of pageFiles) {
      const page = toPosix(relative(siteDir, file));
      let text = rewriteLinks(readFileSync(file, "utf8"), page, context);
      if (tag) text = pinRepositoryLinks(text, tag, context);
      outputs.set(page, text);
    }
    const frozenSidebar = prefixSidebar(sidebar, context);

    if (context.problems.length > 0) {
      throw new Error(
        `archive: ${context.problems.length} link(s) at ${ref} point at no page or public file:\n${context.problems
          .map((problem) => `  ${problem}`)
          .join("\n")}`,
      );
    }

    for (const [page, text] of outputs) {
      const output = join(target, ...page.split("/"));
      mkdirSync(dirname(output), { recursive: true });
      writeFileSync(output, text);
    }
    writeFileSync(
      join(target, SIDEBAR_FILE),
      `${JSON.stringify(frozenSidebar, null, 2)}\n`,
    );

    return { target, commit, tag, pages: outputs.size, ...context.counts };
  } finally {
    rmSync(workDir, { recursive: true, force: true });
  }
}

if (
  process.argv[1] &&
  import.meta.url === pathToFileURL(process.argv[1]).href
) {
  const args = process.argv.slice(2);
  if (args.length < 1 || args.length > 2 || args.includes("--help")) {
    console.log(USAGE);
    process.exitCode = args.includes("--help") ? 0 : 1;
  } else {
    const [version, ref] = args;
    try {
      const result = await archive(version, ref);
      const pinned = result.tag
        ? `${result.pinned} GitHub links pinned to ${result.tag}`
        : `GitHub links left on main (no tag v${version})`;
      console.log(
        `archive: ${toPosix(relative(process.cwd(), result.target))} from ${ref ?? `v${version}`} (${result.commit.slice(0, 7)}): ${result.pages} pages, ${result.links} links prefixed, ${pinned}`,
      );
    } catch (error) {
      console.error(error.message);
      process.exitCode = 1;
    }
  }
}
