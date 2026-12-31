import app from "./app.js";
import { env } from "./config/env.js";
import { prisma } from "./shared/database/prisma.js";

app.get("/db-con-test", async (req, res) => {
  try {
    await prisma.$queryRaw`SELECT 1`;
    res.status(200).json({ success: true });
  } catch (error) {
    console.error("Database connection check failed:", error);
    res.status(503).json({ success: false });
  }
});

app.listen(env.PORT, () => {
  console.log(`App is running at ${env.PORT}`);
});
