const express = require("express");
const path = require("path");

const app = express();
const PORT = process.env.PORT || 3000;
// Address of the Flask backend (set it when the backend runs somewhere else)
const BACKEND_URL = process.env.BACKEND_URL || "http://localhost:5000";

app.set("view engine", "ejs");
app.set("views", path.join(__dirname, "views"));
app.use(express.urlencoded({ extended: true }));
app.use(express.static(path.join(__dirname, "public")));

app.get("/", (req, res) => {
  res.render("index", { success: null, error: null, name: "", email: "" });
});

// The form posts here; Express forwards the data to the Flask backend
app.post("/submit", async (req, res) => {
  const name = (req.body.name || "").trim();
  const email = (req.body.email || "").trim();

  try {
    const response = await fetch(`${BACKEND_URL}/submit`, {
      method: "POST",
      headers: { "Content-Type": "application/x-www-form-urlencoded" },
      body: new URLSearchParams({ name, email }),
    });
    const result = await response.json();

    if (response.ok) {
      return res.render("index", { success: result.message, error: null, name: "", email: "" });
    }
    return res.render("index", { success: null, error: result.message, name, email });
  } catch (err) {
    return res.render("index", {
      success: null,
      error: `Could not reach the backend at ${BACKEND_URL} (${err.message})`,
      name,
      email,
    });
  }
});

// Shows the JSON list that the backend returns from /api
app.get("/api", async (req, res) => {
  try {
    const response = await fetch(`${BACKEND_URL}/api`);
    res.json(await response.json());
  } catch (err) {
    res.status(502).json({ error: `Backend not reachable: ${err.message}` });
  }
});

app.listen(PORT, "0.0.0.0", () => {
  console.log(`Frontend running on port ${PORT}, backend = ${BACKEND_URL}`);
});
