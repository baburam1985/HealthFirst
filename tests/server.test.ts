import { createServer } from "node:http";
import type { AddressInfo } from "node:net";
import { describe, expect, it } from "vitest";
import { handleRequest } from "../src/server.js";

describe("handleRequest (integration)", () => {
  it("serves product JSON", async () => {
    const server = createServer(handleRequest);
    await new Promise<void>((resolve) =>
      server.listen(0, "127.0.0.1", resolve),
    );
    const addr = server.address() as AddressInfo;
    const url = `http://127.0.0.1:${addr.port}/v1/retailers/walmart/products/0000000001001`;
    const res = await fetch(url);
    expect(res.status).toBe(200);
    const json = (await res.json()) as {
      gtin: string;
      score: { value: number };
    };
    expect(json.gtin).toBe("0000000001001");
    expect(json.score.value).toBeTypeOf("number");
    await new Promise<void>((resolve, reject) =>
      server.close((err) => (err ? reject(err) : resolve())),
    );
  });
});
