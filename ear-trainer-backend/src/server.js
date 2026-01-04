require("dotenv").config();
const express = require("express");
const cors = require("cors");

const authRoutes = require("./routes/auth.routes");
const quizRoutes = require("./routes/quiz.routes");
const progressRoutes = require("./routes/progress.routes");
const leaderboardRoutes = require("./routes/leaderboard.routes");

const app = express();
app.use(cors());
app.use(express.json({ limit: "1mb" }));

app.get("/", (req, res) => res.json({ ok: true, name: "Ear Trainer API" }));

app.use("/auth", authRoutes);
app.use("/quiz", quizRoutes);
app.use("/progress", progressRoutes);
app.use("/leaderboard", leaderboardRoutes);

const port = process.env.PORT || 8080;
app.listen(port, () => console.log(`API running on http://localhost:${port}`));
