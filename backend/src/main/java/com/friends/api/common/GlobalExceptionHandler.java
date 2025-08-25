package com.friends.api.common;

import com.friends.api.exception.BadRequestException;
import com.friends.api.exception.ForbiddenException;
import com.friends.api.exception.ResourceNotFoundException;
import com.friends.api.exception.UnauthorizedException;
import jakarta.validation.ConstraintViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.core.AuthenticationException;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.context.request.WebRequest;

import java.util.HashMap;
import java.util.Map;

@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(ResourceNotFoundException.class)
    @ResponseStatus(HttpStatus.NOT_FOUND)
    public ResponseEntity<ApiResponse<Void>> handleResourceNotFoundException(
            ResourceNotFoundException ex,
            WebRequest request
    ) {
        Map<String, String> details = new HashMap<>();
        details.put("message", ex.getMessage());
        details.put("code", "NOT_FOUND");
        
        ApiResponse<Void> response = ApiResponse.error(
                ex.getMessage(), "NOT_FOUND", details);

        return new ResponseEntity<>(response, HttpStatus.NOT_FOUND);
    }

    @ExceptionHandler(BadRequestException.class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public ResponseEntity<ApiResponse<Void>> handleBadRequestException(
            BadRequestException ex,
            WebRequest request
    ) {
        Map<String, String> details = new HashMap<>();
        details.put("message", ex.getMessage());
        details.put("code", ex.getErrorCode());
        
        ApiResponse<Void> response = ApiResponse.error(
                ex.getMessage(), ex.getErrorCode(), details);

        return new ResponseEntity<>(response, HttpStatus.BAD_REQUEST);
    }

    @ExceptionHandler(UnauthorizedException.class)
    @ResponseStatus(HttpStatus.UNAUTHORIZED)
    public ResponseEntity<ApiResponse<Void>> handleUnauthorizedException(
            UnauthorizedException ex,
            WebRequest request
    ) {
        Map<String, String> details = new HashMap<>();
        details.put("message", ex.getMessage());
        details.put("code", ex.getErrorCode());
        
        ApiResponse<Void> response = ApiResponse.error(
                ex.getMessage(), ex.getErrorCode(), details);

        return new ResponseEntity<>(response, HttpStatus.UNAUTHORIZED);
    }

    @ExceptionHandler(ForbiddenException.class)
    @ResponseStatus(HttpStatus.FORBIDDEN)
    public ResponseEntity<ApiResponse<Void>> handleForbiddenException(
            ForbiddenException ex,
            WebRequest request
    ) {
        Map<String, String> details = new HashMap<>();
        details.put("message", ex.getMessage());
        details.put("code", "FORBIDDEN");
        
        ApiResponse<Void> response = ApiResponse.error(
                ex.getMessage(), "FORBIDDEN", details);

        return new ResponseEntity<>(response, HttpStatus.FORBIDDEN);
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public ResponseEntity<ApiResponse<Void>> handleValidationExceptions(
            MethodArgumentNotValidException ex,
            WebRequest request
    ) {
        Map<String, String> errors = new HashMap<>();
        ex.getBindingResult().getAllErrors().forEach((error) -> {
            String fieldName = ((FieldError) error).getField();
            String errorMessage = error.getDefaultMessage();
            errors.put(fieldName, errorMessage);
        });

        String errorMessage = "입력값 검증에 실패했습니다. 입력 항목을 확인해 주세요.";
        ApiResponse<Void> response = ApiResponse.error(
                errorMessage, "INVALID_PARAMETER", errors);

        return new ResponseEntity<>(response, HttpStatus.BAD_REQUEST);
    }

    @ExceptionHandler(ConstraintViolationException.class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public ResponseEntity<ApiResponse<Void>> handleConstraintViolationException(
            ConstraintViolationException ex,
            WebRequest request
    ) {
        Map<String, String> errors = new HashMap<>();
        ex.getConstraintViolations().forEach(violation -> {
            String fieldName = violation.getPropertyPath().toString();
            String errorMessage = violation.getMessage();
            errors.put(fieldName, errorMessage);
        });

        String errorMessage = "입력값 검증에 실패했습니다. 입력 항목을 확인해 주세요.";
        ApiResponse<Void> response = ApiResponse.error(
                errorMessage, "INVALID_PARAMETER", errors);

        return new ResponseEntity<>(response, HttpStatus.BAD_REQUEST);
    }

    @ExceptionHandler(AuthenticationException.class)
    @ResponseStatus(HttpStatus.UNAUTHORIZED)
    public ResponseEntity<ApiResponse<Void>> handleAuthenticationException(
            AuthenticationException ex,
            WebRequest request
    ) {
        String errorCode = "INVALID_TOKEN";
        String errorMessage = "인증에 실패했습니다. 다시 로그인해 주세요.";
        
        if (ex instanceof BadCredentialsException) {
            errorCode = "INVALID_CREDENTIALS";
            errorMessage = "아이디 또는 비밀번호가 올바르지 않습니다. 다시 확인해 주세요.";
        }

        Map<String, String> details = new HashMap<>();
        details.put("message", errorMessage);
        details.put("code", errorCode);
        
        ApiResponse<Void> response = ApiResponse.error(
                errorMessage, errorCode, details);

        return new ResponseEntity<>(response, HttpStatus.UNAUTHORIZED);
    }

    @ExceptionHandler(AccessDeniedException.class)
    @ResponseStatus(HttpStatus.FORBIDDEN)
    public ResponseEntity<ApiResponse<Void>> handleAccessDeniedException(
            AccessDeniedException ex,
            WebRequest request
    ) {
        String errorMessage = "해당 리소스에 접근할 권한이 없습니다.";
        
        Map<String, String> details = new HashMap<>();
        details.put("message", errorMessage);
        details.put("code", "FORBIDDEN");
        
        ApiResponse<Void> response = ApiResponse.error(
                errorMessage, "FORBIDDEN", details);

        return new ResponseEntity<>(response, HttpStatus.FORBIDDEN);
    }

    @ExceptionHandler(Exception.class)
    @ResponseStatus(HttpStatus.INTERNAL_SERVER_ERROR)
    public ResponseEntity<ApiResponse<Void>> handleAllUncaughtException(
            Exception ex,
            WebRequest request
    ) {
        String errorMessage = "서버 내부 오류가 발생했습니다. 나중에 다시 시도해 주세요.";
        
        Map<String, String> details = new HashMap<>();
        details.put("message", errorMessage);
        details.put("code", "SERVER_ERROR");
        
        ApiResponse<Void> response = ApiResponse.error(
                errorMessage, "SERVER_ERROR", details);

        return new ResponseEntity<>(response, HttpStatus.INTERNAL_SERVER_ERROR);
    }
}
