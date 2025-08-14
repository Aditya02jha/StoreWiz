package com.inventory.management.dto;

public class LoginResponseDto {
    private String message;

    public LoginResponseDto(String message) {
        this.message = message;
    }

    public String getMessage() {
        return this.message;
    }

    public void setMessage(String message) {
        this.message = message;
    }
}
