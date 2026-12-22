import hljs from 'highlight.js/lib/core';
import bash from 'highlight.js/lib/languages/bash';
import ruby from 'highlight.js/lib/languages/ruby';
import xml from 'highlight.js/lib/languages/xml';
import { useEffect, useState } from 'react';

hljs.registerLanguage('bash', bash);
hljs.registerLanguage('ruby', ruby);
hljs.registerLanguage('xml', xml);

const languageOf = (file) => (file.endsWith('.xml') ? 'xml' : 'ruby');

// Older browsers have no clipboard on pages opened from disk.
async function copy(text) {
  try {
    await navigator.clipboard.writeText(text);
  } catch {
    const area = Object.assign(document.createElement('textarea'), { value: text });
    document.body.append(area);
    area.select();
    document.execCommand('copy');
    area.remove();
  }
}

export function CopyButton({ text, texts }) {
  const [copied, setCopied] = useState(false);
  useEffect(() => {
    if (!copied) return undefined;
    const timer = setTimeout(() => setCopied(false), 2000);
    return () => clearTimeout(timer);
  }, [copied]);
  return (
    <button type="button" className="btn btn-sm btn-outline-secondary" aria-live="polite"
      onClick={() => copy(text).then(() => setCopied(true))}>{copied ? texts.copied : texts.copy}</button>
  );
}

// A piece of a file, or terminal commands when there is no file.
export function Code({ code, file, note, texts, kind }) {
  const html = hljs.highlight(code, { language: file ? languageOf(file) : 'bash' }).value;
  return (
    <figure className="code" data-kind={kind} data-file={file}>
      <figcaption>
        <span>{file ? <><strong>{file}</strong>{note && <small> ({note})</small>}</> : texts.terminal}</span>
        <CopyButton text={code} texts={texts} />
      </figcaption>
      <pre tabIndex="0"><code dangerouslySetInnerHTML={{ __html: html }} /></pre>
    </figure>
  );
}

export function Output({ text, texts, kind }) {
  return (
    <figure className="code output" data-kind={kind}>
      <figcaption>{texts.output}</figcaption>
      <pre tabIndex="0"><samp>{text}</samp></pre>
    </figure>
  );
}
