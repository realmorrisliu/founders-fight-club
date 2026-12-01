#!/usr/bin/env python3

import math
import struct
import zlib
from pathlib import Path

W = 48
H = 96
SOLE = 95

ELON = "elon_mvsk"
STEVE = "steve_jobz"


def rgb(hex_color):
	value = hex_color.lstrip("#")
	return (int(value[0:2], 16), int(value[2:4], 16), int(value[4:6], 16))


def ramp(*hexes):
	return [rgb(item) for item in hexes]


COAT = ramp("#0c0c10", "#16161e", "#3a3848", "#c8b8a4")
SHIRT = rgb("#101820")
CYAN = rgb("#00AEEF")
CYAN_DEEP = rgb("#0678a8")
ROCKET = ramp("#8a2814", "#FF6A3D", "#ffd0a4")
SKIN = ramp("#7a4636", "#c48468", "#f0c0a4", "#ffe0cc")
HAIR_ELON = ramp("#140e0c", "#3a2820", "#6a5040", "#a08068")
PANTS = ramp("#101018", "#222230", "#3a3a4c")
BOOT = ramp("#0c0c10", "#2a2824", "#6a645c")
TURTLE = ramp("#050505", "#141418", "#32323c", "#d2c8bc")
HAIR_STEVE = ramp("#5a5a60", "#b4b4b8", "#F4F4F4", "#ffffff")
JEANS = ramp("#121820", "#243044", "#3c5068")
SHOE = ramp("#b0b0b4", "#F4F4F4", "#ffffff")
LENS = rgb("#8DD7FF")
LENS_HOT = rgb("#f4fbff")
FRAME = rgb("#121216")
PUPIL = rgb("#1a1210")
INK = rgb("#120c0a")
SCLERA = rgb("#fff8f2")
MOUTH = rgb("#7a2430")
LIP = rgb("#f0b0a8")
FACE = {rgb("#8a4038"), rgb("#e0a098"), rgb("#c08078")}
# Shoe white matches Steve's hair highlights, so the guard uses the darker hair steps.
KEPT = set(SKIN) | set(ROCKET) | set(HAIR_ELON) | {HAIR_STEVE[0], HAIR_STEVE[1], FRAME, PUPIL, LENS, LENS_HOT, INK, SCLERA, MOUTH, LIP} | FACE


class Canvas:
	def __init__(self):
		self.pixels = {}

	def set(self, x, y, color):
		ix = int(round(x))
		iy = int(round(y))
		self.pixels[(ix, iy)] = color

	def paint(self, shaded):
		for point, color in shaded.items():
			self.set(point[0], point[1], color)

	def rows(self):
		raw = []
		for y in range(H):
			row = []
			for x in range(W):
				color = self.pixels.get((x, y))
				if color is None:
					row.extend((0, 0, 0, 0))
				else:
					row.extend((color[0], color[1], color[2], 255))
			raw.append(bytes(row))
		return raw


def write_png(path, width, height, rows):
	def chunk(tag, data):
		return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

	raw = b"".join(b"\x00" + row for row in rows)
	png = b"\x89PNG\r\n\x1a\n"
	png += chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0))
	png += chunk(b"IDAT", zlib.compress(raw, 9))
	png += chunk(b"IEND", b"")
	Path(path).parent.mkdir(parents=True, exist_ok=True)
	Path(path).write_bytes(png)


def scale_rows(rows, factor, background):
	height = len(rows)
	width = (len(rows[0]) if rows else 0) // 4
	out = []
	for y in range(height):
		src = rows[y]
		line = bytearray()
		for x in range(width):
			pixel = src[x * 4:(x + 1) * 4]
			if pixel[3] < 128:
				pixel = bytes(background) + b"\xff"
			line.extend(pixel * factor)
		out.extend([bytes(line)] * factor)
	return out


def polygon_mask(points):
	if len(points) < 3:
		return set()
	ys = [point[1] for point in points]
	y0 = int(math.floor(min(ys)))
	y1 = int(math.ceil(max(ys)))
	mask = set()
	for y in range(y0, y1 + 1):
		crossings = []
		for index in range(len(points)):
			x1, y1 = points[index]
			x2, y2 = points[(index + 1) % len(points)]
			if y1 == y2:
				continue
			if (y1 <= y < y2) or (y2 <= y < y1):
				t = (y - y1) / (y2 - y1)
				crossings.append(x1 + t * (x2 - x1))
		crossings.sort()
		for index in range(0, len(crossings) - 1, 2):
			left = int(round(crossings[index]))
			right = int(round(crossings[index + 1]))
			for x in range(left, right + 1):
				mask.add((x, y))
	return mask


def ellipse_mask(cx, cy, rx, ry):
	mask = set()
	if rx <= 0 or ry <= 0:
		return mask
	for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
		for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
			nx = (x + 0.5 - cx) / rx
			ny = (y + 0.5 - cy) / ry
			if nx * nx + ny * ny <= 1.0:
				mask.add((x, y))
	return mask


def capsule_mask(x0, y0, x1, y1, radius):
	mask = set()
	length = math.hypot(x1 - x0, y1 - y0)
	steps = max(1, int(length * 2))
	pad = int(radius) + 2
	for step in range(steps + 1):
		t = step / steps
		cx = x0 + (x1 - x0) * t
		cy = y0 + (y1 - y0) * t
		for y in range(int(cy) - pad, int(cy) + pad + 1):
			for x in range(int(cx) - pad, int(cx) + pad + 1):
				if _segment_distance(x + 0.5, y + 0.5, x0, y0, x1, y1) <= radius:
					mask.add((x, y))
	return mask


def _segment_distance(px, py, x0, y0, x1, y1):
	dx = x1 - x0
	dy = y1 - y0
	length_sq = dx * dx + dy * dy
	if length_sq <= 0.0001:
		return math.hypot(px - x0, py - y0)
	t = max(0.0, min(1.0, ((px - x0) * dx + (py - y0) * dy) / length_sq))
	return math.hypot(px - (x0 + dx * t), py - (y0 + dy * t))


