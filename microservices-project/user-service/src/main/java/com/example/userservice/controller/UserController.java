package com.example.userservice.controller;

import com.example.userservice.config.AppConfig;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/api/config")
public class UserController {

    @Value("${app.max-value}")
    private Integer maxValueFromAnnotation;

    @Value("${app.min-value}")
    private Integer minValueFromAnnotation;

    @Autowired
    private AppConfig appConfig;

    @GetMapping("/value-annotation")
    public ResponseEntity<Map<String, Object>> getConfigUsingValueAnnotation() {
        Map<String, Object> response = Map.of(
            "method", "Using @Value Annotation",
            "max-value", maxValueFromAnnotation,
            "min-value", minValueFromAnnotation,
            "description", "Config retrieved using @Value annotation from Config Server"
        );
        return new ResponseEntity<>(response, HttpStatus.OK);
    }

    @GetMapping("/configurable-properties")
    public ResponseEntity<Map<String, Object>> getConfigUsingConfigurationProperties() {
        Map<String, Object> response = Map.of(
            "method", "Using @ConfigurationProperties Class",
            "max-value", appConfig.getMaxValue(),
            "min-value", appConfig.getMinValue(),
            "description", "Config retrieved using @ConfigurationProperties class from Config Server"
        );
        return new ResponseEntity<>(response, HttpStatus.OK);
    }

    @GetMapping("/health")
    public ResponseEntity<String> health() {
        return new ResponseEntity<>("Config Service is running", HttpStatus.OK);
    }

}
