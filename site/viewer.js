import * as THREE from 'three';
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';
import { STLLoader } from 'three/addons/loaders/STLLoader.js';

const container = document.querySelector('#viewer');
const status = document.querySelector('#status');
const input = document.querySelector('#model');
const preset = document.querySelector('#preset');
const renderer = new THREE.WebGLRenderer({ antialias: true });
renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
renderer.setClearColor(0xdce5eb);
container.appendChild(renderer.domElement);

const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(45, 1, 0.1, 10000);
camera.up.set(0, 0, 1);
const controls = new OrbitControls(camera, renderer.domElement);
controls.enableDamping = true;
scene.add(new THREE.HemisphereLight(0xffffff, 0x536273, 2));
const light = new THREE.DirectionalLight(0xffffff, 2);
light.position.set(1, -2, 3);
scene.add(light);

const loader = new STLLoader();
const material = new THREE.MeshStandardMaterial({ color: 0x4a806f, roughness: 0.65, side: THREE.DoubleSide });
let mesh;
let request = 0;

function resetView() {
  if (!mesh) return;
  const bounds = new THREE.Box3().setFromObject(mesh);
  const center = bounds.getCenter(new THREE.Vector3());
  const size = bounds.getSize(new THREE.Vector3()).length();
  const verticalHalfFov = THREE.MathUtils.degToRad(camera.fov / 2);
  const halfFov = Math.atan(Math.tan(verticalHalfFov) * Math.min(camera.aspect, 1));
  const distance = size / (2 * Math.sin(halfFov));
  controls.target.copy(center);
  camera.position.copy(center).add(new THREE.Vector3(1, -1.5, 1.2).normalize().multiplyScalar(distance));
  camera.near = Math.max(size / 1000, 0.001);
  camera.far = size * 100;
  camera.updateProjectionMatrix();
  controls.update();
}

function showModel(data, name) {
  const geometry = loader.parse(data);
  geometry.computeBoundingBox();
  const bounds = geometry.boundingBox;
  const size = bounds.getSize(new THREE.Vector3()).length();
  if (bounds.isEmpty() || !Number.isFinite(size) || size === 0) {
    geometry.dispose();
    throw new Error('The STL does not contain a valid model.');
  }
  if (mesh) {
    scene.remove(mesh);
    mesh.geometry.dispose();
  }
  mesh = new THREE.Mesh(geometry, material);
  scene.add(mesh);
  resetView();
  status.textContent = `Showing ${name}`;
}

async function loadPreset() {
  const current = ++request;
  const name = preset.selectedOptions[0].textContent.toLowerCase();
  status.textContent = `Loading the ${name}…`;
  try {
    const response = await fetch(`${preset.value}.stl`);
    if (!response.ok) throw new Error('The model could not be downloaded.');
    const data = await response.arrayBuffer();
    if (current === request) showModel(data, `the ${name}`);
  } catch (error) {
    if (current === request) status.textContent = `Could not load the ${name}: ${error.message} Open an STL file instead.`;
  }
}

preset.addEventListener('change', loadPreset);

input.addEventListener('change', async () => {
  const file = input.files[0];
  if (!file) return;
  input.value = '';
  const current = ++request;
  status.textContent = `Loading ${file.name}…`;
  try {
    const data = await file.arrayBuffer();
    if (current === request) showModel(data, file.name);
  } catch (error) {
    if (current === request) status.textContent = `Could not open ${file.name}: ${error.message}`;
  }
});
document.querySelector('#reset').addEventListener('click', resetView);

function animate() {
  const width = container.clientWidth;
  const height = container.clientHeight;
  if (renderer.domElement.width !== Math.floor(width * renderer.getPixelRatio()) ||
      renderer.domElement.height !== Math.floor(height * renderer.getPixelRatio())) {
    renderer.setSize(width, height, false);
    camera.aspect = width / height;
    camera.updateProjectionMatrix();
  }
  controls.update();
  renderer.render(scene, camera);
  requestAnimationFrame(animate);
}

animate();
loadPreset();
