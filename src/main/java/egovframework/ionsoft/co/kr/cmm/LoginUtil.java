package egovframework.ionsoft.co.kr.cmm;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

import org.apache.log4j.Logger;

import egovframework.ionsoft.co.kr.core.Constants;
import egovframework.ionsoft.co.kr.system.service.UserVO;
//import egovframework.ionsoft.co.kr.member.service.LoginVO;

/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : egovframework.ionsoft.co.kr.cmm
 * 파일명 : LoginUtil.java
 * 작성날짜 : 2015. 6. 30.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.    
 */
public class LoginUtil {
	
	private static Logger log = Logger.getLogger(LoginUtil.class);
	
	/**
	 * 사용자 세션이 있는지 체크
	 * @param request
	 * @return
	 */
	public static boolean exitsAdminSession(HttpServletRequest request) {
		
		if (request.getSession(false) == null || (request.getSession().getAttribute(Constants.ADMIN_SESSION_KEY) == null)) {
			return false;
		}else{
			return true;
		}	
	}

	/**
	 * 사용자 세션 세팅
	 * @param request
	 * @param obj
	 */
	public static void setAdminSession(HttpServletRequest request, Object obj) {
		
		request.getSession(true).setAttribute(Constants.ADMIN_SESSION_KEY, obj);
		log.info("<LoginUtil> setUserSession [" + obj + "]");
	}

	/**
	 * 사용자 세션 초기화
	 * @param request
	 */
	public static void removeAdminSession(HttpServletRequest request) {
		HttpSession session = request.getSession(false);
		if (session != null) {
			session.removeAttribute(Constants.ADMIN_SESSION_KEY);
		}
	}
	
	/**
	 * 사용자 세션 가져오기
	 * @param request
	 * @return
	 */
//	public static LoginVO getAdminSession(HttpServletRequest request){
	public static UserVO getAdminSession(HttpServletRequest request){
		UserVO vo = (UserVO)request.getSession().getAttribute(Constants.ADMIN_SESSION_KEY);
		return vo;
	}
	
	/**
	 * 본사 사용자 여부
	 * @param 
	 * @return boolean
	 */
	public static boolean isHq(HttpServletRequest request){
		boolean result = false;
		
		UserVO vo = (UserVO)request.getSession().getAttribute(Constants.ADMIN_SESSION_KEY);
		if (vo != null) {
			if (vo.getAuthrCd() != null && (vo.getAuthrCd().equals("00") == true || vo.getAuthrCd().equals("STF_IT") == true || vo.getAuthrCd().equals("MNG_RP") == true || vo.getAuthrCd().equals("STF_RP") == true)) {
				result = true;
			}
		}
		return result;
	}
	
	/**
	 * 지점CS팀장 체크
	 * @param 
	 * @return boolean
	 */
	public static boolean isMngBr(HttpServletRequest request){
		boolean result = false;
		
		UserVO vo = (UserVO)request.getSession().getAttribute(Constants.ADMIN_SESSION_KEY);
		if (vo != null) {
			if (vo.getAuthrCd() != null && (vo.getAuthrCd().equals("MNG_BR") == true)) {
				result = true;
			}
		}
		return result;
	}
	
	/**
	 * 지점CS담당자 및 영업담당자 체크
	 * @param 
	 * @return boolean
	 */
	public static boolean isStfBr(HttpServletRequest request){
		boolean result = false;
		
		UserVO vo = (UserVO)request.getSession().getAttribute(Constants.ADMIN_SESSION_KEY);
		if (vo != null) {
			if (vo.getAuthrCd() != null && (vo.getAuthrCd().equals("STF_BR") == true || vo.getAuthrCd().equals("STF_CM") == true)) {
				result = true;
			}
		}
		return result;
	}
}
