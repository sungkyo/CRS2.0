package egovframework.ionsoft.co.kr.main.web;

import java.util.HashMap;
import java.util.Map;

import javax.servlet.http.HttpServletRequest;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;

import egovframework.ionsoft.co.kr.cmm.LoginUtil;
import egovframework.ionsoft.co.kr.cmm.util.EncryptUtil;
import egovframework.ionsoft.co.kr.system.service.SystemService;
import egovframework.ionsoft.co.kr.system.service.UserVO;

/**
 * [CRS2.0] React SPA 인증 API
 *  - 세션 확인/로그인/로그아웃을 JSON 으로 처리한다.
 *  - 화면(SPA)은 이 API 로 로그인 여부를 판단하고, 미로그인 시 로그인 화면만 렌더링한다.
 */
@Controller
public class ReAuthController {

	private static final Logger logger = LoggerFactory.getLogger(ReAuthController.class);

	@Autowired
	private SystemService systemService;

	/**
	 * 현재 세션의 로그인 상태 조회
	 */
	@RequestMapping(value = "/re/api/session.do", method = { RequestMethod.GET, RequestMethod.POST })
	@ResponseBody
	public Map<String, Object> session(HttpServletRequest request) {
		Map<String, Object> result = new HashMap<String, Object>();
		UserVO userVO = LoginUtil.getAdminSession(request);

		if (userVO == null || isEmpty(userVO.getEmpNo())) {
			result.put("success", true);
			result.put("login", false);
			return result;
		}

		result.put("success", true);
		result.put("login", true);
		result.put("empNo", userVO.getEmpNo());
		result.put("empNm", userVO.getEmpNm());
		result.put("authrCd", userVO.getAuthrCd());
		return result;
	}

	/**
	 * 로그인 (JSON)
	 * 요청: { "empNo": "admin", "loginPwd": "a1234" }
	 */
	@RequestMapping(value = "/re/api/login.do", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> login(@RequestBody Map<String, Object> body, HttpServletRequest request) {
		Map<String, Object> result = new HashMap<String, Object>();

		String empNo = firstString(body, "empNo", "userId", "id");
		String pwd = firstString(body, "loginPwd", "pwd", "password");

		if (isEmpty(empNo) || isEmpty(pwd)) {
			result.put("success", false);
			result.put("message", "아이디와 비밀번호를 입력해 주세요.");
			return result;
		}

		try {
			UserVO param = new UserVO();
			param.setEmpNo(empNo.trim());
			param.setLoginPwd(EncryptUtil.encryptHmc(pwd));

			UserVO userVO = systemService.selectUser(param);

			if (userVO == null || isEmpty(userVO.getEmpNo())) {
				result.put("success", false);
				result.put("message", "아이디 또는 비밀번호가 올바르지 않습니다.");
				return result;
			}

			LoginUtil.setAdminSession(request, userVO);

			result.put("success", true);
			result.put("login", true);
			result.put("empNo", userVO.getEmpNo());
			result.put("empNm", userVO.getEmpNm());
			result.put("authrCd", userVO.getAuthrCd());
			return result;

		} catch (Exception e) {
			logger.error("[CRS2.0] 로그인 처리 중 오류", e);
			result.put("success", false);
			result.put("message", "로그인 처리 중 오류가 발생했습니다.");
			return result;
		}
	}

	/**
	 * 로그아웃
	 */
	@RequestMapping(value = "/re/api/logout.do", method = { RequestMethod.GET, RequestMethod.POST })
	@ResponseBody
	public Map<String, Object> logout(HttpServletRequest request) {
		Map<String, Object> result = new HashMap<String, Object>();
		try {
			LoginUtil.removeAdminSession(request);
			if (request.getSession(false) != null) {
				request.getSession(false).invalidate();
			}
			result.put("success", true);
		} catch (Exception e) {
			logger.error("[CRS2.0] 로그아웃 처리 중 오류", e);
			result.put("success", false);
			result.put("message", "로그아웃 처리 중 오류가 발생했습니다.");
		}
		return result;
	}

	private static boolean isEmpty(String value) {
		return value == null || value.trim().length() == 0;
	}

	private static String firstString(Map<String, Object> body, String... keys) {
		if (body == null) {
			return null;
		}
		for (String key : keys) {
			Object value = body.get(key);
			if (value != null && String.valueOf(value).trim().length() > 0) {
				return String.valueOf(value);
			}
		}
		return null;
	}
}
