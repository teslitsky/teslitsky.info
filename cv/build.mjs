// Compiles cv/cv.typ (data: cv/cv.yaml) into public/cv.pdf.
import { writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { NodeCompiler } from '@myriaddreamin/typst-ts-node-compiler';

const path = (p) => fileURLToPath(new URL(p, import.meta.url));
const output = path('../public/cv.pdf');

const compiler = NodeCompiler.create({
  workspace: path('.'),
  fontArgs: [{ fontPaths: [path('fonts')] }],
});

const result = compiler.compile({ mainFilePath: path('cv.typ') });
result.printDiagnostics();

if (result.hasError() || !result.result) {
  process.exitCode = 1;
} else {
  writeFileSync(output, compiler.pdf(result.result));
  console.log(`cv: wrote ${output} (${result.result.numOfPages} pages)`);
}
