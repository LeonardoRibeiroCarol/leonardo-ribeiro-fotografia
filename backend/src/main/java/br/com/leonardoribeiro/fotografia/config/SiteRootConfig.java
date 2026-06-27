package br.com.leonardoribeiro.fotografia.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;

@Configuration
public class SiteRootConfig {

    @Bean
    public Path siteRoot(@Value("${app.site.root}") String configuredRoot) {
        return resolveSiteRoot(configuredRoot);
    }

    static Path resolveSiteRoot(String configuredRoot) {
        Path configured = Paths.get(configuredRoot);
        Path candidate = configured.isAbsolute()
                ? configured.normalize()
                : Paths.get("").toAbsolutePath().resolve(configured).normalize();

        if (Files.exists(candidate.resolve("index.html"))) {
            return candidate;
        }

        Path cwd = Paths.get("").toAbsolutePath().normalize();
        if (Files.exists(cwd.resolve("index.html"))) {
            return cwd;
        }

        Path parent = cwd.getParent();
        if (parent != null && Files.exists(parent.resolve("index.html"))) {
            return parent;
        }

        return candidate;
    }
}
