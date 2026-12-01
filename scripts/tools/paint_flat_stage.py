#!/usr/bin/env python3

import struct
import zlib
from pathlib import Path


def rgb(hex_color):
	value = hex_color.lstrip("#")
	return (int(value[0:2], 16), int(value[2:4], 16), int(value[4:6], 16))


SKY = (
	(0, rgb("#1a2344")),
	(78, rgb("#243456")),
	(150, rgb("#314872")),
	(214, rgb("#3c567f")),
	(300, rgb("#2c4468")),
	(390, rgb("#243656")),
	(470, rgb("#1c2c48")),
)
INK = rgb("#141820")
MOON = rgb("#f2e2bc")
MOON_SHADE = rgb("#c6ae84")
STAR = rgb("#d5e4f6")
CLOUD = (rgb("#6e82a4"), rgb("#8ea2c0"), rgb("#b7c6da"))
FAR = rgb("#314868")
FAR_EDGE = rgb("#4a6490")
WALL = rgb("#3a4e6e")
WALL_DARK = rgb("#2a3c58")
TRIM = rgb("#8aa4c4")
TRIM_DARK = rgb("#243044")
GLASS = rgb("#1c2c40")
GLASS_LIT = rgb("#f0c56e")
GLASS_HOT = rgb("#fff0c4")
GLASS_COOL = rgb("#7eb8d0")
TILE = rgb("#2f6d64")
TILE_DARK = rgb("#1d4c48")
TILE_LIT = rgb("#7dcec0")
WOOD = rgb("#7a4e34")
WOOD_DARK = rgb("#4a2e20")
BRICK = rgb("#8d5a40")
BRICK_DARK = rgb("#5e3a2a")
LANTERN = rgb("#f0b04a")
LANTERN_HOT = rgb("#ffe7a8")
LEAF = (rgb("#1e4a38"), rgb("#2f7a56"), rgb("#8ed48a"))
POT = rgb("#6a4030")


def blank(width, height, color):
	return [[color for _ in range(width)] for _ in range(height)]


def setp(pixels, x, y, color):
	if y < 0 or x < 0 or y >= len(pixels) or x >= len(pixels[0]):
		return
	pixels[y][x] = color


def fill_rect(pixels, x, y, w, h, color):
	for yy in range(y, y + h):
		for xx in range(x, x + w):
			setp(pixels, xx, yy, color)


def hline(pixels, x, y, w, color):
	fill_rect(pixels, x, y, w, 1, color)


def vline(pixels, x, y, h, color):
	fill_rect(pixels, x, y, 1, h, color)


def disc(pixels, cx, cy, radius, color):
	limit = radius * radius
	for y in range(-radius, radius + 1):
		for x in range(-radius, radius + 1):
			if x * x + y * y <= limit:
				setp(pixels, cx + x, cy + y, color)


def stamp(pixels, x, y, rows, palette):
	for dy, row in enumerate(rows):
		for dx, cell in enumerate(row):
			if cell == ".":
				continue
			setp(pixels, x + dx, y + dy, palette[cell])


def paint_sky():
	width, height = 960, 540
	pixels = blank(width, height, SKY[0][1])
	for index, (y0, color) in enumerate(SKY):
		y1 = SKY[index + 1][0] if index + 1 < len(SKY) else height
		fill_rect(pixels, 0, y0, width, y1 - y0, color)
	for x, y in (
		(270, 168), (300, 190), (340, 172), (520, 166), (560, 188),
		(610, 174), (150, 200), (820, 180), (90, 176), (700, 160),
	):
		setp(pixels, x, y, STAR)
		setp(pixels, x + 1, y, STAR)
	_cloud(pixels, 248, 176)
	_cloud(pixels, 600, 168)
	disc(pixels, 406, 196, 16, MOON)
	disc(pixels, 412, 192, 12, MOON_SHADE)
	disc(pixels, 400, 200, 11, MOON)
	setp(pixels, 396, 196, MOON_SHADE)
	setp(pixels, 397, 197, MOON_SHADE)
	setp(pixels, 402, 204, MOON_SHADE)
	_far_roofs(pixels)
	_flank(pixels, 246, 208, 78, 112)
	_pagoda(pixels, 338, 300)
	_shop(pixels, 392, 262, 86)
	_tank(pixels, 488, 248)
	_shop(pixels, 528, 274, 78)
	_flank(pixels, 624, 196, 86, 124)
	fill_rect(pixels, 0, 470, width, height - 470, rgb("#182433"))
	return pixels


def _cloud(pixels, x, y):
	stamp(pixels, x, y, (
		"..aaa..",
		".abbbba.",
		"abccccba",
		".abbbba.",
	), {"a": CLOUD[0], "b": CLOUD[1], "c": CLOUD[2]})


