// Makes the zombie dog (RF-78, X284-Ok): the body, the skeleton, the picture of its fur and the
// clips, all from the numbers below, in one .glb. Nothing is copied from another model.
// Run it after a change, reduce the picture and commit what it saves:
//   node game/dev/hound/build_hound.mjs <folder>/hound_raw.glb
//   npx @gltf-transform/cli webp <folder>/hound_raw.glb assets/zombie/hound.glb
// Everything is in meters, on the floor (y = 0), and it faces +Z; its left is +X.
// The bones have the names of the ones of the zombies who stand, for the limp body and the swing of
// a hit to work the same way: its front legs are the arms.
import { deflateSync } from "node:zlib";
import { writeFileSync } from "node:fs";

// ---------------------------------------------------------------- the skeleton, at rest

const BONES = {
	Hips: [null, 0, 0.67, -0.36],
	Spine: ["Hips", 0, 0.7, -0.2],
	Chest: ["Spine", 0, 0.7, -0.02],
	UpperChest: ["Chest", 0, 0.69, 0.16],
	Neck: ["UpperChest", 0, 0.73, 0.32],
	Head: ["Neck", 0, 0.9, 0.49],
	HeadEnd: ["Head", 0, 0.85, 0.74],
	Jaw: ["Head", 0, 0.86, 0.52],
	Tail1: ["Hips", 0, 0.68, -0.5],
	Tail2: ["Tail1", 0, 0.55, -0.6],
	Tail3: ["Tail2", 0, 0.4, -0.66],
};
const LEG_BONES = {
	Shoulder: ["UpperChest", 0.06, 0.74, 0.2],
	UpperArm: ["Shoulder", 0.1, 0.57, 0.31],
	LowerArm: ["UpperArm", 0.105, 0.44, 0.17],
	Hand: ["LowerArm", 0.105, 0.15, 0.2],
	Fingers: ["Hand", 0.105, 0.05, 0.225],
	UpperLeg: ["Hips", 0.08, 0.64, -0.38],
	LowerLeg: ["UpperLeg", 0.11, 0.42, -0.25],
	Foot: ["LowerLeg", 0.1, 0.23, -0.49],
	Toes: ["Foot", 0.1, 0.05, -0.455],
};
for (const [side, sign] of [["Left", 1], ["Right", -1]])
	for (const [name, [parent, x, y, z]] of Object.entries(LEG_BONES))
		BONES[side + name] = [LEG_BONES[parent] ? side + parent : parent, x * sign, y, z];
const NAMES = Object.keys(BONES);
const at = (name) => BONES[name].slice(1);

// ---------------------------------------------------------------- the shape: soft lumps

const lumps = []; // {bone, f(p), k}: k is how softly it melts into the ones before it
const mix = (a, b, t) => a + (b - a) * t;
const clamp = (v, a = 0, b = 1) => Math.min(b, Math.max(a, v));
const smooth = (a, b, v) => {
	const t = clamp((v - a) / (b - a));
	return t * t * (3 - 2 * t);
};

// A bar from a to b, with a radius at each end, "flat" times as wide in X as it is tall.
function bar(bone, a, b, ra, rb, k = 0.03, flat = 1) {
	const d = [b[0] - a[0], b[1] - a[1], b[2] - a[2]];
	const len = d[0] * d[0] + d[1] * d[1] + d[2] * d[2];
	const f = (p) => {
		const q = [p[0] - a[0], p[1] - a[1], p[2] - a[2]];
		const t = clamp((q[0] * d[0] + q[1] * d[1] + q[2] * d[2]) / len);
		const x = (q[0] - d[0] * t) / flat;
		return (Math.hypot(x, q[1] - d[1] * t, q[2] - d[2] * t) - mix(ra, rb, t)) * Math.min(1, flat);
	};
	lumps.push({ bone, f, k });
}

// An egg at c, with a radius for each axis, leaning "tilt" radians around X.
function egg(bone, c, r, k = 0.03, tilt = 0) {
	const cos = Math.cos(tilt);
	const sin = Math.sin(tilt);
	const f = (p) => {
		const x = p[0] - c[0];
		const y0 = p[1] - c[1];
		const z0 = p[2] - c[2];
		const y = y0 * cos + z0 * sin;
		const z = z0 * cos - y0 * sin;
		const a = Math.hypot(x / r[0], y / r[1], z / r[2]);
		const b = Math.hypot(x / r[0] ** 2, y / r[1] ** 2, z / r[2] ** 2);
		return b < 1e-9 ? -Math.min(...r) : (a * (a - 1)) / b;
	};
	lumps.push({ bone, f, k });
}

// The trunk: a deep and narrow chest, a waist with nothing on it, and the bones of the hips.
egg("UpperChest", [0, 0.62, 0.16], [0.118, 0.178, 0.17], 0.03, 0.1);
egg("Chest", [0, 0.63, 0.0], [0.122, 0.16, 0.19], 0.05, 0.12);
bar("Spine", [0, 0.675, -0.08], [0, 0.69, -0.28], 0.088, 0.074, 0.06, 0.86);
egg("Hips", [0, 0.665, -0.38], [0.096, 0.092, 0.13], 0.05, -0.25);
bar("UpperChest", [0, 0.775, 0.2], [0, 0.785, 0.06], 0.036, 0.026, 0.05); // the withers
bar("Chest", [0, 0.775, 0.06], [0, 0.765, -0.12], 0.022, 0.02, 0.05); // the spine
bar("Spine", [0, 0.765, -0.12], [0, 0.75, -0.34], 0.02, 0.022, 0.05);
bar("UpperChest", [0, 0.55, 0.29], [0, 0.47, 0.1], 0.062, 0.035, 0.06, 1.15); // the breastbone
// The neck, thick at the bottom, with the skin hanging under it.
bar("Neck", [0, 0.68, 0.27], [0, 0.85, 0.44], 0.098, 0.066, 0.06, 0.82);
bar("Neck", [0, 0.61, 0.31], [0, 0.8, 0.46], 0.052, 0.04, 0.05, 0.7);
// The head: the skull, the cheeks, the brow over each eye, and the snout.
egg("Head", [0, 0.92, 0.51], [0.072, 0.066, 0.092], 0.04);
bar("Head", [0, 0.915, 0.57], [0, 0.89, 0.725], 0.044, 0.029, 0.03, 1.02);
egg("Head", [0, 0.9, 0.742], [0.021, 0.017, 0.018], 0.012); // the nose
bar("Head", [0, 0.94, 0.5], [0, 0.978, 0.44], 0.02, 0.018, 0.03);
for (const s of [1, -1]) {
	egg("Head", [0.048 * s, 0.893, 0.52], [0.036, 0.046, 0.055], 0.025);
	bar("Head", [0.02 * s, 0.953, 0.578], [0.055 * s, 0.945, 0.553], 0.013, 0.013, 0.016);
	bar("Head", [0.022 * s, 0.876, 0.59], [0.018 * s, 0.868, 0.725], 0.019, 0.015, 0.015); // lips
}
// The jaw, open.
bar("Jaw", [0, 0.848, 0.53], [0, 0.782, 0.672], 0.03, 0.017, 0.012, 1.15);
for (const s of [1, -1])
	bar("Jaw", [0.042 * s, 0.862, 0.52], [0.018 * s, 0.793, 0.66], 0.021, 0.012, 0.012);
