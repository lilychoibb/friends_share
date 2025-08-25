package com.friends.api.exception;

import lombok.Getter;

@Getter
public class UnauthorizedException extends RuntimeException {
    
    private final String errorCode;
    
    public UnauthorizedException(String message) {
        super(message);
        this.errorCode = "INVALID_TOKEN";
    }
    
    public UnauthorizedException(String message, String errorCode) {
        super(message);
        this.errorCode = errorCode;
    }
}
