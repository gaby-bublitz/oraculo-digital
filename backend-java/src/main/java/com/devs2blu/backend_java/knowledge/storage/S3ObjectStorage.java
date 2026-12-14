package com.devs2blu.backend_java.knowledge.storage;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import software.amazon.awssdk.core.exception.SdkException;
import software.amazon.awssdk.core.sync.RequestBody;
import software.amazon.awssdk.services.s3.S3Client;
import software.amazon.awssdk.services.s3.model.DeleteObjectRequest;
import software.amazon.awssdk.services.s3.model.PutObjectRequest;

@Component
public class S3ObjectStorage implements ObjectStorage {

    private final S3Client s3;
    private final String bucket;

    public S3ObjectStorage(S3Client s3, @Value("${aws.s3.bucket:}") String bucket) {
        this.s3 = s3;
        this.bucket = bucket;
    }

    @Override
    public void put(String objectKey, byte[] content, String contentType) {
        requireBucket();
        try {
            s3.putObject(
                PutObjectRequest.builder()
                    .bucket(bucket)
                    .key(objectKey)
                    .contentType(contentType)
                    .build(),
                RequestBody.fromBytes(content)
            );
        } catch (SdkException ex) {
            throw new StorageUnavailableException("Falha ao gravar objeto no armazenamento.", ex);
        }
    }

    @Override
    public void delete(String objectKey) {
        requireBucket();
        try {
            s3.deleteObject(DeleteObjectRequest.builder().bucket(bucket).key(objectKey).build());
        } catch (SdkException ex) {
            throw new StorageUnavailableException("Falha ao remover objeto do armazenamento.", ex);
        }
    }

    private void requireBucket() {
        if (bucket == null || bucket.isBlank()) {
            throw new StorageUnavailableException("S3_BUCKET_NAME nao configurado.", null);
        }
    }
}
