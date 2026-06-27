/**
 * Lightbox profissional — estilo Lightroom / Adobe Portfolio
 * Suporta: teclado (← → Esc), zoom no celular, navegação por setas
 */
const Lightbox = (function () {
  let photos = [];
  let currentIndex = 0;
  let touchStartX = 0;
  let touchStartY = 0;
  let initialPinchDistance = 0;
  let isZoomed = false;

  const lightbox = document.getElementById('lightbox');
  const image = document.getElementById('lightboxImage');
  const counter = document.getElementById('lightboxCounter');
  const btnClose = document.getElementById('lightboxClose');
  const btnPrev = document.getElementById('lightboxPrev');
  const btnNext = document.getElementById('lightboxNext');

  if (!lightbox) return { open: () => {}, init: () => {} };

  function show(index) {
    if (index < 0 || index >= photos.length) return;
    currentIndex = index;
    isZoomed = false;
    image.classList.remove('zoomed');
    image.src = photos[currentIndex];
    image.alt = `Foto ${currentIndex + 1}`;
    counter.textContent = `${currentIndex + 1} / ${photos.length}`;
    btnPrev.style.visibility = currentIndex === 0 ? 'hidden' : 'visible';
    btnNext.style.visibility = currentIndex === photos.length - 1 ? 'hidden' : 'visible';
  }

  function open(photoList, startIndex) {
    photos = photoList;
    currentIndex = startIndex || 0;
    show(currentIndex);
    lightbox.classList.add('active');
    document.body.classList.add('lightbox-open');
  }

  function close() {
    lightbox.classList.remove('active');
    document.body.classList.remove('lightbox-open');
    image.src = '';
    isZoomed = false;
    image.classList.remove('zoomed');
  }

  function prev() {
    if (currentIndex > 0) show(currentIndex - 1);
  }

  function next() {
    if (currentIndex < photos.length - 1) show(currentIndex + 1);
  }

  function toggleZoom(e) {
    if (window.innerWidth > 768) {
      isZoomed = !isZoomed;
      image.classList.toggle('zoomed', isZoomed);
    }
  }

  function getPinchDistance(touches) {
    const dx = touches[0].clientX - touches[1].clientX;
    const dy = touches[0].clientY - touches[1].clientY;
    return Math.sqrt(dx * dx + dy * dy);
  }

  btnClose.addEventListener('click', close);
  btnPrev.addEventListener('click', prev);
  btnNext.addEventListener('click', next);

  lightbox.addEventListener('click', (e) => {
    if (e.target === lightbox) close();
  });

  image.addEventListener('click', toggleZoom);

  document.addEventListener('keydown', (e) => {
    if (!lightbox.classList.contains('active')) return;
    if (e.key === 'Escape') close();
    if (e.key === 'ArrowLeft') prev();
    if (e.key === 'ArrowRight') next();
  });

  image.addEventListener('touchstart', (e) => {
    if (e.touches.length === 2) {
      initialPinchDistance = getPinchDistance(e.touches);
    } else if (e.touches.length === 1) {
      touchStartX = e.touches[0].clientX;
      touchStartY = e.touches[0].clientY;
    }
  }, { passive: true });

  image.addEventListener('touchmove', (e) => {
    if (e.touches.length === 2) {
      const distance = getPinchDistance(e.touches);
      if (initialPinchDistance > 0) {
        const scale = distance / initialPinchDistance;
        if (scale > 1.3) {
          isZoomed = true;
          image.classList.add('zoomed');
        } else if (scale < 0.7) {
          isZoomed = false;
          image.classList.remove('zoomed');
        }
      }
    }
  }, { passive: true });

  image.addEventListener('touchend', (e) => {
    if (e.changedTouches.length === 1 && !isZoomed) {
      const diffX = e.changedTouches[0].clientX - touchStartX;
      const diffY = e.changedTouches[0].clientY - touchStartY;
      if (Math.abs(diffX) > Math.abs(diffY) && Math.abs(diffX) > 60) {
        if (diffX > 0) prev();
        else next();
      }
    }
    initialPinchDistance = 0;
  }, { passive: true });

  return { open, close };
})();
