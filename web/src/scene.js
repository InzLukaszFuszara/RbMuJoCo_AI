// Draws the abstract scene of MuJoCo (mjvScene) with Three.js.
import {
  AmbientLight, BackSide, BoxGeometry, Color, DirectionalLight, Float32BufferAttribute, Group, Mesh,
  MeshBasicMaterial, MeshPhongMaterial, PointLight, Scene, SpotLight, Vector3
} from 'three';
import { createGeometry } from './geometry.js';
import { cubeTexture, flatTexture } from './textures.js';

const MAX_GEOMS = 10000;
const RGB = 1;
const RGBA = 8;
// Three.js divides the light by pi, OpenGL and MuJoCo do not.
const INTENSITY = Math.PI;

export class SceneView {
  constructor(mujoco, model) {
    this.mujoco = mujoco;
    this.model = model;
    this.root = new Scene();
    this.source = new mujoco.MjvScene(model, MAX_GEOMS);
    this.option = new mujoco.MjvOption();
    this.perturb = new mujoco.MjvPerturb();
    this.camera = new mujoco.MjvCamera();
    mujoco.mjv_defaultFreeCamera(model, this.camera);
    this.geoms = [];
    this.lights = [];
    this.textures = new Map();
    this.skipped = new Set();
    this.addSky();
  }

  addSky() {
    const id = this.model.tex_type.indexOf(this.mujoco.mjtTexture.mjTEXTURE_SKYBOX.value);
    if (id < 0) return;
    const material = new MeshBasicMaterial({ side: BackSide, depthTest: false, depthWrite: false });
    wrapInCube(material, this.texture(id), new Vector3(1, 1, 1));
    this.sky = new Mesh(new BoxGeometry(1, 1, 1), material);
    this.sky.scale.setScalar(this.model.stat.extent);
    // The sky of MuJoCo has y up, its world has z up.
    this.sky.rotation.x = Math.PI / 2;
    this.sky.renderOrder = -1;
    this.root.add(this.sky);
  }

  texture(id) {
    const flat = this.model.tex_type[id] === this.mujoco.mjtTexture.mjTEXTURE_2D.value;
    if (!this.textures.has(id)) this.textures.set(id, (flat ? flatTexture : cubeTexture)(this.model, id));
    return this.textures.get(id);
  }

  // Lets MuJoCo choose what is visible for the current state, and moves the objects of Three.js there.
  update(data, eye) {
    const { mujoco, model, source } = this;
    mujoco.mjv_updateScene(model, data, this.option, this.perturb, this.camera, mujoco.mjtCatBit.mjCAT_ALL.value, source);
    this.sky?.position.copy(eye.position);
    this.updateLights(eye);
    const geoms = source.geoms;
    for (let index = 0; index < source.ngeom; index += 1) {
      const geom = geoms.get(index);
      this.updateGeom(index, geom);
      geom.delete();
    }
    geoms.delete();
    for (let index = source.ngeom; index < this.geoms.length; index += 1) this.geoms[index].object.visible = false;
  }

  updateGeom(index, geom) {
    const shape = [geom.type, geom.dataid, geom.matid, ...geom.size].join();
    if (this.geoms[index]?.shape !== shape) this.replaceGeom(index, shape, geom);
    const { object } = this.geoms[index];
    object.visible = Boolean(object.geometry);
    if (!object.visible) return;
    const [r, g, b, alpha] = geom.rgba;
    const { material } = object;
    material.color.setRGB(r, g, b);
    material.emissive.setRGB(r * geom.emission, g * geom.emission, b * geom.emission);
    material.shininess = Math.max(1, geom.shininess * 128);
    // Three.js makes small highlights brighter, OpenGL does not.
    material.specular.setScalar((geom.specular * this.gloss * 8) / (material.shininess + 2));
    material.opacity = alpha;
    material.transparent = alpha < 1;
    material.depthWrite = alpha === 1;
    const [x, y, z] = geom.pos;
    const m = geom.mat;
    object.matrix.set(m[0], m[1], m[2], x, m[3], m[4], m[5], y, m[6], m[7], m[8], z, 0, 0, 0, 1);
  }

  replaceGeom(index, shape, geom) {
    this.disposeGeom(this.geoms[index]);
    const geometry = createGeometry(this.mujoco.mjtGeom, this.model, geom);
    const object = geometry ? new Mesh(geometry, this.material(geometry, geom)) : new Group();
    if (!geometry) this.warn(geom.type);
    object.matrixAutoUpdate = false;
    object.castShadow = geom.type !== this.mujoco.mjtGeom.mjGEOM_PLANE.value;
    object.receiveShadow = true;
    this.root.add(object);
    this.geoms[index] = { shape, object };
  }

  warn(type) {
    if (!this.skipped.has(type)) console.warn(`mujoco-viewer does not draw geoms of type ${type}`);
    this.skipped.add(type);
  }

  material(geometry, geom) {
    const material = new MeshPhongMaterial();
    const roles = this.model.mat_texid;
    const first = (geom.matid * roles.length) / this.model.nmat;
    const id = geom.matid < 0 ? -1 : Math.max(roles[first + RGB], roles[first + RGBA]);
    if (id < 0) return material;
    const texture = this.texture(id);
    if (texture.isCubeTexture) {
      const scale = geom.texuniform ? [1, 1, 1] : [...geom.size].map((size) => 1 / (size || 1));
      wrapInCube(material, texture, new Vector3(...scale));
    } else {
      if (!geom.texcoord) projectTexture(geometry, geom, geom.type === this.mujoco.mjtGeom.mjGEOM_BOX.value);
      material.map = texture;
    }
    return material;
  }

