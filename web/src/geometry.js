// Shapes of MuJoCo as geometries of Three.js, in the frame of the geom and in its real size.
import {
  BoxGeometry, BufferGeometry, CapsuleGeometry, CylinderGeometry, Float32BufferAttribute, PlaneGeometry, SphereGeometry, Vector3
} from 'three';

const upright = (geometry) => geometry.rotateX(Math.PI / 2);

function plane([x, y], model) {
  const infinite = 40 * model.stat.extent;
  return new PlaneGeometry(2 * (x || infinite), 2 * (y || infinite));
}

// Every face has its own three corners, because MuJoCo numbers positions, normals and texture coordinates separately.
function mesh(model, id) {
  const corners = (faces, start, values, width) => {
    const first = model.mesh_faceadr[id] * 3;
    const result = new Float32Array(model.mesh_facenum[id] * 3 * width);
    for (let corner = 0; corner < model.mesh_facenum[id] * 3; corner += 1) {
      const from = (start + faces[first + corner]) * width;
      for (let axis = 0; axis < width; axis += 1) result[corner * width + axis] = values[from + axis];
    }
    return new Float32BufferAttribute(result, width);
  };
  const geometry = new BufferGeometry();
  geometry.setAttribute('position', corners(model.mesh_face, model.mesh_vertadr[id], model.mesh_vert, 3));
  geometry.setAttribute('normal', corners(model.mesh_facenormal, model.mesh_normaladr[id], model.mesh_normal, 3));
  sharpen(geometry);
  if (model.mesh_texcoordadr[id] >= 0) {
    geometry.setAttribute('uv', corners(model.mesh_facetexcoord, model.mesh_texcoordadr[id], model.mesh_texcoord, 2));
  }
  return geometry;
}

// Like MuJoCo, keeps a normal only where the surface is smooth. At sharp edges the normal of the face replaces it.
function sharpen({ attributes: { position, normal } }) {
  const [a, b, c] = [new Vector3(), new Vector3(), new Vector3()];
  for (let first = 0; first < position.count; first += 3) {
    [a, b, c].forEach((corner, index) => corner.fromBufferAttribute(position, first + index));
    const face = b.sub(a).cross(c.sub(a)).normalize();
    for (let corner = first; corner < first + 3; corner += 1) {
      if (c.fromBufferAttribute(normal, corner).dot(face) < 0.8) normal.setXYZ(corner, ...face);
    }
  }
}

function heightField(model, id) {
  const [x, y, height, base] = model.hfield_size.subarray(id * 4, id * 4 + 4);
  const rows = model.hfield_nrow[id];
  const columns = model.hfield_ncol[id];
  const surface = new PlaneGeometry(2 * x, 2 * y, columns - 1, rows - 1);
  const position = surface.attributes.position;
  const data = model.hfield_data.subarray(model.hfield_adr[id]);
  // The first row of MuJoCo has the lowest y, the first row of Three.js the highest.
  for (let row = 0; row < rows; row += 1) {
    for (let column = 0; column < columns; column += 1) {
      position.setZ((rows - 1 - row) * columns + column, data[row * columns + column] * height);
    }
  }
  const geometry = withWalls(surface, rows, columns, base).toNonIndexed();
  geometry.computeVertexNormals();
  return geometry;
}

// Sides of a height field, down to the bottom of its base.
function withWalls(surface, rows, columns, base) {
  const { position, uv } = surface.attributes;
  const edge = [
    ...Array.from({ length: columns }, (_, column) => column),
    ...Array.from({ length: rows }, (_, row) => row * columns + columns - 1),
    ...Array.from({ length: columns }, (_, column) => rows * columns - 1 - column),
    ...Array.from({ length: rows }, (_, row) => (rows - 1 - row) * columns)
  ];
  const positions = [...position.array];
  const uvs = [...uv.array];
  const index = [...surface.index.array];
  edge.forEach((vertex, place) => {
    const [x, y, z] = [position.getX(vertex), position.getY(vertex), position.getZ(vertex)];
    positions.push(x, y, z, x, y, -base);
    uvs.push(uv.getX(vertex), uv.getY(vertex), uv.getX(vertex), uv.getY(vertex));
    if (place === 0) return;
    const top = position.count + place * 2;
    index.push(top - 2, top, top - 1, top, top + 1, top - 1);
  });
  const geometry = new BufferGeometry();
  geometry.setAttribute('position', new Float32BufferAttribute(positions, 3));
  geometry.setAttribute('uv', new Float32BufferAttribute(uvs, 2));
  geometry.setIndex(index);
  return geometry;
}

// Returns undefined for the shapes that the viewer does not draw.
export function createGeometry(types, model, { type, size, dataid }) {
  switch (type) {
    case types.mjGEOM_PLANE.value:
      return plane(size, model);
    case types.mjGEOM_HFIELD.value:
      return heightField(model, dataid);
    case types.mjGEOM_SPHERE.value:
      return new SphereGeometry(size[0], 32, 24);
    case types.mjGEOM_CAPSULE.value:
      return upright(new CapsuleGeometry(size[0], 2 * size[2], 12, 24));
    case types.mjGEOM_ELLIPSOID.value:
      return new SphereGeometry(1, 32, 24).scale(...size);
    case types.mjGEOM_CYLINDER.value:
      return upright(new CylinderGeometry(size[0], size[0], 2 * size[2], 32));
    case types.mjGEOM_BOX.value:
      return new BoxGeometry(2 * size[0], 2 * size[1], 2 * size[2]);
    case types.mjGEOM_MESH.value:
    case types.mjGEOM_SDF.value:
      // Even numbers are meshes, odd numbers their convex hulls.
      return mesh(model, dataid >> 1);
    default:
      return undefined;
  }
}
