package egovframework.ionsoft.co.kr.cmm.web;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;

import egovframework.ionsoft.co.kr.cmm.EgovFileDownloadUtil;

/**
 * 프로젝트명 : benz_aml
 * 패키지명 : egovframework.ionsoft.co.kr.cmm.web
 * 파일명 : FileDownloadController.java
 * 작성날짜 : 2015. 9. 30.
 * 처리업무 :파일다운로드 Controller
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.  
 */

@Controller
public class FileDownloadController {
	
	/**
	 * 이미지 view
	 * @param request
	 * @param response
	 * @throws Exception
	 */
	@RequestMapping(value="/utl/web/downloadFile.do")
	public void download(HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		String uploadDir = request.getParameter("path"); //컨트롤명
		String uploadSubDir = request.getParameter("subpath");//서브패스명
		String physical = request.getParameter("physical");
		String original = request.getParameter("original");
		String isLastFolder = request.getParameter("isLastFolder");
		
		if(isLastFolder == null || "".equals(isLastFolder)){
			EgovFileDownloadUtil.downloadFile(response, uploadDir, uploadSubDir, physical, original);
		}else{
			EgovFileDownloadUtil.downloadFile(response, uploadDir, uploadSubDir, physical, original, true);
		}
		
	}
	
	/**
	 * 파일 이미지 보기
	 * @param request
	 * @param response
	 * @throws Exception
	 */
	@RequestMapping(value="/utl/web/imageSrc.do")
	public void imageView(HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		
		String uploadDir = request.getParameter("path"); //컨트롤명
		String uploadSubDir = request.getParameter("subpath");//서브패스명
		String physical = request.getParameter("physical");
		String original = request.getParameter("original");
		String mimeType = request.getParameter("contentType");
		String isLastFolder = request.getParameter("isLastFolder");
		
		if(isLastFolder == null || "".equals(isLastFolder)){
			EgovFileDownloadUtil.viewFile(response, uploadDir, uploadSubDir, physical, original, mimeType);
		}else{
			EgovFileDownloadUtil.viewFile(response, uploadDir, uploadSubDir, physical, original, mimeType, true);
		}
		
	}
	
	/**
	 * 파일 존 하지 않을 경우
	 * @param request
	 * @param response
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/utl/web/filenotfound.do")
	public String filenotfound(HttpServletRequest request, HttpServletResponse response) throws Exception {
		
		String v_returl_url = "cmm/error/fileNotFound";
		return v_returl_url;
		
	}
}
