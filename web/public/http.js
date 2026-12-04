// HTTP/1.1 messages as bytes, for the bridge between the browser's requests and a program's
// connections: a request is written the way a client sends it, and the program's reply is parsed
// back into status, headers and body.
//
// @see https://www.rfc-editor.org/rfc/rfc9112

/**
 * A request as the service worker forwards it.
 * @typedef {object} HttpRequest
 * @property {string} method
 * @property {string} target - the path and query the program sees.
 * @property {Array<[string, string]>} headers
 * @property {Uint8Array} body
 */

/**
 * A response as the service worker returns it to the browser.
 * @typedef {object} HttpResponse
 * @property {number} status
 * @property {string} statusText
 * @property {Array<[string, string]>} headers
 * @property {Uint8Array<ArrayBuffer>} body
 */

const encoder = new TextEncoder();
const decoder = new TextDecoder();
const CRLF = "\r\n";

/**
 * The headers that frame a message's body on the connection. The bridge writes its own on a
 * request, and the browser computes its own from the body it gets, so the other side's are
 * dropped (see https://www.rfc-editor.org/rfc/rfc9112#name-message-body-length).
 */
const HEADERS_FRAMING = ["content-length", "transfer-encoding", "connection"];

/**
 * Writes `request` as HTTP/1.1, with a `content-length` for its body and `connection: close`,
 * since each connection carries one request.
 * @param {HttpRequest} request
 * @returns {Uint8Array}
 */
export function requestBytes(request) {
    let head = `${request.method} ${request.target} HTTP/1.1${CRLF}`;
    for (const [name, value] of request.headers) {
        if (HEADERS_FRAMING.includes(name.toLowerCase())) continue;
        head += `${name}: ${value}${CRLF}`;
    }
    head += `content-length: ${request.body.length}${CRLF}connection: close${CRLF}${CRLF}`;

    const headBytes = encoder.encode(head);
    const bytes = new Uint8Array(headBytes.length + request.body.length);
    bytes.set(headBytes, 0);
    bytes.set(request.body, headBytes.length);
    return bytes;
}

/**
 * @param {number} status
 * @param {string} message
 * @returns {HttpResponse} a plain-text response carrying `message`.
 */
export function responseText(status, message) {
    return {
        status,
        statusText: "",
        headers: [["content-type", "text/plain; charset=utf-8"]],
        body: encoder.encode(message),
    };
}

/**
 * Parses an HTTP/1.1 response the program wrote, whose body ends where its `content-length`
 * says, at the end of its chunked encoding, or at the end of the connection.
 * @param {Uint8Array} bytes
 * @returns {HttpResponse}
 */
export function responseParse(bytes) {
    const headEnd = indexOfCrlfCrlf(bytes);
    if (headEnd < 0) return responseText(502, "the program's response ended before its head did\n");

    const lines = decoder.decode(bytes.subarray(0, headEnd)).split(CRLF);
    const statusLine = /^HTTP\/1\.[01] (\d{3})(?: (.*))?$/.exec(lines[0]);
    if (statusLine === null) {
        return responseText(502, `the program's status line is malformed: ${lines[0]}\n`);
    }

    /** @type {Array<[string, string]>} */
    const headers = [];
    for (const line of lines.slice(1)) {
        const colon = line.indexOf(":");
        if (colon <= 0) return responseText(502, `the program sent a malformed header: ${line}\n`);
        headers.push([line.slice(0, colon).trim(), line.slice(colon + 1).trim()]);
    }

    const rest = bytes.subarray(headEnd + 4);
    const header = (/** @type {string} */ name) => {
        const found = headers.find(([key]) => key.toLowerCase() === name);
        return found === undefined ? null : found[1];
    };
    let body = rest;
    const transfer = header("transfer-encoding");
    const length = header("content-length");
    // ? A transfer encoding overrides the content length, and a response's body is chunked when
    // chunked is the last coding listed; otherwise it runs to the end of the connection (see
    // https://www.rfc-editor.org/rfc/rfc9112#section-6.3).
    if (transfer !== null) {
        const codings = transfer.split(",").map((coding) => coding.trim().toLowerCase());
        if (codings[codings.length - 1] === "chunked") {
            const decoded = chunkedDecode(rest);
            if (decoded === null) {
                return responseText(502, "the program's chunked body is malformed\n");
            }
            body = decoded;
        }
    } else if (length !== null) {
        const count = Number(length);
        if (!Number.isSafeInteger(count) || count < 0 || count > rest.length) {
            const message = `the program's content-length doesn't match its body: ${length}\n`;
            return responseText(502, message);
        }
        body = rest.subarray(0, count);
    }

    const passed = headers.filter(([key]) => !HEADERS_FRAMING.includes(key.toLowerCase()));
    const statusText = statusLine[2] ?? "";
    return { status: Number(statusLine[1]), statusText, headers: passed, body: body.slice() };
}

/**
 * @param {Uint8Array} bytes
 * @param {number} index
 * @returns {boolean} whether a CRLF starts at `index`.
 */
function crlfAt(bytes, index) {
    return bytes[index] === 13 && bytes[index + 1] === 10;
}

/**
 * @param {Uint8Array} bytes
 * @returns {number} where the head's blank line starts, or -1 when the bytes don't contain one.
 */
function indexOfCrlfCrlf(bytes) {
    for (let index = 0; index + 3 < bytes.length; index += 1) {
        if (crlfAt(bytes, index) && crlfAt(bytes, index + 2)) return index;
    }
    return -1;
}

/**
 * Decodes a chunked body: chunks of a hexadecimal size line and that many bytes, up to the
 * zero-size chunk.
 * @param {Uint8Array} bytes
 * @returns {Uint8Array | null} the body, or null when the encoding is malformed.
 */
function chunkedDecode(bytes) {
    /** @type {Array<Uint8Array>} */
    const parts = [];
    let at = 0;
    for (;;) {
        let lineEnd = at;
        while (lineEnd + 1 < bytes.length && !crlfAt(bytes, lineEnd)) lineEnd += 1;
        if (lineEnd + 1 >= bytes.length) return null;
        const sizeText = decoder.decode(bytes.subarray(at, lineEnd)).split(";")[0].trim();
        if (!/^[0-9a-fA-F]+$/.test(sizeText)) return null;
        const size = parseInt(sizeText, 16);
        at = lineEnd + 2;
        if (size === 0) break;
        if (at + size + 2 > bytes.length) return null;
        parts.push(bytes.subarray(at, at + size));
        at += size + 2;
    }

    return chunksJoin(parts);
}

/**
 * @param {Array<Uint8Array>} chunks
 * @returns {Uint8Array<ArrayBuffer>} the chunks' bytes, one after another.
 */
export function chunksJoin(chunks) {
    let length = 0;
    for (const chunk of chunks) length += chunk.length;
    const bytes = new Uint8Array(length);
    let at = 0;
    for (const chunk of chunks) {
        bytes.set(chunk, at);
        at += chunk.length;
    }
    return bytes;
}
