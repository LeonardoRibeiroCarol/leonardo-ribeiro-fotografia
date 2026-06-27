package br.com.leonardoribeiro.fotografia.config;

import br.com.leonardoribeiro.fotografia.service.AdminUserService;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class DataInitializer {

    @Bean
    CommandLineRunner initAdmin(
            AdminUserService adminUserService,
            @Value("${app.admin.username}") String username,
            @Value("${app.admin.password}") String password) {
        return args -> adminUserService.ensureDefaultAdmin(username, password);
    }
}