// The tail, thin, hanging.
bar("Tail1", at("Tail1"), at("Tail2"), 0.03, 0.02, 0.03);
bar("Tail2", at("Tail2"), at("Tail3"), 0.02, 0.015, 0.012);
bar("Tail3", at("Tail3"), [0, 0.29, -0.655], 0.015, 0.007, 0.01);
for (const [side, s] of [["Left", 1], ["Right", -1]]) {
	const j = (name) => at(side + name);
	const by = (p, x, y, z) => [p[0] + x * s, p[1] + y, p[2] + z];
	// The ears: the right one is torn in half.
	const tip = s > 0 ? [0.082, 1.062, 0.452] : [-0.07, 1.008, 0.462];
	bar("Head", [0.045 * s, 0.955, 0.482], tip, 0.024, s > 0 ? 0.008 : 0.015, 0.016, 1.3);
	// The front leg: the shoulder blade, the arm, the thin forearm, the wrist and the paw.
	bar(side + "Shoulder", by(j("Shoulder"), 0.012, 0.02, -0.01), by(j("UpperArm"), 0, 0, -0.012), 0.045, 0.043, 0.05, 0.8);
	bar(side + "UpperArm", by(j("UpperArm"), 0, 0, -0.012), j("LowerArm"), 0.045, 0.04, 0.045, 0.85);
	bar(side + "LowerArm", by(j("LowerArm"), 0, 0.012, -0.022), j("LowerArm"), 0.023, 0.034, 0.02);
	bar(side + "LowerArm", j("LowerArm"), by(j("Hand"), 0, 0.07, -0.003), 0.036, 0.02, 0.02);
	bar(side + "LowerArm", by(j("Hand"), 0, 0.07, -0.003), j("Hand"), 0.02, 0.024, 0.015);
	bar(side + "Hand", j("Hand"), j("Fingers"), 0.024, 0.023, 0.012);
	egg(side + "Fingers", by(j("Fingers"), 0, -0.018, 0.028), [0.034, 0.026, 0.048], 0.02);
	// The back leg: the big thigh, the thin shin, the heel in the air and the paw.
	bar(side + "UpperLeg", by(j("UpperLeg"), 0.008, 0, 0), j("LowerLeg"), 0.078, 0.046, 0.04, 0.72);
	bar(side + "UpperLeg", by(j("UpperLeg"), 0.006, -0.06, -0.05), by(j("LowerLeg"), 0, 0, -0.08), 0.056, 0.035, 0.04, 0.72);
	bar(side + "LowerLeg", j("LowerLeg"), j("Foot"), 0.043, 0.02, 0.025, 0.9);
	egg(side + "Foot", by(j("Foot"), 0, 0.008, -0.012), [0.02, 0.026, 0.024], 0.012);
	bar(side + "Foot", j("Foot"), j("Toes"), 0.021, 0.021, 0.012);
	egg(side + "Toes", by(j("Toes"), 0, -0.018, 0.03), [0.033, 0.026, 0.048], 0.02);
	for (const [paw, base] of [["Fingers", j("Fingers")], ["Toes", j("Toes")]])
		for (const toe of [-0.02, 0.0, 0.02])
			egg(side + paw, [base[0] + toe, 0.024, base[2] + 0.066 - Math.abs(toe) * 0.5], [0.0125, 0.021, 0.024], 0.006);
}

function shape(p) {
	let d = 1e9;
	for (const { f, k } of lumps) {
		const e = f(p);
		const h = Math.max(k - Math.abs(d - e), 0) / k;
		d = Math.min(d, e) - (h * h * k) / 4;
	}
	return Math.max(d, 0.002 - p[1]);
}

const normalOf = (p, e = 0.004) => {
	const n = [0, 1, 2].map((i) => {
		const a = p.slice();
		const b = p.slice();
		a[i] += e;
		b[i] -= e;
		return shape(a) - shape(b);
	});
	const l = Math.hypot(...n) || 1;
	return n.map((v) => v / l);
};

// Brings a point to the skin.
function settle(p, passes = 3) {
	for (let pass = 0; pass < passes; pass++) {
		const m = normalOf(p);
		const d = shape(p);
		for (let a = 0; a < 3; a++) p[a] -= m[a] * d * 0.8;
	}
	return p;
}
const EYE = settle([0.05, 0.932, 0.59], 8); // the left one; the right one mirrors it

// ---------------------------------------------------------------- the skin: surface nets

function steps(from, to, size) {
	const out = [from];
	while (out[out.length - 1] < to) out.push(out[out.length - 1] + size(out[out.length - 1]));
	return out;
}
const halfX = steps(0.007, 0.21, (x) => (x < 0.09 ? 0.0135 : 0.018));
const GX = [...halfX.map((x) => -x).reverse(), ...halfX];
const GY = steps(-0.02, 1.1, (y) => (y < 0.07 ? 0.0135 : y < 0.76 ? 0.024 : 0.0135));
const GZ = steps(-0.72, 0.8, (z) => (z < 0.42 ? 0.0205 : 0.0135));

