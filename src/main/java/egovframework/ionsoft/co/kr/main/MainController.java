package egovframework.ionsoft.co.kr.main;

import java.util.ArrayList;

import javax.annotation.Resource;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.apache.commons.lang3.StringUtils;
import org.apache.log4j.Logger;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.ModelAttribute;
import java.util.List;
import egovframework.ionsoft.co.kr.cmm.util.JSONUtil;
import egovframework.ionsoft.co.kr.system.service.MenuAutrVO;
import org.json.simple.JSONObject;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import egovframework.ionsoft.co.kr.cmm.EgovMessageSource;
import egovframework.ionsoft.co.kr.cmm.LoginUtil;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.EncryptUtil;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.cmm.util.RMapUtil;
import egovframework.ionsoft.co.kr.core.Constants;
import egovframework.ionsoft.co.kr.system.service.ConnectionLogVO;
import egovframework.ionsoft.co.kr.system.service.SystemService;
import egovframework.ionsoft.co.kr.system.service.UserVO;

/**
 * 프로젝트명 : hmc_crs
 * 패키지명 : egovframework.ionsoft.co.kr.main
 * 파일명 : MainController.java
 * 작성날짜 : 2016. 5. 30.
 * 처리업무 : 운영자 메인 Controller
 * 수정내용 :
 
 * Copyright (c) 2013-2020 Datamation. Inc All Rights Reserved.    
 */
@Controller
//@RequestMapping("")
public class MainController {
	private Logger log = Logger.getLogger(this.getClass());
	
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
	
	@Autowired
	private SystemService systemService;


	@RequestMapping(value="/login_page.do")
	public String loginPage(ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
		return "main/login";
	}
	
	@RequestMapping(value="/mng/main/main.do")
	public String selectMuliBoardPage(ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
		RMap rmap = RMapUtil.getRMap(request);
		DMap totMap = systemService.selectMainData(rmap);

		model.addAttribute("totMap", totMap);
		model.addAttribute("rmap", rmap);
		return "main/main";
	}

	@RequestMapping(value="/mng/main/mainData.do")
	public @ResponseBody JSONObject selectMainData(HttpServletRequest request) throws Exception {
		RMap rmap = RMapUtil.getRMap(request);
		DMap totMap = systemService.selectMainData(rmap);
		return JSONUtil.getMapToJSONObject(totMap);
	}

	@RequestMapping(value="/menu/userMenuList.do")
	public @ResponseBody JSONObject selectUserMenuList(HttpServletRequest request) throws Exception {
		UserVO userVO = LoginUtil.getAdminSession(request);
		String authrCd = (userVO != null) ? userVO.getAuthrCd() : "ADMIN";
		
		List<MenuAutrVO> list = systemService.selectUsrAuthListAll();
		List<MenuAutrVO> filtered = new java.util.ArrayList<>();
		if (list != null) {
			for (MenuAutrVO vo : list) {
				if (org.apache.commons.lang.StringUtils.equals(vo.getAuthrCd(), authrCd) 
					&& org.apache.commons.lang.StringUtils.equals(vo.getIsuse(), "Y")) {
					filtered.add(vo);
				}
			}
		}
		return JSONUtil.getListToJSONObject(filtered);
	}
	
	
	@RequestMapping(value="/login.do")
	public String login(@ModelAttribute("userVO") UserVO userVO, ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
		log.debug("Start LoginAction.login");
		log.debug(userVO);
		System.out.println("1. userVO.getLoginPwd()="+userVO.getLoginPwd());
		userVO.setLoginPwd(EncryptUtil.encryptHmc(userVO.getLoginPwd()));
		System.out.println("2. userVO.getLoginPwd()="+userVO.getLoginPwd());
		System.out.println("3. EncryptUtil.encryptHmc()="+EncryptUtil.encryptHmc("000"));
		
		userVO = systemService.selectUser(userVO);
		
		if (userVO == null) { // 로그인 실패
			String message = egovMessageSource.getMessage("fail.common.login");
			model.addAttribute("message", message);
			LoginUtil.removeAdminSession(request);
			
			return "main/login";
		}
		
		// 접속로그 기록
		ConnectionLogVO connectionLogVO = new ConnectionLogVO();
		connectionLogVO.setEmpNo(userVO.getEmpNo());
		connectionLogVO.setUserNm(userVO.getEmpNm());
		connectionLogVO.setLoginIpAddr(request.getRemoteAddr());
		connectionLogVO.setLoginLogoutDvcd(Constants.LOGIN_LOGOUT_IN);
		connectionLogVO.setFstId(userVO.getEmpNo());
		systemService.insertConnectionLog(connectionLogVO);
		
		LoginUtil.setAdminSession(request, userVO);
		return "redirect:/mng/main/main.do";
	}
	
	@RequestMapping(value="/logout.do")
	public String logout(ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		// 접속로그 기록
		UserVO userVO = LoginUtil.getAdminSession(request);
		if (userVO != null) {
			ConnectionLogVO connectionLogVO = new ConnectionLogVO();
			connectionLogVO.setEmpNo(userVO.getEmpNo());
			connectionLogVO.setUserNm(userVO.getEmpNm());
			connectionLogVO.setLoginIpAddr(request.getRemoteAddr());
			connectionLogVO.setLoginLogoutDvcd(Constants.LOGIN_LOGOUT_OUT);
			connectionLogVO.setFstId(userVO.getEmpNo());
			systemService.insertConnectionLog(connectionLogVO);
		}
		
		LoginUtil.removeAdminSession(request);
		
		return "redirect:/login_page.do";
	}
	
	/**
	 * 동적 메뉴 라우팅 (DB 기반 100% 동적 리다이렉트)
	 */
	@RequestMapping(value="/menu/{module}.do")
	public String dynamicMenuRedirect(@PathVariable("module") String module, @RequestParam(value="menuCd", required=false) String menuCd, HttpServletRequest request) throws Exception {
		UserVO userVO = LoginUtil.getAdminSession(request);
		String authrCd = (userVO != null && StringUtils.isNotEmpty(userVO.getAuthrCd())) ? userVO.getAuthrCd() : "ADMIN";
		
		// DB(TB_COAC_MENU_NEW)에서 사용자 권한별 메뉴 목록 동적 조회
		List<MenuAutrVO> list = systemService.selectUsrAuthListAll();
		if (list != null) {
			String parentUrl = "/menu/" + module + ".do";
			String parentMenuCd = menuCd;
			
			if (StringUtils.isEmpty(parentMenuCd)) {
				for (MenuAutrVO vo : list) {
					if (StringUtils.equalsIgnoreCase(vo.getMenuUrl(), parentUrl)) {
						parentMenuCd = vo.getMenuCd();
						break;
					}
				}
			}
			
			if (StringUtils.isNotEmpty(parentMenuCd)) {
				for (MenuAutrVO vo : list) {
					if (StringUtils.equals(vo.getAuthrCd(), authrCd) && StringUtils.equals(vo.getUpperCd(), parentMenuCd) && StringUtils.isNotEmpty(vo.getMenuUrl())) {
						return "redirect:" + vo.getMenuUrl() + "?menuCd=" + vo.getMenuCd();
					}
				}
			}
		}
		
		return "main/main";
	}
	
	/**
	 * test
	 */
	@RequestMapping(value="/menu/test.do")
	public String test(ModelMap model, HttpServletRequest request, HttpServletResponse response) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);

		//Param전달
		model.addAttribute("rmap", rmap);
		return "menu/system";
	}
	
}
