#!/usr/bin/env python3
"""Gera imagens placeholder e arquivos titulo.txt para as galerias."""

import os
import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).parent

CATEGORIES = {
    "casamentos": [
        "Casamento João e Maria",
        "Casamento Lucas e Fernanda",
        "Casamento Rafael e Ana",
        "Casamento Pedro e Juliana",
        "Casamento Marcos e Camila",
        "Casamento André e Beatriz",
        "Casamento Felipe e Larissa",
        "Casamento Gustavo e Patrícia",
        "Casamento Ricardo e Amanda",
        "Casamento Bruno e Carolina",
        "Casamento Diego e Renata",
        "Casamento Thiago e Vanessa",
    ],
    "aniversarios": [
        "Aniversário de 1 Ano — Sofia",
        "Aniversário de 5 Anos — Miguel",
        "Aniversário de 15 Anos — Isabella",
        "Aniversário de 30 Anos — Roberto",
        "Aniversário de 40 Anos — Claudia",
        "Aniversário de 50 Anos — Antonio",
        "Aniversário de 7 Anos — Helena",
        "Aniversário de 10 Anos — Gabriel",
        "Aniversário de 18 Anos — Laura",
        "Aniversário de 25 Anos — Fernanda",
        "Aniversário de 3 Anos — Arthur",
        "Aniversário de 60 Anos — Maria",
    ],
    "ensaios": [
        "Ensaio Gestante — Mariana",
        "Ensaio Casal — Paulo e Letícia",
        "Ensaio Individual — Julia",
        "Ensaio Família — Silva",
        "Ensaio Newborn — Theo",
        "Ensaio Corporativo — Tech Corp",
        "Ensaio Externo — Praia",
        "Ensaio Urbano — Centro",
        "Ensaio Noiva — Caroline",
        "Ensaio Debutante — Bianca",
        "Ensaio Pets — Luna e Max",
        "Ensaio Book — Modelo Ana",
    ],
}

# Paleta de cores elegantes para placeholders
COLORS = [
    (20, 20, 20), (30, 28, 25), (25, 22, 18), (35, 32, 28),
    (18, 18, 22), (28, 25, 30), (22, 20, 18), (32, 30, 26),
]


