// A tar reader for the standard-library archive the build produces (see `tools/tar_gz.zig`), ported
// from the standard library's reader (see `std.tar.Iterator.next`). `std.tar.Writer` stores a path
// up to 100 bytes in the header's `name` field, splits a longer one across the USTAR `prefix` and
// `name` fields, and carries one past 255 bytes in a GNU long-name entry before the file's own
// header; a pax `path` record names the file that follows it too.
//
// @see https://pubs.opengroup.org/onlinepubs/9799919799/utilities/pax.html#tag_20_94_13_06

const BLOCK_SIZE = 512;

/** The header `typeflag`s the reader acts on; every other entry is skipped with its contents. */
const KIND = Object.freeze({
    NORMAL: 0x30, // '0'
    NORMAL_ALIAS: 0x00,
    GNU_LONG_NAME: 0x4c, // 'L'
    EXTENDED_HEADER: 0x78, // 'x'
});

const textDecoder = new TextDecoder();

/**
 * @param {Uint8Array} bytes
 * @returns {Uint8Array} `bytes` up to the first NUL.
 */
function nullStr(bytes) {
    const end = bytes.indexOf(0);
    return end < 0 ? bytes : bytes.subarray(0, end);
}

/**
 * Reads a zero-filled octal number in ASCII, with leading zeros and spaces and trailing spaces
 * and NULs around it.
 * @param {Uint8Array} header
 * @param {number} start
 * @param {number} length
 * @returns {number}
 */
function octal(header, start, length) {
    const raw = textDecoder.decode(header.subarray(start, start + length));
    const text = raw.replace(/^[0 ]+|[ \0]+$/g, "");
    if (text.length === 0) return 0;
    if (!/^[0-7]+$/.test(text)) throw new Error(`tar: invalid octal field at byte ${start}`);

    const value = parseInt(text, 8);
    if (!Number.isSafeInteger(value)) throw new Error(`tar: field at byte ${start} overflows`);
    return value;
}

/**
 * @param {Uint8Array} header
 * @returns {number} the entry's size in bytes, octal or, after a leading 0x80 byte, base-256.
 */
function size(header) {
    const raw = header.subarray(124, 136);
    if (raw[0] === 0xff) throw new Error("tar: negative size");
    if (raw[0] === 0x80) {
        if (raw[1] !== 0 || raw[2] !== 0 || raw[3] !== 0) throw new Error("tar: size too large");
        const value = new DataView(raw.buffer, raw.byteOffset + 4, 8).getBigUint64(0, false);
        if (value > BigInt(Number.MAX_SAFE_INTEGER)) throw new Error("tar: size too large");
        return Number(value);
    }
    return octal(header, 124, 12);
}

/**
 * Checks the header's checksum: the sum of its bytes with the checksum field read as spaces,
 * unsigned or signed.
 * @param {Uint8Array} header
 * @returns {number} the checksum, or 0 for an all-zero block, which ends the archive.
 */
function checkChksum(header) {
    const field = octal(header, 148, 8);
    let unsigned = 0;
    let signed = 0;
    for (let index = 0; index < BLOCK_SIZE; index += 1) {
        const byte = index >= 148 && index < 156 ? 0x20 : header[index];
        unsigned += byte;
        signed += byte >= 0x80 ? byte - 0x100 : byte;
    }
    if (field === 0 && unsigned === 256) return 0;
    if (field !== unsigned && field !== signed) throw new Error("tar: header checksum mismatch");
    return field;
}

/**
 * @param {Uint8Array} header
 * @returns {string} the entry's path: the `prefix` and `name` fields joined for a USTAR header.
 */
function fullName(header) {
    const name = textDecoder.decode(nullStr(header.subarray(0, 100)));
    const prefix = textDecoder.decode(nullStr(header.subarray(345, 500)));
    const magic = textDecoder.decode(header.subarray(257, 263));
    const ustar = magic.startsWith("ustar") && (magic[5] === "\0" || magic[5] === " ");
    return ustar && prefix.length > 0 ? `${prefix}/${name}` : name;
}

/**
 * Reads the `path` record of a pax extended header, whose records read `<length> <key>=<value>\n`.
 * @param {Uint8Array} records
 * @returns {string | null} the path, or null when the header doesn't name one.
 */
function paxPath(records) {
    let path = null;
    let at = 0;
    while (at < records.length) {
        const space = records.indexOf(0x20, at);
        if (space < 0) throw new Error("tar: invalid pax record");
        const length = Number(textDecoder.decode(records.subarray(at, space)));
        const end = at + length;
        if (!Number.isSafeInteger(length) || length <= 0 || end > records.length) {
            throw new Error("tar: invalid pax record");
        }
        if (records[end - 1] !== 0x0a) throw new Error("tar: invalid pax record");

        const record = textDecoder.decode(records.subarray(space + 1, end - 1));
        const equals = record.indexOf("=");
        if (equals < 0) throw new Error("tar: invalid pax record");
        if (record.slice(0, equals) === "path") path = record.slice(equals + 1);
        at = end;
    }
    return path;
}

/**
 * Unpacks a tar archive.
 * @param {Uint8Array} archive
 * @returns {Map<string, Uint8Array>} each regular file's bytes by its path in the archive.
 */
export function extract(archive) {
    /** @type {Map<string, Uint8Array>} */
    const files = new Map();
    /**
     * A path a GNU long-name entry or pax header gave the entry that follows it.
     * @type {string | null}
     */
    let pendingName = null;
    let offset = 0;

    while (offset + BLOCK_SIZE <= archive.length) {
        const header = archive.subarray(offset, offset + BLOCK_SIZE);
        if (checkChksum(header) === 0) break;

        const kind = header[156];
        const length = size(header);
        const start = offset + BLOCK_SIZE;
        const end = start + length;
        if (end > archive.length) throw new Error("tar: entry runs past the end of the archive");
        const contents = archive.subarray(start, end);
        offset = start + Math.ceil(length / BLOCK_SIZE) * BLOCK_SIZE;

        switch (kind) {
            case KIND.NORMAL:
            case KIND.NORMAL_ALIAS:
                files.set(pendingName ?? fullName(header), contents.slice());
                pendingName = null;
                break;
            case KIND.GNU_LONG_NAME:
                pendingName = textDecoder.decode(nullStr(contents));
                break;
            case KIND.EXTENDED_HEADER:
                pendingName = paxPath(contents);
                break;
            default:
                pendingName = null;
                break;
        }
    }
    return files;
}
