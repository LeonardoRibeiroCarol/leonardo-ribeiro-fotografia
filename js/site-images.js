/**
 * Aplica imagens configuradas em SiteConfig (hero e estudio)
 */
window.applySiteImages = function () {
  const cfg = window.SiteConfig || {};

  const heroBg = document.querySelector('.hero__bg');
  if (heroBg && cfg.heroImage) {
    heroBg.style.backgroundImage = `url('${cfg.heroImage}')`;
  }

  document.querySelectorAll('.header__logo-img').forEach((img) => {
    if (cfg.logo) img.src = cfg.logo;
  });

  document.querySelectorAll('.site-estudio-img').forEach((img) => {
    if (cfg.estudioImage) img.src = cfg.estudioImage;
  });
};

window.applySiteImages();
