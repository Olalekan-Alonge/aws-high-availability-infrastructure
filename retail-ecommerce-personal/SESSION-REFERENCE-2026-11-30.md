# Retail project reference — November 30, 2026

This is a curated conversation and command reference, not a verbatim chat export. The November 30 notes below are historical and superseded for current status by [the December 2 completed test record](../documentation/07-operational-guide.md#15-controlled-operational-tests--december-2-2026). The storefront was subsequently deployed; all four agreed operational tests and cleanup are complete, and the final Terraform plan reported no changes. Capacity cleanup was manual; restoration covered the approved storefront file. Historical pending items below must not be read as today's status.

## Workspace and files

- Workspace: `/Users/lexyalonge/Downloads/aws-high-availability-infrastructure`
- Active Terraform project: `retail-ecommerce-personal/`
- Original chosen storefront: `/Users/lexyalonge/Downloads/modern_retail_storefront.html`
- Working storefront: `retail-ecommerce-personal/storefront/index.html`
- Separate older Terraform directory: `terraform/`; do not confuse it with the active project.
- Website address: https://shop.lexyalonge.dev

## Decisions and current position

Reuse existing AWS resources; do not rebuild infrastructure to update the webpage. AWS region is us-east-2. Previous session evidence showed HTTPS, ACM certificate issuance, WAF association, two healthy targets, and a Terraform no-changes result. These are historical observations, not current health guarantees.

The supplied HTML template uses ATELIER NORD branding, eight sample products, search, category filtering, sorting, a cart drawer, quantity controls, animations, and a simulated checkout. It uses external Tailwind, fonts, and product photos. Checkout does not process payments, submit real orders, or ship products.

An adapted copy initially added generated PNG images, localStorage cart persistence, keyboard focus management, reduced-motion support, and demo-checkout wording. The user then requested discarding those changes. The working index.html was replaced with an exact copy of the original chosen HTML; cmp returned exit code 0. Those additions are NOT in the current chosen version. No storefront deployment or AWS resource changes were performed during this page work.

Two inline scripts in the discarded adapted version passed a Node.js syntax check. That is not a browser interaction test or a test of the subsequently restored original. Visual QA is pending; the browser tool blocked a file:// preview.

## Where to resume

The user is learning to run a JavaScript syntax check in the macOS terminal (zsh). They remain in retail-ecommerce-personal. The interactive terminal returned:

```
node --version
zsh: command not found: node

command -v brew
/opt/homebrew/bin/brew

brew list --versions node
# No output; prompt returned.
```

Next suggested command was `brew install node`, followed by `node --version`. Installation has NOT been confirmed. The assistant command environment had Node.js, but the user's interactive terminal did not. Do not assume their PATH or installations are identical.

## Command reference

For every command, explain its purpose, expected output, and effects before execution. Show observed results separately from examples. The user prefers to execute learning commands themselves and say "check"; read the app terminal output when available.

### Check Node.js

```sh
node --version
```

Purpose: confirm Node.js is available. Expected: a version number, or command-not-found. Read-only.

```sh
command -v brew
brew list --versions node
```

Purpose: locate Homebrew and inspect its unversioned node package. Expected: Homebrew path and installed package version, if present. No installation.

```sh
brew install node
```

Purpose: install Node.js. Expected: download/install logs, then shell prompt. Downloads software and modifies the Mac's Homebrew installation; no AWS changes. This command was suggested, not confirmed executed.

### Check inline JavaScript syntax

```sh
node - <<'JS'
const fs = require('node:fs');
const vm = require('node:vm');
const file = '/Users/lexyalonge/Downloads/aws-high-availability-infrastructure/retail-ecommerce-personal/storefront/index.html';
const html = fs.readFileSync(file, 'utf8');
let count = 0;
for (const match of html.matchAll(/<script\b[^>]*>([\s\S]*?)<\/script>/g)) {
  const code = match[1];
  if (code.trim()) {
    new vm.Script(code, { filename: `inline-script-${count + 1}.js` });
    count++;
  }
}
console.log(`PASS: ${count} inline scripts parsed`);
JS
```

Purpose: read the HTML and compile inline JavaScript without executing it. Expected: PASS with script count, or a SyntaxError. No downloads, writes, or AWS calls. This simple extraction is suitable for ordinary inline scripts, not a full HTML parser. It does not validate external scripts, runtime behavior, layout, cart correctness, or security.

`node -` reads JavaScript from standard input. The quoted heredoc delimiter passes the multiline program without shell expansion. `fs` reads the file; `vm.Script` parses/compiles without running the code.

### Verify the chosen source copy

```sh
cmp /Users/lexyalonge/Downloads/modern_retail_storefront.html /Users/lexyalonge/Downloads/aws-high-availability-infrastructure/retail-ecommerce-personal/storefront/index.html
```

Purpose: compare files. Expected: no output and exit code 0 when identical. Read-only. This previously passed after restoring the user's template.

## Deployment boundaries

Finish local testing before live deployment. Update website files on both running web servers and plan how future Auto Scaling instances obtain the same page. Existing compute.tf user data serves a placeholder; changing user data alone does not update already-running instances. No deployment method has been approved in this page task. Never run terraform apply/destroy just to preview HTML.

Do not print or copy AWS credentials, private keys, Terraform state, or secret values into chat/reference documents. Source backup is not a Terraform state backup or an off-device disaster recovery system. No Git commit/push was performed for this checkpoint.
