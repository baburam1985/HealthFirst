import http from "node:http";
import { pathToFileURL } from "node:url";
import { getProductDetail } from "./productApi.js";
import { ProductApiError } from "./types.js";

const PORT = Number(process.env.PORT ?? 8787);

export function handleRequest(
  req: http.IncomingMessage,
  res: http.ServerResponse,
): void {
  const url = new URL(req.url ?? "/", `http://${req.headers.host}`);
  const m = /^\/v1\/retailers\/([^/]+)\/products\/([^/]+)$/.exec(url.pathname);
  if (!m || req.method !== "GET") {
    res.writeHead(404, { "content-type": "application/json" });
    res.end(JSON.stringify({ error: "not_found" }));
    return;
  }
  try {
    const body = getProductDetail(m[1], decodeURIComponent(m[2]));
    res.writeHead(200, { "content-type": "application/json" });
    res.end(JSON.stringify(body));
  } catch (e) {
    if (e instanceof ProductApiError) {
      res.writeHead(e.httpStatus, { "content-type": "application/json" });
      res.end(JSON.stringify({ error: e.code, message: e.message }));
      return;
    }
    res.writeHead(500, { "content-type": "application/json" });
    res.end(JSON.stringify({ error: "internal_error" }));
  }
}

export function startServer(): http.Server {
  const server = http.createServer(handleRequest);
  server.listen(PORT, () => {
    process.stderr.write(`healthfirst mock api on :${PORT}\n`);
  });
  return server;
}

const entryScript = process.argv[1];
if (entryScript && import.meta.url === pathToFileURL(entryScript).href) {
  startServer();
}
