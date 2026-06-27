package br.com.leonardoribeiro.fotografia.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.io.Resource;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;
import org.springframework.web.servlet.resource.PathResourceResolver;

import java.io.IOException;
import java.nio.file.Path;

@Configuration
@EnableWebSecurity
public class SecurityConfig implements WebMvcConfigurer {

    private final Path siteRoot;

    public SecurityConfig(Path siteRoot) {
        this.siteRoot = siteRoot;
    }

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
            .csrf(csrf -> csrf
                .ignoringRequestMatchers("/api/admin/**")
            )
            .authorizeHttpRequests(auth -> auth
                .requestMatchers(
                    "/admin/login",
                    "/admin/admin.css",
                    "/admin/admin.js",
                    "/css/**",
                    "/js/**",
                    "/img/**",
                    "/banners/**",
                    "/galerias/**",
                    "/assets/**",
                    "/api/galerias/**",
                    "/",
                    "/index.html",
                    "/*.html"
                ).permitAll()
                .requestMatchers("/admin/**", "/api/admin/**").hasRole("ADMIN")
                .anyRequest().permitAll()
            )
            .formLogin(form -> form
                .loginPage("/admin/login")
                .loginProcessingUrl("/admin/login")
                .defaultSuccessUrl("/admin/dashboard", true)
                .failureUrl("/admin/login?error=true")
                .permitAll()
            )
            .logout(logout -> logout
                .logoutUrl("/admin/logout")
                .logoutSuccessUrl("/admin/login?logout=true")
                .permitAll()
            );

        return http.build();
    }

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        String location = siteRoot.toUri().toString();
        if (!location.endsWith("/")) {
            location += "/";
        }

        registry.addResourceHandler("/**")
            .addResourceLocations(location)
            .resourceChain(true)
            .addResolver(new PathResourceResolver() {
                @Override
                protected Resource getResource(String resourcePath, Resource location) throws IOException {
                    if (resourcePath.startsWith("api/")) {
                        return null;
                    }
                    if ("robots.txt".equals(resourcePath) || "sitemap.xml".equals(resourcePath)) {
                        return null;
                    }
                    if (resourcePath.startsWith("admin/") && !resourcePath.contains(".")) {
                        return null;
                    }
                    Resource requested = location.createRelative(resourcePath);
                    if (requested.exists() && requested.isReadable()) {
                        return requested;
                    }
                    if (resourcePath.isEmpty() || resourcePath.equals("/")) {
                        return location.createRelative("index.html");
                    }
                    if (!resourcePath.contains(".")) {
                        Resource html = location.createRelative(resourcePath + ".html");
                        if (html.exists() && html.isReadable()) {
                            return html;
                        }
                    }
                    return null;
                }
            });
    }
}
