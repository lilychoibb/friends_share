package com.friends.api.controller;

import com.friends.api.common.ApiResponse;
import com.friends.api.dto.auth.AuthResponse;
import com.friends.api.dto.auth.LoginRequest;
import com.friends.api.dto.auth.RegisterRequest;
import com.friends.api.dto.user.UserDto;
import com.friends.api.security.CurrentUser;
import com.friends.api.security.UserPrincipal;
import com.friends.api.service.UserService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/auth")
@RequiredArgsConstructor
public class AuthController {

    private final UserService userService;

    @PostMapping("/login")
    public ResponseEntity<ApiResponse<AuthResponse>> login(@Valid @RequestBody LoginRequest loginRequest) {
        AuthResponse authResponse = userService.login(loginRequest);

        return ResponseEntity.ok(ApiResponse.success(authResponse));
    }

    @PostMapping("/register")
    public ResponseEntity<ApiResponse<AuthResponse>> register(@Valid @RequestBody RegisterRequest registerRequest) {
        AuthResponse authResponse = userService.register(registerRequest);

        return ResponseEntity.ok(ApiResponse.success(authResponse));
    }

    @PostMapping("/logout")
    public ResponseEntity<ApiResponse<Map<String, String>>> logout() {
        Map<String, String> response = new HashMap<>();
        response.put("message", "로그아웃 성공");

        return ResponseEntity.ok(ApiResponse.success(response));
    }

    @GetMapping("/me")
    public ResponseEntity<ApiResponse<UserDto>> getCurrentUser(@CurrentUser UserPrincipal userPrincipal) {
        UserDto userDto = userService.getCurrentUser(userPrincipal.getUser());

        return ResponseEntity.ok(ApiResponse.success(userDto));
    }

    @PutMapping("/password")
    public ResponseEntity<ApiResponse<Map<String, String>>> changePassword(
            @CurrentUser UserPrincipal userPrincipal,
            @RequestBody Map<String, String> request
    ) {
        String currentPassword = request.get("currentPassword");
        String newPassword = request.get("newPassword");
        
        userService.changePassword(userPrincipal.getUser(), currentPassword, newPassword);
        
        Map<String, String> response = new HashMap<>();
        response.put("message", "비밀번호 변경 성공");

        return ResponseEntity.ok(ApiResponse.success(response));
    }

    @DeleteMapping("/account")
    public ResponseEntity<ApiResponse<Map<String, String>>> deleteAccount(
            @CurrentUser UserPrincipal userPrincipal,
            @RequestBody Map<String, String> request
    ) {
        String password = request.get("password");
        
        userService.deleteAccount(userPrincipal.getUser(), password);
        
        Map<String, String> response = new HashMap<>();
        response.put("message", "계정 삭제 성공");

        return ResponseEntity.ok(ApiResponse.success(response));
    }
}
