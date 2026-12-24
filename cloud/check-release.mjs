import {readFileSync, readdirSync} from "node:fs";
import {resolve, relative, sep} from "node:path";
import {fileURLToPath, pathToFileURL} from "node:url";

const rootFiles = new Set([
  ".last_build_id", "index.html", "flutter.js", "flutter_bootstrap.js",
  "flutter_service_worker.js", "main.dart.js", "favicon.png", "manifest.json", "version.json"
]);
const manifests = new Set(["assets/AssetManifest.bin.json", "assets/FontManifest.json"]);

// A Flutter rebuild can leave unrelated browser fixtures in the output tree.
export function allowed(path) {
  if (path.split("/").some(part => part.startsWith(".")) && path !== ".last_build_id") return false;
  return rootFiles.has(path) || manifests.has(path) || path === "assets/NOTICES" ||
    /^(assets|canvaskit|icons|splash)\/[\w./-]+\.(?:png|webp|ttf|otf|wasm|bin|symbols|frag|txt|js)$/.test(path);
}

export function checkRelease(root) {
  function check(dir) {
    for (const entry of readdirSync(dir, {withFileTypes: true})) {
      const file = resolve(dir, entry.name);
      if (entry.isDirectory()) { check(file); continue; }
      const path = relative(root,file).split(sep).join("/");
      if (!entry.isFile() || !allowed(path)) throw Error("Unexpected release file: " + path);
    }
  }
  check(root);
  if (!readFileSync(resolve(root,"main.dart.js"),"utf8").includes("portrait-v1")) {
    throw Error("Build the Cloudflare edition with CLOUD_BOOKS=true");
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  checkRelease(fileURLToPath(new URL("../build/web/",import.meta.url)));
}
