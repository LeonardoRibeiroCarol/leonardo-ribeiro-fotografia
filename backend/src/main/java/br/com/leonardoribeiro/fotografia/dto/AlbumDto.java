package br.com.leonardoribeiro.fotografia.dto;

import java.util.ArrayList;
import java.util.List;

public class AlbumDto {

    private String id;
    private String title;
    private String cover;
    private List<String> photos = new ArrayList<>();

    public AlbumDto() {
    }

    public AlbumDto(String id, String title, String cover, List<String> photos) {
        this.id = id;
        this.title = title;
        this.cover = cover;
        this.photos = photos;
    }

    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getCover() {
        return cover;
    }

    public void setCover(String cover) {
        this.cover = cover;
    }

    public List<String> getPhotos() {
        return photos;
    }

    public void setPhotos(List<String> photos) {
        this.photos = photos;
    }
}
