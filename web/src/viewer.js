// <mujoco-viewer model="/model.xml" autoplay controls>: runs a MuJoCo model in the browser and draws it.
//
// Attributes: `model` (address of an MJCF file) or `xml` (its text) with an optional `base` (address that paths in the
// text are relative to), `autoplay` and `controls`. The attribute `state` is "loading", "ready" or "error".
// Events: `mujoco:ready` and `mujoco:error`. After the first one `mujoco`, `model` and `data` give access to MuJoCo.
import { ColorManagement, LinearSRGBColorSpace, PerspectiveCamera, Vector3, WebGLRenderer } from 'three';
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';
import { downloadXml, loadModel } from './files.js';
import { SceneView } from './scene.js';

// Colors are mixed as in OpenGL, which MuJoCo models are prepared for.
ColorManagement.enabled = false;

// Longest time in seconds that one frame may simulate, so that a slow model does not block the page.
const MAX_FRAME = 0.05;

const TEXTS = {
  en: { play: 'Play', pause: 'Pause', reset: 'Reset', loading: 'Loading…', error: 'The model cannot be shown' },
  pl: { play: 'Start', pause: 'Pauza', reset: 'Zeruj', loading: 'Wczytywanie…', error: 'Nie można pokazać modelu' }
};

const STYLE = new CSSStyleSheet();
STYLE.replaceSync(`
  :host { display: block; position: relative; overflow: hidden; aspect-ratio: 4 / 3; background: #000; }
  :host([hidden]) { display: none; }
  :host(:focus-visible) { outline: 3px solid #4c9ffe; outline-offset: 2px; }
  canvas { display: block; position: absolute; inset: 0; touch-action: none; }
  .bar { position: absolute; left: 8px; bottom: 8px; display: flex; gap: 6px; align-items: center; }
  .bar[hidden], .message[hidden] { display: none; }
  button, output { font: 14px/1 system-ui, sans-serif; padding: 8px 12px; border-radius: 6px; color: #fff;
    background: rgb(20 24 32 / 85%); border: 1px solid rgb(255 255 255 / 35%); }
  button { cursor: pointer; }
  button:hover { background: rgb(60 70 90 / 95%); }
  button:focus-visible { outline: 2px solid #4c9ffe; }
  output { font-variant-numeric: tabular-nums; }
  .message { position: absolute; inset: 0; margin: 0; padding: 16px; overflow: auto; color: #fff; background: #1c222c;
    font: 14px/1.5 system-ui, sans-serif; white-space: pre-wrap; }
`);

// All viewers of a page share one module.
let module;
const loadMujoco = () => (module ??= import('./mujoco.js').then(({ default: load }) => load()));

class MujocoViewer extends HTMLElement {
  #abort;
  #running = false;
  #parts = [];

  connectedCallback() {
    this.#abort = new AbortController();
    this.#build();
    this.#start(this.#abort.signal);
  }

  disconnectedCallback() {
    this.#abort.abort();
    this.#release();
  }

  get running() {
    return this.#running;
  }

  play() {
    this.#setRunning(true);
  }

  pause() {
    this.#setRunning(false);
  }

  reset() {
    this.mujoco.mj_resetData(this.model, this.data);
    this.mujoco.mj_forward(this.model, this.data);
  }

  step() {
    this.mujoco.mj_step(this.model, this.data);
  }

