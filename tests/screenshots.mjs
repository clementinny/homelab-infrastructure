// Takes the README pictures from the running lab.
import { chromium } from "playwright-core";
import { readFileSync, mkdirSync } from "node:fs";

const env = Object.fromEntries(readFileSync(".env", "utf8").split("\n")
  .filter((l) => /^[A-Z_]+=/.test(l)).map((l) => [l.slice(0, l.indexOf("=")), l.slice(l.indexOf("=") + 1)]));
const site = (name) => `http://${name}.${env.LAB_DOMAIN}`;
mkdirSync("screenshots", { recursive: true });

const browser = await chromium.launch({
  channel: "chrome", args: [`--host-resolver-rules=MAP *.${env.LAB_DOMAIN} ${env.LAB_IP}`],
});
const page = await browser.newPage({ viewport: { width: 1440, height: 900 }, deviceScaleFactor: 1.5 });

await page.goto(site("homepage"));
await page.waitForTimeout(15000);
await page.screenshot({ path: "screenshots/homepage.png" });

await page.context().request.post(`${site("grafana")}/login`, { data: { user: "admin", password: env.GRAFANA_PASSWORD } });
await page.goto(`${site("grafana")}/d/homelab?kiosk&from=now-15m&to=now`);
await page.waitForTimeout(15000);
await page.screenshot({ path: "screenshots/grafana.png" });
await browser.close();
