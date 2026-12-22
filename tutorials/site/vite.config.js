import { readdirSync } from 'node:fs';
import react from '@vitejs/plugin-react';
import { load } from 'js-yaml';
import { defineConfig } from 'vite';

// Tutorials are YAML files, the page receives them as plain objects.
const yaml = {
  name: 'yaml',
  transform(source, id) {
    if (id.endsWith('.yml')) return { code: `export default ${JSON.stringify(load(source))}`, map: null };
  }
};

// Browsers refuse modules and CORS requests on file://, and the page has to open with a double click.
const openFromDisk = {
  name: 'open-from-disk',
  enforce: 'post',
  transformIndexHtml: (html) => html.replace('type="module" crossorigin', 'defer').replaceAll(' crossorigin', '')
};

export default defineConfig({
  base: './',
  define: { IMAGES: JSON.stringify(readdirSync('public/images')) },
  plugins: [yaml, react(), openFromDisk],
  server: { fs: { allow: ['..'] } },
  build: {
    outDir: '../../docs',
    emptyOutDir: true,
    modulePreload: false,
    chunkSizeWarningLimit: 1000,
    rollupOptions: {
      output: { format: 'iife', entryFileNames: 'assets/tutorials.js', assetFileNames: 'assets/tutorials[extname]' }
    }
  }
});