def line_points(x0, y0, x1, y1):
	points = []
	ix0, iy0 = int(round(x0)), int(round(y0))
	ix1, iy1 = int(round(x1)), int(round(y1))
	dx = abs(ix1 - ix0)
	dy = -abs(iy1 - iy0)
	sx = 1 if ix0 < ix1 else -1
	sy = 1 if iy0 < iy1 else -1
	err = dx + dy
	while True:
		points.append((ix0, iy0))
		if ix0 == ix1 and iy0 == iy1:
			break
		e2 = 2 * err
		if e2 >= dy:
			err += dy
			ix0 += sx
		if e2 <= dx:
			err += dx
			iy0 += sy
	return points


def shade(mask, colors):
	if not mask:
		return {}
	ys = [point[1] for point in mask]
	xs = [point[0] for point in mask]
	y_min, y_max = min(ys), max(ys)
	x_min, x_max = min(xs), max(xs)
	span_y = max(1, y_max - y_min)
	span_x = max(1, x_max - x_min)
	painted = {}
	for x, y in mask:
		up = (x, y - 1) not in mask
		left = (x - 1, y) not in mask
		down = (x, y + 1) not in mask
		right = (x + 1, y) not in mask
		if up and left:
			band = 3
		elif up or left:
			band = 2
		elif down or right:
			band = 0
		else:
			vertical = (y - y_min) / span_y
			horizontal = (x - x_min) / span_x
			if vertical > 0.62 or horizontal > 0.72:
				band = 0
			elif vertical < 0.34 and horizontal < 0.45:
				band = 2
			else:
				band = 1
		if len(colors) == 3 and band == 3:
			band = 2
		painted[(x, y)] = colors[min(band, len(colors) - 1)]
	return painted


def lean_point(x, y, origin_x, origin_y, degrees):
	angle = math.radians(degrees)
	dx = x - origin_x
	dy = y - origin_y
	cos_a = math.cos(angle)
	sin_a = math.sin(angle)
	return (origin_x + dx * cos_a - dy * sin_a, origin_y + dx * sin_a + dy * cos_a)


def bone(origin, degrees, length):
	angle = math.radians(degrees)
	return (origin[0] + math.sin(angle) * length, origin[1] + math.cos(angle) * length)


def pose(
	bob=0,
	lean=0,
	sway=0,
	front_thigh=6,
	front_knee=8,
	back_thigh=-8,
	back_knee=6,
	front_upper=6,
	front_bend=8,
	back_upper=-12,
	back_bend=-10,
	breath=0,
	fist=False,
	back_fist=False,
	head_extra=0,
	rocket=0,
	arm=19,
	lift=0,
	neck=36,
	grab=False,
	hem=26,
	punch=False,
	heavy_blow=False,
	reach=None,
	root=0,
	wince=False,
	tuck=0,
	head_roll=0,
):
	return {
		"bob": bob,
		"lean": lean,
		"sway": sway,
		"front_thigh": front_thigh,
		"front_knee": front_knee,
		"back_thigh": back_thigh,
		"back_knee": back_knee,
		"front_upper": front_upper,
		"front_bend": front_bend,
		"back_upper": back_upper,
		"back_bend": back_bend,
		"breath": breath,
		"fist": fist,
		"back_fist": back_fist,
		"head_extra": head_extra,
		"rocket": rocket,
		"arm": arm,
		"lift": lift,
		"neck": neck,
		"grab": grab,
		"hem": hem,
		"punch": punch,
		"heavy_blow": heavy_blow,
		"reach": reach,
		"root": root,
		"wince": wince,
		"tuck": tuck,
		"head_roll": head_roll,
	}


IDLE = [
	pose(bob=0, sway=0, breath=0, front_upper=8, front_bend=14, back_upper=-18, back_bend=-12),
	pose(bob=-1, sway=0, breath=1, front_upper=10, front_bend=16, back_upper=-16, back_bend=-10),
	pose(bob=-2, sway=1, breath=2, front_upper=12, front_bend=18, back_upper=-14, back_bend=-8),
	pose(bob=-1, sway=0, breath=1, front_upper=9, front_bend=15, back_upper=-17, back_bend=-11),
]

# Legs lead. Arms and lean arrive a frame later, and the body drops on the planted foot.
WALK = [
	pose(bob=2, sway=-2, front_thigh=52, front_knee=6, back_thigh=-46, back_knee=22, front_upper=-14, front_bend=-6, back_upper=16, back_bend=8),
	pose(bob=6, sway=-1, front_thigh=24, front_knee=58, back_thigh=-16, back_knee=36, front_upper=-36, front_bend=-16, back_upper=32, back_bend=14),
	pose(bob=-3, sway=1, front_thigh=-4, front_knee=14, back_thigh=8, back_knee=46, front_upper=-22, front_bend=-8, back_upper=20, back_bend=8),
	pose(bob=2, sway=2, front_thigh=-50, front_knee=8, back_thigh=48, back_knee=18, front_upper=12, front_bend=6, back_upper=-14, back_bend=-8),
	pose(bob=6, sway=1, front_thigh=-20, front_knee=36, back_thigh=22, back_knee=56, front_upper=34, front_bend=14, back_upper=-30, back_bend=-12),
	pose(bob=-3, sway=-1, front_thigh=10, front_knee=28, back_thigh=-6, back_knee=12, front_upper=16, front_bend=6, back_upper=-14, back_bend=-6),
]

LIGHT = [
	pose(bob=1, lean=-3, sway=-1, back_upper=16, back_bend=8, front_thigh=6, back_thigh=-6, punch=True, reach=8),
	pose(bob=-1, lean=3, sway=-1, back_upper=-28, back_bend=-8, front_thigh=10, front_knee=6, punch=True, reach=15),
	pose(bob=0, lean=4, sway=0, back_upper=-18, back_bend=-6, front_thigh=8, punch=True, reach=14),
	pose(bob=0, lean=1, sway=0, back_upper=-10, back_bend=-6, punch=True, reach=11),
]

JUMP = [
	pose(bob=2, lean=4, sway=1, front_thigh=36, front_knee=48, back_thigh=24, back_knee=40, front_upper=-20, front_bend=-16, back_upper=-36, back_bend=-20),
	pose(bob=-3, lean=-2, sway=-2, front_thigh=108, front_knee=78, back_thigh=96, back_knee=70, front_upper=46, front_bend=10, back_upper=-20, back_bend=8, head_extra=-1),
	pose(bob=-2, lean=2, sway=-3, front_thigh=100, front_knee=64, back_thigh=138, back_knee=96, front_upper=28, front_bend=20, back_upper=18, back_bend=12, head_extra=-1),
]

