package com.devs2blu.backend_java.knowledge.config;

import java.net.URI;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import software.amazon.awssdk.regions.Region;
import software.amazon.awssdk.services.s3.S3Client;
import software.amazon.awssdk.services.s3.S3ClientBuilder;

@Configuration
public class S3Config {

    /**
     * Credenciais pela cadeia padrao da AWS (perfil/IRSA/variaveis de ambiente), nunca no codigo.
     * Para desenvolvimento local, AWS_S3_ENDPOINT permite apontar para um S3 compativel (ex.: MinIO).
     */
    @Bean
    public S3Client s3Client(
        @Value("${aws.region:us-east-1}") String region,
        @Value("${aws.s3.endpoint:}") String endpoint
    ) {
        S3ClientBuilder builder = S3Client.builder().region(Region.of(region));
        if (endpoint != null && !endpoint.isBlank()) {
            builder.endpointOverride(URI.create(endpoint)).forcePathStyle(true);
        }
        return builder.build();
    }
}
