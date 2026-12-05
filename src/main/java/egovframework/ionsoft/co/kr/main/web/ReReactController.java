package egovframework.ionsoft.co.kr.main.web;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.RequestMapping;

@Controller
public class ReReactController {

    /**
     * React CRS2.0 메인 SPA 화면 진입
     */
    @RequestMapping(value = "/re_main.do")
    public String reMainPage(ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
        return "main/re_main";
    }

    /**
     * React CRS2.0 전용 로그인 화면
     */
    @RequestMapping(value = "/re_login.do")
    public String reLoginPage(ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
        return "main/re_login";
    }
}
