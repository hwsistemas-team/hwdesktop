#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 3 ]]; then
    echo 'Uso: release-hwupdate.sh <versao> <pasta-de-trabalho> <pasta-publicada>' >&2
    exit 1
fi

version=$1
if [[ ! $version =~ ^[a-zA-Z0-9][a-zA-Z0-9._-]*$ ]]; then
    echo 'Versão inválida.' >&2
    exit 1
fi

output=$(cd -- "$3" && pwd -P)
cd -- "$2"
folders=(crystalbin relfinanceiro relretaguarda schemas software system32)
for folder in "${folders[@]}"; do
    if [[ ! -d $folder ]]; then
        echo "Pasta ausente na versão: $folder." >&2
        exit 1
    fi
    if [[ $output == "$(pwd -P)/$folder" || $output == "$(pwd -P)/$folder/"* ]]; then
        echo 'A pasta de publicação deve ficar fora do conteúdo do ZIP.' >&2
        exit 1
    fi
done

package_version=''
if [[ -f versao.hw ]]; then
    IFS= read -r package_version < versao.hw || true
    package_version=${package_version%$'\r'}
fi
if [[ $package_version != "$version" ]]; then
    echo "A primeira linha de versao.hw deve ser $version." >&2
    exit 1
fi

if command -v 7zz >/dev/null 2>&1; then
    seven_zip=7zz
elif command -v 7z >/dev/null 2>&1; then
    seven_zip=7z
else
    echo 'Instale 7zz ou 7z no Linux para gerar o pacote.' >&2
    exit 1
fi
if ! command -v localedef >/dev/null || ! python3 -c 'import sys; sys.exit(sys.version_info < (3, 11))'; then
    echo 'Instale os pacotes locales e python3 (3.11 ou superior) no Linux para gerar o ZIP em CP850.' >&2
    exit 1
fi

password_file=${HWUPDATE_ZIP_PASSWORD_FILE:-$HOME/.config/hwupdate/zip-password}
if [[ ! -r $password_file ]]; then
    echo "Configure a senha do ZIP em $password_file." >&2
    exit 1
fi
password=''
IFS= read -r password < "$password_file" || true
if [[ -z $password ]]; then
    echo 'A senha do ZIP está vazia.' >&2
    exit 1
fi

umask 022
temporary=$(mktemp -d -- "$output/.hwupdate.XXXXXXXX")
archive="$temporary/$version.zip"
locale_path="$temporary/locale"
trap 'rm -rf -- "$temporary"' EXIT
mkdir -- "$locale_path"
localedef --no-archive -i en_US -f IBM850 "$locale_path/en_US.IBM850"

LC_ALL=C.UTF-8 "$seven_zip" a -tzip -mx9 -mcu -mem=AES256 "-p$password" "$archive" "${folders[@]}" versao.hw

echo 'Preparando os nomes em CP850 para o Hw Update...'
python3 - "$seven_zip" "$archive" "$locale_path" <<'PY'
import os
import struct
import subprocess
import sys
import zipfile
from collections import Counter
from pathlib import Path

LOCAL_HEADER = struct.Struct('<4s5H3I2H')
CENTRAL_HEADER = struct.Struct('<4s6H3I5H2I')
MAX_16 = 0xffff
MAX_32 = 0xffffffff


def legacy_extra(extra, zip64_offset=None, new_offset=None):
    fields = bytearray()
    position = 0
    while position < len(extra):
        field, length = struct.unpack_from('<HH', extra, position)
        end = position + 4 + length
        if end > len(extra):
            raise ValueError('Campo extra do ZIP incompleto.')
        if field != 0x7075:
            content = bytearray(extra[position:end])
            if field == 1 and zip64_offset is not None:
                struct.pack_into('<Q', content, zip64_offset, new_offset)
            fields.extend(content)
        position = end
    return fields


def copy_payload(source, target, end):
    while source.tell() < end:
        block = source.read(min(1024 * 1024, end - source.tell()))
        if not block:
            raise ValueError('Dados da entrada ZIP incompletos.')
        target.write(block)


