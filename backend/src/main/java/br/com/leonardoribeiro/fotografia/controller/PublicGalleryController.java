package br.com.leonardoribeiro.fotografia.controller;

import br.com.leonardoribeiro.fotografia.dto.AlbumDto;
import br.com.leonardoribeiro.fotografia.model.Categoria;
import br.com.leonardoribeiro.fotografia.service.GalleryService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/galerias")
public class PublicGalleryController {

    private final GalleryService galleryService;

    public PublicGalleryController(GalleryService galleryService) {
        this.galleryService = galleryService;
    }

    @GetMapping("/{categoria}/albums")
    public List<AlbumDto> listAlbums(@PathVariable String categoria) {
        return galleryService.listAlbums(Categoria.fromSlug(categoria));
    }

    @GetMapping("/{categoria}/albums/{albumId}")
    public AlbumDto getAlbum(@PathVariable String categoria, @PathVariable String albumId) {
        return galleryService.getAlbum(Categoria.fromSlug(categoria), albumId);
    }
}
