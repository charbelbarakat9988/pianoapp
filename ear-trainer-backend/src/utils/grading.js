// src/utils/grading.js

function countMatches(expected, user) {
  // ✅ counts how many notes match INCLUDING duplicates
  // Example:
  // expected = [60,60,62]
  // user     = [60,62,60]  -> correctCount = 3

  const expectedCount = new Map();

  for (const n of expected) {
    expectedCount.set(n, (expectedCount.get(n) || 0) + 1);
  }

  let correct = 0;

  for (const n of user) {
    if (expectedCount.has(n)) {
      correct++;
      expectedCount.set(n, expectedCount.get(n) - 1);
      if (expectedCount.get(n) === 0) expectedCount.delete(n);
    }
  }

  return correct;
}

function sameMultiset(expected, user) {
  // ✅ exact match INCLUDING duplicates (order doesn't matter)
  if (expected.length !== user.length) return false;

  const expectedCount = new Map();
  for (const n of expected) {
    expectedCount.set(n, (expectedCount.get(n) || 0) + 1);
  }

  for (const n of user) {
    if (!expectedCount.has(n)) return false;
    expectedCount.set(n, expectedCount.get(n) - 1);
    if (expectedCount.get(n) === 0) expectedCount.delete(n);
  }

  return expectedCount.size === 0;
}

function gradeQuestion(question, userAnswerNotes) {
  const ans = question.answer_json;
  const expected = ans.expectedNotes;

  if (!Array.isArray(userAnswerNotes)) {
    return { isCorrect: false, correctCount: 0, total: expected.length };
  }

  // ✅ MELODY MODE: Order matters
  if (question.type === "melody") {
    const total = expected.length;

    let correctCount = 0;
    for (let i = 0; i < Math.min(expected.length, userAnswerNotes.length); i++) {
      if (expected[i] === userAnswerNotes[i]) correctCount++;
    }

    const isCorrect =
      userAnswerNotes.length === expected.length &&
      correctCount === expected.length;

    return { isCorrect, correctCount, total };
  }

  // ✅ INTERVALS / CHORDS / FIVE NOTES: Order does NOT matter, duplicates DO matter
  const correctCount = countMatches(expected, userAnswerNotes);
  const total = expected.length;

  const isCorrect = sameMultiset(expected, userAnswerNotes);

  return { isCorrect, correctCount, total };
}

module.exports = { gradeQuestion };
