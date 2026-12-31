#!/usr/bin/env python3
"""Build a standalone CPU probe and package it in an Android v4 boot image."""

import argparse
from pathlib import Path
import struct
import subprocess


PAGE_SIZE = 4096
BOOT_MAGIC = b"ANDROID!"
ARM64_MAGIC = b"ARM\x64"
BOOT_HEADER_SIZE = 1584
SOURCE_DIR = Path(__file__).resolve().parent


def page_pad(data: bytes) -> bytes:
    return data + bytes(-len(data) % PAGE_SIZE)


def package_probe(kernel: bytes) -> bytes:
    if len(kernel) < 64 or kernel[56:60] != ARM64_MAGIC:
        raise ValueError("Invalid arm64 Image header")
    if struct.unpack_from("<Q", kernel, 16)[0] != len(kernel):
        raise ValueError("arm64 Image size does not match the binary")

    header = struct.pack(
        "<8s9I", BOOT_MAGIC, len(kernel), 0, 0, BOOT_HEADER_SIZE, 0, 0, 0, 0, 4
    )
    header += bytes(1536) + struct.pack("<I", 0)
    return page_pad(header) + page_pad(kernel)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=SOURCE_DIR.parent / "build")
    parser.add_argument("--tool-prefix", default="aarch64-linux-gnu-")
    args = parser.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)

    obj = args.out / "probe.o"
    elf = args.out / "probe.elf"
    kernel = args.out / "Image"
    image = args.out / "rain-el1-probe.img"
    subprocess.run(
        [args.tool_prefix + "as", "-o", str(obj), str(SOURCE_DIR / "probe.S")],
        check=True,
    )
    subprocess.run(
        [
            args.tool_prefix + "ld",
            "-Ttext", "0",
            "-o", str(elf),
            str(obj),
        ],
        check=True,
    )
    subprocess.run(
        [
            args.tool_prefix + "objcopy",
            "--only-section=.text",
            "-O", "binary",
            str(elf), str(kernel),
        ],
        check=True,
    )
    image.write_bytes(package_probe(kernel.read_bytes()))
    print(image)


if __name__ == "__main__":
    main()