HIT = [
	pose(bob=0, lean=-10, sway=2, front_upper=-20, front_bend=20, back_upper=-28, back_bend=-12, front_thigh=8, back_thigh=-10, head_extra=1),
	pose(bob=1, lean=-12, sway=2, front_upper=-6, front_bend=22, back_upper=-32, back_bend=-8, front_thigh=6, front_knee=12, back_thigh=-4, head_extra=1),
]

HEAVY = [
	pose(bob=0, lean=-6, sway=-1, back_upper=24, back_bend=10, front_thigh=14, back_thigh=-8, punch=True, reach=6, heavy_blow=True),
	pose(bob=0, lean=8, sway=-1, back_upper=-22, front_thigh=18, front_knee=10, punch=True, reach=12, heavy_blow=True),
	pose(bob=-2, lean=14, sway=0, back_upper=-32, back_bend=-8, front_thigh=22, front_knee=12, punch=True, reach=15, heavy_blow=True),
	pose(bob=-1, lean=9, sway=0, back_upper=-14, front_thigh=12, punch=True, reach=12, heavy_blow=True),
]

SPECIAL = [
	pose(bob=0, lean=-6, front_upper=-24, front_bend=-16, back_upper=-28, front_thigh=8, back_thigh=-4, rocket=1),
	pose(bob=-1, lean=4, front_upper=48, front_bend=8, back_upper=-20, fist=True, rocket=2),
	pose(bob=0, lean=8, front_upper=76, front_bend=4, fist=True, rocket=2),
	pose(bob=0, lean=1, front_upper=22, front_bend=16, rocket=0),
]

# Elbows out, forearms back, so the two hands meet on the chest.
THROW = [
	pose(bob=1, lean=4, front_upper=105, front_bend=-140, back_upper=-95, back_bend=130, front_thigh=8, back_thigh=-4, grab=True, arm=13),
	pose(bob=-1, lean=2, front_upper=100, front_bend=-145, back_upper=-90, back_bend=135, front_thigh=6, grab=True, arm=13),
	pose(bob=-1, lean=-6, front_upper=80, front_bend=-120, back_upper=-70, back_bend=110, grab=True, arm=12),
	pose(bob=0, lean=0, front_upper=12, front_bend=18, back_upper=-10, back_bend=-8),
]

BLOCK = [
	pose(bob=3, lean=-6, front_upper=-78, front_bend=92, back_upper=-96, back_bend=88, front_thigh=18, front_knee=26, back_thigh=8, back_knee=18, fist=True, back_fist=True, arm=13),
	pose(bob=5, lean=-8, front_upper=-86, front_bend=96, back_upper=-100, back_bend=92, front_thigh=22, front_knee=32, back_thigh=10, back_knee=22, fist=True, back_fist=True, arm=13),
]

HIT_LIGHT = [
	pose(root=17, lean=-32, sway=-1, bob=1, front_upper=-120, front_bend=18, back_upper=204, back_bend=-10, front_thigh=16, front_knee=72, back_thigh=-10, back_knee=16, head_extra=-2, arm=12, hem=16, tuck=8, wince=True),
	pose(root=14, lean=-26, sway=-1, front_upper=-108, front_bend=16, back_upper=194, back_bend=-10, front_thigh=14, front_knee=64, back_thigh=-8, back_knee=14, head_extra=-1, arm=12, hem=18, tuck=7, wince=True),
]

HIT_HEAVY = [
	pose(lift=6, lean=-8, sway=1, front_upper=-36, front_bend=16, back_upper=-48, back_bend=-8, front_thigh=28, front_knee=10, back_thigh=-18, head_extra=1, neck=34),
	pose(lift=3, lean=-8, sway=1, front_upper=-16, front_bend=20, back_upper=-40, back_bend=-8, front_thigh=16, front_knee=20, back_thigh=-12, head_extra=1),
]

STEVE_HIT_LIGHT = [
	pose(root=8, lean=-32, sway=-1, bob=1, front_upper=-120, front_bend=18, back_upper=204, back_bend=-10, front_thigh=16, front_knee=72, back_thigh=-10, back_knee=16, head_extra=-2, arm=12, wince=True),
	pose(root=8, lean=-26, sway=-1, front_upper=-108, front_bend=16, back_upper=194, back_bend=-10, front_thigh=14, front_knee=64, back_thigh=-8, back_knee=14, head_extra=-1, arm=12, wince=True),
]

STEVE_HIT_HEAVY = [
	pose(root=10, lift=6, lean=-38, sway=-2, front_upper=-130, front_bend=16, back_upper=210, back_bend=-8, front_thigh=40, front_knee=78, back_thigh=-4, back_knee=8, head_extra=-3, arm=12, neck=32, wince=True),
	pose(root=10, lift=4, lean=-32, sway=-2, front_upper=-118, front_bend=14, back_upper=200, back_bend=-8, front_thigh=32, front_knee=70, back_thigh=-6, back_knee=8, head_extra=-2, arm=12, neck=32, wince=True),
]

# Shins fold up. A shin that points down reads as a squat on the canvas floor.
FALL = [
	pose(lift=34, lean=-8, hem=8, neck=30, front_thigh=165, front_knee=20, back_thigh=-170, back_knee=-15, front_upper=-20, back_upper=24, arm=9),
	pose(lift=36, lean=10, hem=8, neck=30, front_thigh=-165, front_knee=-18, back_thigh=168, back_knee=16, front_upper=22, back_upper=-18, arm=9),
	pose(lift=30, lean=-4, hem=8, neck=32, front_thigh=168, front_knee=14, back_thigh=-168, back_knee=-12, front_upper=-8, back_upper=10, arm=8),
]

# Every frame stays on one knee. The clip does not loop, so the match holds the last frame.
GETUP = [
	pose(bob=14, lean=-12, neck=34, hem=12, front_thigh=90, front_knee=88, back_thigh=150, back_knee=30, front_upper=16, front_bend=6, back_upper=-14, arm=12),
	pose(bob=12, lean=-12, neck=34, hem=12, front_thigh=88, front_knee=86, back_thigh=150, back_knee=30, front_upper=16, front_bend=6, back_upper=-14, arm=12),
	pose(bob=10, lean=-12, neck=34, hem=12, front_thigh=88, front_knee=86, back_thigh=148, back_knee=28, front_upper=14, front_bend=6, back_upper=-12, arm=12),
]

