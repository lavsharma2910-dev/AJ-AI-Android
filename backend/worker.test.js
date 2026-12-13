import test from "node:test";
import assert from "node:assert/strict";
import worker from "./worker.js";

const originalFetch = globalThis.fetch;
const originalCaches = globalThis.caches;

function installMocks({ gdeltStatus = 200, articles = [] } = {}) {
  let gdeltCalls = 0;
  let geminiCalls = 0;
  let lastSystemInstruction = "";
  let lastGdeltQuery = "";

  globalThis.caches = {
    default: {
      async match() { return null; },
      async put() {}
    }
  };

  globalThis.fetch = async (input, init = {}) => {
    const target = String(input);

    if (target.includes("api.gdeltproject.org")) {
      gdeltCalls += 1;
      lastGdeltQuery = new URL(target).searchParams.get("query") || "";
      return new Response(JSON.stringify({ articles }), {
        status: gdeltStatus,
        headers: { "Content-Type": "application/json" }
      });
    }

    if (target.includes("generativelanguage.googleapis.com")) {
      geminiCalls += 1;
      const requestBody = JSON.parse(init.body);
      lastSystemInstruction = requestBody.systemInstruction.parts[0].text;
      return new Response(JSON.stringify({
        candidates: [{
          content: {
            parts: [{ text: "AJ test response" }]
          }
        }]
      }), {
        status: 200,
        headers: { "Content-Type": "application/json" }
      });
    }

    throw new Error("Unexpected outbound URL in test: " + target);
  };

  return {
    counts: () => ({ gdeltCalls, geminiCalls }),
    systemInstruction: () => lastSystemInstruction,
    gdeltQuery: () => lastGdeltQuery
  };
}

async function sendChat(message) {
  const request = new Request("https://aj-ai-backend.test/chat", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ message, history: [] })
  });
  const result = await worker.fetch(request, { GEMINI_API_KEY: "test-only-key" });
  return { status: result.status, body: await result.json() };
}

test("Roman Hindi live-news request fetches recent article metadata and supplies exact source links", async () => {
  const mocks = installMocks({
    articles: [{
      title: "India announces a new public programme",
      url: "https://news.example.test/india-update",
      domain: "news.example.test",
      seendate: "20261213T120000Z",
      language: "English",
      sourcecountry: "India"
    }]
  });

  try {
    const result = await sendChat("aaj India ki taaza khabar batao");
    assert.equal(result.status, 200);
    assert.equal(result.body.liveSearch.attempted, true);
    assert.equal(result.body.liveSearch.success, true);
    assert.equal(result.body.liveSearch.sourceCount, 1);
    assert.equal(mocks.counts().gdeltCalls, 1);
    assert.equal(mocks.counts().geminiCalls, 1);
    assert.match(mocks.systemInstruction(), /India announces a new public programme/);
    assert.match(mocks.systemInstruction(), /https:\/\/news\.example\.test\/india-update/);
    assert.match(mocks.systemInstruction(), /Do not claim to have read the full articles/);
  } finally {
    globalThis.fetch = originalFetch;
    if (originalCaches === undefined) delete globalThis.caches;
    else globalThis.caches = originalCaches;
  }
});

test("ordinary digital-help question does not call the live-news provider", async () => {
  const mocks = installMocks();

  try {
    const result = await sendChat("How do I write a Flutter button?");
    assert.equal(result.status, 200);
    assert.equal(result.body.liveSearch.attempted, false);
    assert.equal(mocks.counts().gdeltCalls, 0);
    assert.equal(mocks.counts().geminiCalls, 1);
  } finally {
    globalThis.fetch = originalFetch;
    if (originalCaches === undefined) delete globalThis.caches;
    else globalThis.caches = originalCaches;
  }
});

test("weather question is not incorrectly routed to the news provider", async () => {
  const mocks = installMocks();

  try {
    const result = await sendChat("aaj Bikaner ka mausam kaisa hai?");
    assert.equal(result.status, 200);
    assert.equal(result.body.liveSearch.attempted, false);
    assert.equal(mocks.counts().gdeltCalls, 0);
  } finally {
    globalThis.fetch = originalFetch;
    if (originalCaches === undefined) delete globalThis.caches;
    else globalThis.caches = originalCaches;
  }
});

test("provider rate limit is disclosed instead of inventing live headlines", async () => {
  const mocks = installMocks({ gdeltStatus: 429 });

  try {
    const result = await sendChat("latest news about India");
    assert.equal(result.status, 200);
    assert.equal(result.body.liveSearch.attempted, true);
    assert.equal(result.body.liveSearch.success, false);
    assert.equal(result.body.liveSearch.sourceCount, 0);
    assert.match(mocks.systemInstruction(), /LIVE NEWS SEARCH STATUS: unavailable/);
  } finally {
    globalThis.fetch = originalFetch;
    if (originalCaches === undefined) delete globalThis.caches;
    else globalThis.caches = originalCaches;
  }
});

test("live news search removes email addresses and phone-like numbers from the external query", async () => {
  const mocks = installMocks();

  try {
    const result = await sendChat("latest news about India contact user@example.com 9876543210");
    assert.equal(result.status, 200);
    assert.match(mocks.gdeltQuery(), /India/);
    assert.doesNotMatch(mocks.gdeltQuery(), /user@example\\.com|9876543210/);
  } finally {
    globalThis.fetch = originalFetch;
    if (originalCaches === undefined) delete globalThis.caches;
    else globalThis.caches = originalCaches;
  }
});
