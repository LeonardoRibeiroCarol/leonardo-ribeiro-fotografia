/**
 * Sistema de galerias — carrega via API Spring Boot ou fallback para pastas
 */
const MAX_ALBUMS = 12;
const MAX_PHOTOS = 15;
const API_BASE = '/api/galerias';

function escapeHtml(text) {
  const div = document.createElement('div');
  div.textContent = text;
  return div.innerHTML;
}

async function fetchText(url) {
  try {
    const res = await fetch(url);
    if (!res.ok) return null;
    return (await res.text()).trim();
  } catch {
    return null;
  }
}

async function imageExists(url) {
  return new Promise(resolve => {
    const img = new Image();
    img.onload = () => resolve(true);
    img.onerror = () => resolve(false);
    img.src = url + '?t=' + Date.now();
  });
}

async function loadAlbumsFromApi(category) {
  try {
    const res = await fetch(`${API_BASE}/${category}/albums`);
    if (!res.ok) return null;
    const albums = await res.json();
    return albums.map(album => ({
      id: album.id,
      title: album.title,
      cover: album.cover,
      photos: album.photos || []
    }));
  } catch {
    return null;
  }
}

async function loadAlbumPhotos(basePath) {
  const photos = [];
  for (let i = 1; i <= MAX_PHOTOS; i++) {
    const num = String(i).padStart(2, '0');
    const url = `${basePath}/${num}.jpg`;
    if (await imageExists(url)) {
      photos.push(url);
    }
  }
  return photos;
}

async function loadAlbumFromFolders(category, albumNum) {
  const folder = `album${String(albumNum).padStart(2, '0')}`;
  const basePath = `galerias/${category}/${folder}`;
  const defaultTitle = `Álbum ${albumNum}`;

  const title = await fetchText(`${basePath}/titulo.txt`) || defaultTitle;
  const photos = await loadAlbumPhotos(basePath);

  if (photos.length === 0) return null;

  return { id: folder, title, cover: photos[0], photos, basePath };
}

async function loadAllAlbumsFromFolders(category) {
  const albums = [];
  const results = await Promise.all(
    Array.from({ length: MAX_ALBUMS }, (_, i) => loadAlbumFromFolders(category, i + 1))
  );
  results.forEach(album => { if (album) albums.push(album); });
  return albums;
}

async function loadAllAlbums(category) {
  const fromApi = await loadAlbumsFromApi(category);
  if (fromApi !== null) return fromApi;
  return loadAllAlbumsFromFolders(category);
}

function createAlbumCard(album, onClick) {
  const card = document.createElement('article');
  card.className = 'album-card fade-in';
  card.innerHTML = `
    <div class="album-card__cover">
      <img src="${escapeHtml(album.cover)}" alt="${escapeHtml(album.title)}" loading="lazy">
    </div>
    <div class="album-card__body">
      <h3 class="album-card__title">${escapeHtml(album.title)}</h3>
      <span class="album-card__link">
        Ver Álbum
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M5 12h14M12 5l7 7-7 7"/></svg>
      </span>
    </div>
  `;
  card.addEventListener('click', () => onClick(album));
  return card;
}

function renderAlbums(albums, gridEl, onAlbumClick) {
  gridEl.innerHTML = '';
  if (albums.length === 0) {
    gridEl.innerHTML = '<div class="albums-loading">Nenhum álbum encontrado. Acesse o painel admin para adicionar fotos.</div>';
    return;
  }
  albums.forEach((album, i) => {
    const card = createAlbumCard(album, onAlbumClick);
    gridEl.appendChild(card);
    setTimeout(() => card.classList.add('visible'), i * 80);
  });
}

function showAlbumView(album) {
  const listView = document.getElementById('albumsListView');
  const albumView = document.getElementById('albumView');
  const titleEl = document.getElementById('albumTitle');
  const countEl = document.getElementById('albumCount');
  const photosGrid = document.getElementById('photosGrid');

  listView.classList.add('hidden');
  albumView.classList.add('active');
  titleEl.textContent = album.title;
  countEl.textContent = `${album.photos.length} fotos`;
  photosGrid.innerHTML = '';
  window.location.hash = album.id;

  album.photos.forEach((src, index) => {
    const item = document.createElement('div');
    item.className = 'photo-item fade-in';
    const img = document.createElement('img');
    img.src = src;
    img.alt = `${album.title} - Foto ${index + 1}`;
    img.loading = 'lazy';
    item.appendChild(img);
    item.addEventListener('click', () => Lightbox.open(album.photos, index));
    photosGrid.appendChild(item);
    setTimeout(() => item.classList.add('visible'), index * 50);
  });

  window.scrollTo({ top: 0, behavior: 'smooth' });
}

function hideAlbumView() {
  document.getElementById('albumsListView').classList.remove('hidden');
  document.getElementById('albumView').classList.remove('active');
  history.replaceState(null, '', window.location.pathname);
}

async function initGaleria(category) {
  const gridEl = document.getElementById('albumsGrid');
  const btnBack = document.getElementById('btnBack');

  btnBack.addEventListener('click', hideAlbumView);

  const albums = await loadAllAlbums(category);
  renderAlbums(albums, gridEl, showAlbumView);

  const hash = window.location.hash.replace('#', '');
  if (hash) {
    const album = albums.find(a => a.id === hash);
    if (album) showAlbumView(album);
  }
}
