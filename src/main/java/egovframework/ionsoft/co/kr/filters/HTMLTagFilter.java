package egovframework.ionsoft.co.kr.filters;

import java.io.IOException;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;

/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : winners.com.filters
 * 파일명 : HTMLTagFilter.java
 * 작성날짜 : 2015. 7. 1.
 * 처리업무 :시큐어 코딩 및 SQL Injection 공격 방어
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.    
 */
public class HTMLTagFilter implements Filter{

	private FilterConfig config;	
	
	@Override
	public void doFilter(ServletRequest request, ServletResponse response,
			FilterChain chain) throws IOException, ServletException {
		
		chain.doFilter(new HTMLTagFilterRequestWrapper((HttpServletRequest)request), response);		
	}

	@Override
	public void init(FilterConfig config) throws ServletException {
		this.config = config;		
	}
	
	@Override
	public void destroy() {
		
	}
	
}