const verts = [];
const tris = [];
{
	const [nx, ny, nz] = [GX.length, GY.length, GZ.length];
	const id = (i, j, k) => i + nx * (j + ny * k);
	const val = new Float64Array(nx * ny * nz);
	for (let k = 0; k < nz; k++)
		for (let j = 0; j < ny; j++)
			for (let i = 0; i < nx; i++) val[id(i, j, k)] = shape([GX[i], GY[j], GZ[k]]);
	const cell = new Int32Array(nx * ny * nz).fill(-1);
	for (let k = 0; k < nz - 1; k++)
		for (let j = 0; j < ny - 1; j++)
			for (let i = 0; i < nx - 1; i++) {
				const sum = [0, 0, 0];
				let n = 0;
				const corner = (c) => [i + (c & 1), j + ((c >> 1) & 1), k + ((c >> 2) & 1)];
				for (let a = 0; a < 8; a++)
					for (const bit of [1, 2, 4]) {
						const b = a | bit;
						if (b === a) continue;
						const [pa, pb] = [corner(a), corner(b)];
						const [va, vb] = [val[id(...pa)], val[id(...pb)]];
						if (va < 0 === vb < 0) continue;
						const t = va / (va - vb);
						sum[0] += mix(GX[pa[0]], GX[pb[0]], t);
						sum[1] += mix(GY[pa[1]], GY[pb[1]], t);
						sum[2] += mix(GZ[pa[2]], GZ[pb[2]], t);
						n++;
					}
				if (!n) continue;
				cell[id(i, j, k)] = verts.length;
				verts.push(settle(sum.map((v) => v / n)));
			}
	const quad = (a, b, c, d, flip) => {
		if ([a, b, c, d].includes(-1)) return;
		const q = flip ? [a, d, c, b] : [a, b, c, d];
		const far = (m, n) => Math.hypot(...verts[m].map((v, i) => v - verts[n][i]));
		if (far(q[0], q[2]) < far(q[1], q[3])) tris.push([q[0], q[1], q[2]], [q[0], q[2], q[3]]);
		else tris.push([q[1], q[2], q[3]], [q[1], q[3], q[0]]);
	};
	for (let k = 1; k < nz - 1; k++)
		for (let j = 1; j < ny - 1; j++)
			for (let i = 1; i < nx - 1; i++) {
				const v = val[id(i, j, k)] < 0;
				if (v !== val[id(i + 1, j, k)] < 0)
					quad(cell[id(i, j - 1, k - 1)], cell[id(i, j, k - 1)], cell[id(i, j, k)], cell[id(i, j - 1, k)], !v);
				if (v !== val[id(i, j + 1, k)] < 0)
					quad(cell[id(i - 1, j, k - 1)], cell[id(i - 1, j, k)], cell[id(i, j, k)], cell[id(i, j, k - 1)], !v);
				if (v !== val[id(i, j, k + 1)] < 0)
					quad(cell[id(i - 1, j - 1, k)], cell[id(i, j - 1, k)], cell[id(i, j, k)], cell[id(i - 1, j, k)], !v);
			}
}

// Up to ten dogs come together, so the skin loses the triangles that change its shape the least:
// each pass joins the two ends of the cheapest edges, until only BODY_TRIANGLES are left. The head,
// seen from up close, keeps more of them.
const BODY_TRIANGLES = 4400;
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const minus = (a, b) => a.map((v, i) => v - b[i]);
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
while (tris.length > BODY_TRIANGLES) {
	const around = verts.map(() => []); // the triangles of each corner
	tris.forEach((t, i) => t.forEach((v) => around[v].push(i)));
	const planes = tris.map(([a, b, c]) => {
		const n = cross(minus(verts[b], verts[a]), minus(verts[c], verts[a]));
		const l = Math.hypot(...n) || 1e-12;
		const unit = n.map((v) => v / l);
		return { unit, off: -dot(unit, verts[a]), area: l };
	});
	const cost = (v, p) =>
		around[v].reduce((s, i) => s + planes[i].area * (dot(planes[i].unit, p) + planes[i].off) ** 2, 0);
	const edges = [];
	for (const t of tris)
		for (let e = 0; e < 3; e++) {
			const [a, b] = [t[e], t[(e + 1) % 3]];
			if (a > b) continue;
			const p = settle(verts[a].map((v, i) => (v + verts[b][i]) / 2), 2);
			const long = dot(minus(verts[a], verts[b]), minus(verts[a], verts[b]));
			const care = p[2] > 0.44 && p[1] > 0.76 ? 5 : p[1] < 0.07 ? 2 : 1;
			edges.push({ a, b, p, price: (cost(a, p) + cost(b, p) + long * long * 0.002) * care });
		}
	edges.sort((x, y) => x.price - y.price);
	const busy = new Set();
	const gone = new Set();
	let left = Math.min(tris.length - BODY_TRIANGLES, Math.ceil(tris.length * 0.12));
	for (const { a, b, p } of edges) {
		if (left <= 0) break;
		const ring = (v) => new Set(around[v].flatMap((i) => tris[i]));
		const [ra, rb] = [ring(a), ring(b)];
		if ([...ra, ...rb].some((v) => busy.has(v))) continue;
		if ([...ra].filter((v) => rb.has(v)).length !== 4) continue; // the two ends and two others
		const both = new Set([...around[a], ...around[b]]);
		const kept = [...both].filter((i) => !(tris[i].includes(a) && tris[i].includes(b)));
		const turns = kept.some((i) => {
			const [x, y, z] = tris[i].map((v) => (v === a || v === b ? p : verts[v]));
			const n = cross(minus(y, x), minus(z, x));
			return dot(n, planes[i].unit) < 0.5 * Math.hypot(...n) || Math.hypot(...n) < 1e-7;
		});
		if (turns) continue;
		verts[a] = p;
		for (const i of both) {
			if (!kept.includes(i)) gone.add(i);
			else tris[i] = tris[i].map((v) => (v === b ? a : v));
		}
		for (const v of [...ra, ...rb]) busy.add(v);
		left -= 2;
	}
	if (!gone.size) break;
	const rest = tris.filter((_, i) => !gone.has(i));
	tris.length = 0;
	for (const t of rest) tris.push(t);
}
{
	const used = [...new Set(tris.flat())];
	const place = new Map(used.map((v, i) => [v, i]));
	const rest = used.map((v) => verts[v]);
	verts.length = 0;
	verts.push(...rest);
	for (const t of tris) t.forEach((v, i) => (t[i] = place.get(v)));
}
const bodyVerts = verts.length;
const normals = verts.map((p) => normalOf(p, 0.007));

