/**
 * Aplica configuracoes do SiteConfig ao rodape e links sociais
 */
window.applySiteConfig = function () {
  const cfg = window.SiteConfig;
  if (!cfg) return;

  const map = {
    '#site-telefone': cfg.telefone,
    '#site-email': cfg.email,
    '#site-cidade': cfg.cidade
  };

  Object.entries(map).forEach(([sel, val]) => {
    document.querySelectorAll(sel).forEach(el => {
      if (val) el.textContent = val;
    });
  });

  document.querySelectorAll('#site-instagram, .site-instagram').forEach(el => {
    if (cfg.instagram) el.href = cfg.instagram;
  });

  document.querySelectorAll('#site-facebook, .site-facebook').forEach(el => {
    if (cfg.facebook) el.href = cfg.facebook;
  });

  document.querySelectorAll('#site-email-link').forEach(el => {
    if (cfg.email) {
      el.href = `mailto:${cfg.email}`;
      el.textContent = cfg.email;
    }
  });

  document.querySelectorAll('.footer__copy').forEach(el => {
    el.innerHTML = el.innerHTML.replace(/\d{4}/, new Date().getFullYear());
  });

  document.querySelectorAll('.footer__contact-link').forEach(el => {
    if (cfg.whatsapp) {
      const msg = encodeURIComponent(cfg.whatsappMessage || '');
      el.href = `https://wa.me/${cfg.whatsapp}?text=${msg}`;
    }
  });
};

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', window.applySiteConfig);
} else {
  window.applySiteConfig();
}
