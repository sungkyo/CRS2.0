package egovframework.ionsoft.co.kr.core;

import java.net.URLEncoder;

import javax.servlet.http.HttpServletResponse;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.cmm
 * 파일명 : ExcelPrint.java
 * 작성날짜 : 2016. 4. 27.
 * 처리업무 : 엑셀다운로드
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.    
 */
public class ExcelPrint {
	public static void getCode(HttpServletResponse response, String realFileName) throws Exception { 
		
    	response.setHeader("Pragma", "no-cache;");
        response.setHeader("Expires", "-1;");
        response.setHeader("Content-Transfer-Encoding", "binary;");
        response.setContentType("application/vnd.ms-excel;charset=euc-kr"); //content type setting
       // response.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet;charset=euc-kr"); //content type setting 
        response.setHeader("Content-Disposition", "attachment;filename="+ URLEncoder.encode(realFileName,"utf-8")+".xls");// 한글 파일명 설정시에..

    }
}
