package egovframework.crs.web;

import java.util.Collections;

import javax.servlet.http.HttpServletRequest;

import egovframework.ionsoft.co.kr.cmm.LoginUtil;
import egovframework.ionsoft.co.kr.system.service.UserVO;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.dao.DataAccessException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

//@Controller
public class LoginPageController {

    private static final Logger LOGGER = LoggerFactory.getLogger(LoginPageController.class);

    private final JdbcTemplate jdbcTemplate;

    public LoginPageController(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    @GetMapping("/login_page.do")
    public String loginPage() {
        return "main/login";
    }

    @GetMapping("/login.do")
    public String loginForm() {
        return "redirect:/login_page.do";
    }

    @PostMapping("/login.do")
    public String login(
            @RequestParam String empNo,
            @RequestParam String loginPwd,
            HttpServletRequest request,
            Model model) {
        if (empNo.trim().isEmpty() || loginPwd.isEmpty()) {
            model.addAttribute("message", "\uc0ac\ubc88\uacfc \ube44\ubc00\ubc88\ud638\ub97c \ud655\uc778\ud574 \uc8fc\uc138\uc694.");
            return "main/login";
        }

        try {
            UserVO user = findUser(empNo.trim(), egovframework.ionsoft.co.kr.cmm.util.EncryptUtil.encryptHmc(loginPwd));
            if (user == null) {
                LoginUtil.removeAdminSession(request);
                model.addAttribute("message", "\uc0ac\ubc88 \ub610\ub294 \ube44\ubc00\ubc88\ud638\uac00 \uc798\ubabb\ub418\uc5c8\uc2b5\ub2c8\ub2e4.");
                return "main/login";
            }

            request.getSession(true);
            request.changeSessionId();
            LoginUtil.setAdminSession(request, user);
            return "redirect:/mng/main/main.do";
        } catch (DataAccessException exception) {
            LOGGER.error("MariaDB login query failed", exception);
            model.addAttribute("message", "DB \uc778\uc99d \uc870\ud68c \uc911 \uc624\ub958\uac00 \ubc1c\uc0dd\ud588\uc2b5\ub2c8\ub2e4. \uc11c\ubc84 \ub85c\uadf8\ub97c \ud655\uc778\ud574 \uc8fc\uc138\uc694.");
            return "main/login";
        }
    }

    @GetMapping("/mng/main/main.do")
    public String main(HttpServletRequest request, Model model) {
        if (!LoginUtil.exitsAdminSession(request)) {
            return "redirect:/login_page.do";
        }

        UserVO user = LoginUtil.getAdminSession(request);
        model.addAttribute("userVO", user);
        model.addAttribute("fatcaMap", Collections.emptyMap());
        model.addAttribute("crsMap", Collections.emptyMap());
        return "main/main";
    }

    @GetMapping("/logout.do")
    public String logout(HttpServletRequest request) {
        LoginUtil.removeAdminSession(request);
        return "redirect:/login_page.do";
    }

    private UserVO findUser(String empNo, String encryptedPassword) {
        return jdbcTemplate.query(
                "SELECT CU.EMP_NO, CU.EMP_NM, CU.DEPT_CD, CU.BRCH_CD, CU.EMP_STAT, "
                        + "CU.HDP_NO, CU.EMAIL, CU.LOGIN_CNT, CU.FAIL_CNT, CU.LOGIN_DT, "
                        + "CU.PWD_DT, CU.FST_ID, CU.LT_ID, CU.FST_DT, CU.LT_DT, "
                        + "CU.TEL_NO, CUA.AUTHR_CD "
                        + "FROM TB_COAM_USER CU "
                        + "LEFT JOIN TB_COAM_USERAUTHR CUA ON CUA.EMP_NO = CU.EMP_NO "
                        + "WHERE CU.EMP_NO = ? AND CU.LOGIN_PWD = ? "
                        + "ORDER BY CUA.AUTHR_CD LIMIT 1",
                (resultSet, rowNumber) -> {
                    UserVO user = new UserVO();
                    user.setEmpNo(resultSet.getString("EMP_NO"));
                    user.setEmpNm(resultSet.getString("EMP_NM"));
                    user.setDeptCd(resultSet.getString("DEPT_CD"));
                    user.setBrchCd(resultSet.getString("BRCH_CD"));
                    user.setEmpStat(resultSet.getString("EMP_STAT"));
                    user.setHdpNo(resultSet.getString("HDP_NO"));
                    user.setEmail(resultSet.getString("EMAIL"));
                    user.setLoginCnt(resultSet.getInt("LOGIN_CNT"));
                    user.setFailCnt(resultSet.getString("FAIL_CNT"));
                    user.setLoginDt(resultSet.getString("LOGIN_DT"));
                    user.setPwdDt(resultSet.getString("PWD_DT"));
                    user.setFstId(resultSet.getString("FST_ID"));
                    user.setLtId(resultSet.getString("LT_ID"));
                    user.setFstDt(resultSet.getString("FST_DT"));
                    user.setLtDt(resultSet.getString("LT_DT"));
                    user.setTelNo(resultSet.getString("TEL_NO"));
                    user.setAuthrCd(resultSet.getString("AUTHR_CD"));
                    return user;
                },
                empNo,
                encryptedPassword)
                .stream()
                .findFirst()
                .orElse(null);
    }
}
