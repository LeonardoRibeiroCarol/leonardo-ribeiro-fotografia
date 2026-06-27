package br.com.leonardoribeiro.fotografia.controller;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class SeoController {

    private final String domain;

    public SeoController(@Value("${app.site.domain:https://www.leonardoribeirofotografia.com.br}") String domain) {
        this.domain = domain.replaceAll("/$", "");
    }

    @GetMapping(value = "/robots.txt", produces = MediaType.TEXT_PLAIN_VALUE)
    public String robots() {
        return """
                User-agent: *
                Allow: /
                Disallow: /admin/
                Disallow: /api/admin/

                Sitemap: %s/sitemap.xml
                """.formatted(domain);
    }

    @GetMapping(value = "/sitemap.xml", produces = MediaType.APPLICATION_XML_VALUE)
    public String sitemap() {
        String[] pages = {
                "/", "/index.html", "/casamentos.html", "/aniversarios.html",
                "/ensaios.html", "/equipe.html", "/quem-somos.html"
        };
        String[] freq = {"weekly", "weekly", "weekly", "weekly", "weekly", "monthly", "monthly"};
        String[] priority = {"1.0", "1.0", "0.9", "0.9", "0.9", "0.7", "0.7"};

        StringBuilder xml = new StringBuilder();
        xml.append("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n");
        xml.append("<urlset xmlns=\"http://www.sitemaps.org/schemas/sitemap/0.9\">\n");

        for (int i = 0; i < pages.length; i++) {
            xml.append("  <url><loc>").append(domain).append(pages[i]).append("</loc>");
            xml.append("<changefreq>").append(freq[i]).append("</changefreq>");
            xml.append("<priority>").append(priority[i]).append("</priority></url>\n");
        }

        xml.append("</urlset>");
        return xml.toString();
    }
}
