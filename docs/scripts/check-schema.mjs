// SPDX-FileCopyrightText: 2026 The TalkOver contributors
// SPDX-License-Identifier: Apache-2.0
// Checks every line of the recorded walks, and of the JSON lines files given as arguments, against
// schema/walk.schema.json. Exit 1 when a line does not fit, or when the planted wrong line fits.
import { readFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import Ajv2020 from 'ajv/dist/2020.js';

const root = fileURLToPath(new URL('../../', import.meta.url));
const ajv = new Ajv2020({ allErrors: true });
ajv.addSchema(JSON.parse(await readFile(`${root}schema/walk.schema.json`, 'utf8')), 'walk');
const validate = ajv.getSchema('walk');
// The errors of the line's own type, not those of every other type in the schema's oneOf.
const errors = (line) => {
  const own = ['start', 'step', 'stay', 'end'].includes(line.type) && ajv.getSchema(`walk#/$defs/${line.type}`);
  return own && !own(line) ? own.errors : validate.errors;
};
const files = ['examples/settings/lines.jsonl', 'docs/src/data/settings-walk.jsonl']
  .map((file) => root + file)
  .concat(process.argv.slice(2));

let failed = false;
let count = 0;
let step;
for (const file of files) {
  for (const [index, text] of (await readFile(file, 'utf8')).trimEnd().split('\n').entries()) {
    count += 1;
    let line;
    try {
      line = JSON.parse(text);
    } catch (error) {
      failed = true;
      console.error(`${file}:${index + 1}: not JSON: ${error.message}`);
      continue;
    }
    step ??= line.type === 'step' ? line : undefined;
    if (!validate(line)) {
      failed = true;
      console.error(`${file}:${index + 1}: ${ajv.errorsText(errors(line))}`);
    }
  }
}

const { schemaVersion, ...planted } = step;
if (validate(planted)) {
  failed = true;
  console.error('The control failed: a step line without schemaVersion fits the schema.');
}
console.log(
  failed
    ? 'Some lines do not fit schema/walk.schema.json.'
    : `${count} lines in ${files.length} files fit schema/walk.schema.json. The planted step line without schemaVersion does not, as it should.`,
);
process.exit(failed ? 1 : 0);
