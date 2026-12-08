package com.devs2blu.backend_java;

import static org.assertj.core.api.Assertions.assertThat;

import com.devs2blu.backend_java.shared.health.HealthController;
import javax.sql.DataSource;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;
import org.springframework.http.HttpStatus;

class BackendJavaApplicationTests {

    @Test
    void healthEndpointReturnsUp() {
        DataSource dataSource = Mockito.mock(DataSource.class);
        HealthController controller = new HealthController(dataSource);

        var response = controller.health();

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.OK);
        assertThat(response.getBody()).containsEntry("status", "UP");
    }
}