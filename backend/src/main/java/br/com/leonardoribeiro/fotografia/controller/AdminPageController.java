package br.com.leonardoribeiro.fotografia.controller;

import br.com.leonardoribeiro.fotografia.dto.AlbumDto;
import br.com.leonardoribeiro.fotografia.model.Categoria;
import br.com.leonardoribeiro.fotografia.service.GalleryService;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;

import java.util.Arrays;
import java.util.List;

@Controller
@RequestMapping("/admin")
public class AdminPageController {

    private final GalleryService galleryService;

    public AdminPageController(GalleryService galleryService) {
        this.galleryService = galleryService;
    }

    @GetMapping({"", "/", "/dashboard"})
    public String dashboard(Model model) {
        model.addAttribute("categorias", Arrays.asList(Categoria.values()));
        return "admin/dashboard";
    }

    @GetMapping("/galerias/{categoria}")
    public String categoryAlbums(@PathVariable String categoria, Model model) {
        Categoria cat = Categoria.fromSlug(categoria);
        List<AlbumDto> albums = galleryService.listAllAlbumsIncludingEmpty(cat);
        model.addAttribute("categoria", cat);
        model.addAttribute("albums", albums);
        return "admin/categoria";
    }

    @GetMapping("/galerias/{categoria}/{albumId}")
    public String albumDetail(
            @PathVariable String categoria,
            @PathVariable String albumId,
            Model model) {
        Categoria cat = Categoria.fromSlug(categoria);
        AlbumDto album = galleryService.getAlbumMetadata(cat, albumId);
        model.addAttribute("categoria", cat);
        model.addAttribute("album", album);
        return "admin/album";
    }

    @GetMapping("/senha")
    public String changePasswordPage() {
        return "admin/senha";
    }

    @GetMapping("/login")
    public String login() {
        return "admin/login";
    }
}
