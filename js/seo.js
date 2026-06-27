/**
 * SEO — canonical, Open Graph URL e imagens absolutas
 */
(function () {
  const cfg = window.SiteConfig || {};
  const dominio = (cfg.dominio || window.location.origin).replace(/\/$/, '');

  const path = window.location.pathname.replace(/\/$/, '') || '/';
  const pageUrl = dominio + (path === '/index.html' ? '/' : path);

  function setMeta(attr, name, content) {
    let el = document.querySelector(`meta[${attr}="${name}"]`);
    if (!el) {
      el = document.createElement('meta');
      el.setAttribute(attr, name);
      document.head.appendChild(el);
    }
    el.setAttribute('content', content);
  }

  let canonical = document.querySelector('link[rel="canonical"]');
  if (!canonical) {
    canonical = document.createElement('link');
    canonical.rel = 'canonical';
    document.head.appendChild(canonical);
  }
  canonical.href = pageUrl;

  setMeta('property', 'og:url', pageUrl);
  setMeta('property', 'og:site_name', 'Leonardo Ribeiro Fotografia');

  const heroPath = cfg.heroImage || 'banners/hero.jpg';
  const heroUrl = heroPath.startsWith('/') ? heroPath : '/' + heroPath;

  const ogImage = document.querySelector('meta[property="og:image"]');
  if (ogImage) {
    const src = ogImage.getAttribute('content');
    if (src && src.startsWith('/')) {
      ogImage.setAttribute('content', dominio + src);
    } else if (src && !src.startsWith('http')) {
      ogImage.setAttribute('content', dominio + heroUrl);
    }
  } else {
    setMeta('property', 'og:image', dominio + heroUrl);
  }
})();