// Each piece of the skin goes with the lumps it is made of.
function weightsOf(p) {
	const all = {};
	for (const { bone, f } of lumps) all[bone] = Math.max(all[bone] ?? 0, Math.exp(-Math.max(f(p), -0.02) / 0.012));
	const best = Object.entries(all).sort((a, b) => b[1] - a[1]).slice(0, 4);
	const sum = best.reduce((s, b) => s + b[1], 0);
	return best.map(([bone, w]) => [NAMES.indexOf(bone), w / sum]);
}
const weights = verts.map(weightsOf);
const paint = verts.map(() => "fur");

// The teeth and the claws: small cones of their own.
function spike(bone, base, tip, radius, kind, sides = 5) {
	const d = tip.map((v, i) => v - base[i]);
	const l = Math.hypot(...d);
	const up = d.map((v) => v / l);
	const side = Math.abs(up[1]) < 0.9 ? [0, 1, 0] : [1, 0, 0];
	let u = cross(up, side);
	const ul = Math.hypot(...u);
	u = u.map((v) => v / ul);
	const w = cross(up, u);
	const first = verts.length;
	const add = (p, n) => {
		verts.push(p);
		normals.push(n);
		weights.push([[NAMES.indexOf(bone), 1]]);
		paint.push(kind);
	};
	for (let i = 0; i < sides; i++) {
		const a = (i / sides) * Math.PI * 2;
		const n = u.map((v, c) => v * Math.cos(a) + w[c] * Math.sin(a));
		add(base.map((v, c) => v + n[c] * radius), n);
	}
	add(tip, up);
	for (let i = 0; i < sides; i++) tris.push([first + i, first + ((i + 1) % sides), first + sides]);
}
for (const s of [1, -1]) {
	spike("Head", [0.02 * s, 0.868, 0.715], [0.021 * s, 0.83, 0.722], 0.0068, "tooth");
	spike("Jaw", [0.016 * s, 0.792, 0.66], [0.019 * s, 0.832, 0.678], 0.006, "tooth");
	for (const [i, z] of [0.735, 0.69, 0.668, 0.646, 0.624].entries()) {
		const x = i ? 0.0245 : 0.008;
		spike("Head", [x * s, 0.866, z], [x * s, i ? 0.846 : 0.853, z + 0.002], 0.0052, "tooth", 4);
	}
	for (const t of [0.35, 0.52, 0.68, 0.84]) {
		const p = [mix(0.034, 0.02, t) * s, mix(0.873, 0.803, t), mix(0.525, 0.66, t)];
		spike("Jaw", p, [p[0], p[1] + 0.017, p[2] + 0.007], 0.005, "tooth", 4);
	}
	const side = s > 0 ? "Left" : "Right";
	for (const paw of ["Fingers", "Toes"])
		for (const toe of [-0.02, 0, 0.02]) {
			const [x, , z] = at(side + paw);
			const front = z + 0.083 - Math.abs(toe) * 0.5;
			spike(side + paw, [x + toe, 0.024, front], [x + toe, 0.006, front + 0.026], 0.0065, "claw", 4);
		}
}

// ---------------------------------------------------------------- the picture

const hash = (x, y, z) => {
	let h = (x * 374761393 + y * 668265263 + z * 2147483647) | 0;
	h = Math.imul(h ^ (h >>> 13), 1274126177);
	return ((h ^ (h >>> 16)) >>> 0) / 4294967295;
};
function noise(x, y, z) {
	const [i, j, k] = [Math.floor(x), Math.floor(y), Math.floor(z)];
	const ease = (t) => t * t * (3 - 2 * t);
	const [u, v, w] = [ease(x - i), ease(y - j), ease(z - k)];
	const c = (a, b, d) => hash(i + a, j + b, k + d);
	return mix(
		mix(mix(c(0, 0, 0), c(1, 0, 0), u), mix(c(0, 1, 0), c(1, 1, 0), u), v),
		mix(mix(c(0, 0, 1), c(1, 0, 1), u), mix(c(0, 1, 1), c(1, 1, 1), u), v),
		w,
	);
}
const cloud = (p, s, o = 0) =>
	noise(p[0] * s + o, p[1] * s, p[2] * s) * 0.6 + noise(p[0] * s * 2.3 + o, p[1] * s * 2.3, p[2] * s * 2.3) * 0.4;
const blend = (a, b, t) => a.map((v, i) => mix(v, b[i], t));

const TOOTH = [0.62, 0.54, 0.38];
const CLAW = [0.07, 0.06, 0.055];
const DARK = [0.02, 0.018, 0.018];
const BROWN = [0.066, 0.049, 0.037];
const SKIN = [0.2, 0.145, 0.13];
const MOUTH = [0.2, 0.055, 0.055];

// The way the hair lies: back along the trunk and the head, and down on the legs.
function hairWay(p) {
	const leg = smooth(0.56, 0.44, p[1]);
	const v = [0, mix(-0.35, -1, leg), mix(-1, -0.15, leg)];
	const l = Math.hypot(...v);
	return v.map((c) => c / l);
}

