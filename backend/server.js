const app = require("./app");
const env = require("./config/env");

app.listen(env.PORT, "0.0.0.0", () => {
  console.log(`✅ MISASI API running on http://0.0.0.0:${env.PORT}`);
  console.log(`   Env: ${env.NODE_ENV}`);
  console.log(`   DB: ${env.DB_NAME}@${env.DB_HOST}:${env.DB_PORT}`);
});
