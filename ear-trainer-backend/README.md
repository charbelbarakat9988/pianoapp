# Ear Trainer Backend (Node.js + Express + MySQL)

## Setup (Windows PowerShell)
1) Create MySQL database + tables using `../mysql/schema.sql` (phpMyAdmin).
2) Copy `.env.example` -> `.env` and edit if needed.
3) Install deps:
   ```
   npm install
   ```
4) Seed questions:
   ```
   npm run seed
   ```
5) Run API:
   ```
   npm run dev
   ```

API: http://localhost:8080