// The color of the skin at p, looking to n, as it is seen from up close, with its own shadows.
function color(p, n, kind) {
	if (kind === "tooth") return blend(TOOTH, [0.3, 0.2, 0.1], cloud(p, 160) * 0.6);
	if (kind === "claw") return CLAW;
	const way = hairWay(p);
	const along = p[0] * way[0] + p[1] * way[1] + p[2] * way[2];
	const q = p.map((v, i) => v - way[i] * along * 0.86);
	const strand = noise(q[0] * 330, q[1] * 330, q[2] * 330) * 0.6 + noise(q[0] * 700, q[1] * 700, q[2] * 700) * 0.4;
	const tuft = noise(q[0] * 90 + 7, q[1] * 90, q[2] * 90);
	const back = smooth(0.62, 0.8, p[1]);
	const mark = cloud(p, 9);
	let c = blend(BROWN, DARK, clamp(back * 0.75 + mark * 0.75 - 0.15));
	c = c.map((v) => v * (0.15 + 1.15 * strand + 0.65 * tuft));
	// The bald patches: on the ribs, the haunches, the elbows and the snout.
	const head = smooth(0.42, 0.5, p[2]) * smooth(0.74, 0.8, p[1]);
	const ribs = smooth(-0.14, -0.04, p[2]) * smooth(0.27, 0.18, p[2]) * smooth(0.5, 0.55, p[1]) * smooth(0.76, 0.7, p[1]);
	const onSide = smooth(0.45, 0.8, Math.abs(n[0]));
	let bald = cloud(p, 13, 31) + 0.17 * ribs * onSide - 0.1 * back + 0.09 * head;
	bald = smooth(0.62, 0.72, bald + (strand - 0.5) * 0.2);
	const raw = SKIN.map((v, i) => v * (0.72 + 0.5 * cloud(p, 60, 3)) * (1 - (i ? 0.1 : 0) * cloud(p, 25)));
	c = blend(c, raw, bald * 0.85);
	// The ribs, seen under the skin, and the bones of the back.
	const rib = Math.sin((p[2] + (0.72 - p[1]) * 0.35 + 0.012 * cloud(p, 14, 5)) * 150);
	c = c.map((v) => v * (1 + (0.4 * rib - 0.15) * ribs * onSide));
	const spine = smooth(0.03, 0.005, Math.abs(p[0])) * smooth(0.74, 0.77, p[1]) * smooth(0.3, 0.2, p[2]);
	c = c.map((v) => v * (1 + 0.5 * spine * Math.sin(p[2] * 150)));
	// The snout, the nose, the mouth and the sockets.
	const snout = smooth(0.58, 0.66, p[2]) * smooth(0.76, 0.78, p[1]);
	c = blend(c, SKIN.map((v) => v * (0.25 + 0.35 * cloud(p, 45, 9))), snout * 0.55);
	// The skin of the snout in folds, as it shows its teeth.
	const fold = smooth(0.59, 0.62, p[2]) * smooth(0.69, 0.64, p[2]) * smooth(0.875, 0.89, p[1]) * cloud(p, 40, 2);
	c = c.map((v) => v * (1 + 0.55 * fold * Math.sin((p[2] - 0.5 * p[1] + 0.03 * cloud(p, 28)) * 430)));
	if (p[2] > 0.737 && p[1] > 0.885) c = [0.018, 0.016, 0.016];
	const jawLine = mix(0.866, 0.8, clamp((p[2] - 0.52) / 0.15));
	const roof = p[1] < 0.872 && p[1] > jawLine + 0.004 && n[1] < -0.45;
	const tongue = p[1] < 0.865 && p[1] > jawLine - 0.03 && n[1] > 0.35;
	if (p[2] > 0.535 && Math.abs(p[0]) < 0.03 && (roof || tongue)) c = MOUTH.map((v) => v * (0.7 + 0.6 * cloud(p, 90)));
	// The eyes lean down to the nose, and the brow covers the top of them: it looks angry.
	const lean = p[1] - EYE[1] + 0.55 * (p[2] - EYE[2]) - 0.35 * (Math.abs(p[0]) - EYE[0]);
	const eye = Math.hypot(Math.abs(p[0]) - EYE[0], lean * 1.5, p[2] - EYE[2]);
	if (eye < 0.03) c = blend([0.005, 0.004, 0.004], c, smooth(0.012, 0.03, eye));
	if (eye < 0.0115 && lean < 0.003)
		return blend([0.8, 0.52, 0.08], [0.3, 0.12, 0.02], smooth(0.004, 0.0115, eye)).map((v) => (eye < 0.003 ? 0.01 : v));
	// The inside of the ears.
	if (p[1] > 0.965 && n[2] > 0.35 && Math.abs(p[0]) > 0.045) c = blend(c, SKIN.map((v) => v * 0.55), 0.7);
	// The shade of the folds, and of what is under it.
	let shade = 1;
	for (const d of [0.02, 0.05, 0.1]) {
		const s = shape(p.map((v, i) => v + n[i] * d));
		shade -= (0.3 * Math.max(0, d - s)) / d;
	}
	shade *= mix(0.72, 1.08, smooth(-1, 0.7, n[1]));
	return c.map((v) => clamp(v * Math.max(shade, 0.18)));
}

// The skin cut in pieces, each one seen from the side it faces the most, side by side.
const SIZE = 1024;
const PAD = 3;
const face = tris.map((t) => {
	const [a, b, c] = t.map((i) => verts[i]);
	const u = b.map((v, i) => v - a[i]);
	const w = c.map((v, i) => v - a[i]);
	return [u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]];
});
let axis = face.map((n, i) => {
	if (paint[tris[i][0]] !== "fur") return 6;
	const big = [0, 1, 2].reduce((m, a) => (Math.abs(n[a]) > Math.abs(n[m]) ? a : m), 0);
	return big * 2 + (n[big] < 0 ? 1 : 0);
});
const byEdge = new Map();
tris.forEach((t, i) => {
	for (let e = 0; e < 3; e++) {
		const key = [t[e], t[(e + 1) % 3]].sort((a, b) => a - b).join();
		byEdge.set(key, [...(byEdge.get(key) ?? []), i]);
	}
});
const near = tris.map(() => []);
for (const list of byEdge.values())
	for (const a of list) for (const b of list) if (a !== b) near[a].push(b);
for (let pass = 0; pass < 6; pass++)
	axis = axis.map((own, i) => {
		const count = {};
		for (const o of near[i]) count[axis[o]] = (count[axis[o]] ?? 0) + 1;
		const [top, n] = Object.entries(count).sort((a, b) => b[1] - a[1])[0] ?? [own, 0];
		const l = Math.hypot(...face[i]) || 1;
		const seen = top < 6 ? (face[i][top >> 1] / l) * (top & 1 ? -1 : 1) : 0;
		return n >= 2 && seen > 0.25 ? Number(top) : own;
	});
