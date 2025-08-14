package com.inventory.management.controller;

import com.inventory.management.Utils.JwtUtil;
import com.inventory.management.dto.*;
import com.inventory.management.entity.User;
//import com.inventory.management.service.PublicService;
import com.inventory.management.service.UsersDetailService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.AuthenticationException;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.web.bind.annotation.*;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

@RestController
@RequestMapping("/public")
public class PublicController {
    public static Logger logger = LoggerFactory.getLogger( PublicController.class);
//    @Autowired
//    PublicService publicService;
    @Autowired
    AuthenticationManager authenticationManager;
    @Autowired
    JwtUtil jwtUtil;
    @Autowired
    UsersDetailService userDetailsService;

//    @PostMapping("/register")
//    public ResponseEntity<RegisterUserDto>Register(@RequestBody UserDto userDto){
//        RegisterUserDto registerUserDto = publicService.registerUser(userDto);
//        return ResponseEntity.ok(registerUserDto);
//    }
//    @PostMapping("/password-reset/{token}")
//    ResponseEntity<String> resetPassword(@RequestBody PasswordReqDto passwordReqDto, @PathVariable String token){
//        String response = publicService.resetPassword(passwordReqDto,token);
//        return ResponseEntity.ok(response);
//    }
    @PostMapping("/login")
    public ResponseEntity<?> Login(@RequestBody LoginRequestDto request, HttpServletResponse response) {
        try {
            Authentication authentication = authenticationManager.authenticate(
                    new UsernamePasswordAuthenticationToken(request.getEmail(), request.getPassword())
            );

            UserDetails userDetails = (UserDetails) authentication.getPrincipal();
            logger.info("user details from controller {}",userDetails);
            String accessToken = jwtUtil.generateToken(userDetails);
            String refreshToken = jwtUtil.generateRefreshToken(userDetails); // custom method

            // Send access token in header
            response.setHeader("Authorization", "Bearer " + accessToken);
            response.setHeader("Refresh-Token", refreshToken); // custom header

            // Optional body
            return ResponseEntity.ok(new LoginResponseDto("Login Successful"));
        } catch (AuthenticationException e) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(new LoginResponseDto("Invalid credentials"));
        }
    }

    @PostMapping("/refresh")
    public ResponseEntity<?> refreshToken(HttpServletRequest request, HttpServletResponse response) {
        String refreshToken = request.getHeader("Refresh-Token");

        if (refreshToken == null) return ResponseEntity.badRequest().body("Missing token");

        try {
            String username = jwtUtil.extractUsername(refreshToken);
            UserDetails userDetails = userDetailsService.loadUserByUsername(username);
            if (!jwtUtil.isTokenValid(refreshToken, userDetails)) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("Invalid token");
            }

            String newAccessToken = jwtUtil.generateToken(userDetails);
            response.setHeader("Authorization", "Bearer " + newAccessToken);
            return ResponseEntity.ok("Token refreshed");

        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("Invalid token");
        }
    }
}
