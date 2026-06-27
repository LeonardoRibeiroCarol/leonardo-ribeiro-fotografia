package br.com.leonardoribeiro.fotografia.controller;

import br.com.leonardoribeiro.fotografia.dto.AlbumDto;
import br.com.leonardoribeiro.fotografia.dto.ApiMessage;
import br.com.leonardoribeiro.fotografia.dto.CreateAlbumRequest;
import br.com.leonardoribeiro.fotografia.dto.TituloRequest;
import br.com.leonardoribeiro.fotografia.model.Categoria;
import br.com.leonardoribeiro.fotografia.service.GalleryService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@RestController
@RequestMapping("/api/admin/galerias")
public class AdminGalleryController {

    private final GalleryService galleryService;

    public AdminGalleryController(GalleryService galleryService) {
        this.galleryService = galleryService;
    }

    @GetMapping("/{categoria}/albums")
    public List<AlbumDto> listAlbums(@PathVariable String categoria) {
        return galleryService.listAllAlbumsIncludingEmpty(Categoria.fromSlug(categoria));
    }

    @GetMapping("/{categoria}/albums/{albumId}")
    public AlbumDto getAlbum(@PathVariable String categoria, @PathVariable String albumId) {
        return galleryService.getAlbumMetadata(Categoria.fromSlug(categoria), albumId);
    }

    @PostMapping("/{categoria}/albums")
    @ResponseStatus(HttpStatus.CREATED)
    public AlbumDto createAlbum(@PathVariable String categoria, @Valid @RequestBody CreateAlbumRequest request) {
        return galleryService.createAlbum(Categoria.fromSlug(categoria), request.getTitulo());
    }

    @PutMapping("/{categoria}/albums/{albumId}/titulo")
    public AlbumDto updateTitle(
            @PathVariable String categoria,
            @PathVariable String albumId,
            @Valid @RequestBody TituloRequest request) {
        return galleryService.updateTitle(Categoria.fromSlug(categoria), albumId, request.getTitulo());
    }

    @DeleteMapping("/{categoria}/albums/{albumId}")
    public ApiMessage deleteAlbum(@PathVariable String categoria, @PathVariable String albumId) {
        galleryService.deleteAlbum(Categoria.fromSlug(categoria), albumId);
        return new ApiMessage("Album excluido com sucesso");
    }

    @PostMapping(value = "/{categoria}/albums/{albumId}/fotos", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public AlbumDto uploadPhoto(
            @PathVariable String categoria,
            @PathVariable String albumId,
            @RequestPart("file") MultipartFile file) {
        return galleryService.uploadPhoto(Categoria.fromSlug(categoria), albumId, file);
    }

    @PutMapping(value = "/{categoria}/albums/{albumId}/fotos/{filename}", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public AlbumDto replacePhoto(
            @PathVariable String categoria,
            @PathVariable String albumId,
            @PathVariable String filename,
            @RequestPart("file") MultipartFile file) {
        return galleryService.replacePhoto(Categoria.fromSlug(categoria), albumId, filename, file);
    }

    @DeleteMapping("/{categoria}/albums/{albumId}/fotos/{filename}")
    public AlbumDto deletePhoto(
            @PathVariable String categoria,
            @PathVariable String albumId,
            @PathVariable String filename) {
        return galleryService.deletePhoto(Categoria.fromSlug(categoria), albumId, filename);
    }
}
