import test from "node:test";
import assert from "node:assert/strict";
import {allowed} from "./check-release.mjs";

test("release accepts bundled previews and rejects stray browser exports", () => {
  for (const file of ["index.html","assets/assets/brand/previews/cozy3d.webp","assets/FontManifest.json","canvaskit/canvaskit.js"]) assert.equal(allowed(file),true,file);
  for (const file of ["seed2.json","assets/seed.json","cloud/.dev.vars",".env","family.png","assets/browser-state.json","profile.txt"]) assert.equal(allowed(file),false,file);
});