# Steve's launch. Elon uses ELON_KO so the coat does not turn the same pose into a lunge.
KO = [
	pose(lift=22, lean=-6, front_thigh=40, front_knee=55, back_thigh=-155, back_knee=70, front_upper=-16, back_upper=40, neck=30, arm=12),
	pose(bob=20, lean=4, neck=10, front_thigh=92, front_knee=120, back_thigh=60, back_knee=110, front_upper=24, front_bend=80, back_upper=-16, back_bend=50, fist=True, back_fist=True, arm=9),
]

ELON_KO = [
	pose(lift=30, lean=-10, hem=8, neck=32, front_thigh=160, front_knee=12, back_thigh=-162, back_knee=10, front_upper=-16, back_upper=20, arm=8),
	pose(bob=22, lean=6, hem=8, neck=8, front_thigh=110, front_knee=130, back_thigh=70, back_knee=120, front_upper=30, front_bend=90, back_upper=-10, back_bend=70, arm=8, head_roll=90),
]

# Steve keeps the legs-out launch. His collapse is the low slab pose. Elon keeps the upright heap.
STEVE_KO = [
	KO[0],
	pose(bob=30, lean=90, neck=6, front_thigh=100, front_knee=10, back_thigh=80, back_knee=10, front_upper=20, front_bend=40, back_upper=-10, back_bend=40, arm=8, head_roll=-90),
]


def _head_points(cx, cy, kind):
	if kind == ELON:
		local = [
			(-10, 1), (-12, -8), (-6, -15), (2, -16), (9, -11), (13, -4),
			(13, 3), (9, 8), (3, 11), (-4, 9), (-8, 4),
		]
	else:
		local = [
			(-9, 2), (-10, -7), (-4, -14), (4, -15), (11, -9), (13, -2),
			(12, 5), (6, 9), (0, 10), (-6, 6),
		]
	return [(cx + dx, cy + dy) for dx, dy in local]


def _hair_points(cx, cy, kind):
	if kind == ELON:
		local = [
			(-14, -2), (-16, -10), (-9, -18), (1, -20), (9, -16), (14, -8),
			(10, -4), (3, -8), (-5, -6), (-11, -2),
		]
	else:
		local = [
			(-8, -4), (-9, -10), (-2, -14), (6, -13), (10, -7), (7, -4),
			(1, -6), (-5, -3),
		]
	return [(cx + dx, cy + dy) for dx, dy in local]


def _boot_mask(ankle_x, ankle_y):
	return polygon_mask([
		(ankle_x - 3, ankle_y - 2),
		(ankle_x + 4, ankle_y - 3),
		(ankle_x + 8, ankle_y),
		(ankle_x + 8, ankle_y + 3),
		(ankle_x - 4, ankle_y + 3),
		(ankle_x - 4, ankle_y),
	])


def _stamp_line(canvas, x0, y0, x1, y1, color):
	for x, y in line_points(x0, y0, x1, y1):
		canvas.set(x, y, color)


def _draw_leg(canvas, hip, thigh_deg, knee_deg, colors, boot_colors, thigh_len, shin_len):
	knee = bone(hip, thigh_deg, thigh_len)
	shin_deg = thigh_deg - knee_deg
	ankle = bone(knee, shin_deg, shin_len)
	canvas.paint(shade(capsule_mask(hip[0], hip[1], knee[0], knee[1], 3.1), colors))
	canvas.paint(shade(capsule_mask(knee[0], knee[1], ankle[0], ankle[1], 2.5), colors))
	canvas.paint(shade(_boot_mask(ankle[0], ankle[1]), boot_colors))
	return ankle


def _draw_arm(canvas, shoulder, upper_deg, bend_deg, sleeve, skin, fist, upper_len, fore_len):
	elbow = bone(shoulder, upper_deg, upper_len)
	hand = bone(elbow, upper_deg + bend_deg, fore_len)
	facing = 1 if hand[0] >= elbow[0] else -1
	if fist:
		limit = W - 11 if facing > 0 else 9
		if facing > 0 and hand[0] > limit:
			hand = (limit, hand[1])
		if facing < 0 and hand[0] < limit:
			hand = (limit, hand[1])
		hand = (hand[0], max(8, min(H - 10, hand[1])))
	upper_r = 2.8 if fist else 2.15
	fore_r = 2.5 if fist else 1.85
	canvas.paint(shade(capsule_mask(shoulder[0], shoulder[1], elbow[0], elbow[1], upper_r), sleeve))
	canvas.paint(shade(capsule_mask(elbow[0], elbow[1], hand[0], hand[1], fore_r), sleeve))
	hx, hy = int(round(hand[0])), int(round(hand[1]))
	if fist:
		return _draw_mitt(canvas, hx, hy, facing, skin)
	canvas.paint(shade(ellipse_mask(hx, hy, 2.1, 1.9), skin))
	return hand


def _draw_mitt(canvas, hx, hy, facing, skin):
	# Ink sits in the knuckle gaps. An empty gap gets a rim pixel and the hand reads as one block.
	pattern = (
		"KKIIKKIIKK",
		"KKIIKKIIKK",
		"IIKKKKKKII",
		"ISSSSSSSSI",
		"ISSSSSSSST",
		".ISSSSSSI.",
	)
	width = len(pattern[0])
	height = len(pattern)
	fx = hx - 1 if facing > 0 else hx - (width - 2)
	fx = max(1, min(W - width - 1, fx))
	fy = max(2, min(H - height - 2, hy - 3))
	rows = pattern if facing > 0 else tuple(row[::-1] for row in pattern)
	for dy, row in enumerate(rows):
		for dx, cell in enumerate(row):
			if cell == ".":
				continue
			if cell == "I":
				color = INK
			elif cell == "K":
				color = skin[3]
			elif cell == "T":
				color = skin[1]
			else:
				color = skin[2]
			canvas.set(fx + dx, fy + dy, color)
	thumb_x = fx + width - 2 if facing > 0 else fx + 1
	canvas.set(thumb_x, fy - 1, skin[2])
	canvas.set(thumb_x, fy - 2, INK)
	return (fx + (width - 2 if facing > 0 else 1), fy + 3)


