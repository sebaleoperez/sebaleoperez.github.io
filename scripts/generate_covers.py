#!/usr/bin/env python3
"""Generate reusable 1200×630 PNG backgrounds with standard-library Python."""
from pathlib import Path
import struct
import zlib

ROOT = Path(__file__).resolve().parents[1] / 'assets' / 'img' / 'covers'
COLORS = {'default': (108, 83, 238), 'dotnet': (119, 74, 215), 'azure': (32, 137, 218), 'ai': (25, 179, 188), 'blockchain': (225, 137, 62)}

def chunk(kind, data):
    return struct.pack('!I', len(data)) + kind + data + struct.pack('!I', zlib.crc32(kind + data) & 0xffffffff)

def write_cover(name, color):
    width, height = 1200, 630
    rows = bytearray()
    for y in range(height):
        rows.append(0)
        for x in range(width):
            light = max(0, 1 - ((x - 930) ** 2 + (y - 140) ** 2) ** .5 / 850)
            grid = 7 if x % 120 == 0 or y % 120 == 0 else 0
            rows.extend(max(0, min(255, int(9 + channel * light * .55 + grid))) for channel in color)
    png = b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('!IIBBBBB', width, height, 8, 2, 0, 0, 0)) + chunk(b'IDAT', zlib.compress(rows, 9)) + chunk(b'IEND', b'')
    (ROOT / (name + '.png')).write_bytes(png)

if __name__ == '__main__':
    ROOT.mkdir(parents=True, exist_ok=True)
    for name, color in COLORS.items():
        write_cover(name, color)
        print('Created', ROOT / (name + '.png'))
