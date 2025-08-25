package com.friends.api.common;

import lombok.Builder;
import lombok.NoArgsConstructor;
import java.util.Objects;

@Builder
@NoArgsConstructor
public class ApiResponse<T> {

    private T data;
    private boolean success;
    private ErrorResponse error;
    
    public ApiResponse(T data, boolean success, ErrorResponse error) {
        this.data = data;
        this.success = success;
        this.error = error;
    }
    
    public T getData() {
        return data;
    }
    
    public void setData(T data) {
        this.data = data;
    }
    
    public boolean isSuccess() {
        return success;
    }
    
    public void setSuccess(boolean success) {
        this.success = success;
    }
    
    public ErrorResponse getError() {
        return error;
    }
    
    public void setError(ErrorResponse error) {
        this.error = error;
    }
    
    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        ApiResponse<?> that = (ApiResponse<?>) o;

        return success == that.success &&
               Objects.equals(data, that.data) &&
               Objects.equals(error, that.error);
    }
    
    @Override
    public int hashCode() {
        return Objects.hash(data, success, error);
    }
    
    @Override
    public String toString() {
        return "ApiResponse{" +
                "data=" + data +
                ", success=" + success +
                ", error=" + error +
                '}';
    }

    public static <T> ApiResponse<T> success(T data) {
        return ApiResponse.<T>builder()
                .data(data)
                .success(true)
                .build();
    }

    public static <T> ApiResponse<T> error(String message, String code, Object details) {
        ErrorResponse errorResponse = ErrorResponse.builder()
                .code(code)
                .details(details)
                .build();

        return ApiResponse.<T>builder()
                .success(false)
                .error(errorResponse)
                .build();
    }

    @Builder
    @NoArgsConstructor
    public static class ErrorResponse {

        private String code;
        private Object details;
        
        public ErrorResponse(String code, Object details) {
            this.code = code;
            this.details = details;
        }
        
        public String getCode() {
            return code;
        }
        
        public void setCode(String code) {
            this.code = code;
        }
        
        public Object getDetails() {
            return details;
        }
        
        public void setDetails(Object details) {
            this.details = details;
        }
        
        @Override
        public boolean equals(Object o) {
            if (this == o) return true;
            if (o == null || getClass() != o.getClass()) return false;
            ErrorResponse that = (ErrorResponse) o;

            return Objects.equals(code, that.code) &&
                   Objects.equals(details, that.details);
        }
        
        @Override
        public int hashCode() {
            return Objects.hash(code, details);
        }
        
        @Override
        public String toString() {
            return "ErrorResponse{" +
                    "code='" + code + '\'' +
                    ", details=" + details +
                    '}';
        }
    }
}