  updateLights(eye) {
    const lights = this.source.lights;
    let [diffuse, specular] = [0, 0];
    for (let index = 0; index < this.source.nlight; index += 1) {
      const light = lights.get(index);
      this.lights[index] ??= this.addLight(light);
      moveLight(this.lights[index], light, eye);
      diffuse += light.diffuse[0];
      specular += light.specular[0];
      light.delete();
    }
    lights.delete();
    // Lights of Three.js have one color, so the highlights get the average of all lights.
    this.gloss = diffuse ? specular / diffuse : 0;
  }

  addLight(source) {
    const types = this.mujoco.mjtLightType;
    const ambient = new AmbientLight(new Color(...source.ambient), INTENSITY);
    const color = new Color(...source.diffuse);
    const light =
      source.headlight || source.type === types.mjLIGHT_DIRECTIONAL.value ? new DirectionalLight(color, INTENSITY)
      : source.type === types.mjLIGHT_SPOT.value ? new SpotLight(color, INTENSITY, 0, spotAngle(source), source.exponent > 0 ? 1 : 0, 0)
      : new PointLight(color, INTENSITY, 0, 0);
    if (source.castshadow && !source.headlight && !light.isPointLight) this.addShadow(light);
    this.root.add(ambient, light);
    if (light.target) this.root.add(light.target);
    return light;
  }

  addShadow(light) {
    const { extent } = this.model.stat;
    const { camera, mapSize } = light.shadow;
    light.castShadow = true;
    mapSize.set(2048, 2048);
    light.shadow.normalBias = extent * 0.005;
    camera.near = extent * 0.01;
    camera.far = extent * 20;
    if (light.isDirectionalLight) {
      Object.assign(camera, { left: -2 * extent, right: 2 * extent, top: 2 * extent, bottom: -2 * extent });
    }
    camera.updateProjectionMatrix();
  }

  disposeGeom(geom) {
    if (!geom) return;
    this.root.remove(geom.object);
    geom.object.geometry?.dispose();
    geom.object.material?.dispose();
  }

  dispose() {
    this.sky?.geometry.dispose();
    this.sky?.material.dispose();
    this.geoms.forEach((geom) => this.disposeGeom(geom));
    this.textures.forEach((texture) => texture.dispose());
    this.lights.forEach((light) => light.dispose());
    [this.source, this.option, this.perturb, this.camera].forEach((object) => object.delete());
  }
}

// Three.js supports spots up to 90 degrees from the axis.
const spotAngle = ({ cutoff }) => (Math.min(cutoff, 89) * Math.PI) / 180;

function moveLight(light, source, eye) {
  if (source.headlight) {
    light.position.copy(eye.position);
    light.target.position.copy(eye.target);
  } else {
    light.position.set(...source.pos);
    light.target?.position.set(...source.dir).add(light.position);
  }
}

// Repeats the texture over the x and y of the geom, as MuJoCo does for shapes without texture coordinates.
// Every side of a box has its own picture.
function projectTexture(geometry, { size, texrepeat, texuniform }, box) {
  const { position, normal } = geometry.attributes;
  const uv = new Float32Array(position.count * 2);
  // Distance from the edge of the geom, or from the center of an infinite plane.
  const place = (vertex, axis, direction) => {
    const distance = position.getComponent(vertex, axis) * direction + size[axis];
    return distance / 2 / (texuniform || !size[axis] ? 1 : size[axis]);
  };
  for (let vertex = 0; vertex < position.count; vertex += 1) {
    const [x, y, z] = [normal.getX(vertex), normal.getY(vertex), normal.getZ(vertex)].map(Math.round);
    let [across, down] = [place(vertex, 0, box && z < 0 ? -1 : 1), place(vertex, 1, -1)];
    if (box && y) [across, down] = [place(vertex, 0, -y), place(vertex, 2, -1)];
    if (box && x) [across, down] = [place(vertex, 1, x), place(vertex, 2, -1)];
    uv.set([across * texrepeat[0], down * texrepeat[1]], vertex * 2);
  }
  geometry.setAttribute('uv', new Float32BufferAttribute(uv, 2));
}

// Colors every point with the part of the cube texture that lies in its direction from the center of the geom.
function wrapInCube(material, texture, scale) {
  material.onBeforeCompile = (shader) => {
    shader.uniforms.cube = { value: texture };
    shader.uniforms.cubeScale = { value: scale };
    shader.vertexShader = shader.vertexShader
      .replace('#include <common>', '#include <common>\nuniform vec3 cubeScale;\nvarying vec3 cubePlace;')
      .replace('#include <begin_vertex>', '#include <begin_vertex>\ncubePlace = position * cubeScale;');
    shader.fragmentShader = shader.fragmentShader
      .replace('#include <common>', '#include <common>\nuniform samplerCube cube;\nvarying vec3 cubePlace;')
      .replace('#include <map_fragment>', 'diffuseColor *= textureCube(cube, cubePlace);');
  };
}

