const express = require("express");
const pool = require("../db");
const auth = require("../middleware/auth");

const router = express.Router();

router.get("/summary", auth, async (req, res) => {
  const [skills] = await pool.query(
    "SELECT type, category, attempts_count, correct_count, rating FROM skills WHERE user_id=? ORDER BY rating ASC",
    [req.user.id]
  );

  const [recent] = await pool.query(
    "SELECT a.id, a.is_correct, a.created_at, q.type, q.category FROM attempts a JOIN questions q ON q.id=a.question_id WHERE a.user_id=? ORDER BY a.created_at DESC LIMIT 20",
    [req.user.id]
  );

  return res.json({ skills, weakest: skills.slice(0, 3), recent });
});

module.exports = router;
