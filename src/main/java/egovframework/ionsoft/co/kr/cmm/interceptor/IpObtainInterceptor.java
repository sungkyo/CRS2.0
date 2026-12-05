package egovframework.ionsoft.co.kr.cmm.interceptor;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.springframework.web.servlet.handler.HandlerInterceptorAdapter;

/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : egovframework.ionsoft.co.kr.cmm.interceptor
 * 파일명 : IpObtainInterceptor.java
 * 작성날짜 : 2015. 7. 2.
 * 처리업무 :사용자IP 체크 인터셉터
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.    
 */
public class IpObtainInterceptor extends HandlerInterceptorAdapter {

	@Override
	public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) throws Exception {
		
		String clientIp = request.getRemoteAddr();
		
		return true;
	}
}