def _punch_rows(heavy):
	if heavy:
		rows = (
			"...KKIK..",
			"..KKKIKT.",
			".KKKIKKTT",
			"KKKIKKKTT",
			"IKKKISSTT",
			"ISSSSSST.",
			".ISSSSST.",
			"..IIIIII.",
			"...III...",
		)
	else:
		rows = (
			"..KKIK..",
			".KKIKKT.",
			"KKIKKKTT",
			"IKKIKSTT",
			"ISSSSST.",
			".ISSSST.",
			"..IIII..",
			"...II...",
		)
	width = len(rows[0])
	for row in rows:
		if len(row) != width:
			raise SystemExit("punch fist row width %d != %d" % (len(row), width))
	return rows


def _draw_punch_fist(canvas, hx, hy, facing, skin, heavy):
	pattern = _punch_rows(heavy)
	width = len(pattern[0])
	height = len(pattern)
	fx = hx if facing > 0 else hx - (width - 1)
	fx = max(1, min(W - width - 1, fx))
	fy = max(2, min(H - height - 2, hy))
	rows = pattern if facing > 0 else tuple(row[::-1] for row in pattern)
	for dy, row in enumerate(rows):
		for dx, cell in enumerate(row):
			if cell == ".":
				continue
			if cell == "I":
				color = INK
			elif cell == "K":
				color = skin[3]
			elif cell == "T":
				color = skin[1]
			else:
				color = skin[2]
			canvas.set(fx + dx, fy + dy, color)
	return fx, fy, width, height


def _stamp_punch(canvas, shoulder, head, sleeve, skin, reach, heavy):
	pattern = _punch_rows(heavy)
	fist_w = len(pattern[0])
	fist_h = len(pattern)
	sx, sy = int(round(shoulder[0])), int(round(shoulder[1]))
	hx = min(W - fist_w - 2, sx + int(reach))
	hx = max(sx + 5, hx)
	drop = 22 if heavy else 15
	hy = int(round(head[1])) + drop
	hy = max(sy + 2, min(H - fist_h - 3, hy))
	wrist_x = hx - 1
	sleeve_end = wrist_x - 1
	wrist_y = hy + fist_h - 3
	dark = sleeve[:3]
	arm = shade(capsule_mask(sx + 1, sy + 3, sleeve_end, wrist_y, 1.7), dark)
	head_left = int(round(head[0])) - 6
	head_right = int(round(head[0])) + 14
	chin = int(round(head[1])) + 10
	for point, color in arm.items():
		px, py = point
		if py < chin and head_left <= px <= head_right:
			continue
		if px >= hx:
			continue
		canvas.set(px, py, color)
	for dy in range(fist_h - 4, fist_h - 1):
		canvas.set(sleeve_end, hy + dy, sleeve[0])
		canvas.set(wrist_x, hy + dy, INK)
	fx, fy, fw, fh = _draw_punch_fist(canvas, hx, hy, 1, skin, heavy)
	garment = set(dark)
	skin_colors = set(skin)
	for y in range(fy, fy + fh):
		for x in range(fx, fx + fw):
			if canvas.pixels.get((x, y)) not in skin_colors:
				continue
			if canvas.pixels.get((x - 1, y)) in garment:
				canvas.set(x - 1, y, INK)
			break


def _cluster(canvas, x, y, w, h, color):
	for dy in range(h):
		for dx in range(w):
			canvas.set(x + dx, y + dy, color)


def _draw_elon_coat(canvas, back_shoulder, front_shoulder, hip, sway, breath, hem=26, tuck=0):
	bx, by = back_shoulder
	fx, fy = front_shoulder
	hx, hy = hip
	shirt = polygon_mask([
		(fx - 1, fy + 4),
		(fx + 4, fy + 5),
		(hx + 2, hy),
		(hx - 3, hy),
	])
	canvas.paint(shade(shirt, [SHIRT, SHIRT, CYAN_DEEP, CYAN]))
	tail = hem / 26.0
	back = polygon_mask([
		(bx - 8 + tuck, by - 2),
		(bx + 5, by - 5),
		(hx - 1, hy + 2),
		(hx - 8 + sway + tuck, hy + 16 * tail),
		(hx - 16 + sway * 1.4 + tuck, hy + hem),
		(hx - 9 + tuck * 0.5, hy + 8 * tail),
	])
	front = polygon_mask([
		(fx - 1, fy + 1),
		(fx + 9 + breath - tuck, fy - 1),
		(hx + 13 + sway * 0.3 - tuck, hy + 8 * tail),
		(hx + 16 + sway - tuck, hy + 20 * tail),
		(hx + 8 + sway - tuck * 0.5, hy + hem),
		(hx + 2, hy + 8 * tail),
	])
	canvas.paint(shade(back, COAT))
	canvas.paint(shade(front, COAT))
	canvas.paint(shade(ellipse_mask(bx - 1, by, max(3.2, 6.2 - tuck * 0.35), 4.2), COAT))
	canvas.paint(shade(ellipse_mask(fx + 2, fy - 1, max(3.6, 7.2 - tuck * 0.4), 4.8), COAT))
	collar_x = int(round(fx - 1))
	collar_y = int(round(fy - 2))
	_cluster(canvas, collar_x, collar_y, 6, 2, COAT[2])
	_cluster(canvas, collar_x + 1, collar_y + 2, 3, 2, COAT[1])
	for ox, oy in ((hx - 12 + sway, hy + 8), (hx - 14 + sway, hy + 15), (hx + 8 + sway, hy + 12)):
		_cluster(canvas, ox, oy, 2, 4, COAT[0])
		_cluster(canvas, ox + 2, oy + 1, 1, 2, COAT[2])
	hem_y = int(round(hy + hem))
	left = int(round(hx - 16 + sway * 1.4 + tuck))
	right = int(round(hx + 15 + sway - tuck))
	for x in range(left, right):
		canvas.set(x, hem_y, COAT[0])
		canvas.set(x, hem_y - 1, COAT[1] if (x + int(sway)) % 4 else COAT[2])
	open_x = int(round(fx))
	for y in range(int(fy) + 6, int(fy) + 11):
		canvas.set(open_x, y, CYAN_DEEP)
		canvas.set(open_x + 1, y, CYAN)


