require("dotenv").config();
const pool = require("../src/db");

function randInt(a, b) { return Math.floor(Math.random() * (b - a + 1)) + a; }

// ✅ allowed midi range is only the keys you have sound for + piano UI
const ALLOWED = [60,61,62,63,64,65,66,67,68,69,70,71];

// ✅ generate 5 notes only from allowed keys
function generateFiveNotes() {
  let notes = [];
  while (notes.length < 5) {
    notes.push(ALLOWED[randInt(0, ALLOWED.length - 1)]);
  }
  return notes;
}

async function insertQuestion(notes) {
  const prompt = { notes }; // only notes
  const answer = { notes };

  await pool.query(
    "INSERT INTO questions (type, category, difficulty, prompt_json, answer_json) VALUES (?,?,?,?,?)",
    ["melody", "fiveNotes", 1, JSON.stringify(prompt), JSON.stringify(answer)]
  );
}

async function run() {
  // ✅ delete everything old
  await pool.query("DELETE FROM attempts");
  await pool.query("DELETE FROM skills");
  await pool.query("DELETE FROM questions");

  // ✅ insert new 40 questions
  for (let i = 0; i < 40; i++) {
    const notes = generateFiveNotes();
    await insertQuestion(notes);
  }

  console.log("Seeded ONLY 5-note melodies in range 60–71 ✅");
  process.exit(0);
}

run().catch(e => { console.error(e); process.exit(1); });
