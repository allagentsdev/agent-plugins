import { decodeHastLines, encodeHastLines } from './package/dist/worker/hastLinesTransport.js';
import { DiffHunksRenderer } from './package/dist/renderers/DiffHunksRenderer.js';
import { processFile } from './package/dist/utils/parsePatchFiles.js';
import { ColumnReconciler } from './package/dist/dom/ColumnReconciler.js';

const text = (value) => ({ type: 'text', value });
const element = (tagName, properties, children) => ({ type: 'element', tagName, properties, children });
const lines = Array.from({ length: 80 }, (_, i) => 'const x' + i + ' = 1;');
let color = 'first';
function highlights(side) {
  const rows = lines.map(line => element('div', {}, [element('span', { className: [color] }, [text(side + line)])]));
  return decodeHastLines(encodeHastLines(rows));
}
const renderer = new DiffHunksRenderer({ diffStyle: 'split', disableFileHeader: true, lineDiffType: 'none' });
function file() {
  return processFile(['--- a/demo.ts', '+++ b/demo.ts', '@@ -1,80 +1,80 @@',
    ...lines.map(line => '--' + line), ...lines.map(line => '++' + line), ''].join('\n'),
    { disableLineMatching: true, throwOnError: true });
}
const bind = () => ({ code: { deletionLines: highlights('-'), additionLines: highlights('+') } });
let diff = file();
let highlight = bind();
const columns = ['additions', 'deletions'].map(method => {
  const content = document.body.appendChild(document.createElement('section'));
  const reconciler = new ColumnReconciler(document.createElement('aside'), content);
  return { content, method, reconciler };
});
function render(start) {
  const layout = renderer.layoutResult(diff, { startingLine: start, totalLines: 24, bufferBefore: 0, bufferAfter: 0 }, highlight);
  for (const { method, reconciler } of columns) reconciler.reconcile(layout.columns[method]);
}
render(0);
const start = performance.now();
for (let line = 1; line <= 40; line++) render(line);
document.body.textContent = JSON.stringify({ frames: 40, elapsedMs: performance.now() - start });