def _draw_steve_torso(canvas, back_shoulder, front_shoulder, hip, breath):
	bx, by = back_shoulder
	fx, fy = front_shoulder
	hx, hy = hip
	torso = polygon_mask([
		(bx - 3, by + 1),
		(fx + 5 + breath, fy - 1),
		(fx + 3, hy),
		(hx + 5, hy + 2),
		(hx - 5, hy + 2),
		(bx, by + 4),
	])
	canvas.paint(shade(torso, TURTLE))
	canvas.paint(shade(ellipse_mask(fx + 1, fy, 5.5, 3.6), TURTLE))
	_cluster(canvas, hx - 2, hy - 4, 2, 4, TURTLE[0])


def _draw_face(canvas, cx, cy, kind):
	cx = int(round(cx))
	cy = int(round(cy))
	if kind == ELON:
		# Steve's lens interior is 3x3 and reads because the black frame holds it.
		# A bare 3x3 on this cheek is a speck at match zoom. The old 8x5 white block sat on the hairline.
		# The opening here is 5x4, in the cheek, with a one-pixel brow, a lid, an iris, and a pupil.
		iris = rgb("#8a4038")

		def put(dx, dy, color):
			canvas.set(cx + dx, cy + dy, color)

		for dx in range(2, 11):
			put(dx, -6, SKIN[1])
		for dx in range(3, 10):
			put(dx, -5, INK)
		for dx in range(4, 9):
			put(dx, -4, SKIN[0])
		put(3, -4, INK)
		put(9, -4, INK)
		eye = ("HSSSS", "SIISS", "SSPPS", "SSSSS")
		for row, cells in enumerate(eye):
			for col, cell in enumerate(cells):
				put(4 + col, -3 + row, {"H": LENS_HOT, "S": SCLERA, "I": iris, "P": INK}[cell])
		for dx in range(4, 9):
			put(dx, 1, SKIN[0])
		put(3, 1, INK)
		put(9, 1, INK)
		put(10, -1, SKIN[2])
		put(10, 0, SKIN[3])
		put(11, 1, SKIN[2])
		for dx in range(3, 10):
			put(dx, 2, SKIN[1])
			put(dx, 3, SKIN[2])
		put(4, 5, INK)
		put(5, 5, MOUTH)
		put(6, 5, MOUTH)
		put(7, 5, LIP)
		put(8, 5, INK)
		for dx in range(5, 9):
			put(dx, 7, SKIN[2])
		for dx in range(4, 10):
			put(dx, 8, SKIN[0])
		return
	x0 = cx + 2
	y0 = cy - 7
	for x in range(x0, x0 + 12):
		canvas.set(x, y0, FRAME)
		canvas.set(x, y0 + 6, FRAME)
	for y in range(y0, y0 + 7):
		canvas.set(x0, y, FRAME)
		canvas.set(x0 + 11, y, FRAME)
	canvas.set(x0 + 5, y0 + 3, FRAME)
	canvas.set(x0 + 6, y0 + 3, FRAME)
	for y in range(y0 + 2, y0 + 5):
		for x in range(x0 + 2, x0 + 5):
			canvas.set(x, y, SCLERA)
		for x in range(x0 + 7, x0 + 10):
			canvas.set(x, y, SCLERA)
	canvas.set(x0 + 3, y0 + 3, INK)
	canvas.set(x0 + 4, y0 + 3, INK)
	canvas.set(x0 + 8, y0 + 3, INK)
	canvas.set(x0 + 2, y0 + 2, LENS)
	for x in range(x0 + 1, x0 + 11):
		canvas.set(x, y0 - 1, HAIR_STEVE[2])
		canvas.set(x, y0 - 2, HAIR_STEVE[1])
	for step in range(4):
		canvas.set(x0 - 1 - step, y0 + 2 + step, FRAME)
	canvas.set(x0 + 12, cy, SKIN[2])
	canvas.set(x0 + 8, y0 + 9, MOUTH)
	canvas.set(x0 + 9, y0 + 9, MOUTH)
	canvas.set(x0 + 10, y0 + 9, LIP)


def _draw_wince(canvas, cx, cy, kind):
	cx = int(round(cx))
	cy = int(round(cy))
	if kind == ELON:
		canvas.set(cx + 2, cy + 6, INK)
		canvas.set(cx + 3, cy + 6, MOUTH)
		canvas.set(cx + 9, cy + 6, MOUTH)
		canvas.set(cx + 10, cy + 6, INK)
		canvas.set(cx + 12, cy + 2, INK)
		canvas.set(cx + 13, cy + 3, INK)
		return
	x0 = cx + 2
	y0 = cy - 7
	canvas.set(x0 + 7, y0 + 10, INK)
	canvas.set(x0 + 8, y0 + 10, MOUTH)
	canvas.set(x0 + 9, y0 + 10, MOUTH)
	canvas.set(x0 + 10, y0 + 10, LIP)
	canvas.set(x0 + 11, y0 + 10, INK)


def _draw_rocket(canvas, hip, sway, boost):
	hx, hy = hip
	ox = int(round(hx - 11 + sway))
	oy = int(round(hy + 14))
	rows = (
		"..ss..",
		".sMMs.",
		"sM##Ms",
		".sMMs.",
		"..ff..",
	)
	if boost:
		rows = rows + ("..FF..",)
	if boost > 1:
		rows = rows + (".F..F.",)
	ink = rgb("#1a100c")
	for dy, row in enumerate(rows):
		for dx, cell in enumerate(row):
			if cell == ".":
				continue
			color = {
				"s": ink,
				"M": ROCKET[0],
				"#": ROCKET[2],
				"f": ROCKET[1],
				"F": ROCKET[2],
			}[cell]
			canvas.set(ox + dx, oy + dy, color)
	canvas.set(ox + 1, oy - 1, COAT[1])
	canvas.set(ox + 4, oy - 1, COAT[1])


def _draw_phone(canvas, hand):
	hx, hy = int(round(hand[0])) - 1, int(round(hand[1])) - 3
	for y in range(7):
		for x in range(4):
			screen = 1 <= y <= 4 and 1 <= x <= 2
			canvas.set(hx + x, hy + y, LENS_HOT if screen and y == 2 else CYAN if screen else rgb("#141820"))


def _draw_arc(canvas, shoulder):
	sx, sy = int(round(shoulder[0])), int(round(shoulder[1]))
	canvas.set(sx + 2, sy + 6, LENS)
	canvas.set(sx + 3, sy + 7, CYAN_DEEP)
	canvas.set(sx + 4, sy + 6, LENS)


