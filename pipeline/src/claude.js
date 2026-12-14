// Thin wrapper over the Anthropic SDK: structured JSON calls, web research,
// refusal handling and a hard cost cap per run.
import Anthropic from '@anthropic-ai/sdk';
import { betaZodOutputFormat } from '@anthropic-ai/sdk/helpers/beta/zod';

// Claude Opus 5.5 list prices (USD per token). Web search is billed
// separately per search; we count it too.
const PRICE = { input: 4 / 1e6, output: 20 / 1e6, cacheRead: 0.2 / 1e6, webSearch: 10 / 1000 };

export class BudgetExceeded extends Error {}
export class Refused extends Error {}

export class ClaudeClient {
  /**
   * @param {{ model: string, maxUsd: number, client?: Anthropic, log?: (m: string) => void }} opts
   */
  constructor({ model, maxUsd, client, log = console.log }) {
    this.model = model;
    this.maxUsd = maxUsd;
    this.client = client ?? new Anthropic();
    this.log = log;
    this.spentUsd = 0;
    this.calls = 0;
  }

  #account(usage) {
    if (!usage) return;
    const searches = usage.server_tool_use?.web_search_requests ?? 0;
    this.spentUsd +=
      (usage.input_tokens ?? 0) * PRICE.input +
      (usage.output_tokens ?? 0) * PRICE.output +
      (usage.cache_read_input_tokens ?? 0) * PRICE.cacheRead +
      searches * PRICE.webSearch;
    this.calls++;
  }

  #checkBudget() {
    if (this.spentUsd >= this.maxUsd) {
      throw new BudgetExceeded(`Run budget $${this.maxUsd} reached ($${this.spentUsd.toFixed(2)} spent)`);
    }
  }

  #common() {
    return {
      model: this.model,
      // Re-run on another model if a safety classifier declines.
      betas: ['server-side-fallback-2026-07-01'],
      fallbacks: 'default',
    };
  }

  /**
   * One structured call. Returns data matching the zod `schema`.
   * @template T
   * @param {{ system: string, prompt: string, schema: import('zod').ZodType<T>, effort?: string, maxTokens?: number }} p
   * @returns {Promise<T>}
   */
  async json({ system, prompt, schema, effort = 'medium', maxTokens = 16000 }) {
    this.#checkBudget();
    const res = await this.client.beta.messages.parse({
      ...this.#common(),
      max_tokens: maxTokens,
      system,
      messages: [{ role: 'user', content: prompt }],
      output_config: { effort, format: betaZodOutputFormat(schema) },
    });
    this.#account(res.usage);
    if (res.stop_reason === 'refusal') throw new Refused(res.stop_details?.category ?? 'refused');
    if (res.stop_reason === 'max_tokens') throw new Error('Response hit max_tokens');
    if (!res.parsed_output) throw new Error('No parsed output');
    return res.parsed_output;
  }

  /**
   * Free-text research using web search (official sources). Returns the
   * text plus the URLs it cited/visited.
   */
  async research({ system, prompt, maxSearches = 5, maxTokens = 16000 }) {
    this.#checkBudget();
    const messages = [{ role: 'user', content: prompt }];
    const tools = [{ type: 'web_search_20260318', name: 'web_search', max_uses: maxSearches }];
    let res;
    // Server tools may pause a long turn; resume a few times.
    for (let i = 0; i < 4; i++) {
      res = await this.client.beta.messages.create({
        ...this.#common(),
        max_tokens: maxTokens,
        system,
        tools,
        output_config: { effort: 'medium' },
        messages,
      });
      this.#account(res.usage);
      if (res.stop_reason !== 'pause_turn') break;
      messages.push({ role: 'assistant', content: res.content });
    }
    if (res.stop_reason === 'refusal') throw new Refused(res.stop_details?.category ?? 'refused');
    const text = res.content.filter((b) => b.type === 'text').map((b) => b.text).join('\n').trim();
    const urls = new Set();
    for (const b of res.content) {
      if (b.type === 'web_search_tool_result' && Array.isArray(b.content)) {
        for (const r of b.content) if (r.url) urls.add(r.url);
      }
      if (b.type === 'text') for (const c of b.citations ?? []) if (c.url) urls.add(c.url);
    }
    if (!text) throw new Error('Research returned no text');
    return { text, sources: [...urls].slice(0, 10) };
  }
}
