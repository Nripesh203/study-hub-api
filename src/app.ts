import express from "express";

const app = express();

app.get("/", (req, res) => {
  res.send("Api working");
});

export default app;