  #build() {
    this.texts = TEXTS[document.documentElement.lang.slice(0, 2)] ?? TEXTS.en;
    if (!this.hasAttribute('tabindex')) this.tabIndex = 0;
    const root = this.shadowRoot ?? this.attachShadow({ mode: 'open' });
    root.adoptedStyleSheets = [STYLE];
    root.innerHTML = `<div class="bar" hidden><button class="toggle"></button><button class="reset"></button><output></output></div>
      <p class="message"></p>`;
    this.message = root.querySelector('.message');
    this.toggle = root.querySelector('.toggle');
    this.time = root.querySelector('output');
    this.toggle.onclick = () => this.#setRunning(!this.#running);
    const reset = root.querySelector('.reset');
    reset.textContent = this.texts.reset;
    reset.onclick = () => this.reset();
    this.#show('loading', this.texts.loading);
  }

  #show(state, text = '') {
    this.setAttribute('state', state);
    this.message.textContent = text;
    this.message.hidden = !text;
  }

  async #start(signal) {
    try {
      const base = new URL(this.getAttribute('model') ?? this.getAttribute('base') ?? '', document.baseURI);
      const [mujoco, xml] = await Promise.all([loadMujoco(), this.getAttribute('xml') ?? downloadXml(base)]);
      if (signal.aborted) return;
      const model = await loadModel(mujoco, xml, base);
      if (signal.aborted) return model.delete();
      this.#open(mujoco, model, signal);
    } catch (error) {
      if (signal.aborted) return;
      this.#release();
      const text = error.message.replace(/^MuJoCo Error: (Loading error: )?/, '').trim();
      this.#show('error', `${this.texts.error}\n${text}`);
      this.dispatchEvent(new CustomEvent('mujoco:error', { bubbles: true, detail: error }));
    }
  }

  #open(mujoco, model, signal) {
    const data = this.#own(new mujoco.MjData(model), (value) => value.delete());
    this.#own(model, (value) => value.delete());
    Object.assign(this, { mujoco, model, data });
    mujoco.mj_forward(model, data);
    this.renderer = this.#own(new WebGLRenderer({ antialias: true }), (value) => {
      value.dispose();
      value.forceContextLoss();
      value.domElement.remove();
    });
    this.renderer.outputColorSpace = LinearSRGBColorSpace;
    this.renderer.shadowMap.enabled = true;
    this.shadowRoot.prepend(this.renderer.domElement);
    this.view = this.#own(new SceneView(mujoco, model), (value) => value.dispose());
    this.#addCamera();
    this.#own(new ResizeObserver(() => this.#resize()), (value) => value.disconnect()).observe(this);
    this.addEventListener('keydown', (event) => this.#press(event), { signal });
    this.shadowRoot.querySelector('.bar').hidden = !this.hasAttribute('controls');
    this.#setRunning(this.hasAttribute('autoplay'));
    this.#show('ready');
    this.renderer.setAnimationLoop((now) => this.#frame(now));
    this.dispatchEvent(new CustomEvent('mujoco:ready', { bubbles: true }));
  }

  // Remembers how to release an object. Objects are released in the opposite order.
  #own(value, release) {
    this.#parts.push(() => release(value));
    return value;
  }

  #release() {
    this.renderer?.setAnimationLoop(null);
    while (this.#parts.length) this.#parts.pop()();
    this.#running = false;
    this.renderer = this.view = this.model = this.data = undefined;
  }

  // The same view as the free camera of MuJoCo.
  #addCamera() {
    const { lookat, distance, azimuth, elevation } = this.view.camera;
    const { fovy } = this.model.vis.global;
    const { znear, zfar } = this.model.vis.map;
    const { extent } = this.model.stat;
    this.camera = new PerspectiveCamera(fovy, 1, znear * extent, zfar * extent);
    this.camera.up.set(0, 0, 1);
    const [turn, tilt] = [azimuth, elevation].map((angle) => (angle * Math.PI) / 180);
    const forward = new Vector3(Math.cos(tilt) * Math.cos(turn), Math.cos(tilt) * Math.sin(turn), Math.sin(tilt));
    this.camera.position.set(...lookat).addScaledVector(forward, -distance);
    this.orbit = this.#own(new OrbitControls(this.camera, this.renderer.domElement), (value) => value.dispose());
    this.orbit.target.set(...lookat);
    this.orbit.update();
  }

  #resize() {
    const { clientWidth: width, clientHeight: height } = this;
    if (!width || !height) return;
    this.renderer.setPixelRatio(window.devicePixelRatio);
    this.renderer.setSize(width, height);
    this.camera.aspect = width / height;
    this.camera.updateProjectionMatrix();
    this.#draw();
  }

  #setRunning(running) {
    this.#running = running;
    this.toggle.textContent = running ? this.texts.pause : this.texts.play;
  }

  #press(event) {
    // A focused button handles its own keys.
    if (event.composedPath()[0] !== this) return;
    if (event.key === ' ') this.#setRunning(!this.#running);
    else if (event.key === 'r' || event.key === 'R') this.reset();
    else if (event.key === 'ArrowRight') this.step();
    else return;
    event.preventDefault();
  }

  #frame(now) {
    const passed = Math.min((now - (this.last ?? now)) / 1000, MAX_FRAME);
    this.last = now;
    try {
      if (this.#running) this.#advance(passed);
      this.#draw();
    } catch (error) {
      this.#release();
      this.#show('error', `${this.texts.error}\n${error.message}`);
      this.dispatchEvent(new CustomEvent('mujoco:error', { bubbles: true, detail: error }));
    }
  }

  // Simulates `seconds`, or less when the computer is too slow for that.
  #advance(seconds) {
    const { data } = this;
    this.debt = Math.min((this.debt ?? 0) + seconds, MAX_FRAME);
    const deadline = performance.now() + MAX_FRAME * 1000;
    const { timestep } = this.model.opt;
    while (this.debt >= timestep && performance.now() < deadline) {
      this.mujoco.mj_step(this.model, data);
      this.debt -= timestep;
    }
  }

  #draw() {
    this.view.update(this.data, { position: this.camera.position, target: this.orbit.target });
    this.time.textContent = `${this.data.time.toFixed(3)} s`;
    this.renderer.render(this.view.root, this.camera);
  }
}

if (!customElements.get('mujoco-viewer')) customElements.define('mujoco-viewer', MujocoViewer);
