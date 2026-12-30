// Evaluate the filtered coefficient vector of a word via deck_filtered_coefficient_oracle.js.
// argv: <schreier.json> <quadratic-snf.json> <prime-relator-selection.json> <prime> <word-json>
// word-json is an array of signed generator indices (1-based, sign = exponent orientation).
const fs = require('fs');
const oracle = require('./deck_filtered_coefficient_oracle.js');

const [cPath, qPath, sPath, pStr, wordJson] = process.argv.slice(2);
const c = JSON.parse(fs.readFileSync(cPath, 'utf8'));
const q = JSON.parse(fs.readFileSync(qPath, 'utf8'));
const selections = JSON.parse(fs.readFileSync(sPath, 'utf8'));
const p = Number(pStr);
const sel = selections.find((x) => x.p === p);
if (!sel) {
  console.error('no selection for prime ' + p);
  process.exit(1);
}
const word = JSON.parse(wordJson);
const evaluate = oracle(c, q, sel, p);
console.log(JSON.stringify(evaluate(word)));