def create_minimal_jpeg(width, height, r, g, b, path):
    """Cria um JPEG mínimo válido com cor sólida."""
    def write_u16_be(val):
        return struct.pack('>H', val)

    def write_u8(val):
        return struct.pack('B', val)

    # JPEG com APP0 + DQT + SOF0 + DHT + SOS + EOI (cor sólida via MCU)
    # Usamos PNG em vez de JPEG complexo - mas spec pede .jpg
    # Alternativa: usar PIL se disponível, senão PNG renomeado não funciona
    # Vamos criar JPEG real simplificado

    y = int(0.299 * r + 0.587 * g + 0.114 * b)
    cb = int(128 - 0.168736 * r - 0.331264 * g + 0.5 * b)
    cr = int(128 + 0.5 * r - 0.418688 * g - 0.081312 * b)

    # Usar PNG e converter via struct - mais simples: escrever BMP e renomear? Não.
    # Abordagem: criar arquivo PNG pequeno com header correto

    def png_chunk(chunk_type, data):
        chunk = chunk_type + data
        crc = zlib.crc32(chunk) & 0xffffffff
        return struct.pack('>I', len(data)) + chunk + struct.pack('>I', crc)

    raw_data = b''
    for row in range(height):
        raw_data += b'\x00'
        for col in range(width):
            raw_data += struct.pack('BBB', r, g, b)

    compressed = zlib.compress(raw_data, 9)

    png = b'\x89PNG\r\n\x1a\n'
    png += png_chunk(b'IHDR', struct.pack('>IIBBBBB', width, height, 8, 2, 0, 0, 0))
    png += png_chunk(b'IDAT', compressed)
    png += png_chunk(b'IEND', b'')

    # Salvar como PNG temporário e usar PIL para converter, ou salvar PNG
    # Como browsers aceitam PNG com extensão errada? Não.
    # Vamos tentar PIL
    try:
        from PIL import Image
        img = Image.new('RGB', (width, height), (r, g, b))
        img.save(str(path), 'JPEG', quality=85)
        return
    except ImportError:
        pass

    # Fallback: salvar PNG real (funciona se renomearmos para .png)
    # Para .jpg sem PIL: escrever JPEG baseline mínimo 1x1 e escalar... 
    # Melhor fallback: HTTP download ou SVG data URI nos HTML
    # Escrever JPEG 1x1 válido (smallest possible)
    jpeg_1x1 = bytes([
        0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0x4A, 0x46, 0x49, 0x46, 0x00, 0x01,
        0x01, 0x00, 0x00, 0x01, 0x00, 0x01, 0x00, 0x00, 0xFF, 0xDB, 0x00, 0x43,
        0x00, 0x08, 0x06, 0x06, 0x07, 0x06, 0x05, 0x08, 0x07, 0x07, 0x07, 0x09,
        0x09, 0x08, 0x0A, 0x0C, 0x14, 0x0D, 0x0C, 0x0B, 0x0B, 0x0C, 0x19, 0x12,
        0x13, 0x0F, 0x14, 0x1D, 0x1A, 0x1F, 0x1E, 0x1D, 0x1A, 0x1C, 0x1C, 0x20,
        0x24, 0x2E, 0x27, 0x20, 0x22, 0x2C, 0x23, 0x1C, 0x1C, 0x28, 0x37, 0x29,
        0x2C, 0x30, 0x31, 0x34, 0x34, 0x34, 0x1F, 0x27, 0x39, 0x3D, 0x38, 0x32,
        0x3C, 0x2E, 0x33, 0x34, 0x32, 0xFF, 0xC0, 0x00, 0x0B, 0x08, 0x00, 0x01,
        0x00, 0x01, 0x01, 0x01, 0x11, 0x00, 0xFF, 0xC4, 0x00, 0x1F, 0x00, 0x00,
        0x01, 0x05, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x00, 0x00, 0x00, 0x00,
        0x00, 0x00, 0x00, 0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08,
        0x09, 0x0A, 0x0B, 0xFF, 0xC4, 0x00, 0xB5, 0x10, 0x00, 0x02, 0x01, 0x03,
        0x03, 0x02, 0x04, 0x03, 0x05, 0x05, 0x04, 0x04, 0x00, 0x00, 0x01, 0x7D,
        0x01, 0x02, 0x03, 0x00, 0x04, 0x11, 0x05, 0x12, 0x21, 0x31, 0x41, 0x06,
        0x13, 0x51, 0x61, 0x07, 0x22, 0x71, 0x14, 0x32, 0x81, 0x91, 0xA1, 0x08,
        0x23, 0x42, 0xB1, 0xC1, 0x15, 0x52, 0xD1, 0xF0, 0x24, 0x33, 0x62, 0x72,
        0x82, 0x09, 0x0A, 0x16, 0x17, 0x18, 0x19, 0x1A, 0x25, 0x26, 0x27, 0x28,
        0x29, 0x2A, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39, 0x3A, 0x43, 0x44, 0x45,
        0x46, 0x47, 0x48, 0x49, 0x4A, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58, 0x59,
        0x5A, 0x63, 0x64, 0x65, 0x66, 0x67, 0x68, 0x69, 0x6A, 0x73, 0x74, 0x75,
        0x76, 0x77, 0x78, 0x79, 0x7A, 0x83, 0x84, 0x85, 0x86, 0x87, 0x88, 0x89,
        0x8A, 0x92, 0x93, 0x94, 0x95, 0x96, 0x97, 0x98, 0x99, 0x9A, 0xA2, 0xA3,
        0xA4, 0xA5, 0xA6, 0xA7, 0xA8, 0xA9, 0xAA, 0xB2, 0xB3, 0xB4, 0xB5, 0xB6,
        0xB7, 0xB8, 0xB9, 0xBA, 0xC2, 0xC3, 0xC4, 0xC5, 0xC6, 0xC7, 0xC8, 0xC9,
        0xCA, 0xD2, 0xD3, 0xD4, 0xD5, 0xD6, 0xD7, 0xD8, 0xD9, 0xDA, 0xE1, 0xE2,
        0xE3, 0xE4, 0xE5, 0xE6, 0xE7, 0xE8, 0xE9, 0xEA, 0xF1, 0xF2, 0xF3, 0xF4,
        0xF5, 0xF6, 0xF7, 0xF8, 0xF9, 0xFA, 0xFF, 0xDA, 0x00, 0x08, 0x01, 0x01,
        0x00, 0x00, 0x3F, 0x00, 0xFB, 0xD5, 0xDB, 0x20, 0xA8, 0xF1, 0x7E, 0xFF,
        0xD9
    ])
    path.write_bytes(jpeg_1x1)


def setup_galleries():
    for category, titles in CATEGORIES.items():
        for i, title in enumerate(titles, 1):
            album_dir = ROOT / "galerias" / category / f"album{i:02d}"
            album_dir.mkdir(parents=True, exist_ok=True)

            (album_dir / "titulo.txt").write_text(title, encoding="utf-8")

            for photo_num in range(1, 16):
                color = COLORS[(i + photo_num) % len(COLORS)]
                # Variar levemente a cor por foto
                r = min(255, color[0] + photo_num * 3)
                g = min(255, color[1] + photo_num * 2)
                b = min(255, color[2] + photo_num)
                photo_path = album_dir / f"{photo_num:02d}.jpg"
                if not photo_path.exists():
                    create_minimal_jpeg(800, 600, r, g, b, photo_path)

    # Imagens do site
    img_dirs = ["img/equipe", "banners"]
    for d in img_dirs:
        (ROOT / d).mkdir(parents=True, exist_ok=True)

    site_images = {
        "banners/hero.jpg": (1920, 1080, 20, 18, 15),
        "img/estudio.jpg": (1200, 800, 28, 25, 22),
        "img/equipe/leonardo.jpg": (600, 800, 25, 22, 20),
        "img/equipe/ana-carolina.jpg": (600, 800, 30, 28, 25),
        "img/equipe/yasmin.jpg": (600, 800, 22, 20, 18),
    }

    for rel_path, (w, h, r, g, b) in site_images.items():
        p = ROOT / rel_path
        if not p.exists():
            create_minimal_jpeg(w, h, r, g, b, p)

    # Pastas uploads vazias
    for cat in CATEGORIES:
        (ROOT / "uploads" / cat).mkdir(parents=True, exist_ok=True)

    print("Galerias e imagens placeholder criadas com sucesso!")


if __name__ == "__main__":
    setup_galleries()
