package egovframework.ionsoft.co.kr.cmm.service.impl;

import java.util.ArrayList;
import java.util.List;

import javax.servlet.http.HttpServletRequest;

import org.springframework.web.context.request.RequestAttributes;
import org.springframework.web.context.request.RequestContextHolder;

import egovframework.ionsoft.co.kr.cmm.service.EgovUserDetailsService;
import egovframework.rte.fdl.cmmn.AbstractServiceImpl;

/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : egovframework.ionsoft.co.kr.cmm.service.impl
 * 파일명 : EgovUserDetailsSessionServiceImpl.java
 * 작성날짜 : 2015. 6. 30.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.    
 */
public class EgovUserDetailsSessionServiceImpl extends AbstractServiceImpl implements EgovUserDetailsService{

	public Object getAuthenticatedAdmin(HttpServletRequest request) {
		return RequestContextHolder.getRequestAttributes().getAttribute("loginVO", RequestAttributes.SCOPE_SESSION);
	}
	
	public List<String> getAuthorities() {
		
		// 권한 설정을 리턴한다.
		List<String> listAuth = new ArrayList<String>();
		
		return listAuth;
	}
	
	public Boolean isAuthenticated() {
		
		// 인증된 유저인지 확인한다.
		if (RequestContextHolder.getRequestAttributes() == null) {
			return false;
		} else {
		
			if (RequestContextHolder.getRequestAttributes().getAttribute("loginVO", RequestAttributes.SCOPE_SESSION) == null) {
				return false;
			} else {
				return true;
			}
		}
	}

}
