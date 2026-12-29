// Starts `mogram preview` on an example, fetches the page and the project from it, and stops it.
// Fails if any of that does not happen within a minute. Run from the repository's top:
//   node .github/scripts/preview.mjs mogram/examples/orders/mogram.yaml
import { spawn } from "node:child_process";

const file = process.argv[2] ?? "mogram/examples/orders/mogram.yaml";
const child = spawn(process.execPath, ["mogram/bin/mogram.mjs", "preview", file, "--json"], {
  stdio: ["ignore", "pipe", "inherit"],
});
let stopping = false;
const timer = setTimeout(() => fail("preview did not answer within a minute"), 60_000);

function fail(why) {
  console.error(`preview: ${why}`);
  stopping = true;
  child.kill();
  process.exit(1);
}

let out = "";
child.stdout.setEncoding("utf8");
child.stdout.on("data", async (chunk) => {
  out += chunk;
  const found = /"url":\s*"(http:\/\/[^"]+)"/.exec(out);
  if (found === null) return;
  child.stdout.removeAllListeners("data");
  try {
    const url = found[1];
    const page = await fetch(url);
    const text = await page.text();
    if (!page.ok || !text.includes("<html")) fail(`${url} answered ${page.status}`);
    const project = await fetch(new URL("project.json", url));
    const body = await project.json();
    if (!project.ok || typeof body !== "object" || body === null)
      fail("project.json did not answer");
    console.log(`preview: ${url} and ${url}project.json answered`);
    clearTimeout(timer);
    stopping = true;
    child.kill();
  } catch (error) {
    fail(String(error));
  }
});
child.on("exit", (code, signal) => {
  // (Stopped by us: however the system reports it, that is the end it should have.)
  if (!stopping) fail(`it exited by itself (${signal ?? code})`);
});
