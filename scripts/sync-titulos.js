const fs = require('fs');
const path = require('path');

const root = path.join(__dirname, '..');
const source = path.join(root, 'content', 'titulos.json');

function readTitle(item) {
  if (typeof item === 'string') return item;
  if (item && item.titulo) return item.titulo;
  return '';
}

if (!fs.existsSync(source)) {
  console.log('content/titulos.json nao encontrado — pulando sync.');
  process.exit(0);
}

const data = JSON.parse(fs.readFileSync(source, 'utf8'));
let count = 0;

Object.entries(data).forEach(([categoria, titulos]) => {
  if (!Array.isArray(titulos)) return;
  titulos.forEach((item, index) => {
    const titulo = readTitle(item);
    if (!titulo) return;
    const albumId = `album${String(index + 1).padStart(2, '0')}`;
    const dir = path.join(root, 'galerias', categoria, albumId);
    if (!fs.existsSync(dir)) return;
    fs.writeFileSync(path.join(dir, 'titulo.txt'), titulo, 'utf8');
    count++;
  });
});

console.log(`Titulos sincronizados: ${count} album(s).`);