const pieces = [];
{
	const seen = new Set();
	tris.forEach((_, start) => {
		if (seen.has(start)) return;
		const list = [start];
		seen.add(start);
		for (let i = 0; i < list.length; i++)
			for (const o of near[list[i]])
				if (!seen.has(o) && axis[o] === axis[start]) {
					seen.add(o);
					list.push(o);
				}
		pieces.push({ list, axis: axis[start] });
	});
}
const flatten = (p, a) => (a >> 1 === 0 || a === 6 ? [p[2], p[1]] : a >> 1 === 1 ? [p[0], p[2]] : [p[0], p[1]]);
for (const piece of pieces) {
	const all = piece.list.flatMap((t) => tris[t].map((v) => flatten(verts[v], piece.axis)));
	piece.min = [0, 1].map((c) => Math.min(...all.map((p) => p[c])));
	// The head has twice the picture of the rest, for its size.
	const isHead = piece.list.every((t) => tris[t].every((v) => verts[v][2] > 0.36 && verts[v][1] > 0.7));
	piece.zoom = isHead ? 2 : 1;
	piece.size = [0, 1].map((c) => (Math.max(...all.map((p) => p[c])) - piece.min[c]) * piece.zoom);
}
pieces.sort((a, b) => b.size[1] - a.size[1]);
function place(scale) {
	let [x, y, row] = [0, 0, 0];
	for (const piece of pieces) {
		const [w, h] = piece.size.map((s) => Math.ceil(s * scale) + PAD * 2);
		if (x + w > SIZE) [x, y, row] = [0, y + row, 0];
		piece.at = [x + PAD, y + PAD];
		x += w;
		row = Math.max(row, h);
	}
	return y + row <= SIZE;
}
let scale = 2000;
while (!place(scale)) scale *= 0.985;

const out = { p: [], n: [], uv: [], j: [], w: [], i: [] };
const image = new Float32Array(SIZE * SIZE * 3).fill(-1);
for (const piece of pieces) {
	const made = new Map();
	for (const t of piece.list) {
		const ids = tris[t].map((v) => {
			if (!made.has(v)) {
				const flat = flatten(verts[v], piece.axis);
				made.set(v, out.p.length);
				out.p.push(verts[v]);
				out.n.push(normals[v]);
				out.uv.push(flat.map((c, i) => ((c - piece.min[i]) * piece.zoom * scale + piece.at[i]) / SIZE));
				const four = [0, 1, 2, 3].map((i) => weights[v][i] ?? [0, 0]);
				out.j.push(four.map((f) => f[0]));
				out.w.push(four.map((f) => f[1]));
			}
			return made.get(v);
		});
		out.i.push(...ids);
		const uv = ids.map((i) => out.uv[i].map((c) => c * SIZE));
		const [a, b, c] = uv;
		const area = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]);
		if (Math.abs(area) < 1e-9) continue;
		const lo = [0, 1].map((k) => Math.max(0, Math.floor(Math.min(a[k], b[k], c[k])) - 1));
		const hi = [0, 1].map((k) => Math.min(SIZE - 1, Math.ceil(Math.max(a[k], b[k], c[k])) + 1));
		for (let y = lo[1]; y <= hi[1]; y++)
			for (let x = lo[0]; x <= hi[0]; x++) {
				const [px, py] = [x + 0.5, y + 0.5];
				const u = ((px - a[0]) * (c[1] - a[1]) - (py - a[1]) * (c[0] - a[0])) / area;
				const v = ((b[0] - a[0]) * (py - a[1]) - (b[1] - a[1]) * (px - a[0])) / area;
				const inside = u >= -0.001 && v >= -0.001 && u + v <= 1.001;
				const o = (y * SIZE + x) * 3;
				if (!inside && (image[o] >= 0 || u < -0.6 || v < -0.6 || u + v > 1.6)) continue;
				const m = [1 - u - v, u, v];
				const p = [0, 1, 2].map((k) => ids.reduce((s, id, i) => s + out.p[id][k] * m[i], 0));
				const n = [0, 1, 2].map((k) => ids.reduce((s, id, i) => s + out.n[id][k] * m[i], 0));
				const l = Math.hypot(...n) || 1;
				image.set(color(p, n.map((k) => k / l), paint[tris[t][0]]), o);
			}
	}
}
function png() {
	const raw = Buffer.alloc((SIZE * 3 + 1) * SIZE);
	const curve = (v) => (v <= 0.0031308 ? v * 12.92 : 1.055 * v ** (1 / 2.4) - 0.055);
	for (let y = 0; y < SIZE; y++)
		for (let x = 0; x < SIZE * 3; x++) {
			const v = image[y * SIZE * 3 + x];
			raw[y * (SIZE * 3 + 1) + 1 + x] = Math.round(255 * curve(v < 0 ? 0.06 : v));
		}
	const table = [...Array(256).keys()].map((n) => {
		for (let k = 0; k < 8; k++) n = n & 1 ? 0xedb88320 ^ (n >>> 1) : n >>> 1;
		return n >>> 0;
	});
	const chunk = (type, data) => {
		const body = Buffer.concat([Buffer.from(type), data]);
		let c = 0xffffffff;
		for (const b of body) c = table[(c ^ b) & 255] ^ (c >>> 8);
		const [len, sum] = [Buffer.alloc(4), Buffer.alloc(4)];
		len.writeUInt32BE(data.length);
		sum.writeUInt32BE((c ^ 0xffffffff) >>> 0);
		return Buffer.concat([len, body, sum]);
	};
	const head = Buffer.alloc(13);
	head.writeUInt32BE(SIZE, 0);
	head.writeUInt32BE(SIZE, 4);
	head.set([8, 2, 0, 0, 0], 8);
	const start = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);
	return Buffer.concat([start, chunk("IHDR", head), chunk("IDAT", deflateSync(raw)), chunk("IEND", Buffer.alloc(0))]);
}

// ---------------------------------------------------------------- the clips

// A pose says how many degrees each bone turns around X (more brings a leg back, and the head
// down), or [x, y, z]; "up" and "ahead" move the whole body, in m.
const wave = (t, at = 0) => Math.cos((t - at) * Math.PI * 2);

// One leg of a step: it goes back on the floor, and comes ahead folded. t from 0 (all ahead) to 1.
function frontLeg(side, t, swing, fold, base = 0) {
	const s = wave(t);
	const lift = Math.max(0, -Math.sin(t * Math.PI * 2)) ** 1.3;
	return {
		[side + "Shoulder"]: base - swing * 0.35 * s,
		[side + "UpperArm"]: -swing * 0.75 * s - fold * 0.1 * lift,
		[side + "LowerArm"]: swing * 0.1 * s - fold * 0.75 * lift,
		[side + "Hand"]: fold * 1.15 * lift + swing * 0.15 * Math.max(0, -s),
		[side + "Fingers"]: fold * 0.5 * lift + swing * 0.35 * Math.max(0, s),
	};
}
function backLeg(side, t, swing, fold, base = 0) {
	const s = wave(t);
	const lift = Math.max(0, -Math.sin(t * Math.PI * 2)) ** 1.3;
	return {
		[side + "UpperLeg"]: base - swing * s - fold * 0.3 * lift,
		[side + "LowerLeg"]: fold * 0.75 * lift - swing * 0.35 * Math.max(0, -s) + swing * 0.2 * Math.max(0, s),
		[side + "Foot"]: -fold * 0.7 * lift + swing * 0.45 * Math.max(0, -s) - swing * 0.1 * Math.max(0, s),
		[side + "Toes"]: fold * 0.55 * lift + swing * 0.5 * Math.max(0, -s) - swing * 0.2 * Math.max(0, s),
	};
}

