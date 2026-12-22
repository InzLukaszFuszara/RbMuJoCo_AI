/* global IMAGES -- file names from public/images, see vite.config.js */
const sources = import.meta.glob('../../content/*.yml', { eager: true, import: 'default' });

export const LEVELS = ['basic', 'intermediate', 'expert'];

// Joins the fragments of every file in the order of the steps.
function joinFiles(steps) {
  const files = {};
  for (const step of steps.filter(({ code }) => code)) files[step.file] = (files[step.file] ?? '') + step.code;
  return files;
}

function build(path, source) {
  const id = path.split('/').pop().replace('.yml', '');
  const seen = new Set();
  const steps = source.steps.map((step) => {
    const file = step.code && (step.file ?? 'main.rb');
    const continued = seen.has(file);
    seen.add(file);
    return { ...step, file, continued };
  });
  const result = source.image && `${id}-${source.image}`;
  return {
    ...source,
    id,
    level: id.split('-')[0],
    number: Number(id.split('-')[1]),
    steps,
    files: joinFiles(steps),
    preview: IMAGES.includes(`${id}.webp`) ? `images/${id}.webp` : null,
    result: result && `images/${result}`,
    exercise: { file: 'main.rb', ...source.exercise }
  };
}

export const TUTORIALS = Object.entries(sources)
  .map(([path, source]) => build(path, source))
  .sort((one, other) => LEVELS.indexOf(one.level) - LEVELS.indexOf(other.level) || one.number - other.number);
