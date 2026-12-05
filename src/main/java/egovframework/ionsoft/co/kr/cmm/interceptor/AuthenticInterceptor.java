package egovframework.ionsoft.co.kr.cmm.interceptor;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import java.util.Set;

import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.apache.commons.lang.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.servlet.ModelAndViewDefiningException;
import org.springframework.web.servlet.handler.HandlerInterceptorAdapter;
import org.springframework.web.util.UrlPathHelper;

import com.hmcib.sso.Ticket;

import egovframework.ionsoft.co.kr.cmm.LoginUtil;
import egovframework.ionsoft.co.kr.core.Constants;
import egovframework.ionsoft.co.kr.core.EgovProperties;
import egovframework.ionsoft.co.kr.core.EgovStringUtil;
import egovframework.ionsoft.co.kr.system.service.ConnectionLogVO;
import egovframework.ionsoft.co.kr.system.service.MenuAutrVO;
import egovframework.ionsoft.co.kr.system.service.SystemService;
import egovframework.ionsoft.co.kr.system.service.UserVO;


import org.springframework.stereotype.Component;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.cmm.interceptor
 * 파일명 : AuthenticInterceptor.java
 * 작성날짜 : 2016. 3. 24.
 * 처리업무 :로그인권한 체크 Interceptor
 * 수정내용 :

 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.    
 */
@Component
public class AuthenticInterceptor extends HandlerInterceptorAdapter  {
	private Set<String> permittedURL;

	@Autowired
	private SystemService systemService;

	public void setPermittedURL(Set<String> permittedURL) {
		this.permittedURL = permittedURL;
	}

