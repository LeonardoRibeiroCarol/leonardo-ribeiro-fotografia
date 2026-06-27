package br.com.leonardoribeiro.fotografia.service;

import br.com.leonardoribeiro.fotografia.dto.AlbumDto;
import br.com.leonardoribeiro.fotografia.exception.GalleryException;
import br.com.leonardoribeiro.fotografia.exception.ResourceNotFoundException;
import br.com.leonardoribeiro.fotografia.model.Categoria;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardOpenOption;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;
import java.util.stream.Stream;

@Service
public class GalleryService {

    private static final List<String> IMAGE_EXTENSIONS = List.of(".jpg", ".jpeg", ".png", ".webp");

    private final Path siteRoot;
    private final Path galleryRoot;
    private final int maxAlbums;
    private final int maxPhotos;

    public GalleryService(
            Path siteRoot,
            @Value("${app.gallery.path}") String galleryPath,
            @Value("${app.gallery.max-albums}") int maxAlbums,
            @Value("${app.gallery.max-photos}") int maxPhotos) {
        this.siteRoot = siteRoot;
        this.galleryRoot = this.siteRoot.resolve(galleryPath).normalize();
        this.maxAlbums = maxAlbums;
        this.maxPhotos = maxPhotos;
    }

    public List<AlbumDto> listAlbums(Categoria categoria) {
        Path categoryPath = resolveCategoryPath(categoria);
        ensureDirectory(categoryPath);

        List<AlbumDto> albums = new ArrayList<>();
        try (Stream<Path> paths = Files.list(categoryPath)) {
            paths.filter(Files::isDirectory)
                    .filter(path -> path.getFileName().toString().matches("album\\d{2}"))
                    .sorted(Comparator.comparing(path -> path.getFileName().toString()))
                    .forEach(path -> {
                        AlbumDto album = buildAlbumDto(categoria, path.getFileName().toString());
                        if (!album.getPhotos().isEmpty()) {
                            albums.add(album);
                        }
                    });
        } catch (IOException e) {
            throw new GalleryException("Erro ao listar albuns: " + e.getMessage());
        }
        return albums;
    }

    public AlbumDto getAlbum(Categoria categoria, String albumId) {
        AlbumDto album = buildAlbumDto(categoria, normalizeAlbumId(albumId));
        if (album.getPhotos().isEmpty()) {
            throw new ResourceNotFoundException("Album nao encontrado ou sem fotos");
        }
        return album;
    }

    public AlbumDto createAlbum(Categoria categoria, String titulo) {
        Path categoryPath = resolveCategoryPath(categoria);
        ensureDirectory(categoryPath);

        String nextAlbumId = findNextAlbumId(categoryPath);
        Path albumPath = categoryPath.resolve(nextAlbumId);
        try {
            Files.createDirectories(albumPath);
            Files.writeString(albumPath.resolve("titulo.txt"), titulo.trim(), StandardCharsets.UTF_8,
                    StandardOpenOption.CREATE, StandardOpenOption.TRUNCATE_EXISTING);
        } catch (IOException e) {
            throw new GalleryException("Erro ao criar album: " + e.getMessage());
        }

        return buildAlbumDto(categoria, nextAlbumId);
    }

    public AlbumDto updateTitle(Categoria categoria, String albumId, String titulo) {
        Path albumPath = resolveAlbumPath(categoria, albumId);
        if (!Files.isDirectory(albumPath)) {
            throw new ResourceNotFoundException("Album nao encontrado");
        }
        try {
            Files.writeString(albumPath.resolve("titulo.txt"), titulo.trim(), StandardCharsets.UTF_8);
        } catch (IOException e) {
            throw new GalleryException("Erro ao atualizar titulo: " + e.getMessage());
        }
        return buildAlbumDto(categoria, normalizeAlbumId(albumId));
    }

    public void deleteAlbum(Categoria categoria, String albumId) {
        Path albumPath = resolveAlbumPath(categoria, albumId);
        if (!Files.isDirectory(albumPath)) {
            throw new ResourceNotFoundException("Album nao encontrado");
        }
        deleteDirectory(albumPath);
    }

