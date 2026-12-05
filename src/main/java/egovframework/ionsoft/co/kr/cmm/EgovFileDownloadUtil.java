package egovframework.ionsoft.co.kr.cmm;

import java.io.BufferedInputStream;
import java.io.BufferedOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileNotFoundException;

import javax.servlet.http.HttpServletResponse;

import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.servlet.ModelAndViewDefiningException;

import egovframework.ionsoft.co.kr.core.EgovProperties;
import egovframework.ionsoft.co.kr.core.EgovStringUtil;
import egovframework.ionsoft.co.kr.core.EgovWebUtil;

/**
 * 프로젝트명 : benz_aml
 * 패키지명 : egovframework.ionsoft.co.kr.cmm
 * 파일명 : EgovFileDownloadUtil.java
 * 작성날짜 : 2015. 9. 30.
 * 처리업무 : 파일다운로드 Util
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.  
 */
public class EgovFileDownloadUtil extends EgovFormBasedFileUtil{

	/**
	 * 파일 다운로드
	 * @param response
	 * @param controllerPath
	 * @param physicalName
	 * @param original
	 * @throws Exception
	 */
	public static void downloadFile(HttpServletResponse response, String controllerPath, String subPath, String physicalName, String original, boolean isLastFolder) throws Exception {
		
		
		String controllerName = EgovStringUtil.BASE64Decode(controllerPath);
		controllerName = getConrollerName(controllerName);
		
		String getDirKey = getDirKey("dir.upload", controllerName);
		String uploadDir = EgovProperties.getPathProperty("dir.upload." + getDirKey);
    	String downFileName = "";
		
    	subPath = EgovStringUtil.replace(subPath, "/", "");
    	subPath = EgovStringUtil.replace(subPath, "./", "");
    	
    	physicalName = EgovStringUtil.replace(physicalName, "/", "");
    	physicalName = EgovStringUtil.replace(physicalName, "./", "");
    	
    	original = EgovStringUtil.replace(original, "/", "");
    	original = EgovStringUtil.replace(original, "./", "");
    	
		if("".equals(subPath) || subPath == null){
			downFileName = uploadDir + SEPERATOR + physicalName;
		}else{
			
			if(isLastFolder){
				uploadDir = uploadDir.substring(0, uploadDir.lastIndexOf("/"));
			}
			downFileName = uploadDir + SEPERATOR + subPath + SEPERATOR + physicalName;
		}
			
		File file = new File(EgovWebUtil.filePathBlackList(downFileName));
		if (!file.exists()) {
			ModelAndView modelAndView = new ModelAndView("redirect:/utl/web/filenotfound.do");			
			throw new ModelAndViewDefiningException(modelAndView);
		}

		if (!file.isFile()) {
			ModelAndView modelAndView = new ModelAndView("redirect:/utl/web/filenotfound.do");			
			throw new ModelAndViewDefiningException(modelAndView);
		}

		byte[] b = new byte[BUFFER_SIZE];

		original = original.replaceAll("\r", "").replaceAll("\n", "");
		
		response.setContentType("application/octet-stream");
		response.setHeader("Content-Disposition", "attachment; filename=\"" + convert(original) + "\";");
		response.setHeader("Content-Transfer-Encoding", "binary");
		response.setHeader("Pragma", "no-cache");
		response.setHeader("Expires", "0");

		BufferedInputStream fin = null;
		BufferedOutputStream outs = null;

		try {
			fin = new BufferedInputStream(new FileInputStream(file));
			outs = new BufferedOutputStream(response.getOutputStream());

			int read = 0;

			while ((read = fin.read(b)) != -1) {
				outs.write(b, 0, read);
			}
		}
		catch(Exception e)
		{
			e.printStackTrace();
			ModelAndView modelAndView = new ModelAndView("redirect:/utl/web/filenotfound.do");			
			throw new ModelAndViewDefiningException(modelAndView);
		}
		finally {
			if (outs != null) {
				try {	// 2012.11 KISA 보안조치
					outs.close();
				} catch (Exception ignore) {	
					// no-op
				}
			}

			if (fin != null) {
				try {	// 2012.11 KISA 보안조치
					fin.close();
				} catch (Exception ignore) {
					// no-op
				}
			}
		}
	}
	
	/**
	 * 파일 다운로드
	 * @param response
	 * @param controllerPath
	 * @param subPath
	 * @param physicalName
	 * @param original
	 * @throws Exception
	 */
	public static void downloadFile(HttpServletResponse response, String controllerPath, String subPath,  String physicalName, String original) throws Exception {
		downloadFile(response, controllerPath, subPath, physicalName, original, false);
	}
	
	/**
	 * 이미지에 대한 미리보기 기능을 제공한다.
	 * mimeType의 경우는 JSP 상에서 다음과 같이 얻을 수 있다.
	 * getServletConfig().getServletContext().getMimeType(name);
	 * @param response
	 * @param controllerPath
	 * @param physicalName
	 * @param original
	 * @param mimeTypeParam
	 * @throws Exception
	 */
	public static void viewFile(HttpServletResponse response, String controllerPath, String subPath,  String physicalName, String original, String mimeTypeParam, boolean isLastFolder) throws Exception {
		
		String mimeType = mimeTypeParam;
		String controllerName = EgovStringUtil.BASE64Decode(controllerPath);
		controllerName = getConrollerName(controllerName);
		String getDirKey = getDirKey("dir.upload", controllerName);
		String uploadDir = EgovProperties.getPathProperty("dir.upload." + getDirKey);
    	String downFileName = "";
		
		if("".equals(subPath) || subPath == null){
			downFileName = uploadDir + SEPERATOR + physicalName;
		}else{
			
			if(isLastFolder){
				uploadDir = uploadDir.substring(0, uploadDir.lastIndexOf("/"));
			}
			downFileName = uploadDir + SEPERATOR + subPath + SEPERATOR + physicalName;
		}
		
		File file = new File(EgovWebUtil.filePathBlackList(downFileName));

		if (!file.exists()) {
		    throw new FileNotFoundException(downFileName);
		}

		if (!file.isFile()) {
		    throw new FileNotFoundException(downFileName);
		}

		byte[] b = new byte[BUFFER_SIZE];

		if (mimeType == null) {
		    mimeType = "application/octet-stream;";
		}

		response.setContentType(EgovWebUtil.removeCRLF(mimeType));
		response.setHeader("Content-Disposition", "filename=image;");

		BufferedInputStream fin = null;
		BufferedOutputStream outs = null;

		try {
		    fin = new BufferedInputStream(new FileInputStream(file));
		    outs = new BufferedOutputStream(response.getOutputStream());

		    int read = 0;

		    while ((read = fin.read(b)) != -1) {
		    	outs.write(b, 0, read);
		    }
	// 2011.10.10 보안점검 후속조치
		} finally {
		    if (outs != null) {
				try {
				    outs.close();
				} catch (Exception ignore) {
				   
				}
		    }
		    if (fin != null) {
				try {
				    fin.close();
				} catch (Exception ignore) {
				    
				}
			}
		}
	}
	
	/**
	 * 이미지에 대한 미리보기 기능을 제공한다.
	 * @param response
	 * @param controllerPath
	 * @param subPath
	 * @param physicalName
	 * @param original
	 * @param mimeTypeParam
	 * @throws Exception
	 */
	public static void viewFile(HttpServletResponse response, String controllerPath, String subPath,  String physicalName, String original, String mimeTypeParam) throws Exception {
		viewFile(response, controllerPath, subPath, physicalName, original, mimeTypeParam, false);
	}
}
