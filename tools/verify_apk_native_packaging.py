#!/usr/bin/env python3
"""Check native library compression and debug symbols in distributed APKs."""
import os
import struct
import sys
import zipfile

TLS_VERIFIER_DEX_MARKER = b'org/rustls/platformverifier/CertificateVerifier'
# Classes R8 removed from minified release APKs (gplayapi, Shizuku).
JNI_REFLECTION_DEX_MARKERS = (
    b'com/aurora/gplayapi/PlayClient;',
    b'Lrikka/shizuku/Shizuku;',
)


def sections(data):
    if data[:4] != b'\x7fELF':
        raise ValueError('not an ELF file')
    endian = '<' if data[5] == 1 else '>'
    if data[4] == 2:
        shoff = struct.unpack_from(endian + 'Q', data, 0x28)[0]
        shentsize, shnum, shstrndx = struct.unpack_from(endian + 'HHH', data, 0x3A)
        fmt = endian + 'IIQQQQIIQQ'
    else:
        shoff = struct.unpack_from(endian + 'I', data, 0x20)[0]
        shentsize, shnum, shstrndx = struct.unpack_from(endian + 'HHH', data, 0x2E)
        fmt = endian + 'IIIIIIIIII'
    headers = [struct.unpack_from(fmt, data, shoff + i * shentsize) for i in range(shnum)]
    names = headers[shstrndx]
    table = data[names[4]:names[4] + names[5]]
    result = set()
    for h in headers:
        end = table.find(b'\0', h[0])
        result.add(table[h[0]:end].decode('ascii', 'replace'))
    return result

def check(debug, release):
    errors = []
    for apk in [debug, *release]:
        is_debug = apk == debug
        with zipfile.ZipFile(apk) as z:
            libs = [i for i in z.infolist() if i.filename.startswith('lib/') and i.filename.endswith('.so')]
            abis = sorted({i.filename.split('/')[1] for i in libs})
            print(f'{os.path.basename(apk)}: {os.path.getsize(apk)} bytes ({os.path.getsize(apk) / 1048576:.2f} MiB), ABIs: {", ".join(abis)}')
            if not libs:
                errors.append(f'{apk}: no native libraries')
            # The rustls platform verifier class is only reached from Rust via
            # JNI, so R8 can drop it from shrunk release APKs. Without it every
            # HTTPS request fails with "failed to call native verifier: Error".
            dex = b''.join(
                z.read(name) for name in z.namelist()
                if name.startswith('classes') and name.endswith('.dex')
            )
            if TLS_VERIFIER_DEX_MARKER not in dex:
                errors.append(
                    f'{apk}: missing {TLS_VERIFIER_DEX_MARKER.decode()} '
                    '(rustls platform verifier stripped by R8?)'
                )
            for marker in JNI_REFLECTION_DEX_MARKERS:
                if marker not in dex:
                    errors.append(
                        f'{apk}: missing {marker.decode()} (stripped by R8?)'
                    )
            if is_debug and abis != ['arm64-v8a', 'armeabi-v7a', 'x86_64']:
                errors.append(f'{apk}: debug APK should contain all supported ABIs')
            for i in libs:
                names = sections(z.read(i))
                has_debug = '.debug_info' in names
                print(f'  {i.filename}: {i.file_size} -> {i.compress_size} bytes, compression={i.compress_type}, debug_info={has_debug}')
                if i.compress_type != zipfile.ZIP_DEFLATED:
                    errors.append(f'{apk}: {i.filename} is not DEFLATE-compressed')
                if is_debug and i.filename.endswith('/libapi_proxy.so'):
                    if not has_debug:
                        errors.append(f'{apk}: {i.filename} lost its debug information')
                elif any(name.startswith(('.debug_', '.zdebug_')) for name in names) or '.symtab' in names:
                    errors.append(f'{apk}: {i.filename} still contains debug symbols')
    if errors:
        for e in errors:
            print(f'::error::{e}', file=sys.stderr)
        return 1
    return 0

if __name__ == '__main__':
    if len(sys.argv) < 3:
        print('usage: verify_apk_native_packaging.py <debug-apk> <release-apk>...', file=sys.stderr)
        sys.exit(2)
    sys.exit(check(sys.argv[1], sys.argv[2:]))