	/**
	 * 세션에 계정정보(LoginVO)가 있는지 여부로 인증 여부를 체크한다.
	 * 계정정보(LoginVO)가 없다면, 로그인 페이지로 이동한다.
	 */
	@Override
	public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {	
		boolean isPermittedURL = false; 
		boolean isAuthURL = true;
		UrlPathHelper urlPathHelper = new UrlPathHelper();
		UserVO userVO = LoginUtil.getAdminSession(request);

		String authrCd = "X";
		if (userVO != null) {
			authrCd = userVO.getAuthrCd();
		}

		String server_domain = request.getServerName();
		String hmc_domains[] =  EgovStringUtil.split(EgovProperties.getPathProperty("dmation.hmc.host"), ";");
		String hmc_domain = "";

		for(int i = 0, j = hmc_domains.length; i < j; i++){

			if(hmc_domains[i].equals(server_domain)){
				hmc_domain = hmc_domains[i];
				break;
			}

		}

		if(!"".equals(hmc_domain)){
			//실서버의 경우 SSO인증으로 체크
			Cookie[] cookies = request.getCookies();
			String hssoTicket = null;

			if (cookies != null) {
				for(int i=0;i<cookies.length;i++){
					if ("hssoTicket".equals(cookies[i].getName())) {
						hssoTicket = cookies[i].getValue();
						break;
					}
				}
			}
			Ticket ticket = new Ticket();
			if (hssoTicket == null) {

				if (StringUtils.equals("Y", request.getHeader("X-AJAX")) == true) {
					ModelAndView modelAndView = new ModelAndView("common/error/ssoAuthJSON");
					throw new ModelAndViewDefiningException(modelAndView);
				}

				ModelAndView modelAndView = new ModelAndView("common/error/ssoAuth");
				throw new ModelAndViewDefiningException(modelAndView);

			}else{
				String userId = null;
				if (ticket.isAlive() != true) {
				// 통합인증서버 접속테스트
				} else if (hssoTicket == null || ticket.validate(hssoTicket) != Ticket.ERR_OK) {

					if (StringUtils.equals("Y", request.getHeader("X-AJAX")) == true) {
						ModelAndView modelAndView = new ModelAndView("common/error/ssoAuthJSON");
						throw new ModelAndViewDefiningException(modelAndView);
					}

					ModelAndView modelAndView = new ModelAndView("common/error/ssoAuth");
					throw new ModelAndViewDefiningException(modelAndView);

				} else {
					userId = ticket.getUserId(hssoTicket);
				}

				// SSO 처리결과 사용자 아이디가 존재하면 로그인 처리
				if (userId != null) {

					if(userVO == null){
						userVO = systemService.loginSSO(request, userId);

						if (userVO == null) {


							if (StringUtils.equals("Y", request.getHeader("X-AJAX")) == true) {
								ModelAndView modelAndView = new ModelAndView("common/error/ssoAuthJSON");
								throw new ModelAndViewDefiningException(modelAndView);
							}

							ModelAndView modelAndView = new ModelAndView("common/error/ssoAuth");
							throw new ModelAndViewDefiningException(modelAndView);
						}else{
							LoginUtil.removeAdminSession(request);
							authrCd = userVO.getAuthrCd();
							// 접속로그 기록
							ConnectionLogVO connectionLogVO = new ConnectionLogVO();
							connectionLogVO.setEmpNo(userVO.getEmpNo());
							connectionLogVO.setUserNm(userVO.getEmpNm());
							connectionLogVO.setLoginIpAddr(request.getRemoteAddr());
							connectionLogVO.setLoginLogoutDvcd(Constants.LOGIN_LOGOUT_IN);
							connectionLogVO.setFstId(userVO.getEmpNo());
							systemService.insertConnectionLog(connectionLogVO);

							LoginUtil.setAdminSession(request, userVO);
						}
					}
				}else{

					if (StringUtils.equals("Y", request.getHeader("X-AJAX")) == true) {
						ModelAndView modelAndView = new ModelAndView("common/error/ssoAuthJSON");
						throw new ModelAndViewDefiningException(modelAndView);
					}

					ModelAndView modelAndView = new ModelAndView("common/error/ssoAuth");
					throw new ModelAndViewDefiningException(modelAndView);
				}
			}

		}

		String requestURI = urlPathHelper.getOriginatingRequestUri(request); //요청 URI

		// 로그인제외 url
		Iterator<String> permittedURLs = permittedURL.iterator();
		
		while(permittedURLs.hasNext()){
			if(requestURI.equals(permittedURLs.next())){
				isPermittedURL = true;
				break;
			}
		}

		// [CRS2.0] React SPA 인증 처리
		// 로그인 화면/인증 API/정적 자원만 예외. /re_main.do 등 SPA 화면과 /re/api/** 는 세션 필수
		if (requestURI.startsWith("/re_assets/") || requestURI.startsWith("/re/api/session.do")
				|| requestURI.startsWith("/re/api/login.do") || requestURI.startsWith("/re/api/logout.do")
				|| requestURI.startsWith("/listBatch/") || requestURI.startsWith("/target/")) {
			isPermittedURL = true;
		}
		
		if (isPermittedURL == false &&!"X".equals(authrCd)) {

			if (StringUtils.equals("Y", request.getHeader("X-AJAX")) == false) {
				//사용자가 호출한 url검증
				MenuAutrVO mav = new MenuAutrVO();
				mav.setMenuUrl(requestURI);
				mav.setAuthrCd(authrCd);
				//메뉴여부 체크
				String menuYn = systemService.selectMenuCheck(mav);

				if("Y".equals(menuYn)){
					//메뉴 권한체크				
					String authYn = systemService.selectMenuAuthCheck(mav);			
					if(!"Y".equals(authYn)){
						isAuthURL = false;
					}
				}
			}
		}	
		
		if(isPermittedURL == false){
			if (userVO == null) {
				// [CRS2.0] React SPA: 화면 요청은 로그인 화면으로 리다이렉트, API 요청은 401 JSON
				if (requestURI.startsWith("/re")) {
					if (requestURI.startsWith("/re/api")) {
						response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
						response.setContentType("application/json");
						response.setCharacterEncoding("UTF-8");
						response.getWriter().write("{\"success\":false,\"login\":false,\"message\":\"로그인이 필요합니다.\",\"redirect\":\"/re_login.do\"}");
						response.getWriter().flush();
						return false;
					}
					response.sendRedirect(request.getContextPath() + "/re_login.do");
					return false;
				}
				if (isPermittedURL == false) {
					if (StringUtils.equals("Y", request.getHeader("X-AJAX")) == true) {
						ModelAndView modelAndView = new ModelAndView("common/error/noAuthJSON");
						throw new ModelAndViewDefiningException(modelAndView);
					}
	
					ModelAndView modelAndView = new ModelAndView("common/error/noAuth");
					throw new ModelAndViewDefiningException(modelAndView);
				}
			}else{
				if (isPermittedURL == false) {
					if (isAuthURL == false) {				
						ModelAndView modelAndView = new ModelAndView("common/error/noAuth");
						throw new ModelAndViewDefiningException(modelAndView);
					}
				}	
			}
		}
		
		List<MenuAutrVO> menuList = new ArrayList<MenuAutrVO>();

		// 사용자 메뉴 리스트
		List<MenuAutrVO> list = systemService.selectUsrAuthListAll();
		// 현재 메뉴의 권한 정보, read, write, download 등의 권한제어에 사용
		MenuAutrVO menuAutrVO = new MenuAutrVO();
		MenuAutrVO parentAutrVO = null;
		String paramMenuCd = request.getParameter("menuCd");

		if (list != null) {
			// 현재 메뉴 찾기
			for (int i=0; i<list.size(); i++) {
				MenuAutrVO menuAutrVO1 = list.get(i);
				
				if (StringUtils.equals(menuAutrVO1.getAuthrCd(), authrCd) == true) {
					if (StringUtils.equals(menuAutrVO1.getIsuse(), "Y") == true) {	// 시스템관리 > 메뉴권한관리  사용여부 적용. 2016.08.23
						menuList.add(menuAutrVO1);
					}
				}
				if (StringUtils.isNotEmpty(paramMenuCd) && StringUtils.equalsIgnoreCase(paramMenuCd, menuAutrVO1.getMenuCd())) {
					menuAutrVO = menuAutrVO1;
				} else if (StringUtils.isEmpty(paramMenuCd) && StringUtils.equalsIgnoreCase(requestURI, menuAutrVO1.getMenuUrl())) {
					menuAutrVO = menuAutrVO1;
				} else if (StringUtils.isEmpty(paramMenuCd) && StringUtils.isNotEmpty(menuAutrVO1.getMenuPrefix()) 
						&& StringUtils.startsWithIgnoreCase(requestURI, menuAutrVO1.getMenuPrefix())) {
					menuAutrVO = menuAutrVO1;
				}
			}
			if (menuAutrVO != null && StringUtils.isNotEmpty(menuAutrVO.getMenuCd())) {
				// 부모 메뉴 찾기
				for (int i=0; i<menuList.size(); i++) {
					if (StringUtils.equals(menuList.get(i).getMenuCd(), menuAutrVO.getUpperCd()) == true) {
						parentAutrVO = menuList.get(i);
						break;
					}
				}
			}
		}
		request.setAttribute("userVO", userVO);
		request.setAttribute("menuList", menuList);
		request.setAttribute("menuAutrVO", menuAutrVO);
		request.setAttribute("parentAutrVO", parentAutrVO);

		return true;
	}

	/**
	 * 메뉴 및 권한 목록  
	 */
	@Override
	public void postHandle(HttpServletRequest request, HttpServletResponse response, Object handler, ModelAndView modelAndView) throws Exception {
		super.postHandle(request, response, handler, modelAndView);
	}

}
