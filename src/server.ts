import "dotenv/config";
import app from "./app.js";
import { prisma } from "./shared/database/prisma.js";

const PORT = process.env.PORT || 5000;

app.get("/db-con-test", async (req, res) => {
  try {
    await prisma.$queryRaw`SELECT 1`;
    res.status(200).json({ success: true });
  } catch (error) {
    console.error("Database connection check failed:", error);
    res.status(503).json({ success: false });
  }
});

app.listen(PORT, () => {
  console.log(`App is running at ${PORT}`);
});
