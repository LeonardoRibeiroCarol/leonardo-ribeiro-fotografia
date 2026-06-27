/**
 * Carrega textos de content/site.json (editavel pelo CMS Netlify)
 */
(function () {
  function setText(sel, val) {
    if (!val) return;
    document.querySelectorAll(sel).forEach(el => { el.textContent = val; });
  }

  function setHtml(sel, val) {
    if (!val) return;
    document.querySelectorAll(sel).forEach(el => { el.innerHTML = val; });
  }

  function applySiteContent(data) {
    const top = ['dominio', 'whatsapp', 'whatsappMessage', 'email', 'telefone', 'cidade', 'instagram', 'facebook', 'heroImage', 'estudioImage', 'logo'];
    top.forEach(key => {
      if (data[key] !== undefined) window.SiteConfig[key] = data[key];
    });

    const home = data.home || {};
    setText('#hero-subtitulo', home.heroSubtitulo);
    setText('#hero-nome', home.heroNome);
    setText('#hero-texto', home.heroTexto);
    setText('#about-titulo', home.aboutTitulo);
    setText('#about-p1', home.aboutParagrafo1);
    setText('#about-p2', home.aboutParagrafo2);
    setText('#footer-desc', home.footerDescricao);

    (home.depoimentos || []).forEach((dep, i) => {
      setText(`#depoimento-texto-${i}`, `"${dep.texto}"`);
      setText(`#depoimento-autor-${i}`, `— ${dep.autor}`);
    });

    const qs = data.quemSomos || {};
    setText('#quem-somos-subtitulo', qs.subtitulo);
    setText('#quem-somos-citacao', `"${qs.citacao}"`);
    setText('#quem-somos-historia-1', qs.historiaParagrafo1);
    setText('#quem-somos-historia-2', qs.historiaParagrafo2);
    setText('#quem-somos-missao', qs.missao);
    setText('#quem-somos-como', qs.comoTrabalhamos);
    (qs.valores || []).forEach((v, i) => {
      setText(`#valor-titulo-${i}`, v.titulo);
      setText(`#valor-texto-${i}`, v.texto);
    });

    const eq = data.equipe || {};
    setText('#equipe-subtitulo', eq.subtitulo);
    (eq.membros || []).forEach((m, i) => {
      setText(`#equipe-nome-${i}`, m.nome);
      setText(`#equipe-cargo-${i}`, m.cargo);
      setText(`#equipe-desc-${i}`, m.descricao);
    });

    if (window.applySiteConfig) window.applySiteConfig();
    if (window.applySiteImages) window.applySiteImages();
  }

  async function loadContent() {
    try {
      const res = await fetch('content/site.json?t=' + Date.now());
      if (!res.ok) return;
      const data = await res.json();
      applySiteContent(data);
    } catch {
      if (window.applySiteConfig) window.applySiteConfig();
    }
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', loadContent);
  } else {
    loadContent();
  }
})();
