// Generator for src/shared/Words/ValidGuesses.luau
// Run from the repo root: node scripts/gen-valid-guesses.mjs
// Sources: /usr/share/dict/words (5-letter lowercase words), naive s-plurals
// of 4-letter words, plus every curated answer from Answers.luau.
import { readFileSync, writeFileSync } from "node:fs";

const dict = readFileSync("/usr/share/dict/words", "utf8").split("\n");
const five = new Set();
for (const w of dict) {
  if (/^[a-z]{5}$/.test(w)) five.add(w);
}
// The system dictionary omits most plurals; add naive s-plurals of 4-letter
// words so common guesses like "tears"/"beans" are accepted. A permissive
// guess list is fine — answers stay curated.
for (const w of dict) {
  if (/^[a-z]{4}$/.test(w)) five.add(w + "s");
}

// Every curated answer must be a legal guess.
const answersSrc = readFileSync("src/shared/Words/Answers.luau", "utf8");
const answers = [...answersSrc.matchAll(/"([a-z]{5})"/g)].map((m) => m[1]);
for (const a of answers) five.add(a);

const words = [...five].sort();

const luau = `--!strict
-- Accepted guess dictionary (${words.length} words): common 5-letter English
-- words plus every Roblox answer term. GENERATED FILE — regenerate with
-- scripts/gen-valid-guesses.mjs; do not hand-edit the word blob.

local RAW_WORDS = [[
${words.join("\n")}
]]

local ValidGuesses: { [string]: boolean } = {}
for word in RAW_WORDS:gmatch("%a+") do
\tValidGuesses[word] = true
end

return table.freeze(ValidGuesses)
`;

writeFileSync("src/shared/Words/ValidGuesses.luau", luau);
console.log(`answers: ${answers.length}, total words: ${words.length}`);
