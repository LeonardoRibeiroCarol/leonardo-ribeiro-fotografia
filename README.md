# Leonardo Ribeiro Fotografia

Site portfolio para estúdio fotográfico com backend Spring Boot e painel administrativo.

## Requisitos

- **JDK 17+** — instalado automaticamente pelo `setup-e-iniciar.bat` se necessário
- **Maven** — incluído em `tools/apache-maven-3.9.6/` (não precisa instalar)

## Executar o projeto

**Forma mais simples:** dê duplo clique em `setup-e-iniciar.bat` na raiz do projeto.

Para **parar** o servidor: `parar-servidor.bat`

Para **reiniciar** (aplica mudancas do backend): `reiniciar-servidor.bat`

Para **fotos de demonstração** (substitui placeholders): `baixar-fotos-demo.bat`

Para **substituir pelas suas fotos**: `substituir-fotos.bat` (veja `uploads/LEIA-ME.txt`)

Para **substituir fotos da equipe**: `substituir-fotos-equipe.bat`

Para **foto da pagina inicial**: `substituir-foto-inicial.bat`

Para **subir fotos pelo admin**: `subir-fotos-admin.bat`

Para **gerar JAR de produção**: `gerar-producao.bat`

Para **executar JAR de produção**: `executar-producao.bat`

Para **configurar seu domínio**: `configurar-dominio.bat`

## Enviar para o GitHub

1. Instale o Git: [git-scm.com/download/win](https://git-scm.com/download/win) (ou `winget install Git.Git`)
2. Crie um repositório vazio em [github.com/new](https://github.com/new)
3. Execute **`enviar-github.bat`** na raiz do projeto e siga as instruções na tela

Ou manualmente:

```powershell
cd C:\Users\Leona\Projects\studio-fotografia-portfolio
git add -A
git commit -m "Site Leonardo Ribeiro Fotografia - versao inicial"
git remote add origin https://github.com/SEU_USUARIO/SEU-REPO.git
git push -u origin main
```

Na primeira vez, o GitHub pode pedir login (navegador ou token).

## Publicar no Netlify (grátis, editar textos no navegador)

1. Crie conta em [netlify.com](https://www.netlify.com) e envie o projeto para o **GitHub**
2. Netlify → **Add new site → Import from Git**
3. **Build command:** `node scripts/sync-titulos.js`
4. **Publish directory:** `.`
5. Ative **Identity** e **Git Gateway** (Site settings → Identity)
6. Convide seu e-mail (Identity → Invite users)

**Editar textos:** `https://seu-site.netlify.app/cms/`

No CMS você altera contatos, textos das páginas e títulos dos álbuns. Fotos continuam nas pastas `galerias/` (via GitHub ou scripts locais).

### Configurações do site

Edite `js/config.js` para alterar WhatsApp, e-mail, telefone e redes sociais. O rodapé é atualizado automaticamente.

**Domínio público** — use `configurar-dominio.bat` ou edite manualmente:

| Arquivo | Campo |
|---------|-------|
| `js/config.js` | `dominio: 'https://www.seusite.com.br'` |
| `backend/src/main/resources/application.properties` | `app.site.domain=https://www.seusite.com.br` |

Com o backend rodando, `robots.txt` e `sitemap.xml` são gerados automaticamente com seu domínio. O script `js/seo.js` define canonical e Open Graph em todas as páginas.

Use `https://` e **sem barra no final** (ex.: `https://www.leonardoribeirofotografia.com.br`).

Ou manualmente:

```powershell
cd backend
..\tools\apache-maven-3.9.6\bin\mvn.cmd spring-boot:run
```

Acesse:

| URL | Descrição |
|-----|-----------|
| http://localhost:8080 | Site público |
| http://localhost:8080/admin/login | Painel administrativo |

**Login padrão:** `admin` / `admin123`

Altere em `backend/src/main/resources/application.properties`:

```properties
app.admin.username=admin
app.admin.password=sua-senha-segura
```

## Estrutura

```
├── index.html, casamentos.html...   Site público (HTML/CSS/JS)
├── css/, js/, galerias/, img/       Assets estáticos
├── admin/                           CSS/JS do painel admin
└── backend/                         Spring Boot
    ├── pom.xml
    └── src/main/java/...            API REST + Security + Admin
```

## Painel administrativo

Após login em `/admin/login`:

1. Escolha a categoria (Casamentos, Aniversários ou Ensaios)
2. **Renomear álbum** — ícone ✎ na lista ou campo "Nome do album" dentro do álbum
3. **Criar álbum** — botão "+ Novo Album"
4. **Adicionar fotos** — abra o álbum, clique em "+ Adicionar fotos" ou arraste para a área tracejada
5. **Substituir foto** — passe o mouse e clique no ícone ↻
6. **Excluir foto** — passe o mouse e clique no ×
7. **Excluir álbum** — ícone × no canto do card na lista
8. **Alterar senha** — `/admin/senha`

Alterações refletem imediatamente no site público.

## API REST

### Pública (sem login)

```
GET /api/galerias/{categoria}/albums
GET /api/galerias/{categoria}/albums/{albumId}
```

### Admin (requer autenticação)

```
GET    /api/admin/galerias/{categoria}/albums
POST   /api/admin/galerias/{categoria}/albums
PUT    /api/admin/galerias/{categoria}/albums/{albumId}/titulo
DELETE /api/admin/galerias/{categoria}/albums/{albumId}
POST   /api/admin/galerias/{categoria}/albums/{albumId}/fotos
PUT    /api/admin/galerias/{categoria}/albums/{albumId}/fotos/{filename}
DELETE /api/admin/galerias/{categoria}/albums/{albumId}/fotos/{filename}
POST   /api/admin/conta/senha
```

Categorias: `casamentos`, `aniversarios`, `ensaios`

## Atualização manual (alternativa)

Sem o backend, ainda é possível editar pastas diretamente:

```
galerias/casamentos/album01/
├── titulo.txt
├── 01.jpg ... 15.jpg
```

Com o backend rodando, o painel admin é a forma recomendada.

## WhatsApp e contatos

Edite `js/config.js`:

```javascript
window.SiteConfig = {
  whatsapp: '5524999774720',
  email: 'Leonardoribeirofotografo@hotmail.com',
  telefone: '(11) 99999-9999',
  // ...
};
```

## Build para produção

```powershell
gerar-producao.bat
executar-producao.bat
```

Ou com perfil de producao (altere a senha em `application-prod.properties`):

```powershell
java -jar backend/target/fotografia-1.0.0.jar --spring.profiles.active=prod
```
