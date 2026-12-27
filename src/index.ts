import express from "express";
import "dotenv/config";

const PORT = process.env.PORT || 5000;

const app = express();

app.get("/", (req, res) => {
  res.send("Basic SetUp Done");
});

app.listen(PORT, () => {
  console.log(`App is running at ${PORT}`);
});
