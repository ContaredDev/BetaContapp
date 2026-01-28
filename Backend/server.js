require("dotenv").config();
const express = require("express");
const routes = require("./src/routes");
const cors = require("cors");


const app = express();
app.use(cors());
const PORT = process.env.PORT || 5000;

app.use(express.json());
app.use("/api", routes);

app.listen(PORT, '192.168.20.22', () => {
    console.log(`Servidor corriendo en http://192.168.20.22:${PORT}`);
});
