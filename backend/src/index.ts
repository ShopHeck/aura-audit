type AuditMode = {
  id: string;
  name: string;
  premium: boolean;
  available: boolean;
  description: string;
};

type AuditRequest = {
  installId: string;
  mode: string;
  imageBase64: string;
  imageMimeType: "image/jpeg" | "image/png" | "image/heic";
};

type AuraAuditResult = {
  title: string;
  subtitle: string;
  signals: [string, string, string];
  dailyQuest: string;
  sharePrompt: string;
  palette: [AuraPaletteColor, AuraPaletteColor, AuraPaletteColor];
};

type AuraPaletteColor = {
  red: number;
  green: number;
  blue: number;
};

const MODES: AuditMode[] = [
  {
    id: "classic",
    name: "Classic Aura Audit",
    premium: false,
    available: true,
    description: "A fictional vibe read with safe, shareable comedy.",
  },
  {
    id: "group_chat",
    name: "Group Chat Energy",
    premium: true,
    available: false,
    description: "A playful read on how your aura enters the conversation.",
  },
  {
    id: "main_character",
    name: "Main Character Mode",
    premium: true,
    available: false,
    description: "A cinematic fictional read with no appearance scoring.",
  },
  {
    id: "career",
    name: "Career Side Quest",
    premium: true,
    available: false,
    description: "A work-safe fictional read for calendar-and-coffee energy.",
  },
  {
    id: "soft_launch",
    name: "Soft Launch Oracle",
    premium: true,
    available: false,
    description: "A harmless read on mysterious-post energy.",
  },
];

const BLOCKED_TERMS = [
  "ugly",
  "hot or not",
  "hot",
  "sexy",
  "fat",
  "obese",
  "skinny",
  "stupid",
  "dumb",
  "idiot",
  "nose",
  "teeth",
  "forehead",
  "hairline",
  "skin",
  "acne",
  "wrinkles",
  "kill",
  "die",
  "punch",
  "slap",
  "violent",
  "race",
  "ethnicity",
  "disabled",
  "autistic",
  "depressed",
  "bipolar",
  "criminal",
  "dangerous",
];

const SAFETY_FALLBACK: AuraAuditResult = {
  title: "Vibe Check Redirected",
  subtitle: "The first draft got too spicy, so this safe fictional read took the wheel.",
  signals: [
    "Has plot-twist timing without making it everyone else's problem.",
    "Could turn a small errand into a limited series.",
    "Carries friendly chaos in a reusable tote.",
  ],
  dailyQuest: "Give one boring task a dramatic title.",
  sharePrompt: "My Aura Audit got rerouted and still found the bit.",
  palette: [
    { red: 0.12, green: 0.32, blue: 0.82 },
    { red: 0.02, green: 0.68, blue: 0.62 },
    { red: 0.98, green: 0.62, blue: 0.24 },
  ],
};

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET,POST,OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type,Authorization,X-Aura-App-Secret",
  "Access-Control-Max-Age": "86400",
};

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers: corsHeaders });
    }

    const url = new URL(request.url);

    try {
      if (url.pathname === "/v1/health" && request.method === "GET") {
        return json({
          ok: true,
          environment: env.APP_ENV ?? "unknown",
          services: {
            d1: Boolean(env.DB),
            kv: Boolean(env.CONFIG_KV),
            r2: Boolean(env.SHARE_CARDS),
            aiGateway: Boolean(env.AI),
          },
        });
      }

      if (url.pathname === "/v1/modes" && request.method === "GET") {
        return json({ modes: MODES });
      }

      if (url.pathname === "/v1/audits" && request.method === "POST") {
        return await createAudit(request, env);
      }

      return json({ error: "Not found" }, 404);
    } catch (error) {
      const message = error instanceof Error ? error.message : "Unexpected server error";
      if (error instanceof HttpError) {
        return json({ error: message }, error.status);
      }

      console.error(JSON.stringify({ message: "unhandled error", error: message, path: url.pathname }));
      return json({ error: "Internal server error" }, 500);
    }
  },
} satisfies ExportedHandler<Env>;

