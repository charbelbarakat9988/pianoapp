const express = require("express");
const pool = require("../db");
const { getWeekKey } = require("../utils/weekKey");

const router = express.Router();

router.get("/weekly", async (req, res) => {
  const wk = getWeekKey(new Date());

  const sql =
    "SELECT lb.user_id, lb.points, u.display_name " +
    "FROM leaderboard_weekly lb " +
    "JOIN users u ON u.id = lb.user_id " +
    "WHERE lb.week_key=? " +
    "ORDER BY lb.points DESC " +
    "LIMIT 20";

  const [rows] = await pool.query(sql, [wk]);
  return res.json({ weekKey: wk, top: rows });
});

module.exports = router;