    public AlbumDto uploadPhoto(Categoria categoria, String albumId, MultipartFile file) {
        validateImageFile(file);
        Path albumPath = resolveAlbumPath(categoria, albumId);
        if (!Files.isDirectory(albumPath)) {
            throw new ResourceNotFoundException("Album nao encontrado");
        }

        List<String> existing = listPhotoFilenames(albumPath);
        if (existing.size() >= maxPhotos) {
            throw new GalleryException("Limite de " + maxPhotos + " fotos por album atingido");
        }

        String filename = nextPhotoFilename(existing);
        Path target = albumPath.resolve(filename);
        try {
            Files.copy(file.getInputStream(), target);
        } catch (IOException e) {
            throw new GalleryException("Erro ao salvar foto: " + e.getMessage());
        }
        return buildAlbumDto(categoria, normalizeAlbumId(albumId));
    }

    public AlbumDto replacePhoto(Categoria categoria, String albumId, String filename, MultipartFile file) {
        validateImageFile(file);
        Path albumPath = resolveAlbumPath(categoria, albumId);
        Path target = albumPath.resolve(sanitizeFilename(filename));
        if (!Files.exists(target)) {
            throw new ResourceNotFoundException("Foto nao encontrada");
        }
        try {
            Files.delete(target);
            Files.copy(file.getInputStream(), target);
        } catch (IOException e) {
            throw new GalleryException("Erro ao substituir foto: " + e.getMessage());
        }
        return buildAlbumDto(categoria, normalizeAlbumId(albumId));
    }

    public AlbumDto deletePhoto(Categoria categoria, String albumId, String filename) {
        Path albumPath = resolveAlbumPath(categoria, albumId);
        Path target = albumPath.resolve(sanitizeFilename(filename));
        if (!Files.exists(target)) {
            throw new ResourceNotFoundException("Foto nao encontrada");
        }
        try {
            Files.delete(target);
        } catch (IOException e) {
            throw new GalleryException("Erro ao excluir foto: " + e.getMessage());
        }
        return buildAlbumDto(categoria, normalizeAlbumId(albumId));
    }

    public AlbumDto getAlbumMetadata(Categoria categoria, String albumId) {
        Path albumPath = resolveAlbumPath(categoria, albumId);
        if (!Files.isDirectory(albumPath)) {
            throw new ResourceNotFoundException("Album nao encontrado");
        }
        return buildAlbumDto(categoria, normalizeAlbumId(albumId));
    }

    public List<AlbumDto> listAllAlbumsIncludingEmpty(Categoria categoria) {
        Path categoryPath = resolveCategoryPath(categoria);
        ensureDirectory(categoryPath);

        List<AlbumDto> albums = new ArrayList<>();
        try (Stream<Path> paths = Files.list(categoryPath)) {
            paths.filter(Files::isDirectory)
                    .filter(path -> path.getFileName().toString().matches("album\\d{2}"))
                    .sorted(Comparator.comparing(path -> path.getFileName().toString()))
                    .forEach(path -> albums.add(buildAlbumDto(categoria, path.getFileName().toString())));
        } catch (IOException e) {
            throw new GalleryException("Erro ao listar albuns: " + e.getMessage());
        }
        return albums;
    }

    private AlbumDto buildAlbumDto(Categoria categoria, String albumId) {
        Path albumPath = resolveAlbumPath(categoria, albumId);
        String title = readTitle(albumPath, albumId);
        List<String> photos = listPhotoUrls(categoria, albumPath);
        String cover = photos.isEmpty() ? null : photos.get(0);

        AlbumDto dto = new AlbumDto();
        dto.setId(albumId);
        dto.setTitle(title);
        dto.setCover(cover);
        dto.setPhotos(photos);
        return dto;
    }

    private String readTitle(Path albumPath, String albumId) {
        Path titleFile = albumPath.resolve("titulo.txt");
        if (Files.exists(titleFile)) {
            try {
                String content = Files.readString(titleFile, StandardCharsets.UTF_8).trim();
                if (content.startsWith("\uFEFF")) {
                    content = content.substring(1).trim();
                }
                if (!content.isEmpty()) {
                    return content;
                }
            } catch (IOException ignored) {
                // fallback abaixo
            }
        }
        return "Album " + albumId.replace("album", "");
    }

