package egovframework.crs.service;

import com.fasterxml.jackson.databind.JsonNode;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.web.client.RestTemplateBuilder;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;
import org.springframework.web.client.HttpStatusCodeException;
import org.springframework.web.client.ResourceAccessException;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.server.ResponseStatusException;

import java.time.Duration;
import java.util.List;
import java.util.Map;

@Service
public class GeminiChatService {

    private static final Logger logger = LoggerFactory.getLogger(GeminiChatService.class);
    private static final String GENERATE_CONTENT_URL =
            "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent";

    private final RestTemplate restTemplate;
    private final String apiKey;

    public GeminiChatService(
            RestTemplateBuilder restTemplateBuilder,
            @Value("${gemini.api-key:}") String apiKey) {
        this.restTemplate = restTemplateBuilder
                .setConnectTimeout(Duration.ofSeconds(10))
                .setReadTimeout(Duration.ofSeconds(60))
                .build();
        this.apiKey = apiKey;
    }

    public String generateReply(String message) {
        if (apiKey == null || apiKey.isBlank()) {
            throw new ResponseStatusException(HttpStatus.SERVICE_UNAVAILABLE, "Gemini API 키가 설정되지 않았습니다.");
        }

        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.APPLICATION_JSON);
        headers.set("x-goog-api-key", apiKey);
        Map<String, Object> requestBody = Map.of(
                "contents", List.of(Map.of("parts", List.of(Map.of("text", message))))
        );

        ResponseEntity<JsonNode> response;
        try {
            response = restTemplate.exchange(
                    GENERATE_CONTENT_URL,
                    HttpMethod.POST,
                    new HttpEntity<>(requestBody, headers),
                    JsonNode.class
            );
        } catch (HttpStatusCodeException exception) {
            logger.warn("Gemini API returned HTTP {}", exception.getStatusCode().value());
            throw new ResponseStatusException(
                    HttpStatus.BAD_GATEWAY,
                    "Gemini API 요청에 실패했습니다. API 키와 사용량 설정을 확인해 주세요."
            );
        } catch (ResourceAccessException exception) {
            logger.warn("Could not connect to Gemini API", exception);
            throw new ResponseStatusException(HttpStatus.GATEWAY_TIMEOUT, "Gemini API에 연결하지 못했습니다.");
        }

        JsonNode parts = response.getBody() == null
                ? null
                : response.getBody().path("candidates").path(0).path("content").path("parts");
        if (parts == null || !parts.isArray()) {
            throw new ResponseStatusException(HttpStatus.BAD_GATEWAY, "Gemini 응답에서 답변을 찾을 수 없습니다.");
        }

        StringBuilder reply = new StringBuilder();
        for (JsonNode part : parts) {
            if (part.hasNonNull("text")) {
                if (!reply.isEmpty()) {
                    reply.append('\n');
                }
                reply.append(part.get("text").asText());
            }
        }
        if (reply.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.BAD_GATEWAY, "Gemini가 텍스트 답변을 반환하지 않았습니다.");
        }
        return reply.toString();
    }
}