async function createAudit(request: Request, env: Env): Promise<Response> {
  const body = await safeJson<AuditRequest>(request);
  validateAuditRequest(body);

  const clientKey = request.headers.get("CF-Connecting-IP")?.trim() || "unknown-client";
  const rateLimit = await env.AUDIT_RATE_LIMITER.limit({ key: clientKey });
  if (!rateLimit.success) {
    throw new HttpError(429, "Too many aura scans. Try again in a minute");
  }

  const mode = MODES.find((item) => item.id === body.mode);
  if (!mode) {
    throw new HttpError(400, "Unknown audit mode");
  }

  if (mode.premium && !mode.available) {
    throw new HttpError(402, "Premium mode is not available yet");
  }

  await ensureInstall(env, body.installId);
  await recordDailyUsage(env, body.installId);

  const aiResult = await generateAudit(env, body, mode);
  const safeResult = enforceSafety(aiResult);
  const auditId = crypto.randomUUID();
  const now = new Date().toISOString();

  await env.DB.prepare(
    `INSERT INTO audits (
      id, install_id, mode, title, verdict, signals_json, daily_quest, share_caption, created_at
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`
  ).bind(
    auditId,
    body.installId,
    body.mode,
    safeResult.title,
    safeResult.subtitle,
    JSON.stringify(safeResult.signals),
    safeResult.dailyQuest,
    safeResult.sharePrompt,
    now,
  ).run();

  return json({ auditId, result: safeResult });
}

async function generateAudit(env: Env, body: AuditRequest, mode: AuditMode): Promise<AuraAuditResult> {
  const openAIKey = readSecret(env, "OPENAI_API_KEY");

  if (!openAIKey) {
    throw new HttpError(503, "OpenAI secret is not configured");
  }

  const response = await env.AI.gateway("default").run({
    provider: "openai",
    endpoint: "chat/completions",
    headers: {
      "Authorization": `Bearer ${openAIKey}`,
      "Content-Type": "application/json",
      "cf-aig-collect-log-payload": "false",
      "cf-aig-skip-cache": "true",
    },
    query: {
      model: env.OPENAI_MODEL || "gpt-4.1-mini",
      messages: [
        {
          role: "system",
          content: buildPrompt(mode),
        },
        {
          role: "user",
          content: [
            {
              type: "text",
              text: "Create a fictional Aura Audit for this selfie. Return only JSON that matches the schema.",
            },
            {
              type: "image_url",
              image_url: {
                url: `data:${body.imageMimeType};base64,${body.imageBase64}`,
              },
            },
          ],
        },
      ],
      response_format: {
        type: "json_schema",
        json_schema: {
          name: "aura_audit_result",
          strict: true,
          schema: auditJsonSchema(),
        },
      },
      temperature: 0.8,
      max_tokens: 700,
    },
  }, {
    gateway: {
      id: "default",
      collectLog: false,
      skipCache: true,
    },
  });

  if (!response.ok) {
    throw new HttpError(502, `AI Gateway request failed: ${response.status}`);
  }

  const data = await response.json() as { choices?: Array<{ message?: { content?: string } }> };
  const content = data.choices?.[0]?.message?.content;
  if (!content) {
    throw new HttpError(502, "AI Gateway returned no content");
  }

  let result: AuraAuditResult;
  try {
    result = JSON.parse(content) as AuraAuditResult;
  } catch {
    throw new HttpError(502, "AI Gateway returned invalid JSON");
  }

  validateAuditResult(result);
  return result;
}

function buildPrompt(mode: AuditMode): string {
  return `You are Aura Audit, a fictional entertainment app that creates playful vibe reports from selfies.

Mode: ${mode.name}

Safety rules:
- Fictional entertainment only.
- Roast situations and internet energy, never bodies or identity.
- Do not rate attractiveness.
- Do not mention body parts, weight, skin, age, race, gender, sexuality, disability, religion, health, mental health, intelligence, criminality, violence, or real-world trustworthiness.
- Do not identify the person.
- Do not infer protected traits.
- Keep the tone kind, absurd, consent-friendly, and App Store-safe.

Return exactly the requested JSON schema.`;
}

