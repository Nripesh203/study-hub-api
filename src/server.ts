import app from "./app.js";
import { env } from "./config/env.js";

const startServer = () => {
  app.listen(env.PORT, () =>
    console.log(`SERVER is running on port: http://localhost:${env.PORT}`),
  );
};

startServer();
