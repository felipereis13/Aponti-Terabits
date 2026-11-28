const http = require("node:http");

const port = Number(process.env.PORT || 3000);
const appVersion = process.env.APP_VERSION || "1.0.0";
const nonSensitiveConfig = process.env.PUBLIC_GREETING || "hello-from-terabits";

const server = http.createServer((req, res) => {
  if (req.url === "/health") {
    res.writeHead(200, { "Content-Type": "application/json; charset=utf-8" });
    res.end(
      JSON.stringify({
        status: "ok",
        version: appVersion,
        publicConfig: nonSensitiveConfig
      })
    );
    return;
  }

  res.writeHead(404, { "Content-Type": "application/json; charset=utf-8" });
  res.end(JSON.stringify({ error: "not_found" }));
});

server.listen(port, "0.0.0.0", () => {
  console.log(`Sample app listening on port ${port}`);
});