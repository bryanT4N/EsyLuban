"""Render the first page of a PDF to PNG and trim the white margin.

    python pdf_to_png.py IN.pdf OUT.png [ZOOM]

ZOOM defaults to 2, the scale the doc images use.
"""
import sys

import pymupdf
from PIL import Image, ImageChops


def main():
    pdf, png = sys.argv[1], sys.argv[2]
    zoom = float(sys.argv[3]) if len(sys.argv) > 3 else 2.0
    page = pymupdf.open(pdf)[0]
    pix = page.get_pixmap(matrix=pymupdf.Matrix(zoom, zoom), alpha=False)
    img = Image.frombytes("RGB", (pix.width, pix.height), pix.samples)
    box = ImageChops.difference(img, Image.new("RGB", img.size, (255, 255, 255))).getbbox()
    if box:
        pad = int(6 * zoom)
        img = img.crop((max(box[0] - pad, 0), max(box[1] - pad, 0),
                        min(box[2] + pad, img.width), min(box[3] + pad, img.height)))
    img.save(png)
    print(png, img.size)


if __name__ == "__main__":
    main()
