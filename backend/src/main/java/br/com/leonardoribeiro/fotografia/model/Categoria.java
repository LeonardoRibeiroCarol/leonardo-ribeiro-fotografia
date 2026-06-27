package br.com.leonardoribeiro.fotografia.model;

public enum Categoria {
    CASAMENTOS("casamentos", "Casamentos"),
    ANIVERSARIOS("aniversarios", "Anivers\u00e1rios"),
    ENSAIOS("ensaios", "Ensaios");

    private final String slug;
    private final String label;

    Categoria(String slug, String label) {
        this.slug = slug;
        this.label = label;
    }

    public String getSlug() {
        return slug;
    }

    public String getLabel() {
        return label;
    }

    public static Categoria fromSlug(String slug) {
        for (Categoria categoria : values()) {
            if (categoria.slug.equalsIgnoreCase(slug)) {
                return categoria;
            }
        }
        throw new IllegalArgumentException("Categoria invalida: " + slug);
    }
}
