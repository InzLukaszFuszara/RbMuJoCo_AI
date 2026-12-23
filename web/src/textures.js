// Textures of a model as textures of Three.js.
import { CubeTexture, DataTexture, LinearFilter, LinearMipmapLinearFilter, RepeatWrapping } from 'three';

// Pixels of a texture as RGBA, `height` rows from the row `first`.
function pixels(model, id, first, height) {
  const width = model.tex_width[id];
  const channels = model.tex_nchannel[id];
  const start = Number(model.tex_adr[id]) + first * width * channels;
  const source = model.tex_data.subarray(start, start + width * height * channels);
  const result = new Uint8Array(width * height * 4).fill(255);
  for (let pixel = 0; pixel < width * height; pixel += 1) {
    for (let channel = 0; channel < 4; channel += 1) {
      if (channel < channels) result[pixel * 4 + channel] = source[pixel * channels + channel];
      else if (channel < 3) result[pixel * 4 + channel] = source[pixel * channels];
    }
  }
  return new DataTexture(result, width, height);
}

function finish(texture) {
  texture.magFilter = LinearFilter;
  texture.minFilter = LinearMipmapLinearFilter;
  texture.generateMipmaps = true;
  texture.needsUpdate = true;
  return texture;
}

export function flatTexture(model, id) {
  const texture = pixels(model, id, 0, model.tex_height[id]);
  texture.wrapS = texture.wrapT = RepeatWrapping;
  texture.anisotropy = 8;
  return finish(texture);
}

// MuJoCo keeps the six faces below each other, in the order of OpenGL.
export function cubeTexture(model, id) {
  const size = model.tex_width[id];
  const faces = Math.floor(model.tex_height[id] / size);
  const images = Array.from({ length: 6 }, (_, face) => pixels(model, id, faces === 6 ? face * size : 0, size));
  for (const image of images) image.needsUpdate = true;
  return finish(new CubeTexture(images));
}