def _far_roofs(pixels):
	for x, top, w, h in (
		(40, 230, 70, 80),
		(130, 210, 44, 100),
		(188, 248, 50, 64),
		(760, 220, 48, 96),
		(830, 246, 80, 70),
		(900, 228, 40, 88),
	):
		fill_rect(pixels, x, top, w, h, FAR)
		hline(pixels, x, top, w, FAR_EDGE)
		fill_rect(pixels, x + 4, top - 10, max(8, w // 3), 10, FAR)
		for wy in range(top + 12, top + h - 8, 14):
			for wx in range(x + 6, x + w - 8, 12):
				fill_rect(pixels, wx, wy, 3, 4, GLASS)


def _window(pixels, x, y, lit):
	fill_rect(pixels, x, y, 7, 9, INK)
	color = GLASS_LIT if lit == 1 else GLASS_COOL if lit == 2 else GLASS
	fill_rect(pixels, x + 1, y + 1, 5, 7, color)
	vline(pixels, x + 3, y + 1, 7, INK)
	hline(pixels, x + 1, y + 4, 5, INK)
	if lit == 1:
		setp(pixels, x + 1, y + 1, GLASS_HOT)
		setp(pixels, x + 2, y + 1, GLASS_HOT)


def _flank(pixels, x, top, w, h):
	fill_rect(pixels, x, top, w, h, WALL)
	fill_rect(pixels, x, top, 3, h, WALL_DARK)
	hline(pixels, x, top, w, TRIM)
	hline(pixels, x, top + 1, w, TRIM_DARK)
	fill_rect(pixels, x + w // 3, top - 16, w // 3, 16, WALL_DARK)
	hline(pixels, x + w // 3, top - 16, w // 3, TRIM)
	if w > 80:
		_billboard(pixels, x + 8, top + 18)
		grid_top = top + 40
	else:
		_escape(pixels, x + w - 12, top + 18, h - 36)
		grid_top = top + 14
	col = 0
	for wx in range(x + 8, x + w - 16, 12):
		row = 0
		for wy in range(grid_top, top + h - 16, 16):
			kind = 1 if (col * 3 + row) % 5 in (0, 1) else 2 if (col + row) % 7 == 0 else 0
			_window(pixels, wx, wy, kind)
			row += 1
		col += 1
	_tree(pixels, x + 10, top)


def _escape(pixels, x, y, h):
	rail = rgb("#9aa8b8")
	for step in range(0, h, 14):
		hline(pixels, x, y + step, 10, rail)
		hline(pixels, x, y + step + 1, 10, TRIM_DARK)
	vline(pixels, x, y, h, rail)
	vline(pixels, x + 9, y, h, rail)


def _billboard(pixels, x, y):
	fill_rect(pixels, x, y, 28, 16, INK)
	fill_rect(pixels, x + 2, y + 2, 24, 12, rgb("#1a3a4a"))
	for row in range(4):
		hline(pixels, x + 4 + row, y + 4 + row * 2, 8, TILE_LIT)
	fill_rect(pixels, x + 16, y + 4, 6, 8, LANTERN)
	setp(pixels, x + 17, y + 5, LANTERN_HOT)
	vline(pixels, x + 13, y + 16, 8, TRIM_DARK)


def _pagoda(pixels, x, base):
	wall = rgb("#6a3a48")
	roof = rgb("#9a3040")
	roof_edge = rgb("#e0a0a8")
	widths = (34, 26, 16)
	y = base
	for index, w in enumerate(widths):
		body = 18 if index == 0 else 12
		left = x + (widths[0] - w) // 2
		fill_rect(pixels, left, y - body, w, body, wall)
		if index == 0:
			_window(pixels, left + 6, y - body + 4, 1)
			_window(pixels, left + 20, y - body + 4, 0)
		roof_w = w + 10
		roof_left = x + (widths[0] - roof_w) // 2
		for row in range(7):
			hline(pixels, roof_left + row, y - body - 7 + row, roof_w - row * 2, roof)
		hline(pixels, roof_left, y - body - 7, roof_w, roof_edge)
		y = y - body - 7


def _shop(pixels, x, top, w):
	fill_rect(pixels, x, top, w, 46, rgb("#4a4038"))
	hline(pixels, x, top, w, rgb("#c4b09a"))
	fill_rect(pixels, x, top + 8, w, 6, WOOD)
	for stripe in range(0, w, 4):
		fill_rect(pixels, x + stripe, top + 8, 2, 6, rgb("#c46a3a"))
	fill_rect(pixels, x + 8, top + 18, w - 16, 22, INK)
	fill_rect(pixels, x + 10, top + 20, w - 20, 18, rgb("#f2c07a"))
	fill_rect(pixels, x + w // 2 - 1, top + 20, 2, 18, INK)
	hline(pixels, x + 10, top + 28, w - 20, INK)
	setp(pixels, x + 12, top + 22, GLASS_HOT)
	setp(pixels, x + w - 14, top + 22, GLASS_HOT)
	_tree(pixels, x + w - 16, top)


def _tank(pixels, x, roof_y):
	fill_rect(pixels, x, roof_y, 36, 6, WALL_DARK)
	hline(pixels, x, roof_y, 36, TRIM)
	disc(pixels, x + 18, roof_y - 16, 13, rgb("#5a6a7c"))
	disc(pixels, x + 16, roof_y - 18, 9, rgb("#8aa0b4"))
	hline(pixels, x + 8, roof_y - 16, 20, rgb("#d0dce8"))
	for leg in (x + 8, x + 26):
		vline(pixels, leg, roof_y - 6, 6, TRIM)
		hline(pixels, leg - 2, roof_y, 5, TRIM_DARK)


def _tree(pixels, x, y):
	fill_rect(pixels, x + 3, y - 8, 4, 8, POT)
	fill_rect(pixels, x + 4, y - 14, 2, 6, WOOD_DARK)
	disc(pixels, x + 5, y - 20, 7, LEAF[0])
	disc(pixels, x + 3, y - 22, 4, LEAF[1])
	disc(pixels, x + 7, y - 18, 3, LEAF[2])


def _lantern(pixels, x, y):
	vline(pixels, x + 2, y, 4, WOOD_DARK)
	fill_rect(pixels, x, y + 4, 6, 7, LANTERN)
	setp(pixels, x + 1, y + 5, LANTERN_HOT)
	setp(pixels, x + 2, y + 5, LANTERN_HOT)
	hline(pixels, x + 1, y + 11, 4, WOOD)


def _tiles(pixels, x, y, w, h):
	for row in range(0, h, 4):
		shift = 4 if (row // 4) % 2 else 0
		for col in range(-4, w, 8):
			left = x + col + shift
			fill_rect(pixels, left, y + row, 7, 3, TILE)
			vline(pixels, left, y + row, 3, TILE_DARK)
			hline(pixels, left, y + row, 7, TILE_LIT)
			setp(pixels, left + 6, y + row + 2, TILE_DARK)


def paint_deck():
	pixels = blank(380, 52, WOOD_DARK)
	hline(pixels, 0, 0, 380, TILE_LIT)
	_tiles(pixels, 0, 1, 380, 12)
	fill_rect(pixels, 0, 13, 380, 3, WOOD)
	hline(pixels, 0, 15, 380, WOOD_DARK)
	for x in range(16, 370, 28):
		_lantern(pixels, x, 16)
		fill_rect(pixels, x + 1, 28, 4, 8, WOOD)
		hline(pixels, x - 2, 36, 10, WOOD_DARK)
	fill_rect(pixels, 0, 30, 380, 22, BRICK_DARK)
	for y in range(30, 50, 4):
		shift = 5 if ((y - 30) // 4) % 2 else 0
		for x in range(shift, 380, 10):
			fill_rect(pixels, x, y, 8, 3, BRICK)
	fill_rect(pixels, 168, 32, 44, 20, INK)
	fill_rect(pixels, 171, 34, 38, 16, rgb("#f2c07a"))
	vline(pixels, 189, 34, 16, INK)
	hline(pixels, 171, 41, 38, INK)
	setp(pixels, 174, 36, GLASS_HOT)
	setp(pixels, 204, 36, GLASS_HOT)
	hline(pixels, 0, 50, 380, rgb("#2a241e"))
	hline(pixels, 0, 51, 380, rgb("#161410"))
	return pixels


def paint_platform():
	plank = rgb("#e4c48a")
	plank_dark = rgb("#a87840")
	pixels = blank(72, 22, WOOD_DARK)
	hline(pixels, 0, 0, 72, rgb("#fff0cc"))
	for x in range(0, 72, 9):
		fill_rect(pixels, x, 1, 8, 6, plank if (x // 9) % 2 == 0 else plank_dark)
		vline(pixels, x, 1, 6, WOOD_DARK)
	fill_rect(pixels, 0, 7, 72, 2, WOOD)
	for x in (6, 58):
		fill_rect(pixels, x, 9, 5, 10, WOOD)
		hline(pixels, x - 3, 19, 11, rgb("#2a1c14"))
	fill_rect(pixels, 32, 9, 8, 6, LANTERN)
	setp(pixels, 34, 10, LANTERN_HOT)
	setp(pixels, 35, 10, LANTERN_HOT)
	return pixels


def write_png(path, pixels):
	height = len(pixels)
	width = len(pixels[0]) if height else 0

	def chunk(tag, data):
		return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

	raw = b"".join(b"\x00" + bytes(channel for pixel in row for channel in (pixel[0], pixel[1], pixel[2], 255)) for row in pixels)
	png = b"\x89PNG\r\n\x1a\n"
	png += chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0))
	png += chunk(b"IDAT", zlib.compress(raw, 9))
	png += chunk(b"IEND", b"")
	Path(path).parent.mkdir(parents=True, exist_ok=True)
	Path(path).write_bytes(png)


def main():
	out = Path("assets/sprites/flat_stage")
	write_png(out / "sky.png", paint_sky())
	write_png(out / "deck.png", paint_deck())
	write_png(out / "platform.png", paint_platform())
	print("wrote %s" % out)


if __name__ == "__main__":
	main()
