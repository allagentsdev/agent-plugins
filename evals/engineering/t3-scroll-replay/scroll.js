import { decodeHastLines, encodeHastLines } from './package/dist/worker/hastLinesTransport.js';
import { DiffHunksRenderer } from './package/dist/renderers/DiffHunksRenderer.js';
import { processFile } from './package/dist/utils/parsePatchFiles.js';
import { ColumnReconciler } from './package/dist/dom/ColumnReconciler.js';

const text = (value) => ({ type: 'text', value });
const element = (tagName, properties, children) => ({ type: 'element', tagName, properties, children });
const lines = Array.from({ length: 80 }, (_, i) => 'const x' + i + ' = 1;');
let color = 'first';
let freshRowsOnReread = 0;
function highlights(side) {
  const rows = lines.map(line => element('div', {}, [element('span', { className: [color] }, [text(side + line)])]));
  const decoded = decodeHastLines(encodeHastLines(rows));
  const seen = new Map();
  return new Proxy(decoded, { get(target, key) {
    const value = Reflect.get(target, key);
    if (typeof key === 'string' && /^\d+$/.test(key)) {
      if (seen.has(key) && seen.get(key) !== value) freshRowsOnReread++;
      seen.set(key, value);
    }
    return value;
  } });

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
const setter = Object.getOwnPropertyDescriptor(Element.prototype, 'innerHTML');
let duplicates = 0;
Object.defineProperty(Element.prototype, 'innerHTML', { ...setter, set(value) {
  if (setter.get.call(this) === value) duplicates++;
  setter.set.call(this, value);
} });
const columns = ['additions', 'deletions'].map(method => {
  const content = document.body.appendChild(document.createElement('section'));
  const reconciler = new ColumnReconciler(document.createElement('aside'), content);
  return { content, method, reconciler };
});
function frame(start, checkOverlap = false) {
  const layout = renderer.layoutResult(diff, { startingLine: start, totalLines: 24, bufferBefore: 0, bufferAfter: 0 }, highlight);
  for (const { content, method, reconciler } of columns) {
    const previous = new Map(Array.from(content.children, row => [row.textContent, row.firstElementChild]));
    const specs = layout.columns[method];
    reconciler.reconcile(specs);
    const prefix = method === 'additions' ? '+' : '-';
    if (content.children.length !== 24) throw Error('wrong row count');
    for (const [offset, row] of Array.from(content.children).entries()) {
      if (checkOverlap && previous.has(row.textContent) && previous.get(row.textContent) !== row.firstElementChild) replaced++;
      if (row.textContent !== prefix + lines[start + offset] ||
          row.firstElementChild?.className !== color) throw Error('stale or misplaced row');
    }
  }
}
let replaced = 0;
try {
  frame(0);
  duplicates = 0;
  freshRowsOnReread = 0;
  const start = performance.now();
  for (let i = 1; i <= 40; i++) frame(i, true);
  const result = { duplicates, replaced, freshRowsOnReread, correct: true, elapsedMs: performance.now() - start };
  color = 'second';
  highlight = bind();
  frame(40);
  lines[46] = 'const changed = 2;';
  diff = file();
  highlight = bind();
  frame(40);
  document.body.textContent = 'REPLAY_RESULT ' + JSON.stringify(result);
} catch (error) {
  document.body.textContent = 'REPLAY_RESULT ' + JSON.stringify({ correct: false, reason: error.message });
}