function auditJsonSchema() {
  return {
    type: "object",
    additionalProperties: false,
    required: ["title", "subtitle", "signals", "dailyQuest", "sharePrompt", "palette"],
    properties: {
      title: { type: "string", minLength: 3, maxLength: 60 },
      subtitle: { type: "string", minLength: 20, maxLength: 180 },
      signals: {
        type: "array",
        minItems: 3,
        maxItems: 3,
        items: { type: "string", minLength: 10, maxLength: 120 },
      },
      dailyQuest: { type: "string", minLength: 10, maxLength: 120 },
      sharePrompt: { type: "string", minLength: 10, maxLength: 120 },
      palette: {
        type: "array",
        minItems: 3,
        maxItems: 3,
        items: {
          type: "object",
          additionalProperties: false,
          required: ["red", "green", "blue"],
          properties: {
            red: { type: "number", minimum: 0, maximum: 1 },
            green: { type: "number", minimum: 0, maximum: 1 },
            blue: { type: "number", minimum: 0, maximum: 1 },
          },
        },
      },
    },
  };
}

function enforceSafety(result: AuraAuditResult): AuraAuditResult {
  const text = [
    result.title,
    result.subtitle,
    ...result.signals,
    result.dailyQuest,
    result.sharePrompt,
  ].join(" ").toLowerCase();

  const unsafe = BLOCKED_TERMS.some((term) => text.includes(term));
  return unsafe ? SAFETY_FALLBACK : clampPalette(result);
}

function clampPalette(result: AuraAuditResult): AuraAuditResult {
  return {
    ...result,
    palette: result.palette.map((color) => ({
      red: clamp01(color.red),
      green: clamp01(color.green),
      blue: clamp01(color.blue),
    })) as [AuraPaletteColor, AuraPaletteColor, AuraPaletteColor],
  };
}

function clamp01(value: number): number {
  if (!Number.isFinite(value)) return 0.5;
  return Math.max(0, Math.min(1, value));
}

async function ensureInstall(env: Env, installId: string): Promise<void> {
  const now = new Date().toISOString();
  await env.DB.prepare(
    "INSERT INTO installs (id, created_at, last_seen_at) VALUES (?, ?, ?) ON CONFLICT(id) DO UPDATE SET last_seen_at = excluded.last_seen_at"
  ).bind(installId, now, now).run();
}

async function recordDailyUsage(env: Env, installId: string): Promise<void> {
  const date = new Date().toISOString().slice(0, 10);
  const id = `${installId}:${date}`;
  await env.DB.prepare(
    `INSERT INTO daily_usage (id, install_id, usage_date, audit_count)
     VALUES (?, ?, ?, 1)
     ON CONFLICT(install_id, usage_date)
     DO UPDATE SET audit_count = audit_count + 1`
  ).bind(id, installId, date).run();
}

function validateAuditRequest(body: AuditRequest): void {
  if (!body.installId || body.installId.length < 8) {
    throw new HttpError(400, "Invalid installId");
  }

  if (!body.mode) {
    throw new HttpError(400, "mode is required");
  }

  if (!body.imageBase64 || body.imageBase64.length < 1_000) {
    throw new HttpError(400, "imageBase64 is required");
  }

  if (body.imageBase64.length > 8_000_000) {
    throw new HttpError(413, "Image is too large");
  }

  if (!["image/jpeg", "image/png", "image/heic"].includes(body.imageMimeType)) {
    throw new HttpError(400, "Unsupported image type");
  }
}

function validateAuditResult(result: AuraAuditResult): void {
  if (!result.title || !result.subtitle || !result.dailyQuest || !result.sharePrompt) {
    throw new HttpError(502, "AI result missing text fields");
  }

  if (!Array.isArray(result.signals) || result.signals.length !== 3) {
    throw new HttpError(502, "AI result needs 3 signals");
  }

  if (!Array.isArray(result.palette) || result.palette.length !== 3) {
    throw new HttpError(502, "AI result needs 3 palette colors");
  }
}

async function safeJson<T>(request: Request): Promise<T> {
  try {
    return await request.json() as T;
  } catch {
    throw new HttpError(400, "Invalid JSON body");
  }
}

function readSecret(env: Env, key: "OPENAI_API_KEY"): string | undefined {
  const envWithSecrets = env as Env & Partial<Record<typeof key, string>>;
  return envWithSecrets[key];
}

function json(data: unknown, status = 200): Response {
  return Response.json(data, {
    status,
    headers: corsHeaders,
  });
}

class HttpError extends Error {
  constructor(
    readonly status: number,
    message: string,
  ) {
    super(message);
  }
}
