// Downloads a model and puts it, with every file it names, into the file system of the WASM module.

const parse = (xml) => new DOMParser().parseFromString(xml, 'text/xml');

async function download(url) {
  const response = await fetch(url);
  if (!response.ok) throw new Error(`${response.status} ${url.pathname}`);
  return new Uint8Array(await response.arrayBuffer());
}

// Values of the attributes `file`, `fileright` and so on.
const fileNames = (element) =>
  [...element.attributes].filter(({ name, value }) => /^file(right|left|up|down|front|back)?$/.test(name) && value)
    .map(({ value }) => value);

// Meshes, textures and other data in documents that MuJoCo reads as one model.
// Every one is a list of places to look at: from the model, and from the document that names the file.
function dataPlaces(documents) {
  const compilers = documents.flatMap(({ document }) => [...document.querySelectorAll('compiler')]);
  const setting = (name) => compilers.map((compiler) => compiler.getAttribute(name)).findLast((value) => value !== null);
  const meshes = setting('meshdir') ?? setting('assetdir') ?? '';
  const textures = setting('texturedir') ?? setting('assetdir') ?? '';
  return documents.flatMap(({ document, url, base }) =>
    [...document.querySelectorAll('*:not(include)')].flatMap((element) =>
      fileNames(element).map((name) => {
        const path = [element.tagName === 'texture' ? textures : meshes, name].filter(Boolean).join('/');
        return [new URL(path, base), new URL(path, url), new URL(name, url)];
      })
    )
  );
}

function write(FS, path, content) {
  FS.mkdirTree(path.slice(0, path.lastIndexOf('/')));
  FS.writeFile(path, content);
}

let models = 0;

// Compiles the XML. Paths in the model are relative to the address `base`, as if it was the file of the model.
export async function loadModel(mujoco, xml, base) {
  const { FS, MjModel } = mujoco;
  const root = `/models/${(models += 1)}`;
  const written = new Set();
  const locate = (url) => root + decodeURIComponent(url.pathname);

  // Saves a file from the first of the places that has it.
  const save = async ([url, ...others]) => {
    const file = locate(url);
    if (written.has(file)) return undefined;
    try {
      const content = await download(url);
      written.add(file);
      write(FS, file, content);
      return { content, url };
    } catch (error) {
      const next = others.filter((other) => other.href !== url.href);
      if (!next.length) throw error;
      return save(next).catch(() => Promise.reject(error));
    }
  };

  // The document and all documents that it includes.
  const collect = async (text, url) => {
    const document = parse(text);
    const included = [...document.querySelectorAll('include')].flatMap(fileNames).map(async (path) => {
      const found = await save([new URL(path, base), new URL(path, url)]);
      return found ? collect(new TextDecoder().decode(found.content), found.url) : [];
    });
    return [{ document, url, base }, ...(await Promise.all(included)).flat()];
  };

  const main = locate(new URL('rb_mujoco_model.xml', base));
  try {
    await Promise.all(dataPlaces(await collect(xml, base)).map(save));
    write(FS, main, xml);
    written.add(main);
    return MjModel.from_xml_path(main);
  } finally {
    for (const file of written) if (FS.analyzePath(file).exists) FS.unlink(file);
  }
}

export async function downloadXml(url) {
  return new TextDecoder().decode(await download(url));
}
