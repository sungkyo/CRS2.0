package egovframework.ionsoft.co.kr.cmm.service.impl;

import java.util.ArrayList;
import java.util.List;

import javax.servlet.http.HttpServletRequest;

import egovframework.rte.fdl.cmmn.AbstractServiceImpl;
import egovframework.ionsoft.co.kr.cmm.LoginUtil;
import egovframework.ionsoft.co.kr.cmm.service.EgovUserDetailsService;
//import egovframework.ionsoft.co.kr.member.service.LoginVO;

/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : egovframework.ionsoft.co.kr.cmm.service.impl
 * 파일명 : EgovTestUserDetailsServiceImpl.java
 * 작성날짜 : 2015. 6. 30.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.    
 */
public class EgovTestUserDetailsServiceImpl extends AbstractServiceImpl implements EgovUserDetailsService {

	public Object getAuthenticatedAdmin(HttpServletRequest request) {
		return null;
	}

	public List<String> getAuthorities() {

		// 권한 설정을 리턴한다.

		List<String> listAuth = new ArrayList<String>();
		listAuth.add("IS_AUTHENTICATED_ANONYMOUSLY");
		listAuth.add("IS_AUTHENTICATED_FULLY");
		listAuth.add("IS_AUTHENTICATED_REMEMBERED");
		listAuth.add("ROLE_ADMIN");
		listAuth.add("ROLE_ANONYMOUS");
		listAuth.add("ROLE_RESTRICTED");
		listAuth.add("ROLE_USER");

		return listAuth;
	}

	public Boolean isAuthenticated() {
		// 인증된 유저인지 확인한다.


		return true;
	}
	
}
