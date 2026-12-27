import { spawnSync } from 'node:child_process';
import { readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { dirname, join, relative, resolve, sep } from 'node:path';
import { fileURLToPath } from 'node:url';

const REPO_ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const PROJECT_FILE = join(REPO_ROOT, 'sfdx-project.json');
const INSTALLATION_FILE = join(REPO_ROOT, 'website', 'installation.md');

const SOURCE_DIRS = ['force-app', 'package'];
// Classes of other libraries, e.g. HttpMock, keep their own version
const DEPENDENCIES_DIR = 'dependencies';

const PACKAGE = 'Callout Lib';
const DEV_HUB = 'beyondthecloud-prod';

const HEADER_VERSION_PATTERN = /^( \* v)(\d+\.\d+\.\d+)(?=\r?$)/m;
const INSTALL_SECTION_PATTERN =
  /\*\*2\.\*\* Install Callout Lib:[\s\S]*?(?=\n#{2,} )/;
const PACKAGE_ID_PATTERN =
  /(?<=p0=)04t[A-Za-z0-9]{15}|(?<=p0=)04t[A-Za-z0-9]{12}/g;

const readProject = () => JSON.parse(readFileSync(PROJECT_FILE, 'utf8'));

function sf(...args) {
  const { status, error } = spawnSync('sf', args, {
    cwd: REPO_ROOT,
    stdio: 'inherit'
  });
  if (error) console.error(error.message);
  return status === 0;
}

function bumpVersion(project) {
  const directory = project.packageDirectories.find(
    entry => entry.package === PACKAGE
  );
  const match = directory?.versionNumber?.match(/^(\d+)\.(\d+)\.\d+\.NEXT$/);
  if (!match) {
    throw new Error(
      `release: ${PACKAGE} has no versionNumber like 0.1.0.NEXT in sfdx-project.json`
    );
  }
  const [major, minor] = [match[1], Number(match[2]) + 1];
  const version = `${major}.${minor}.0`;
  directory.versionName = `${PACKAGE} ${version}`;
  directory.versionNumber = `${version}.NEXT`;
  return version;
}

function findVersionedClasses() {
  return SOURCE_DIRS.flatMap(directory =>
    readdirSync(join(REPO_ROOT, directory), { recursive: true })
      .filter(
        path =>
          path.endsWith('.cls') && !path.split(sep).includes(DEPENDENCIES_DIR)
      )
      .map(path => join(REPO_ROOT, directory, path))
  ).flatMap(file => {
    const match = readFileSync(file, 'utf8').match(HEADER_VERSION_PATTERN);
    return match ? [{ file, version: match[2] }] : [];
  });
}

function setHeaderVersion(file, version) {
  const text = readFileSync(file, 'utf8');
  writeFileSync(
    file,
    text.replace(
      HEADER_VERSION_PATTERN,
      (match, prefix) => `${prefix}${version}`
    )
  );
}

function updateInstallation(packageId) {
  const text = readFileSync(INSTALLATION_FILE, 'utf8');
  writeFileSync(
    INSTALLATION_FILE,
    text.replace(INSTALL_SECTION_PATTERN, section =>
      section.replace(PACKAGE_ID_PATTERN, packageId)
    )
  );
}

function release() {
  const section = readFileSync(INSTALLATION_FILE, 'utf8').match(
    INSTALL_SECTION_PATTERN
  );
  if (!section?.[0].match(PACKAGE_ID_PATTERN)) {
    throw new Error(
      `release: website/installation.md has no package ID under "**2.** Install Callout Lib:"`
    );
  }

  const original = readFileSync(PROJECT_FILE, 'utf8');
  const project = JSON.parse(original);
  const knownAliases = new Set(Object.keys(project.packageAliases));
  const version = bumpVersion(project);
  const classes = findVersionedClasses();
  writeFileSync(PROJECT_FILE, `${JSON.stringify(project, null, 2)}\n`);
  for (const { file } of classes) {
    setHeaderVersion(file, version);
    console.log(`release: ${relative(REPO_ROOT, file)} is v${version}`);
  }

  console.log(`release: creating ${PACKAGE} ${version}`);
  const created = sf(
    'package',
    'version',
    'create',
    '--package',
    PACKAGE,
    '--target-dev-hub',
    DEV_HUB,
    '--installation-key-bypass',
    '--wait',
    '30',
    '--code-coverage'
  );

  // sf adds the alias of a new version, e.g. "Callout Lib@0.2.0-1", to sfdx-project.json
  const [alias, packageId] =
    Object.entries(readProject().packageAliases).find(
      ([name]) =>
        name.startsWith(`${PACKAGE}@${version}-`) && !knownAliases.has(name)
    ) ?? [];
  if (!created || !packageId) {
    writeFileSync(PROJECT_FILE, original);
    for (const { file, version: previous } of classes) {
      setHeaderVersion(file, previous);
    }
    throw new Error(
      `release: ${PACKAGE} ${version} was not created; sfdx-project.json and the class headers are restored`
    );
  }

  console.log(`release: promoting ${alias} (${packageId})`);
  const promoted = sf(
    'package',
    'version',
    'promote',
    '--package',
    alias,
    '--target-dev-hub',
    DEV_HUB,
    '--no-prompt'
  );
  if (!promoted) {
    throw new Error(
      `release: ${alias} was created but not promoted. Do not run this script again, it would create another version. Instead:
  1. sf package version promote --package "${alias}" --target-dev-hub ${DEV_HUB}
  2. put ${packageId} into website/installation.md`
    );
  }

  updateInstallation(packageId);
  console.log(
    `release: ${alias} is released, website/installation.md installs ${packageId}`
  );
}

try {
  release();
} catch (error) {
  console.error(error.message);
  process.exitCode = 1;
}
