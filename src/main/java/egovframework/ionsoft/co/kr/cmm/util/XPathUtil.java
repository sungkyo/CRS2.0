package egovframework.ionsoft.co.kr.cmm.util;

/**
 * XPathUtil
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : egovframework.ionsoft.co.kr.cmm.util
 * 파일명 : XMLUtils.java
 * 작성날짜 : 2016. 9. 20.
 * 처리업무 : 
 * 수정내용 : 
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.
 */
public class XPathUtil {
	/**
	 * 문자열 변경
	 * @param 
	 * @return String
	 */
	public static String xpathFilter(String data) {
		
		data = data.replaceAll("[',()=\\[\\]:*/]","");
		
		return data;
	}
	
}