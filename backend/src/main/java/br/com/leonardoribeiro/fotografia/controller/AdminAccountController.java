package br.com.leonardoribeiro.fotografia.controller;

import br.com.leonardoribeiro.fotografia.dto.ApiMessage;
import br.com.leonardoribeiro.fotografia.dto.ChangePasswordRequest;
import br.com.leonardoribeiro.fotografia.service.AdminAccountService;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/admin/conta")
public class AdminAccountController {

    private final AdminAccountService accountService;

    public AdminAccountController(AdminAccountService accountService) {
        this.accountService = accountService;
    }

    @PostMapping("/senha")
    public ApiMessage changePassword(@Valid @RequestBody ChangePasswordRequest request) {
        accountService.changePassword(request.getSenhaAtual(), request.getNovaSenha());
        return new ApiMessage("Senha alterada com sucesso");
    }
}
