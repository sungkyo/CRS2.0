package egovframework.crs;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.ComponentScan;
import org.springframework.context.annotation.ImportResource;

@SpringBootApplication
@ComponentScan(basePackages = {"egovframework"})
@ImportResource("classpath:/spring/context-*.xml")
public class CrsApplication {

    public static void main(String[] args) {
        SpringApplication.run(CrsApplication.class, args);
    }
}
