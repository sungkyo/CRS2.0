package egovframework.crs.web;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/crs")
public class CrsController {

    @GetMapping("/status")
    public Map<String, Object> getCrsStatus() {
        Map<String, Object> result = new HashMap<>();
        result.put("projectName", "CRS2.0");
        result.put("eGovFrameVersion", "4.3.0");
        result.put("status", "ACTIVE");
        result.put("message", "전자정부 프레임워크 4.3.0 기반 CRS2.0 시스템 정상 동작 중");
        return result;
    }
}