const CLIPS = {
	Zombie_idle: [2.0, (t) => {
		const breath = wave(t);
		const twitch = Math.max(0, Math.sin(t * Math.PI * 2 - 1)) ** 8;
		return {
			Spine: 0.5 * breath,
			Chest: 0.5 * breath,
			Neck: [22 + 3 * breath, 6 * wave(t, 0.3), 0],
			Head: [-6 - 2 * breath, 8 * wave(t, 0.35), 9 * twitch],
			Jaw: -4 + 4 * breath,
			Tail1: [6, 5 * wave(t, 0.2), 0],
			Tail2: [4, 6 * wave(t, 0.1), 0],
			LeftShoulder: -4,
			LeftUpperArm: 4,
			up: -0.006 + 0.004 * breath,
		};
	}],
	Walking: [0.7, (t) => ({
		...frontLeg("Left", t, 24, 42),
		...frontLeg("Right", t + 0.5, 24, 42),
		...backLeg("Right", t + 0.03, 24, 42),
		...backLeg("Left", t + 0.53, 24, 42),
		Spine: [0, 4 * wave(t), 0],
		Neck: 20 + 3 * wave(t * 2, 0.1),
		Head: -8,
		Jaw: 2 * wave(t * 2),
		Tail1: [-8, 8 * wave(t), 0],
		Tail2: [-4, 8 * wave(t, 0.15), 0],
		up: -0.02 + 0.012 * wave(t * 2, 0.35),
	})],
	Running: [0.42, (t) => {
		const reach = wave(t, 0.03); // 1 stretched, with the front legs ahead and the back ones behind
		return {
			...frontLeg("Left", t, 46, 62),
			...frontLeg("Right", t - 0.09, 46, 62),
			...backLeg("Left", t + 0.47, 44, 62),
			...backLeg("Right", t + 0.4, 44, 62),
			// The back bends and stretches, and the chest stays at about the same height.
			Hips: 1 + 9 * reach,
			Spine: 3 - 13 * reach,
			Chest: 1 - 6 * reach,
			UpperChest: -2 + 5 * reach,
			Neck: 24 + 5 * reach,
			Head: -14 - 4 * reach,
			Jaw: 5 * wave(t, 0.2),
			Tail1: [-46 + 14 * wave(t, 0.25), 0, 0],
			Tail2: [-14 + 16 * wave(t, 0.4), 0, 0],
			Tail3: [-10 + 14 * wave(t, 0.55), 0, 0],
			up: -0.035 + 0.045 * wave(t * 2, 0.12),
			ahead: 0.02 * reach,
		};
	}],
	Zombie_attack: [1.0, (t) => {
		// It pulls back, rises on its back legs up to the chest of the player, where she sees it,
		// bites, and shakes what it got.
		const pull = smooth(0, 0.06, t) * smooth(0.16, 0.08, t);
		const lunge = smooth(0.06, 0.17, t) * smooth(0.62, 0.36, t);
		const open = smooth(0.02, 0.1, t) * smooth(0.21, 0.17, t);
		const closed = smooth(0.17, 0.21, t) * smooth(0.75, 0.5, t);
		const shake = Math.sin(t * 62) * smooth(0.2, 0.25, t) * smooth(0.6, 0.45, t);
		return {
			Hips: 4 * pull - 34 * lunge,
			Spine: 3 * pull - 12 * lunge,
			Chest: -8 * lunge,
			Neck: [20 + 12 * pull + 14 * lunge, 12 * shake, 0],
			Head: [-8 - 12 * pull + 26 * lunge, 16 * shake, 10 * shake],
			Jaw: 16 * open - 22 * closed,
			LeftShoulder: 6 * pull - 14 * lunge,
			RightShoulder: 4 * pull - 2 * lunge,
			LeftUpperArm: -26 * lunge,
			LeftLowerArm: -14 * lunge,
			LeftHand: 34 * lunge,
			RightUpperArm: -10 * lunge,
			RightLowerArm: -34 * lunge,
			RightHand: 52 * lunge,
			LeftUpperLeg: -5 * pull + 52 * lunge,
			LeftLowerLeg: 6 * pull - 20 * lunge,
			LeftFoot: -3 * pull + 10 * lunge,
			RightUpperLeg: -5 * pull + 40 * lunge,
			RightLowerLeg: 6 * pull - 8 * lunge,
			RightFoot: -3 * pull + 4 * lunge,
			Tail1: 14 * lunge,
			up: 0,
			ahead: -0.05 * pull + 0.14 * lunge,
		};
	}],
};
CLIPS.Zombie_walking = CLIPS.Walking;

function turnOf(degrees) {
	const [x, y, z] = (Array.isArray(degrees) ? degrees : [degrees ?? 0, 0, 0]).map((d) => (d * Math.PI) / 360);
	const [cx, sx, cy, sy, cz, sz] = [Math.cos(x), Math.sin(x), Math.cos(y), Math.sin(y), Math.cos(z), Math.sin(z)];
	return [
		sx * cy * cz + cx * sy * sz,
		cx * sy * cz - sx * cy * sz,
		cx * cy * sz - sx * sy * cz,
		cx * cy * cz + sx * sy * sz,
	];
}

// How high the lowest paw is in a pose, in m: 0 is on the floor.
function lowest(pose) {
	const placed = {}; // each bone: where it is, and how it is turned
	const turn = (q, v) => {
		const t = cross(q, v).map((c) => c * 2);
		return v.map((c, i) => c + q[3] * t[i] + cross(q, t)[i]);
	};
	const times = (a, b) => {
		const v = cross(a, b).map((c, i) => c + a[3] * b[i] + b[3] * a[i]);
		return [...v, a[3] * b[3] - dot(a, b)];
	};
	let low = Infinity;
	for (const name of NAMES) {
		const parent = BONES[name][0];
		const own = turnOf(pose[name]);
		if (!parent) {
			const [x, y, z] = at(name);
			placed[name] = [[x, y + (pose.up ?? 0), z + (pose.ahead ?? 0)], own];
			continue;
		}
		const [p, q] = placed[parent];
		const place = turn(q, minus(at(name), at(parent))).map((v, i) => v + p[i]);
		const whole = times(q, own);
		placed[name] = [place, whole];
		if (!/Fingers|Toes/.test(name)) continue;
		for (const z of [-0.015, 0.03, 0.075]) low = Math.min(low, place[1] + turn(whole, [0, -0.048, z])[1]);
	}
	return low;
}

