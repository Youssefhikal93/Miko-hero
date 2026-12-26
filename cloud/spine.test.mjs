import assert from "node:assert/strict";
import test from "node:test";
import {occasion, setting} from "./occasions.mjs";
import {kinds} from "./plots.mjs";
import {pageBeats, planTokens, problemsFor, spineLines} from "./spine.mjs";

test("the suggested lessons are known in every language and only name real problems", () => {
  const same = [["Kindness", "اللطف", "Vänlighet", "Naxariis"], ["Sharing", "المشاركة", "Dela med sig", "Wadaag"],
    ["Courage", "الشجاعة", "Mod", "Geesinimo"], ["Patience", "الصبر", "Tålamod", "Dulqaad"],
    ["Gratitude", "الشكر", "Tacksamhet", "Mahadnaq"], ["Honesty", "الصدق", "Ärlighet", "Daacadnimo"]];
  const seen = same.map(words => {
    const found = words.map(problemsFor);
    for (const problems of found) {
      assert.ok(problems, words.join());
      assert.equal(problems, found[0]);
      for (const id of problems) assert.ok(Object.hasOwn(kinds.problem, id));
    }
    return found[0];
  });
  assert.equal(new Set(seen).size, same.length);
  for (const other of [undefined, "", "Take care of nature", "modern life"]) assert.equal(problemsFor(other), null);
});

test("every page has its own beat, the lesson has a shape and is never named", () => {
  for (const count of [6, 8, 10]) {
    const lines = pageBeats(count).split("\n");
    assert.equal(lines.length, count);
    assert.equal(new Set(lines.map(line => line.slice(3))).size, count);
    assert.match(lines[0], /wants one particular thing/);
    assert.match(lines.at(-1), /comes at last/);
    assert.ok(planTokens(count) > 300);
  }
  assert.match(spineLines({count: 6, moral: "Patience"}), /longs for one thing that can only come later[\s\S]*Never name the lesson/);
  assert.match(spineLines({count: 6, moral: "Tidying up"}), /doing the opposite of the lesson/);
  assert.match(spineLines({count: 6}), /ask the listening child/);
  assert.match(spineLines({count: 6, short: true}), /no question to the listener/);
});

test("Ramadan and Eid bring real customs and a different wish, other themes nothing", () => {
  const wishes = theme => new Set([0, 0.2, 0.4, 0.6, 0.8, 0.99].map(n => occasion(theme, () => n)));
  for (const theme of ["Ramadan nights in Egypt", "ليلة رمضان", "Ramadankvällar", "Habeennada Ramadaanka"]) {
    assert.match(occasion(theme, () => 0), /adhan[\s\S]*no eating iftar before sunset/);
    assert.ok(wishes(theme).size > 4);
  }
  for (const theme of ["Eid at grandma's", "العيد عند الجدة", "عيد الفطر"]) assert.match(occasion(theme, () => 0), /Eid Mubarak/);
  for (const theme of ["A trip to the moon", "عيد ميلاد سعيد", "Meeting Reid", ""]) assert.equal(occasion(theme), "");
  assert.match(setting("Ramadan nights in Egypt"), /fanous/);
  assert.match(setting("مصر"), /^Egypt\./);
  assert.equal(setting("ليلة رمضان"), "");
});
