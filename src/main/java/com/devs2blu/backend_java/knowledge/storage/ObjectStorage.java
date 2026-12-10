package com.devs2blu.backend_java.knowledge.storage;

/** Armazenamento de originais (S3 privado). */
public interface ObjectStorage {

    void put(String objectKey, byte[] content, String contentType);

    void delete(String objectKey);
}
