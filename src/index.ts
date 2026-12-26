import express from "express";

const PORT = 3000;

const app = express();

app.get("/", (req, res) => {
  res.send("Basic SetUp Done");
});

app.listen(PORT, () => {
  console.log(`App is running at ${PORT}`);
});
