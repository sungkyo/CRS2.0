package egovframework.ionsoft.co.kr.cmm.util;

import java.util.List;

import javax.servlet.http.HttpServletRequest;

import egovframework.ionsoft.co.kr.cmm.service.EgovUserDetailsService;

/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : egovframework.ionsoft.co.kr.cmm.util
 * 파일명 : EgovUserDetailsHelper.java
 * 작성날짜 : 2015. 6. 30.
 * 처리업무 :Helper 클래스
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.    
 */
public class EgovUserDetailsHelper {
	
	static EgovUserDetailsService egovUserDetailsService;
	
	public EgovUserDetailsService getEgovUserDetailsService() {
		return egovUserDetailsService;
	}

	public void setEgovUserDetailsService(EgovUserDetailsService egovUserDetailsService) {
		this.egovUserDetailsService = egovUserDetailsService;
	}

	/**
	 * 인증된 사용자객체를 VO형식으로 가져온다.
	 * @return Object - 사용자 ValueObject
	 */
	public static Object getAuthenticatedAdmin(HttpServletRequest request) {
		return egovUserDetailsService.getAuthenticatedAdmin(request);
	}

	/**
	 * 인증된 사용자의 권한 정보를 가져온다.
	 * 
	 * @return List - 사용자 권한정보 목록
	 */
	public static List<String> getAuthorities() {
		return egovUserDetailsService.getAuthorities();
	}
	
	/**
	 * 인증된 사용자 여부를 체크한다.
	 * @return Boolean - 인증된 사용자 여부(TRUE / FALSE)	
	 */
	public static Boolean isAuthenticated() {
		return egovUserDetailsService.isAuthenticated();
	}
}
