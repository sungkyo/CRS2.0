package egovframework.ionsoft.co.kr.core;

import java.util.ArrayList;
import java.util.List;
import java.util.regex.Pattern;

import javax.servlet.http.HttpServletRequest;

import egovframework.ionsoft.co.kr.cmm.LoginUtil;
import egovframework.ionsoft.co.kr.system.service.CustLogVO;
import egovframework.ionsoft.co.kr.system.service.MenuAutrVO;
import egovframework.ionsoft.co.kr.system.service.UserVO;

/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : egovframework.ionsoft.co.kr.core
 * 파일명 : EgovWebUtil.java
 * 작성날짜 : 2015. 7. 2.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.    
 */
public class EgovWebUtil {
	
	public static String clearXSSMinimum(String value) {
		if (value == null || value.trim().equals("")) {
			return "";
		}

		String returnValue = value;

		returnValue = returnValue.replaceAll("&", "&amp;");
		returnValue = returnValue.replaceAll("<", "&lt;");
		returnValue = returnValue.replaceAll(">", "&gt;");
		returnValue = returnValue.replaceAll("\"", "&#34;");
		returnValue = returnValue.replaceAll("\'", "&#39;");
		return returnValue;
	}

	public static String clearHtmlReplace(String value) {
		if (value == null || value.trim().equals("")) {
			return "";
		}

		String returnValue = value;
	
		returnValue = returnValue.replaceAll("&amp;", "&");
		returnValue = returnValue.replaceAll("&lt;", "<");
		returnValue = returnValue.replaceAll("&gt;", ">");
		returnValue = returnValue.replaceAll("&quot;", "\"");
		returnValue = returnValue.replaceAll("&apos;", "\'");
		return returnValue;
	}

	public static String clearXSSMaximum(String value) {
		String returnValue = value;
		returnValue = clearXSSMinimum(returnValue);
	
		returnValue = returnValue.replaceAll("%00", null);
	
		returnValue = returnValue.replaceAll("%", "&#37;");
	
		// \\. => .
	
		returnValue = returnValue.replaceAll("\\.\\./", ""); // ../
		returnValue = returnValue.replaceAll("\\.\\.\\\\", ""); // ..\
		returnValue = returnValue.replaceAll("\\./", ""); // ./
		returnValue = returnValue.replaceAll("%2F", "");
	
		return returnValue;
	}

	public static String filePathBlackList(String value) {
		String returnValue = value;
		if (returnValue == null || returnValue.trim().equals("")) {
			return "";
		}
	
		returnValue = returnValue.replaceAll("\\.\\./", ""); // ../
		returnValue = returnValue.replaceAll("\\.\\.\\\\", ""); // ..\
	
		return returnValue;
	}

	/**
	* 행안부 보안취약점 점검 조치 방안.
	*
	* @param value
	* @return
	*/
	public static String filePathReplaceAll(String value) {
		String returnValue = value;
		if (returnValue == null || returnValue.trim().equals("")) {
			return "";
		}
	
		returnValue = returnValue.replaceAll("/", "");
		returnValue = returnValue.replaceAll("\\", "");
		returnValue = returnValue.replaceAll("\\.\\.", ""); // ..
		returnValue = returnValue.replaceAll("&", "");
	
		return returnValue;
	}

	public static String filePathWhiteList(String value) {
		return value; // TODO
	}

	public static boolean isIPAddress(String str) {
		Pattern ipPattern = Pattern.compile("\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}");
	
		return ipPattern.matcher(str).matches();
	}

	public static String removeCRLF(String parameter) {
		return parameter.replaceAll("\r", "").replaceAll("\n", "");
	}

	public static String removeSQLInjectionRisk(String parameter) {
		return parameter.replaceAll("\\p{Space}", "").replaceAll("\\*", "").replaceAll("%", "").replaceAll(";", "").replaceAll("-", "").replaceAll("\\+", "").replaceAll(",", "");
	}

	public static String removeOSCmdRisk(String parameter) {
		return parameter.replaceAll("\\p{Space}", "").replaceAll("\\*", "").replaceAll("|", "").replaceAll(";", "");
	}
	
	
	/**
	 * 고객정보조회기록 VO 생성
	 * @param 
	 * @return CustLogVO
	 */
	public static CustLogVO generateCustLogVO(HttpServletRequest request) {
		CustLogVO custLogVO = new CustLogVO();
		
		MenuAutrVO menuAutrVO = (MenuAutrVO)request.getAttribute("menuAutrVO");
		if (menuAutrVO != null) {
			custLogVO.setMenuPrefix(menuAutrVO.getMenuPrefix());
			custLogVO.setMenuUrl(menuAutrVO.getMenuUrl());
			custLogVO.setMenuCd(menuAutrVO.getMenuCd());
		}		
		UserVO userVO = LoginUtil.getAdminSession(request);
		String empNo = "GUEST";
		if (userVO != null && userVO.getEmpNo() != null) {
			empNo = userVO.getEmpNo();
		}
		custLogVO.setEmpNo(empNo);
		custLogVO.setFstId(empNo);
		
		return custLogVO;
	}
	
	/**
	 * null 처리
	 * @param 
	 * @return String
	 */
	public static String defaultValue(String param) {
		if (param == null) return "";		
		//return param.replace("&amp;", "&");
		return param;
	}
	
	/**
	 * null 처리
	 * @param 
	 * @return String
	 */
	public static int defaultValue(int param) {
		return param;
	}
	
	/**
	 * null 처리
	 * @param 
	 * @return String
	 */
	public static long defaultValue(long param) {
		return param;
	}
	
	/**
	 * null 처리
	 * @param 
	 * @return String
	 */
	@SuppressWarnings("rawtypes")
	public static List defaultValue(List param) {
		if (param == null) return new ArrayList();
		return param;
	}
}
