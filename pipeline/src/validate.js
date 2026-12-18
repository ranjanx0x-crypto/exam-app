// Same content rules as packages/core (Dart). Keep in sync with
// packages/core/lib/src/models.dart (Question.fromMap, isValidId).

export const ID_PATTERN = /^[a-z0-9][a-z0-9_-]{0,63}$/;
export const CATEGORIES = ['odisha_state', 'central_govt', 'entrance', 'school_board', 'other'];
export const LANGUAGES = ['en', 'or'];
export const DIFFICULTIES = ['easy', 'medium', 'hard'];

export function isValidId(id) {
  return typeof id === 'string' && ID_PATTERN.test(id);
}

/** Turns any name into a valid id (ASCII slug), unique against `taken`. */
export function slugify(text, taken = new Set(), fallback = 'item') {
  let base = String(text ?? '')
    .toLowerCase()
    .normalize('NFKD')
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '')
    .slice(0, 56);
  if (!base || !/^[a-z0-9]/.test(base)) base = fallback;
  let id = base;
  for (let n = 2; taken.has(id); n++) id = `${base}-${n}`;
  return id;
}

/** Throws Error with a reason if the question would be rejected by the app. */
export function validateQuestion(q) {
  if (!q || typeof q !== 'object') throw new Error('not an object');
  if (typeof q.id !== 'string' || !q.id) throw new Error('missing id');
  const text = typeof q.text === 'string' ? q.text.trim() : '';
  if (!text) throw new Error('empty text');
  if (!Array.isArray(q.options) || q.options.some((o) => typeof o !== 'string' || !o.trim())) {
    throw new Error('options must be non-empty strings');
  }
  const options = q.options.map((o) => o.trim());
  if (options.length < 2 || options.length > 6) throw new Error('needs 2-6 options');
  if (new Set(options).size !== options.length) throw new Error('duplicate options');
  if (!Number.isInteger(q.correctIndex) || q.correctIndex < 0 || q.correctIndex >= options.length) {
    throw new Error('correctIndex out of range');
  }
  const explanation = typeof q.explanation === 'string' ? q.explanation.trim() : '';
  if (/\uFFFD/.test(text + options.join('') + explanation)) throw new Error('broken characters (U+FFFD)');
  if (q.difficulty !== undefined && !DIFFICULTIES.includes(q.difficulty)) throw new Error(`bad difficulty ${q.difficulty}`);
  return {
    id: q.id,
    text,
    options,
    correctIndex: q.correctIndex,
    ...(explanation ? { explanation } : {}),
    difficulty: q.difficulty ?? 'medium',
  };
}

/** Normalised text used to spot duplicate questions across sets. */
export function questionKey(text) {
  return String(text).toLowerCase().normalize('NFKC').replace(/[\s\p{P}]+/gu, ' ').trim();
}

/** LocalizedText map with only non-empty values; requires English. */
export function localized(en, or) {
  const m = {};
  if (typeof en === 'string' && en.trim()) m.en = en.trim();
  if (typeof or === 'string' && or.trim()) m.or = or.trim();
  if (!m.en) throw new Error('English text required');
  return m;
}

/** Options that only make sense in their written position ("All of the above"). */
const ORDER_BOUND = /\babove\b|ଉପରୋକ୍ତ/i;

/**
 * Deterministically shuffles a question's options (seeded by its text) so the
 * correct answer is not always in the same slot. Questions with order-bound
 * options are left as written. Returns a new { options, correctIndex }.
 */
export function shuffleOptions(text, options, correctIndex) {
  if (!Array.isArray(options) || options.some((o) => ORDER_BOUND.test(String(o)))) {
    return { options, correctIndex };
  }
  let h = 2166136261;
  for (const ch of String(text)) h = Math.imul(h ^ ch.codePointAt(0), 16777619) >>> 0;
  const order = options.map((_, i) => i);
  for (let i = order.length - 1; i > 0; i--) {
    h = Math.imul(h ^ (h >>> 15), 2246822507) >>> 0;
    const j = h % (i + 1);
    [order[i], order[j]] = [order[j], order[i]];
  }
  return { options: order.map((i) => options[i]), correctIndex: order.indexOf(correctIndex) };
}
