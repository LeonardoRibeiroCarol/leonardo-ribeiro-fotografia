/**

 * Cliente da API administrativa de galerias

 */

const UploadManager = {

  apiBase: '/api/admin/galerias',



  async listAlbums(categoria) {

    const res = await fetch(`${this.apiBase}/${categoria}/albums`);

    if (!res.ok) throw new Error('Falha ao listar albuns');

    return res.json();

  },



  async createAlbum(categoria, titulo) {

    const res = await fetch(`${this.apiBase}/${categoria}/albums`, {

      method: 'POST',

      headers: { 'Content-Type': 'application/json' },

      body: JSON.stringify({ titulo })

    });

    if (!res.ok) throw new Error('Falha ao criar album');

    return res.json();

  },



  async updateTitle(categoria, album, titulo) {

    const res = await fetch(`${this.apiBase}/${categoria}/albums/${album}/titulo`, {

      method: 'PUT',

      headers: { 'Content-Type': 'application/json' },

      body: JSON.stringify({ titulo })

    });

    if (!res.ok) throw new Error('Falha ao atualizar titulo');

    return res.json();

  },



  async uploadPhoto(categoria, album, file) {

    const formData = new FormData();

    formData.append('file', file);

    const res = await fetch(`${this.apiBase}/${categoria}/albums/${album}/fotos`, {

      method: 'POST',

      body: formData

    });

    if (!res.ok) throw new Error('Falha no upload');

    return res.json();

  },



  async deletePhoto(categoria, album, filename) {

    const res = await fetch(`${this.apiBase}/${categoria}/albums/${album}/fotos/${filename}`, {

      method: 'DELETE'

    });

    if (!res.ok) throw new Error('Falha ao excluir foto');

    return res.json();

  },



  async deleteAlbum(categoria, album) {

    const res = await fetch(`${this.apiBase}/${categoria}/albums/${album}`, {

      method: 'DELETE'

    });

    if (!res.ok) throw new Error('Falha ao excluir album');

    return res.json();

  }

};