// ---------------------------------------------------------------- the file

const parts = [];
const gltf = {
	asset: { version: "2.0", generator: "build_hound.mjs" },
	scene: 0,
	scenes: [{ nodes: [0] }],
	nodes: [],
	meshes: [],
	skins: [],
	animations: [],
	accessors: [],
	bufferViews: [],
	materials: [{ name: "Fur", pbrMetallicRoughness: { baseColorTexture: { index: 0 }, metallicFactor: 0, roughnessFactor: 0.85 } }],
	textures: [{ source: 0, sampler: 0 }],
	samplers: [{ magFilter: 9729, minFilter: 9987 }],
	images: [{ name: "Image_0", mimeType: "image/png" }],
	buffers: [{}],
};
let length = 0;
function view(data) {
	const pad = (4 - (data.length % 4)) % 4;
	parts.push(data, Buffer.alloc(pad));
	gltf.bufferViews.push({ buffer: 0, byteOffset: length, byteLength: data.length });
	length += data.length + pad;
	return gltf.bufferViews.length - 1;
}
function numbers(list, type, Kind, bounds = false) {
	const wide = { SCALAR: 1, VEC2: 2, VEC3: 3, VEC4: 4, MAT4: 16 }[type];
	const flat = list.flat();
	const made = {
		bufferView: view(Buffer.from(new Kind(flat).buffer)),
		componentType: { Float32Array: 5126, Uint16Array: 5123, Uint8Array: 5121 }[Kind.name],
		count: flat.length / wide,
		type,
	};
	if (bounds) {
		const rows = Array.from({ length: made.count }, (_, i) => flat.slice(i * wide, i * wide + wide));
		made.min = rows[0].map((_, c) => rows.reduce((m, r) => Math.min(m, r[c]), Infinity));
		made.max = rows[0].map((_, c) => rows.reduce((m, r) => Math.max(m, r[c]), -Infinity));
	}
	gltf.accessors.push(made);
	return gltf.accessors.length - 1;
}

const FIRST = 1; // the armature, and then the bones
gltf.nodes.push({ name: "Armature", children: [FIRST, FIRST + NAMES.length] });
for (const name of NAMES) {
	const [parent, ...p] = BONES[name];
	const from = parent ? at(parent) : [0, 0, 0];
	const node = { name, translation: p.map((v, i) => v - from[i]) };
	const children = NAMES.flatMap((other, i) => (BONES[other][0] === name ? [FIRST + i] : []));
	if (children.length) node.children = children;
	gltf.nodes.push(node);
}
gltf.nodes.push({ name: "body", mesh: 0, skin: 0 });
gltf.meshes.push({
	name: "body",
	primitives: [{
		attributes: {
			POSITION: numbers(out.p, "VEC3", Float32Array, true),
			NORMAL: numbers(out.n, "VEC3", Float32Array),
			TEXCOORD_0: numbers(out.uv, "VEC2", Float32Array),
			JOINTS_0: numbers(out.j, "VEC4", Uint8Array),
			WEIGHTS_0: numbers(out.w, "VEC4", Float32Array),
		},
		indices: numbers(out.i, "SCALAR", Uint16Array),
		material: 0,
	}],
});
gltf.skins.push({
	joints: NAMES.map((_, i) => FIRST + i),
	skeleton: FIRST,
	inverseBindMatrices: numbers(NAMES.map((n) => [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, ...at(n).map((v) => -v), 1]), "MAT4", Float32Array),
});
for (const [name, [seconds, pose]] of Object.entries(CLIPS)) {
	const frames = Math.round(seconds * 30);
	const poses = Array.from({ length: frames + 1 }, (_, i) => pose(i / frames));
	// No paw goes into the floor, and only the run takes all of them off it.
	const lows = poses.map(lowest);
	poses.forEach((p, i) => {
		if (lows[i] < 0 || name !== "Running") p.up = (p.up ?? 0) - lows[i];
	});
	console.log(`${name}: the lowest paw was from ${Math.min(...lows).toFixed(3)} to ${Math.max(...lows).toFixed(3)} m`);
	const input = numbers(poses.map((_, i) => (seconds * i) / frames), "SCALAR", Float32Array, true);
	const clip = { name, channels: [], samplers: [] };
	const add = (node, path, list, type) => {
		clip.channels.push({ sampler: clip.samplers.length, target: { node, path } });
		clip.samplers.push({ input, output: numbers(list, type, Float32Array), interpolation: "LINEAR" });
	};
	const [hx, hy, hz] = at("Hips");
	add(FIRST, "translation", poses.map((p) => [hx, hy + (p.up ?? 0), hz + (p.ahead ?? 0)]), "VEC3");
	NAMES.forEach((bone, i) => add(FIRST + i, "rotation", poses.map((p) => turnOf(p[bone])), "VEC4"));
	gltf.animations.push(clip);
}
gltf.images[0].bufferView = view(png());
gltf.buffers[0].byteLength = length;

let json = Buffer.from(JSON.stringify(gltf));
json = Buffer.concat([json, Buffer.alloc((4 - (json.length % 4)) % 4, " ")]);
const words = (...list) => {
	const b = Buffer.alloc(list.length * 4);
	list.forEach((v, i) => b.writeUInt32LE(v, i * 4));
	return b;
};
const target = process.argv[2] ?? "hound_raw.glb";
writeFileSync(target, Buffer.concat([
	words(0x46546c67, 2, 28 + json.length + length),
	words(json.length, 0x4e4f534a), json,
	words(length, 0x004e4942), ...parts,
]));
console.log(`${target}: ${tris.length} triangles, ${out.p.length} vertices (${bodyVerts} of the body), ${pieces.length} pieces, ${Math.round(scale)} px/m, eye at ${EYE.map((v) => v.toFixed(3))}`);
