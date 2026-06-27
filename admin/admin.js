/**

 * Painel administrativo — interacoes com API REST

 */

(function () {

  const API = '/api/admin/galerias';



  function toast(message, isError) {

    const el = document.getElementById('toast');

    if (!el) return;

    el.textContent = message;

    el.style.borderColor = isError ? '#dc3545' : 'var(--color-accent)';

    el.classList.add('show');

    setTimeout(() => el.classList.remove('show'), 3000);

  }



  function setLoading(active, message) {

    const el = document.getElementById('adminLoading');

    if (!el) return;

    el.classList.toggle('active', active);

    const msg = el.querySelector('p');

    if (msg && message) msg.textContent = message;

  }



  async function apiRequest(url, options) {

    const res = await fetch(url, {

      credentials: 'same-origin',

      ...options

    });

    const data = await res.json().catch(() => ({}));

    if (!res.ok) {

      throw new Error(data.message || 'Erro na operacao');

    }

    return data;

  }



  async function saveAlbumTitle(albumId, titulo) {

    return apiRequest(`${API}/${CATEGORIA}/albums/${albumId}/titulo`, {

      method: 'PUT',

      headers: { 'Content-Type': 'application/json' },

      body: JSON.stringify({ titulo })

    });

  }



  async function uploadFiles(files) {

    const list = Array.from(files).filter(f => f.type.startsWith('image/'));

    if (list.length === 0) {

      toast('Selecione arquivos de imagem validos (JPG, PNG ou WEBP)', true);

      return;

    }

    setLoading(true, `Enviando ${list.length} foto(s)...`);

    for (let i = 0; i < list.length; i++) {

      setLoading(true, `Enviando foto ${i + 1} de ${list.length}...`);

      const formData = new FormData();

      formData.append('file', list[i]);

      try {

        await apiRequest(`${API}/${CATEGORIA}/albums/${ALBUM_ID}/fotos`, {

          method: 'POST',

          body: formData

        });

      } catch (err) {

        setLoading(false);

        toast(err.message, true);

        return;

      }

    }

    setLoading(false);

    toast('Fotos enviadas com sucesso');

    location.reload();

  }



  function bindEnterSubmit(input, button) {

    if (!input || !button) return;

    input.addEventListener('keydown', (e) => {

      if (e.key === 'Enter') {

        e.preventDefault();

        button.click();

      }

    });

  }



  /* ===== Pagina de categoria (lista de albuns) ===== */

  const btnNewAlbum = document.getElementById('btnNewAlbum');

  const modalNewAlbum = document.getElementById('modalNewAlbum');

  const btnCancelAlbum = document.getElementById('btnCancelAlbum');

  const btnCreateAlbum = document.getElementById('btnCreateAlbum');

  const newAlbumTitle = document.getElementById('newAlbumTitle');

  const modalRenameAlbum = document.getElementById('modalRenameAlbum');

  const renameAlbumTitle = document.getElementById('renameAlbumTitle');

  const btnCancelRename = document.getElementById('btnCancelRename');

  const btnSaveRename = document.getElementById('btnSaveRename');

  let renameAlbumId = null;



  if (btnNewAlbum && modalNewAlbum) {

    btnNewAlbum.addEventListener('click', () => {

      modalNewAlbum.classList.add('active');

      newAlbumTitle.focus();

    });



    btnCancelAlbum.addEventListener('click', () => {

      modalNewAlbum.classList.remove('active');

      newAlbumTitle.value = '';

    });



    btnCreateAlbum.addEventListener('click', async () => {

      const titulo = newAlbumTitle.value.trim();

      if (!titulo) {

        toast('Digite o titulo do album', true);

        return;

      }

      try {

        const album = await apiRequest(`${API}/${CATEGORIA}/albums`, {

          method: 'POST',

          headers: { 'Content-Type': 'application/json' },

          body: JSON.stringify({ titulo })

        });

        window.location.href = `/admin/galerias/${CATEGORIA}/${album.id}`;

      } catch (err) {

        toast(err.message, true);

      }

    });



    bindEnterSubmit(newAlbumTitle, btnCreateAlbum);



    document.querySelectorAll('.admin-album-card__delete').forEach(btn => {

      btn.addEventListener('click', async (e) => {

        e.preventDefault();

        e.stopPropagation();

        const albumId = btn.dataset.id;

        if (!confirm('Excluir este album e todas as fotos?')) return;

        try {

          await apiRequest(`${API}/${CATEGORIA}/albums/${albumId}`, { method: 'DELETE' });

          btn.closest('.admin-album-card').remove();

          toast('Album excluido');

        } catch (err) {

          toast(err.message, true);

        }

      });

    });

  }



  if (modalRenameAlbum && renameAlbumTitle && btnSaveRename) {

    document.querySelectorAll('.admin-album-card__rename').forEach(btn => {

      btn.addEventListener('click', (e) => {

        e.preventDefault();

        e.stopPropagation();

        const card = btn.closest('.admin-album-card');

        renameAlbumId = card.dataset.id;

        renameAlbumTitle.value = card.dataset.title || card.querySelector('.admin-album-card__title')?.textContent.trim() || '';

        modalRenameAlbum.classList.add('active');

        renameAlbumTitle.focus();

        renameAlbumTitle.select();

      });

    });



    btnCancelRename.addEventListener('click', () => {

      modalRenameAlbum.classList.remove('active');

      renameAlbumId = null;

      renameAlbumTitle.value = '';

    });



    btnSaveRename.addEventListener('click', async () => {

      const titulo = renameAlbumTitle.value.trim();

      if (!titulo || !renameAlbumId) {

        toast('Digite o titulo do album', true);

        return;

      }

      try {

        await saveAlbumTitle(renameAlbumId, titulo);

        const card = document.querySelector(`.admin-album-card[data-id="${renameAlbumId}"]`);

        if (card) {

          card.dataset.title = titulo;

          const titleEl = card.querySelector('.admin-album-card__title');

          if (titleEl) titleEl.textContent = titulo;

          const coverImg = card.querySelector('.admin-album-card__cover img');

          if (coverImg) coverImg.alt = titulo;

        }

        modalRenameAlbum.classList.remove('active');

        renameAlbumId = null;

        renameAlbumTitle.value = '';

        toast('Album renomeado');

      } catch (err) {

        toast(err.message, true);

      }

    });



    bindEnterSubmit(renameAlbumTitle, btnSaveRename);

  }



  /* ===== Pagina de album (fotos) ===== */

  const btnSaveTitle = document.getElementById('btnSaveTitle');

  const albumTitleInput = document.getElementById('albumTitle');

  const photoUpload = document.getElementById('photoUpload');

  const photosGrid = document.getElementById('photosGrid');

  const photoCount = document.getElementById('photoCount');

  const albumBreadcrumbTitle = document.getElementById('albumBreadcrumbTitle');



  if (btnSaveTitle && typeof ALBUM_ID !== 'undefined') {

    btnSaveTitle.addEventListener('click', async () => {

      const titulo = albumTitleInput.value.trim();

      if (!titulo) {

        toast('Digite o nome do album', true);

        return;

      }

      try {

        await saveAlbumTitle(ALBUM_ID, titulo);

        if (albumBreadcrumbTitle) albumBreadcrumbTitle.textContent = titulo;

        document.title = `${titulo} | Admin`;

        toast('Nome do album atualizado');

      } catch (err) {

        toast(err.message, true);

      }

    });



    bindEnterSubmit(albumTitleInput, btnSaveTitle);



    if (photoUpload) {

      photoUpload.addEventListener('change', async () => {

        await uploadFiles(photoUpload.files);

        photoUpload.value = '';

      });

    }



    const dropzone = document.getElementById('dropzone');

    if (dropzone) {

      dropzone.addEventListener('click', () => photoUpload && photoUpload.click());



      ['dragenter', 'dragover'].forEach(evt => {

        dropzone.addEventListener(evt, (e) => {

          e.preventDefault();

          dropzone.classList.add('dragover');

        });

      });



      ['dragleave', 'drop'].forEach(evt => {

        dropzone.addEventListener(evt, (e) => {

          e.preventDefault();

          dropzone.classList.remove('dragover');

        });

      });



      dropzone.addEventListener('drop', (e) => {

        if (e.dataTransfer.files.length) {

          uploadFiles(e.dataTransfer.files);

        }

      });

    }



    if (photosGrid) {

      photosGrid.addEventListener('click', async (e) => {

        const deleteBtn = e.target.closest('.admin-photo-card__delete');

        if (deleteBtn) {

          const card = deleteBtn.closest('.admin-photo-card');

          const filename = card.dataset.filename;

          if (!confirm('Excluir esta foto?')) return;

          try {

            await apiRequest(`${API}/${CATEGORIA}/albums/${ALBUM_ID}/fotos/${filename}`, {

              method: 'DELETE'

            });

            card.remove();

            const remaining = photosGrid.querySelectorAll('.admin-photo-card').length;

            if (photoCount) photoCount.textContent = `${remaining} / 15 fotos`;

            toast('Foto excluida');

          } catch (err) {

            toast(err.message, true);

          }

        }

      });



      photosGrid.addEventListener('change', async (e) => {

        if (!e.target.classList.contains('replace-input')) return;

        const file = e.target.files[0];

        if (!file) return;

        const card = e.target.closest('.admin-photo-card');

        const filename = card.dataset.filename;

        const formData = new FormData();

        formData.append('file', file);

        setLoading(true, 'Substituindo foto...');

        try {

          await apiRequest(`${API}/${CATEGORIA}/albums/${ALBUM_ID}/fotos/${filename}`, {

            method: 'PUT',

            body: formData

          });

          setLoading(false);

          toast('Foto substituida');

          location.reload();

        } catch (err) {

          setLoading(false);

          toast(err.message, true);

        }

      });

    }

  }



  /* ===== Alterar senha ===== */

  const btnChangePassword = document.getElementById('btnChangePassword');

  if (btnChangePassword) {

    btnChangePassword.addEventListener('click', async () => {

      const senhaAtual = document.getElementById('senhaAtual').value;

      const novaSenha = document.getElementById('novaSenha').value;

      const confirmar = document.getElementById('confirmarSenha').value;



      if (!senhaAtual || !novaSenha) {

        toast('Preencha todos os campos', true);

        return;

      }

      if (novaSenha !== confirmar) {

        toast('As senhas nao coincidem', true);

        return;

      }

      if (novaSenha.length < 6) {

        toast('A nova senha deve ter pelo menos 6 caracteres', true);

        return;

      }



      try {

        await apiRequest('/api/admin/conta/senha', {

          method: 'POST',

          headers: { 'Content-Type': 'application/json' },

          body: JSON.stringify({ senhaAtual, novaSenha })

        });

        toast('Senha alterada com sucesso');

        document.getElementById('senhaAtual').value = '';

        document.getElementById('novaSenha').value = '';

        document.getElementById('confirmarSenha').value = '';

      } catch (err) {

        toast(err.message, true);

      }

    });

  }

})();

