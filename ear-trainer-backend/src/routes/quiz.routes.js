const express = require("express");
const pool = require("../db");
const auth = require("../middleware/auth");

const router = express.Router();

/**
 * ✅ Utility:
 * Count correct notes including duplicates (multiset match)
 * Example:
 * expected = [60,60,62]
 * user     = [60,62,60]  -> correct = 3
 */
function countMatches(expected, user) {
  const map = new Map();

  for (const n of expected) {
    map.set(n, (map.get(n) || 0) + 1);
  }

  let correct = 0;

  for (const n of user) {
    if (map.has(n)) {
      correct++;
      map.set(n, map.get(n) - 1);
      if (map.get(n) === 0) map.delete(n);
    }
  }

  return correct;
}

/**
 * ✅ Utility:
 * Melody mode = order matters
 * Count how many positions match exactly
 */
function countOrderedMatches(expected, user) {
  let correct = 0;
  const len = Math.min(expected.length, user.length);

  for (let i = 0; i < len; i++) {
    if (expected[i] === user[i]) correct++;
  }
  return correct;
}

// ✅ Always return melody questions
router.get("/next", auth, async (req, res) => {
  const [rows] = await pool.query(
    "SELECT id, type, category, difficulty, prompt_json FROM questions WHERE type='melody' ORDER BY RAND() LIMIT 1"
  );

  if (!rows.length) {
    return res.status(404).json({ error: "No questions found. Run npm run seed." });
  }

  const q = rows[0];

  res.json({
    question: {
      id: q.id,
      type: q.type,
      category: q.category,
      difficulty: q.difficulty,
      prompt: JSON.parse(q.prompt_json),
    }
  });
});

// ✅ Submit: return X/5 correct (handles repeated notes)
router.post("/submit", auth, async (req, res) => {
  const { questionId, userAnswerNotes } = req.body || {};

  if (!questionId || !Array.isArray(userAnswerNotes)) {
    return res.status(400).json({ error: "questionId and userAnswerNotes required" });
  }

  const [rows] = await pool.query(
    "SELECT id, prompt_json FROM questions WHERE id=?",
    [questionId]
  );

  if (!rows.length) return res.status(404).json({ error: "Question not found" });

  const q = rows[0];
  const correctNotes = JSON.parse(q.prompt_json).notes || [];

  // ✅ melody = order matters
  const correctCount = countOrderedMatches(correctNotes, userAnswerNotes);

  const total = correctNotes.length;
  const isCorrect =
    userAnswerNotes.length === correctNotes.length &&
    correctCount === total;

  await pool.query(
    "INSERT INTO attempts (user_id, question_id, user_answer_json, is_correct) VALUES (?,?,?,?)",
    [req.user.id, questionId, JSON.stringify({ notes: userAnswerNotes }), isCorrect]
  );

  res.json({ isCorrect, correctCount, total });
});

module.exports = router;
