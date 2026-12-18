package sn.dgcv.badgepro;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Tag;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.test.web.servlet.assertj.MockMvcTester;

/** L'application démarre et répond à la sonde de santé utilisée par Docker et le déploiement. */
@Tag("integration")
@SpringBootTest
@AutoConfigureMockMvc
class DemarrageApplicationTest {

  @Autowired private MockMvcTester mvc;

  @Test
  void leServeurDemarreEtSaSanteEstUp() {
    assertThat(mvc.get().uri("/actuator/health"))
        .hasStatusOk()
        .bodyJson()
        .extractingPath("$.status")
        .isEqualTo("UP");
  }
}
