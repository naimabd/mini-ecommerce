package com.miniecommerce.ecommerce.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import software.amazon.awssdk.core.sync.RequestBody;
import software.amazon.awssdk.services.s3.S3Client;
import software.amazon.awssdk.services.s3.model.DeleteObjectRequest;
import software.amazon.awssdk.services.s3.model.PutObjectRequest;

import java.io.IOException;
import java.util.UUID;

@Service
@RequiredArgsConstructor
@Slf4j
public class StorageService {

    private final S3Client s3Client;

    @Value("${r2.bucket}")
    private String bucket;

    @Value("${r2.public-url}")
    private String publicUrl;

    /**
     * Upload a file to R2 storage
     * @param file The file to upload
     * @param folder The folder path (e.g., "products", "categories", "brands")
     * @return The public URL of the uploaded file
     */
    public String uploadFile(MultipartFile file, String folder) throws IOException {
        String originalFilename = file.getOriginalFilename();
        String extension = "";
        if (originalFilename != null && originalFilename.contains(".")) {
            extension = originalFilename.substring(originalFilename.lastIndexOf("."));
        }

        // Generate unique filename
        String filename = folder + "/" + UUID.randomUUID().toString() + extension;

        // Determine content type
        String contentType = file.getContentType();
        if (contentType == null) {
            contentType = "application/octet-stream";
        }

        PutObjectRequest putObjectRequest = PutObjectRequest.builder()
                .bucket(bucket)
                .key(filename)
                .contentType(contentType)
                .build();

        s3Client.putObject(putObjectRequest, RequestBody.fromBytes(file.getBytes()));

        log.info("File uploaded successfully: {}", filename);

        return publicUrl + "/" + filename;
    }

    /**
     * Delete a file from R2 storage
     * @param fileUrl The public URL of the file to delete
     */
    public void deleteFile(String fileUrl) {
        if (fileUrl == null || !fileUrl.startsWith(publicUrl)) {
            return;
        }

        String key = fileUrl.replace(publicUrl + "/", "");

        DeleteObjectRequest deleteObjectRequest = DeleteObjectRequest.builder()
                .bucket(bucket)
                .key(key)
                .build();

        s3Client.deleteObject(deleteObjectRequest);
        log.info("File deleted successfully: {}", key);
    }

    /**
     * Upload product image
     */
    public String uploadProductImage(MultipartFile file) throws IOException {
        return uploadFile(file, "products");
    }

    /**
     * Upload category image
     */
    public String uploadCategoryImage(MultipartFile file) throws IOException {
        return uploadFile(file, "categories");
    }

    /**
     * Upload brand logo
     */
    public String uploadBrandImage(MultipartFile file) throws IOException {
        return uploadFile(file, "brands");
    }

    /**
     * Upload variant image
     */
    public String uploadVariantImage(MultipartFile file) throws IOException {
        return uploadFile(file, "variants");
    }

    /**
     * Upload banner image
     */
    public String uploadBannerImage(MultipartFile file) throws IOException {
        return uploadFile(file, "banners");
    }
}
