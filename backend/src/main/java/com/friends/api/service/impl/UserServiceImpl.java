package com.friends.api.service.impl;

import com.friends.api.dto.auth.AuthResponse;
import com.friends.api.dto.auth.LoginRequest;
import com.friends.api.dto.auth.RegisterRequest;
import com.friends.api.dto.user.UserDto;
import com.friends.api.exception.BadRequestException;
import com.friends.api.exception.ResourceNotFoundException;
import com.friends.api.exception.UnauthorizedException;
import com.friends.api.model.User;
import com.friends.api.repository.UserRepository;
import com.friends.api.security.JwtTokenProvider;
import com.friends.api.service.UserService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class UserServiceImpl implements UserService {

    private static final int MINIMUM_PASSWORD_LENGTH = 6;
    private static final String EMAIL_EXISTS_ERROR = "EMAIL_ALREADY_EXISTS";
    private static final String USERNAME_EXISTS_ERROR = "USERNAME_ALREADY_EXISTS";
    private static final String USERNAME_LENGTH_ERROR = "USERNAME_TOO_SHORT";
    private static final String INCORRECT_PASSWORD_ERROR = "INCORRECT_PASSWORD";
    private static final String PASSWORD_TOO_SHORT_ERROR = "PASSWORD_TOO_SHORT";

    private final UserRepository userRepository;
    private final AuthenticationManager authenticationManager;
    private final JwtTokenProvider tokenProvider;
    private final PasswordEncoder passwordEncoder;

    @Override
    public AuthResponse login(LoginRequest loginRequest) {
        authenticateUser(loginRequest);
        User user = findUserByEmail(loginRequest.getEmail());
        String token = createAuthToken(user);

        return AuthResponse.from(token, user);
    }

    private Authentication authenticateUser(LoginRequest loginRequest) {
        Authentication authentication = authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(
                        loginRequest.getEmail(),
                        loginRequest.getPassword()
                )
        );

        SecurityContextHolder.getContext().setAuthentication(authentication);
        return authentication;
    }

    private User findUserByEmail(String email) {
        return userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("사용자", "이메일", email));
    }

    private String createAuthToken(User user) {
        return tokenProvider.createToken(user.getEmail(), user.getId().toString());
    }

    @Override
    @Transactional
    public AuthResponse register(RegisterRequest registerRequest) {
        validateRegistrationRequest(registerRequest);
        User savedUser = createAndSaveUser(registerRequest);
        String token = createAuthToken(savedUser);

        return AuthResponse.from(token, savedUser);
    }

    private void validateRegistrationRequest(RegisterRequest registerRequest) {
        validateEmailNotInUse(registerRequest.getEmail());
        validateUsernameNotInUse(registerRequest.getUsername());
        validateUsernameLength(registerRequest.getUsername());
    }

    private void validateEmailNotInUse(String email) {
        if (userRepository.existsByEmail(email)) {
            throw new BadRequestException("이미 사용 중인 이메일입니다. 다른 이메일 주소를 사용해 주세요.", EMAIL_EXISTS_ERROR);
        }
    }

    private void validateUsernameNotInUse(String username) {
        if (userRepository.existsByUsername(username)) {
            throw new BadRequestException("이미 사용 중인 사용자 이름입니다. 다른 사용자 이름을 선택해 주세요.", USERNAME_EXISTS_ERROR);
        }
    }

    private void validateUsernameLength(String username) {
        if (username == null || username.length() < 1) {
            throw new BadRequestException("사용자 이름은 최소 1자 이상이어야 합니다. 유효한 사용자 이름을 입력해 주세요.", USERNAME_LENGTH_ERROR);
        }
    }

    private User createAndSaveUser(RegisterRequest registerRequest) {
        User user = User.fromRegisterRequest(registerRequest, passwordEncoder);

        return userRepository.save(user);
    }

    @Override
    public UserDto getCurrentUser(User user) {
        return UserDto.from(user);
    }

    @Override
    @Transactional
    public void changePassword(User user, String currentPassword, String newPassword) {
        validateCurrentPassword(user, currentPassword);
        validateNewPassword(newPassword);
        updateUserPassword(user, newPassword);
    }

    private void validateCurrentPassword(User user, String currentPassword) {
        if (!passwordEncoder.matches(currentPassword, user.getPassword())) {
            throw new BadRequestException("현재 비밀번호가 올바르지 않습니다. 정확한 비밀번호를 입력해 주세요.", INCORRECT_PASSWORD_ERROR);
        }
    }

    private void validateNewPassword(String newPassword) {
        if (newPassword.length() < MINIMUM_PASSWORD_LENGTH) {
            throw new BadRequestException(
                    "비밀번호는 최소 " + MINIMUM_PASSWORD_LENGTH + "자 이상이어야 합니다. 더 긴 비밀번호를 설정해 주세요.",
                    PASSWORD_TOO_SHORT_ERROR
            );
        }
    }

    private void updateUserPassword(User user, String newPassword) {
        user.setPassword(passwordEncoder.encode(newPassword));
        userRepository.save(user);
    }

    @Override
    @Transactional
    public void deleteAccount(User user, String password) {
        validatePasswordForDeletion(user, password);
        userRepository.delete(user);
    }

    private void validatePasswordForDeletion(User user, String password) {
        if (!passwordEncoder.matches(password, user.getPassword())) {
            throw new UnauthorizedException("비밀번호가 올바르지 않습니다. 계정 삭제를 위해 정확한 비밀번호를 입력해 주세요.", INCORRECT_PASSWORD_ERROR);
        }
    }
}