def write_legacy_headers(archive):
    with zipfile.ZipFile(archive, metadata_encoding='cp850') as package:
        entries = package.infolist()
        directory_offset = package.start_dir
        comment = package.comment

    target_path = archive.with_suffix('.legacy.zip')
    offsets = {}
    with archive.open('rb') as source, target_path.open('wb') as target:
        positions = sorted(entry.header_offset for entry in entries)
        for start, end in zip(positions, positions[1:] + [directory_offset]):
            source.seek(start)
            offsets[start] = target.tell()
            header = list(LOCAL_HEADER.unpack(source.read(LOCAL_HEADER.size)))
            name = source.read(header[-2])
            extra = legacy_extra(source.read(header[-1]))
            header[-1] = len(extra)
            target.write(LOCAL_HEADER.pack(*header) + name + extra)
            copy_payload(source, target, end)

        source.seek(directory_offset)
        directory_start = target.tell()
        for entry in entries:
            header = list(CENTRAL_HEADER.unpack(source.read(CENTRAL_HEADER.size)))
            name = source.read(header[10])
            extra = source.read(header[11])
            entry_comment = source.read(header[12])
            # O ZipTV aplica a conversão OEM aos nomes de entradas marcadas como DOS.
            header[1] &= 0xff
            header[-2] &= 0xff
            new_offset = offsets[entry.header_offset]
            if header[-1] == MAX_32:
                offset_field = 4 + 8 * sum(size == MAX_32 for size in header[8:10])
                extra = legacy_extra(extra, offset_field, new_offset)
            else:
                extra = legacy_extra(extra)
                header[-1] = new_offset
            header[11] = len(extra)
            target.write(CENTRAL_HEADER.pack(*header) + name + extra + entry_comment)

        directory_size = target.tell() - directory_start
        count = len(entries)
        if count >= MAX_16 or max(directory_size, directory_start) >= MAX_32:
            end_offset = target.tell()
            target.write(struct.pack('<4sQ2H2I4Q', b'PK\x06\x06', 44, 45, 45, 0, 0,
                                     count, count, directory_size, directory_start))
            target.write(struct.pack('<4sIQI', b'PK\x06\x07', 0, end_offset, 1))
        target.write(struct.pack('<4s4H2IH', b'PK\x05\x06', 0, 0, min(count, MAX_16), min(count, MAX_16),
                                 min(directory_size, MAX_32), min(directory_start, MAX_32), len(comment)))
        target.write(comment)
    target_path.replace(archive)


seven_zip, archive_name, locale_path = sys.argv[1:]
archive = Path(archive_name)
with zipfile.ZipFile(archive) as package:
    entries = package.infolist()

expected_names = Counter(entry.filename for entry in entries)
rename_pairs = []
for entry in entries:
    name = entry.filename
    if name.isascii():
        continue
    if not entry.flag_bits & 0x0800:
        raise SystemExit(f'Nome no ZIP sem marcação UTF-8: {name!r}. Corrija o nome na pasta da versão.')
    try:
        legacy_name = name.encode('cp850')
    except UnicodeEncodeError:
        raise SystemExit(f'Nome incompatível com CP850: {name!r}. Corrija o nome na pasta da versão.') from None
    rename_pairs.extend((legacy_name, legacy_name))

if rename_pairs:
    # O locale define a escrita em CP850. No Debian, -mcp também altera a leitura dos nomes do ZIP de origem.
    environment = dict(os.environ, LC_ALL='en_US.IBM850', LOCPATH=locale_path)
    subprocess.run([seven_zip, 'rn', '-mcl', '-spd', archive, *rename_pairs], env=environment, check=True)
write_legacy_headers(archive)

with zipfile.ZipFile(archive, metadata_encoding='cp850') as package:
    if Counter(package.namelist()) != expected_names or any(
        entry.flag_bits & 0x0800 or entry.create_system != 0 for entry in package.infolist()
    ):
        raise SystemExit('A conferência dos nomes em CP850 falhou. O ZIP não foi publicado.')
PY

LC_ALL=C.UTF-8 "$seven_zip" t "-p$password" "$archive"
mv -fT -- "$archive" "$output/$version.zip"
echo "ZIP publicado: $output/$version.zip"
