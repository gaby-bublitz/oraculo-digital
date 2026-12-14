package com.devs2blu.backend_java.shared.config;

import com.zaxxer.hikari.HikariDataSource;
import javax.sql.DataSource;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Primary;

/**
 * Dois datasources, respeitando o isolamento de schemas da DevOps:
 * <ul>
 *   <li>{@code dataSource} (primario, usuario app_auth): JPA e Flyway do modulo auth.</li>
 *   <li>{@code knowledgeDataSource} (usuario app_knowledge): modulo knowledge (JdbcClient + Flyway proprio).</li>
 * </ul>
 */
@Configuration
public class DataSourcesConfig {

    @Bean
    @Primary
    public DataSource dataSource(
        @Value("${spring.datasource.url}") String url,
        @Value("${spring.datasource.username}") String username,
        @Value("${spring.datasource.password}") String password
    ) {
        return pool("auth-pool", url, username, password);
    }

    @Bean
    public DataSource knowledgeDataSource(
        @Value("${knowledge.datasource.url}") String url,
        @Value("${knowledge.datasource.username}") String username,
        @Value("${knowledge.datasource.password}") String password
    ) {
        return pool("knowledge-pool", url, username, password);
    }

    private static HikariDataSource pool(String name, String url, String username, String password) {
        HikariDataSource ds = new HikariDataSource();
        ds.setPoolName(name);
        ds.setJdbcUrl(url);
        ds.setUsername(username);
        ds.setPassword(password);
        ds.setMaximumPoolSize(5);
        return ds;
    }
}
