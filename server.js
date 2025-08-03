const express = require('express');
const app = express();
const port = 3000;

app.use(express.static('public')); // твоя папка з сайтом

app.listen(port, () => {
  console.log(`Сервер працює: http://localhost:${port}`);
});
