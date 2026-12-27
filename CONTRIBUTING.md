# Contributing to Callout Lib

Thank you for considering contributing to the **Callout Lib** project! 🙌
We welcome contributions that improve performance, add features, fix bugs, or enhance documentation and tests.

## 🚀 How to Contribute

To contribute to this project, please follow the standard GitHub fork-and-pull workflow:

### 1. Fork the Repository

Start by [forking the repository](https://github.com/beyond-the-cloud-dev/callout-lib/fork) to your own GitHub account.

### 2. Clone Your Fork

```bash
git clone https://github.com/YOUR_USERNAME/callout-lib.git
cd callout-lib
```

### 3. Create a New Branch

```bash
git checkout -b feature/my-awesome-feature
```

### 4. Make Your Changes

Make your changes in the appropriate files. Please follow the current coding style and conventions used in the codebase.

- For Salesforce metadata: follow Salesforce best practices
- For Apex classes: follow the patterns in `Callout.cls` and the examples
- For documentation: update relevant markdown files in `website/`

If you're updating logic, add or update unit tests.

### 5. Run Tests

Before committing, deploy to a scratch org, run the Apex tests and check the formatting:

```bash
sf apex run test --test-level RunLocalTests --wait 10 -o dev
npm run prettier:verify     # Check code formatting
```

### 6. Commit and Push

```bash
git add .
git commit -m "feat: add support for XYZ feature"
git push origin feature/my-awesome-feature
```

Use conventional commit messages:

- `feat:` - New feature
- `fix:` - Bug fix
- `docs:` - Documentation changes
- `test:` - Adding or updating tests
- `chore:` - Maintenance tasks

### 7. Open a Pull Request

Open a Pull Request (PR) from your fork to the main branch of the original repository:

```
https://github.com/beyond-the-cloud-dev/callout-lib
```

- Base: `main`
- Compare: your feature branch

Please include:

- Clear description of the changes
- Code examples if applicable
- Screenshots for UI changes
- Reference to related issues

## ✅ Pull Request Checklist

Before submitting your PR, make sure you've:

- [ ] Written clear and concise commit messages
- [ ] Followed existing code style and naming conventions
- [ ] Added or updated relevant documentation (if applicable)
- [ ] Added or updated unit tests (if applicable)
- [ ] Verified that all existing Apex tests pass
- [ ] Run formatting (`npm run prettier`)
- [ ] Updated the documentation site if needed
- [ ] Updated the AI skill in `skills/` if the public API changed

## 📝 Types of Contributions

We welcome the following types of contributions:

### Code Contributions

- Apex classes and utilities
- CI/CD improvements
- Test coverage improvements

### Documentation Contributions

- Fix typos or clarify existing docs
- Add new guides or examples
- Improve API documentation
- Add code snippets and best practices

### Bug Reports

- Use GitHub Issues to report bugs
- Include reproduction steps
- Provide error messages and logs
- Mention your Salesforce API version

### Feature Requests

- Use GitHub Issues to suggest features
- Describe the use case
- Explain why it would benefit the library

## 🛠 Development Setup

```bash
# Install dependencies
npm install

# Authenticate with Dev Hub
sf org login web -d -a DevHub

# Create a scratch org and deploy the library with the examples
sf org create scratch -f config/project-scratch-def.json -a dev -d 30
sf project deploy start -o dev
sf org assign permset --name FakeApi -o dev
```

### Scripts

```bash
npm run prettier               # Format all files
npm run prettier:verify        # Check formatting
npm run docs:dev               # Run documentation locally
npm run docs:build             # Build documentation
npm run docs:archive -- 0.1.0  # Archive the docs of a released version
npm run package:release        # Create and promote the next package version, update the install links
```

### CI

`.github/workflows/ci.yml` runs on every push and pull request to `main`: scratch org creation, deployment, Apex tests and coverage upload. Required repository secrets: `SFDX_AUTH_URL_DEVHUB`, optional `CODECOV_TOKEN`.

### Documentation Versions

The root of the docs site documents `LATEST_VERSION` from `website/.vitepress/versions.mjs`. Older versions are frozen in `website/versions/<version>/` and served at `/<version>/`, with a version switcher in the top navigation. When a release starts documenting the next version:

1. Raise `LATEST_VERSION` to the next version.
2. Archive the previous one: `npm run docs:archive -- <previous version>` (reads the docs at tag `v<previous version>`; pass a git ref as the second argument to use another commit).
3. Add the release notes to `website/release.md`.

## 📚 Resources

- [Full Documentation](https://callout.beyondthecloud.dev/)
- [Introduction](https://callout.beyondthecloud.dev/introduction)
- [Examples](https://callout.beyondthecloud.dev/examples)

## 💬 Questions?

If you have questions about contributing:

- Open a [GitHub Discussion](https://github.com/beyond-the-cloud-dev/callout-lib/discussions)
- Check existing [Issues](https://github.com/beyond-the-cloud-dev/callout-lib/issues)
- Review the [documentation](https://callout.beyondthecloud.dev/)

Thank you for helping make this library better! 🚀
