import app from "./app.js";

const PORT = Number(process.env.PORT ?? 3000);

const startServer = () => {
  app.listen(PORT, () =>
    console.log(`SERVER is running on port: http://localhost:3000:${PORT}`),
  );
};

startServer();