def _paint_head(canvas, head, kind, frame_pose, front_shoulder, back_shoulder, elon):
	canvas.paint(shade(polygon_mask(_head_points(head[0], head[1], kind)), SKIN))
	neck_top = (head[0] - 1, head[1] + 7)
	neck_mask = capsule_mask(neck_top[0], neck_top[1], (front_shoulder[0] + back_shoulder[0]) * 0.5, front_shoulder[1], 3.3)
	canvas.paint(shade(neck_mask, TURTLE if not elon else SKIN))
	if not elon:
		for x, y in neck_mask:
			if y < head[1] + 10:
				canvas.set(x, y, TURTLE[1] if (x + y) % 2 == 0 else TURTLE[0])
	canvas.paint(shade(polygon_mask(_hair_points(head[0], head[1], kind)), HAIR_ELON if elon else HAIR_STEVE))
	if elon:
		for dx, dy in ((-1, -18), (2, -17), (6, -14), (-10, -12)):
			canvas.set(head[0] + dx, head[1] + dy, HAIR_ELON[2])
	_draw_face(canvas, head[0], head[1], kind)
	if frame_pose["wince"]:
		_draw_wince(canvas, head[0], head[1], kind)


def _roll_pixels(pixels, cx, cy, degrees):
	# Quarter turns only, so the 5x4 eye and the glasses map onto themselves.
	if int(degrees) % 90 != 0:
		raise SystemExit("head roll must be a quarter turn")
	quarter = (int(degrees) // 90) % 4
	icx = int(round(cx))
	icy = int(round(cy))
	rolled = {}
	for (x, y), color in pixels.items():
		dx = x - icx
		dy = y - icy
		for _step in range(quarter):
			dx, dy = -dy, dx
		rolled[(icx + dx, icy + dy)] = color
	return rolled


def _seat_delta(pixels):
	if not pixels:
		return 0, 0
	xs = [point[0] for point in pixels]
	ys = [point[1] for point in pixels]
	min_x, max_x = min(xs), max(xs)
	min_y, max_y = min(ys), max(ys)
	if max_x - min_x >= W or max_y - min_y >= H:
		return 0, 0
	dx = 0
	dy = 0
	if min_x < 0:
		dx = -min_x
	elif max_x >= W:
		dx = W - 1 - max_x
	if min_y < 0:
		dy = -min_y
	elif max_y >= H:
		dy = H - 1 - max_y
	return dx, dy


def paint_frame(kind, frame_pose):
	canvas = Canvas()
	elon = kind == ELON
	hip_x = (18 if elon else 22) + int(frame_pose["root"])
	hip_y = 64 + frame_pose["bob"] - frame_pose["lift"]
	hip = (hip_x, hip_y)
	lean = frame_pose["lean"]
	sway = frame_pose["sway"]
	breath = frame_pose["breath"]
	front_shoulder = lean_point(hip_x + 2, hip_y - 28, hip_x, hip_y, lean)
	back_shoulder = lean_point(hip_x - 4, hip_y - 26, hip_x, hip_y, lean)
	head = lean_point(
		hip_x + (2 if elon else 1),
		hip_y - frame_pose["neck"] + frame_pose["head_extra"],
		hip_x,
		hip_y,
		lean,
	)

	sleeve = COAT if elon else TURTLE
	back_hand = _draw_arm(
		canvas, back_shoulder, frame_pose["back_upper"], frame_pose["back_bend"],
		sleeve, SKIN, frame_pose["back_fist"] and not frame_pose["grab"], 9, 8,
	)
	leg_colors = PANTS if elon else JEANS
	boot_colors = BOOT if elon else SHOE
	_draw_leg(
		canvas, (hip_x - 2, hip_y), frame_pose["back_thigh"], frame_pose["back_knee"],
		leg_colors, boot_colors, 14, 14,
	)

	if elon:
		_draw_elon_coat(canvas, back_shoulder, front_shoulder, hip, sway, breath, frame_pose["hem"], frame_pose["tuck"])
	else:
		_draw_steve_torso(canvas, back_shoulder, front_shoulder, hip, breath)
		ridge_y = int(round(head[1] + 8))
		for x in range(int(head[0] - 3), int(head[0] + 6)):
			canvas.set(x, ridge_y, TURTLE[2])
			canvas.set(x, ridge_y + 1, TURTLE[0])

	_draw_leg(
		canvas, (hip_x + 3, hip_y), frame_pose["front_thigh"], frame_pose["front_knee"],
		leg_colors, boot_colors, 14, 14,
	)
	arm = int(frame_pose["arm"])
	upper = max(8, arm * 10 // 19)
	fore = max(7, arm - upper)
	show_fist = frame_pose["fist"] and not frame_pose["grab"]
	if frame_pose["punch"]:
		hand = front_shoulder
	else:
		hand = _draw_arm(
			canvas, front_shoulder, frame_pose["front_upper"], frame_pose["front_bend"],
			sleeve, SKIN, show_fist, upper, fore,
		)
	if frame_pose["grab"]:
		_draw_mitt(canvas, int(round(hand[0])), int(round(hand[1])), 1, SKIN)
		_draw_mitt(canvas, int(round(back_hand[0])), int(round(back_hand[1])), 1, SKIN)
	if elon:
		_draw_rocket(canvas, hip, sway, frame_pose["rocket"])
	if elon and not frame_pose["fist"] and abs(frame_pose["front_upper"]) < 16 and abs(frame_pose["lean"]) < 4:
		_draw_phone(canvas, hand)
	if not elon and abs(frame_pose["front_upper"]) < 16 and abs(frame_pose["lean"]) < 4:
		_draw_arc(canvas, front_shoulder)

	head_canvas = Canvas()
	_paint_head(head_canvas, head, kind, frame_pose, front_shoulder, back_shoulder, elon)
	roll = int(frame_pose["head_roll"])
	if roll == 0:
		for point, color in head_canvas.pixels.items():
			canvas.pixels[point] = color
	elif frame_pose["punch"] or frame_pose["wince"]:
		raise SystemExit("head roll stays on the lying KO frame")
	else:
		# Seat from the unrotated sprite so the slab does not slide.
		union = dict(canvas.pixels)
		union.update(head_canvas.pixels)
		dx, dy = _seat_delta(union)
		if dx or dy:
			canvas.pixels = {(x + dx, y + dy): color for (x, y), color in canvas.pixels.items()}
		turning = head_canvas.pixels
		if not elon:
			# Steve's turtleneck is the lying body's collar. Turning it stands up as a spike.
			turning = {}
			for (x, y), color in head_canvas.pixels.items():
				if color in TURTLE:
					canvas.pixels[(x + dx, y + dy)] = color
				else:
					turning[(x, y)] = color
		for (x, y), color in _roll_pixels(turning, head[0], head[1], roll).items():
			canvas.pixels[(x + dx, y + dy)] = color
		# The seated slab stays put. A quarter-turn can leave one skin pixel past the cell.
		kept = {}
		for (x, y), color in canvas.pixels.items():
			if x < 0 or y < 0 or x >= W or y >= H:
				if color not in SKIN:
					raise SystemExit("head roll moved the face off the canvas")
				continue
			kept[(x, y)] = color
		canvas.pixels = kept
		_rim(canvas)
		return canvas
	if frame_pose["punch"]:
		reach = frame_pose["reach"]
		if reach is None:
			reach = frame_pose["arm"]
		_stamp_punch(canvas, front_shoulder, head, sleeve, SKIN, reach, frame_pose["heavy_blow"])
		outside = [point for point in canvas.pixels if point[0] < 0 or point[1] < 0 or point[0] >= W or point[1] >= H]
		if outside:
			raise SystemExit("punch frame leaves the canvas (%d pixels)" % len(outside))
	if frame_pose["wince"]:
		outside = [point for point in canvas.pixels if point[0] < 0 or point[1] < 0 or point[0] >= W or point[1] >= H]
		if outside:
			xs = [point[0] for point in outside]
			ys = [point[1] for point in outside]
			raise SystemExit("hit frame leaves the canvas (%d pixels, x %d..%d y %d..%d)" % (len(outside), min(xs), max(xs), min(ys), max(ys)))
	_seat(canvas)
	_rim(canvas)
	return canvas


def _seat(canvas):
	if not canvas.pixels:
		return
	xs = [point[0] for point in canvas.pixels]
	ys = [point[1] for point in canvas.pixels]
	min_x, max_x = min(xs), max(xs)
	min_y, max_y = min(ys), max(ys)
	if max_x - min_x >= W or max_y - min_y >= H:
		return
	dx = 0
	dy = 0
	if min_x < 0:
		dx = -min_x
	elif max_x >= W:
		dx = W - 1 - max_x
	if min_y < 0:
		dy = -min_y
	elif max_y >= H:
		dy = H - 1 - max_y
	if dx == 0 and dy == 0:
		return
	canvas.pixels = {(x + dx, y + dy): color for (x, y), color in canvas.pixels.items()}


RIM = rgb("#d5e2ee")


def _rim(canvas):
	filled = set(canvas.pixels)
	extra = {}
	for x, y in filled:
		for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
			nx, ny = x + dx, y + dy
			if (nx, ny) in filled or nx < 0 or ny < 0 or nx >= W or ny >= H:
				continue
			extra[(nx, ny)] = RIM
	for point, color in extra.items():
		canvas.pixels[point] = color


CLIPS = {
	"idle": IDLE,
	"walk": WALK,
	"light": LIGHT,
	"jump": JUMP,
	"hit": HIT,
	"heavy": HEAVY,
	"special": SPECIAL,
	"throw": THROW,
	"block": BLOCK,
	"hit_light": HIT_LIGHT,
	"hit_heavy": HIT_HEAVY,
	"fall": FALL,
	"getup": GETUP,
	"ko": KO,
}

ELON_POSES = {
	"ko": ELON_KO,
}

STEVE_POSES = {
	"ko": STEVE_KO,
	"hit_light": STEVE_HIT_LIGHT,
	"hit_heavy": STEVE_HIT_HEAVY,
}


def main():
	import argparse
	parser = argparse.ArgumentParser()
	parser.add_argument("--out", default="assets/sprites/pixel_look")
	parser.add_argument("--sheet", default="")
	args = parser.parse_args()
	out = Path(args.out)
	frames = []
	for kind in (ELON, STEVE):
		for clip_name, clip in CLIPS.items():
			overrides = ELON_POSES if kind == ELON else STEVE_POSES
			if clip_name in overrides:
				clip = overrides[clip_name]
			for index, frame_pose in enumerate(clip):
				canvas = paint_frame(kind, frame_pose)
				missed = [
					(x, y)
					for (x, y), color in canvas.pixels.items()
					if color in KEPT and (x < 0 or y < 0 or x >= W or y >= H)
				]
				if missed:
					raise SystemExit("%s %s_%d leaves %d kept pixels outside the canvas" % (kind, clip_name, index, len(missed)))
				path = out / kind / ("%s_%d.png" % (clip_name, index))
				write_png(path, W, H, canvas.rows())
				if args.sheet:
					frames.append((kind, clip_name, index, canvas.rows()))
	if args.sheet:
		sheet = Path(args.sheet)
		_write_sheet(sheet / "sheet_dark.png", frames, (18, 22, 34))
		_write_sheet(sheet / "sheet_gray.png", frames, (168, 168, 172))
	print("wrote frames under %s" % out)


def _write_sheet(path, frames, background):
	scale = 4
	pad = 6
	cell_w = W * scale
	cell_h = H * scale
	columns = 10
	rows_n = math.ceil(len(frames) / columns)
	width = columns * (cell_w + pad) + pad
	height = rows_n * (cell_h + pad) + pad
	pixels = [[background for _ in range(width)] for _ in range(height)]
	for index, (_kind, _clip, _frame, rows) in enumerate(frames):
		col = index % columns
		row = index // columns
		origin_x = pad + col * (cell_w + pad)
		origin_y = pad + row * (cell_h + pad)
		for y in range(H):
			src = rows[y]
			for x in range(W):
				pixel = src[x * 4:(x + 1) * 4]
				color = background if pixel[3] < 128 else (pixel[0], pixel[1], pixel[2])
				for sy in range(scale):
					for sx in range(scale):
						pixels[origin_y + y * scale + sy][origin_x + x * scale + sx] = color
	raw_rows = []
	for y in range(height):
		row = bytearray()
		for color in pixels[y]:
			row.extend((color[0], color[1], color[2], 255))
		raw_rows.append(bytes(row))
	write_png(path, width, height, raw_rows)


if __name__ == "__main__":
	main()
