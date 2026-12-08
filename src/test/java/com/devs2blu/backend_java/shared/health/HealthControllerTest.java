package com.devs2blu.backend_java.shared.health;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import java.sql.Connection;
import java.sql.SQLException;
import javax.sql.DataSource;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;

class HealthControllerTest {

    @Test
    void healthEndpointReturnsUp() {
        DataSource dataSource = mock(DataSource.class);
        HealthController controller = new HealthController(dataSource);

        var response = controller.health();

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.OK);
        assertThat(response.getBody())
            .containsEntry("status", "UP")
            .containsEntry("service", "backend-java")
            .containsKey("timestamp");
    }

    @Test
    void readyEndpointReturnsReadyWhenDatabaseConnectionIsValid() throws Exception {
        DataSource dataSource = mock(DataSource.class);
        Connection connection = mock(Connection.class);
        when(dataSource.getConnection()).thenReturn(connection);
        when(connection.isValid(2)).thenReturn(true);

        HealthController controller = new HealthController(dataSource);
        var response = controller.ready();

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.OK);
        assertThat(response.getBody())
            .containsEntry("status", "READY")
            .containsEntry("database", "UP")
            .containsKey("timestamp");
    }

    @Test
    void readyEndpointReturnsServiceUnavailableWhenDatabaseConnectionIsInvalid() throws Exception {
        DataSource dataSource = mock(DataSource.class);
        Connection connection = mock(Connection.class);
        when(dataSource.getConnection()).thenReturn(connection);
        when(connection.isValid(2)).thenReturn(false);

        HealthController controller = new HealthController(dataSource);
        var response = controller.ready();

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.SERVICE_UNAVAILABLE);
        assertThat(response.getBody())
            .containsEntry("status", "NOT_READY")
            .containsEntry("database", "DOWN");
    }

    @Test
    void readyEndpointFailsClosedWhenDatabaseThrowsException() throws Exception {
        DataSource dataSource = mock(DataSource.class);
        when(dataSource.getConnection()).thenThrow(new SQLException("Connection refused"));

        HealthController controller = new HealthController(dataSource);
        var response = controller.ready();

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.SERVICE_UNAVAILABLE);
        assertThat(response.getBody())
            .containsEntry("status", "NOT_READY")
            .containsEntry("database", "DOWN")
            .doesNotContainValue("Connection refused");
    }
}