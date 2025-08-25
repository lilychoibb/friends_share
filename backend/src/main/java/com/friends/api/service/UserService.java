package com.friends.api.service;

import com.friends.api.dto.auth.AuthResponse;
import com.friends.api.dto.auth.LoginRequest;
import com.friends.api.dto.auth.RegisterRequest;
import com.friends.api.dto.user.UserDto;
import com.friends.api.model.User;

public interface UserService {
    AuthResponse login(LoginRequest loginRequest);
    AuthResponse register(RegisterRequest registerRequest);
    UserDto getCurrentUser(User user);
    void changePassword(User user, String currentPassword, String newPassword);
    void deleteAccount(User user, String password);
}
