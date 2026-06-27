package br.com.leonardoribeiro.fotografia.service;

import br.com.leonardoribeiro.fotografia.exception.GalleryException;
import br.com.leonardoribeiro.fotografia.model.AdminUser;
import br.com.leonardoribeiro.fotografia.repository.AdminUserRepository;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class AdminAccountService {

    private final AdminUserRepository repository;
    private final PasswordEncoder passwordEncoder;

    public AdminAccountService(AdminUserRepository repository, PasswordEncoder passwordEncoder) {
        this.repository = repository;
        this.passwordEncoder = passwordEncoder;
    }

    @Transactional
    public void changePassword(String currentPassword, String newPassword) {
        String username = SecurityContextHolder.getContext().getAuthentication().getName();
        AdminUser admin = repository.findByUsername(username)
                .orElseThrow(() -> new GalleryException("Usuario nao encontrado"));

        if (!passwordEncoder.matches(currentPassword, admin.getPassword())) {
            throw new GalleryException("Senha atual incorreta");
        }

        admin.setPassword(passwordEncoder.encode(newPassword));
        repository.save(admin);
    }
}
