package com.friends.api.exception;

import lombok.Getter;

@Getter
public class BadRequestException extends RuntimeException {
    
    private final String errorCode;
    
    public BadRequestException(String message) {
        super(message);
        this.errorCode = "INVALID_PARAMETER";
    }
    
    public BadRequestException(String message, String errorCode) {
        super(message);
        this.errorCode = errorCode;
    }
}
