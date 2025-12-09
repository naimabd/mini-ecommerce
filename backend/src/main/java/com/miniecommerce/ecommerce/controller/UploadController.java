package com.miniecommerce.ecommerce.controller;

import com.miniecommerce.ecommerce.service.StorageService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/upload")
@RequiredArgsConstructor
@Slf4j
public class UploadController {

    private final StorageService storageService;

    @PostMapping("/product")
    public ResponseEntity<Map<String, String>> uploadProductImage(@RequestParam("file") MultipartFile file) {
        return uploadImage(file, "product");
    }

    @PostMapping("/category")
    public ResponseEntity<Map<String, String>> uploadCategoryImage(@RequestParam("file") MultipartFile file) {
        return uploadImage(file, "category");
    }

    @PostMapping("/brand")
    public ResponseEntity<Map<String, String>> uploadBrandImage(@RequestParam("file") MultipartFile file) {
        return uploadImage(file, "brand");
    }

    @PostMapping("/variant")
    public ResponseEntity<Map<String, String>> uploadVariantImage(@RequestParam("file") MultipartFile file) {
        return uploadImage(file, "variant");
    }

    @PostMapping("/banner")
    public ResponseEntity<Map<String, String>> uploadBannerImage(@RequestParam("file") MultipartFile file) {
        return uploadImage(file, "banner");
    }

    private ResponseEntity<Map<String, String>> uploadImage(MultipartFile file, String type) {
        try {
            // Validate file
            if (file.isEmpty()) {
                return ResponseEntity.badRequest().body(Map.of("error", "File is empty"));
            }

            // Validate content type
            String contentType = file.getContentType();
            if (contentType == null || !contentType.startsWith("image/")) {
                return ResponseEntity.badRequest().body(Map.of("error", "Only image files are allowed"));
            }

            // Validate file size (max 5MB)
            if (file.getSize() > 5 * 1024 * 1024) {
                return ResponseEntity.badRequest().body(Map.of("error", "File size must be less than 5MB"));
            }

            String url;
            switch (type) {
                case "product":
                    url = storageService.uploadProductImage(file);
                    break;
                case "category":
                    url = storageService.uploadCategoryImage(file);
                    break;
                case "brand":
                    url = storageService.uploadBrandImage(file);
                    break;
                case "variant":
                    url = storageService.uploadVariantImage(file);
                    break;
                case "banner":
                    url = storageService.uploadBannerImage(file);
                    break;
                default:
                    url = storageService.uploadFile(file, "general");
            }

            Map<String, String> response = new HashMap<>();
            response.put("url", url);
            response.put("message", "File uploaded successfully");

            log.info("Image uploaded successfully: {} -> {}", type, url);
            return ResponseEntity.ok(response);

        } catch (IOException e) {
            log.error("Failed to upload image: {}", e.getMessage());
            return ResponseEntity.internalServerError().body(Map.of("error", "Failed to upload file: " + e.getMessage()));
        }
    }

    @DeleteMapping
    public ResponseEntity<Map<String, String>> deleteImage(@RequestParam("url") String url) {
        try {
            storageService.deleteFile(url);
            return ResponseEntity.ok(Map.of("message", "File deleted successfully"));
        } catch (Exception e) {
            log.error("Failed to delete image: {}", e.getMessage());
            return ResponseEntity.internalServerError().body(Map.of("error", "Failed to delete file: " + e.getMessage()));
        }
    }
}
