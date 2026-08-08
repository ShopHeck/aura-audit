import { afterEach, describe, expect, it, vi } from "vitest";
import worker from "../src/index";

const baseEnv = {
  APP_ENV: "test",
  OPENAI_MODEL: "gpt-4.1-mini",
  OPENAI_API_KEY: "test-openai-key",
};

describe("Aura Audit Worker M2 endpoints", () => {
  afterEach(() => {
    vi.unstubAllGlobals();
  });

  it("returns health with configured service flags", async () => {
    const env = createEnv();
    const response = await worker.fetch(
      new Request("https://worker.test/v1/health"),
      env as unknown as Env,
    );

    expect(response.status).toBe(200);
    await expect(response.json()).resolves.toEqual({
      ok: true,
      environment: "test",
      services: {
        d1: true,
        kv: true,
        r2: true,
        aiGateway: true,
      },
    });
  });

  it("returns safe audit modes", async () => {
    const env = createEnv();
    const response = await worker.fetch(
      new Request("https://worker.test/v1/modes"),
      env as unknown as Env,
    );

    expect(response.status).toBe(200);
    const body = await response.json() as { modes: Array<{ id: string; premium: boolean; description: string }> };
    expect(body.modes.map((mode) => mode.id)).toContain("classic");
    expect(body.modes.every((mode) => !mode.description.toLowerCase().includes("attractiveness"))).toBe(true);
  });

  it("responds to CORS preflight", async () => {
    const env = createEnv();
    const response = await worker.fetch(
      new Request("https://worker.test/v1/modes", { method: "OPTIONS" }),
      env as unknown as Env,
    );

    expect(response.status).toBe(204);
    expect(response.headers.get("Access-Control-Allow-Methods")).toContain("GET");
  });

  it("creates an audit through AI Gateway with strict JSON schema", async () => {
    const recorder = createD1Recorder();
    const safeAIResult = {
      title: "Cosmic Side Quest Energy",
      subtitle: "A fictional read with highly specific snack-finding energy.",
      signals: [
        "Finds the fun button in normal situations.",
        "Has a suspiciously accurate playlist for errands.",
        "Would be trusted with the group chat lore.",
      ],
      dailyQuest: "Give one boring task a dramatic title.",
      sharePrompt: "Post the card, not the selfie.",
      palette: [
        { red: 0.16, green: 0.28, blue: 0.86 },
        { red: 0.0, green: 0.7, blue: 0.64 },
        { red: 1.0, green: 0.63, blue: 0.22 },
      ],
    };

    let aiRequestBody: Record<string, unknown> | undefined;
    let aiRequestHeaders: Headers | undefined;
    let aiGatewayOptions: Record<string, unknown> | undefined;
    const env = createEnv({
      DB: recorder.database,
      AI: {
        gateway() {
          return {
            async run(
              request: { query: Record<string, unknown>; headers: Record<string, string> },
              options: Record<string, unknown>,
            ) {
              aiRequestBody = request.query;
              aiRequestHeaders = new Headers(request.headers);
              aiGatewayOptions = options;
              return Response.json({
                choices: [
                  {
                    message: {
                      content: JSON.stringify(safeAIResult),
                    },
                  },
                ],
              });
            },
          };
        },
      },
    });

    const imageBase64 = "a".repeat(1_200);
    const response = await worker.fetch(
      new Request("https://worker.test/v1/audits", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          installId: "install-12345",
          mode: "classic",
          imageBase64,
          imageMimeType: "image/jpeg",
        }),
      }),
      env as unknown as Env,
    );

    expect(response.status).toBe(200);
    const body = await response.json() as { auditId: string; result: typeof safeAIResult };
    expect(body.auditId).toHaveLength(36);
    expect(body.result).toEqual(safeAIResult);
    expect(aiRequestBody?.response_format).toMatchObject({
      type: "json_schema",
      json_schema: {
        name: "aura_audit_result",
        strict: true,
      },
    });
    expect(aiRequestHeaders?.get("cf-aig-collect-log-payload")).toBe("false");
    expect(aiRequestHeaders?.get("cf-aig-skip-cache")).toBe("true");
    expect(aiGatewayOptions).toEqual({
      gateway: {
        id: "default",
        collectLog: false,
        skipCache: true,
      },
    });
    expect(JSON.stringify(recorder.statements)).not.toContain(imageBase64);
  });

  it("rate limits audit generation before calling AI", async () => {
    const aiFetch = vi.fn();
    vi.stubGlobal("fetch", aiFetch);
    const env = createEnv({
      AUDIT_RATE_LIMITER: {
        limit: vi.fn(async () => ({ success: false })),
      },
    });

    const response = await worker.fetch(
      new Request("https://worker.test/v1/audits", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "CF-Connecting-IP": "203.0.113.10",
        },
        body: JSON.stringify({
          installId: "install-12345",
          mode: "classic",
          imageBase64: "r".repeat(1_200),
          imageMimeType: "image/jpeg",
        }),
      }),
      env as unknown as Env,
    );

    expect(response.status).toBe(429);
    expect(aiFetch).not.toHaveBeenCalled();
  });

  it("uses the safety fallback before returning or storing unsafe AI text", async () => {
    const recorder = createD1Recorder();
    const env = createEnv({ DB: recorder.database });
    vi.stubGlobal("fetch", vi.fn(async () => Response.json({
      choices: [
        {
          message: {
            content: JSON.stringify({
              title: "Ugly Aura",
              subtitle: "This unsafe response should never reach the app.",
              signals: ["Ugly joke one.", "Ugly joke two.", "Ugly joke three."],
              dailyQuest: "Mention ugly again.",
              sharePrompt: "Unsafe ugly caption.",
              palette: [
                { red: 0.2, green: 0.2, blue: 0.2 },
                { red: 0.3, green: 0.3, blue: 0.3 },
                { red: 0.4, green: 0.4, blue: 0.4 },
              ],
            }),
          },
        },
      ],
    })));

    const response = await worker.fetch(
      new Request("https://worker.test/v1/audits", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          installId: "install-12345",
          mode: "classic",
          imageBase64: "b".repeat(1_200),
          imageMimeType: "image/png",
        }),
      }),
      env as unknown as Env,
    );

    expect(response.status).toBe(200);
    const body = await response.json() as { result: { title: string; subtitle: string; signals: string[] } };
    const returnedText = JSON.stringify(body.result).toLowerCase();
    const storedText = JSON.stringify(recorder.statements).toLowerCase();
    expect(body.result.title).toBe("Vibe Check Redirected");
    expect(returnedText).not.toContain("ugly");
    expect(storedText).not.toContain("ugly");
  });
});

function createEnv(overrides: Record<string, unknown> = {}) {
  return {
    ...baseEnv,
    CONFIG_KV: {},
    SHARE_CARDS: {},
    AI: {
      gateway() {
        return {
          async run(
            request: { headers: Record<string, string>; query: Record<string, unknown> },
          ) {
            return fetch("https://gateway.ai.cloudflare.com/v1/example/default/openai/chat/completions", {
              method: "POST",
              headers: request.headers,
              body: JSON.stringify(request.query),
            });
          },
        };
      },
    },
    DB: createD1Recorder().database,
    AUDIT_RATE_LIMITER: {
      async limit() {
        return { success: true };
      },
    },
    ...overrides,
  };
}

function createD1Recorder() {
  const statements: Array<{ sql: string; values: unknown[] }> = [];
  const database = {
    prepare(sql: string) {
      return {
        bind(...values: unknown[]) {
          statements.push({ sql, values });
          return {
            async first() {
              return null;
            },
            async run() {
              return { success: true };
            },
          };
        },
      };
    },
  };

  return { database, statements };
}
