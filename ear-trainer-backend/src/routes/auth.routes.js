const express = require("express");
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const pool = require("../db");

const router = express.Router();

router.post("/register", async (req, res) => {
  const { email, password, displayName } = req.body || {};
  if (!email || !password) return res.status(400).json({ error: "email/password required" });

  const password_hash = await bcrypt.hash(password, 10);
  try {
    const [r] = await pool.query(
      "INSERT INTO users (email, password_hash, display_name) VALUES (?,?,?)",
      [email, password_hash, displayName || null]
    );
    const uid = r.insertId;
    const token = jwt.sign({ uid, email }, process.env.JWT_SECRET, { expiresIn: "30d" });
    return res.json({ token, user: { id: uid, email, displayName: displayName || null } });
  } catch (e) {
    if (String(e.message).includes("Duplicate")) return res.status(409).json({ error: "Email already exists" });
    return res.status(500).json({ error: "Server error" });
  }
});

router.post("/login", async (req, res) => {
  const { email, password } = req.body || {};
  if (!email || !password) return res.status(400).json({ error: "email/password required" });

  const [rows] = await pool.query("SELECT id, email, password_hash, display_name FROM users WHERE email=?", [email]);
  if (!rows.length) return res.status(401).json({ error: "Invalid credentials" });

  const user = rows[0];
  const ok = await bcrypt.compare(password, user.password_hash);
  if (!ok) return res.status(401).json({ error: "Invalid credentials" });

  const token = jwt.sign({ uid: user.id, email: user.email }, process.env.JWT_SECRET, { expiresIn: "30d" });
  return res.json({ token, user: { id: user.id, email: user.email, displayName: user.display_name } });
});

module.exports = router;