    private List<String> listPhotoUrls(Categoria categoria, Path albumPath) {
        List<String> urls = new ArrayList<>();
        if (!Files.isDirectory(albumPath)) {
            return urls;
        }
        String albumId = albumPath.getFileName().toString();
        for (String filename : listPhotoFilenames(albumPath)) {
            urls.add(String.format("/galerias/%s/%s/%s", categoria.getSlug(), albumId, filename));
        }
        return urls;
    }

    private List<String> listPhotoFilenames(Path albumPath) {
        List<String> filenames = new ArrayList<>();
        if (!Files.isDirectory(albumPath)) {
            return filenames;
        }
        try (Stream<Path> paths = Files.list(albumPath)) {
            paths.filter(Files::isRegularFile)
                    .map(path -> path.getFileName().toString())
                    .filter(this::isImageFilename)
                    .sorted()
                    .forEach(filenames::add);
        } catch (IOException e) {
            throw new GalleryException("Erro ao listar fotos: " + e.getMessage());
        }
        return filenames;
    }

    private String findNextAlbumId(Path categoryPath) {
        for (int i = 1; i <= maxAlbums; i++) {
            String albumId = String.format(Locale.ROOT, "album%02d", i);
            if (!Files.exists(categoryPath.resolve(albumId))) {
                return albumId;
            }
        }
        throw new GalleryException("Limite de " + maxAlbums + " albuns por categoria atingido");
    }

    private String nextPhotoFilename(List<String> existing) {
        for (int i = 1; i <= maxPhotos; i++) {
            String base = String.format(Locale.ROOT, "%02d", i);
            boolean taken = existing.stream().anyMatch(name -> name.startsWith(base));
            if (!taken) {
                return base + ".jpg";
            }
        }
        throw new GalleryException("Nenhum slot disponivel para nova foto");
    }

    private void validateImageFile(MultipartFile file) {
        if (file == null || file.isEmpty()) {
            throw new GalleryException("Arquivo de imagem obrigatorio");
        }
        String original = file.getOriginalFilename();
        if (original == null || !isImageFilename(original.toLowerCase(Locale.ROOT))) {
            throw new GalleryException("Formato invalido. Use JPG, PNG ou WEBP");
        }
    }

    private boolean isImageFilename(String filename) {
        String lower = filename.toLowerCase(Locale.ROOT);
        return IMAGE_EXTENSIONS.stream().anyMatch(lower::endsWith);
    }

    private String sanitizeFilename(String filename) {
        if (filename == null || filename.contains("..") || filename.contains("/") || filename.contains("\\")) {
            throw new GalleryException("Nome de arquivo invalido");
        }
        return filename;
    }

    private String normalizeAlbumId(String albumId) {
        if (albumId == null || !albumId.matches("album\\d{2}")) {
            throw new GalleryException("ID de album invalido");
        }
        return albumId;
    }

    private Path resolveCategoryPath(Categoria categoria) {
        return galleryRoot.resolve(categoria.getSlug()).normalize();
    }

    private Path resolveAlbumPath(Categoria categoria, String albumId) {
        return resolveCategoryPath(categoria).resolve(normalizeAlbumId(albumId)).normalize();
    }

    private void ensureDirectory(Path path) {
        try {
            Files.createDirectories(path);
        } catch (IOException e) {
            throw new GalleryException("Erro ao criar diretorio: " + e.getMessage());
        }
    }

    private void deleteDirectory(Path path) {
        try (Stream<Path> walk = Files.walk(path)) {
            walk.sorted(Comparator.reverseOrder()).forEach(p -> {
                try {
                    Files.delete(p);
                } catch (IOException e) {
                    throw new GalleryException("Erro ao excluir album: " + e.getMessage());
                }
            });
        } catch (IOException e) {
            throw new GalleryException("Erro ao excluir album: " + e.getMessage());
        }
    }
}
