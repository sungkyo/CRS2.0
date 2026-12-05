package egovframework.ionsoft.co.kr.cmm;

import java.io.File;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

import javax.servlet.http.HttpServletRequest;

import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.multipart.MultipartHttpServletRequest;

import egovframework.ionsoft.co.kr.core.EgovDateUtil;
import egovframework.ionsoft.co.kr.core.EgovNumberUtil;
import egovframework.ionsoft.co.kr.core.EgovProperties;
import egovframework.ionsoft.co.kr.core.EgovStringUtil;
import egovframework.ionsoft.co.kr.core.EgovWebUtil;

/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : egovframework.ionsoft.co.kr.cmm
 * 파일명 : EgovFileUploadUtil.java
 * 작성날짜 : 2015. 6. 30.
 * 처리업무 :Spring 기반 File Upload 유틸리티
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.    
 */
public class EgovFileUploadUtil extends EgovFormBasedFileUtil{

	/**
     * 파일을 Upload 처리한다.
     *
     * @param request
     * @param where
     * @param maxFileSize
     * @return
     * @throws Exception
     */
    @SuppressWarnings("unchecked")
    public static List<EgovFormBasedFileVo> uploadFiles(HttpServletRequest request, String controllerPath, String isTodayFolderCreate, boolean isLastFolder) throws Exception {
    	return uploadFiles(request, controllerPath, isTodayFolderCreate, isLastFolder, -1);
    }
    
    /**
     * 파일을 Upload 처리한다.
     *
     * @param request
     * @param where
     * @param maxFileSize
     * @return
     * @throws Exception
     */
    @SuppressWarnings("unchecked")
    public static List<EgovFormBasedFileVo> uploadFiles(HttpServletRequest request, 
    		String controllerPath, 
    		String isTodayFolderCreate, 
    		
    		boolean isLastFolder, 
    		int seq_no) throws Exception {
    	
    	List<EgovFormBasedFileVo> tempList = new ArrayList<EgovFormBasedFileVo>();
    	EgovFormBasedFileVo tempVo = new EgovFormBasedFileVo();
    	
    	List<EgovFormBasedFileVo> list = new ArrayList<EgovFormBasedFileVo>();
    	
    	String type = request.getContentType();
    	type = type.toLowerCase();
    	
    	//multipart/form-data 없을 경우 return

    	if(type == null || !type.startsWith("multipart/form-data")){
    		return list;
    	}
    	
    	MultipartHttpServletRequest mptRequest = (MultipartHttpServletRequest)request;
    	
    	
    	Iterator fileIter = mptRequest.getFileNames();
    	String controllerName = getConrollerName(controllerPath);
    	
    	String getDirKey = getDirKey("dir.upload", controllerName);
    	String getSizeKey = getDirKey("file.size", controllerName);
    	String getTypeKey = getDirKey("file.type", controllerName);
    	
    	String uploadDir = EgovProperties.getPathProperty("dir.upload." + getDirKey);
    	String subUploadDir = "";
    	
    	String uploadExes[] = EgovStringUtil.split(EgovProperties.getPathProperty("file.type." + getTypeKey), ";");
    	
    	String uploadExe = "";
    	long upladMaxSize = 1024 * 1024 * EgovNumberUtil.getLong(EgovProperties.getPathProperty("file.size." + getSizeKey));
    	
    	EgovFormBasedFileVo vo = null;
    	
    	String inputName = "";
    	String tmp = "";
    	long tmp_fileSize = 0;
    	String fileExe = "";
    	
    	List<MultipartFile> mFiles = null;
		MultipartFile mFile = null;
		
    	while (fileIter.hasNext()) {
		    
    		inputName = (String)fileIter.next();
    		mFiles = mptRequest.getFiles(inputName);
    		
    		if(mFiles == null || mFiles.size() == 0 ){
    			
    			mFile = mptRequest.getFile(inputName);
    			
    			tmp = mFile.getOriginalFilename();
    			tmp_fileSize = mFile.getSize();
    			
    			if (tmp.lastIndexOf("\\") >= 0) {
    	        	tmp = tmp.substring(tmp.lastIndexOf("\\") + 1);
    	        }
    			fileExe = getFileExe(tmp); 
    			
    			/**
    	         * 확장자가 유효한지 검사
    	         * */
    	        uploadExe = "";
    	        
    	        if (checkFileType(fileExe, uploadExes)) {
    	        	uploadExe = fileExe;
    	        } else {
    	        	throw new UnMatchedFileTypeException();
    	        }
    		
    	        /**
    	         * 파일 사이즈 및 확장자가 만족해야 저장 list에 담는다
    	         * */
    	        if(mFile.getSize() > upladMaxSize ){
    	        	throw new UnMatchedFileSizeException();
    			}else{
    	        	
    		        vo = new EgovFormBasedFileVo();
    		        tmp_fileSize  = mFile.getSize();
    		        vo.setFileName(tmp);
    		        vo.setContentType(mFile.getContentType());
    		        vo.setPhysicalPath(uploadDir);
    		        if("today".equals(isTodayFolderCreate)){
    		        	vo.setServerSubPath(getTodayString());
    		        }else if("todayDepth".equals(isTodayFolderCreate)){ //--> 20101 / 08 / 31 경로가 발생 
    		        	if(isLastFolder){
    		        		
    		        		subUploadDir = uploadDir.substring(uploadDir.lastIndexOf("/") + 1, uploadDir.length());
    		        		uploadDir = uploadDir.substring(0, uploadDir.lastIndexOf("/"));
    		        		vo.setServerSubPath(SEPERATOR + subUploadDir + SEPERATOR + EgovDateUtil.currentDate("yyyy") + SEPERATOR + EgovDateUtil.currentDate("MM") +  SEPERATOR + EgovDateUtil.currentDate("dd") + SEPERATOR);
    		        	}else{
    		        		vo.setServerSubPath(SEPERATOR + EgovDateUtil.currentDate("yyyy") + SEPERATOR + EgovDateUtil.currentDate("MM") +  SEPERATOR + EgovDateUtil.currentDate("dd") + SEPERATOR);
    		        	}
    		        	
    		        
    		        }else{
    		        	vo.setServerSubPath("");
    		        }
    		        vo.setPhysicalName(getPhysicalFileName());
    		        vo.setSize(tmp_fileSize);
    		        vo.setFileExt(fileExe);
    		        vo.setInputName(inputName);
    		        if (tmp.lastIndexOf(".") >= 0) {
    		   	 		vo.setPhysicalName(vo.getPhysicalName());	// 2012.11 KISA 보안조치
    		        }
    	
    		       
    		        
    		        if (mFile.getSize() > 0) {
    		        	InputStream is = null;
    		        	
    		        	try {
    		        		is = mFile.getInputStream();
    		        		if("today".equals(isTodayFolderCreate) || "todayDepth".equals(isTodayFolderCreate)) {
    		        			saveFile(is, new File(EgovWebUtil.filePathBlackList(uploadDir + vo.getServerSubPath() + vo.getPhysicalName())));
    		        		} else {
    		        			saveFile(is, new File(EgovWebUtil.filePathBlackList(uploadDir + SEPERATOR + vo.getPhysicalName())));
    		        		}

    		        	} finally {
    		        		if (is != null) {
    		        			is.close();
    		        		}
    		        	}
    		        	
    		        	
    		        	vo.setClassPath(EgovStringUtil.BASE64Encode(controllerPath));
    		        	vo.setWebSubPath(vo.getServerSubPath().replace("\\", "/"));
    		        	
    		        	list.add(vo);
    		        }
    	        }
    	        
    		}else{
    			
    			/**input box 이름이 multi 인경우 */
    			for(int i = 0, j = mFiles.size(); i < j; i++){
    				
    				
    				tmp = mFiles.get(i).getOriginalFilename();
    				tmp_fileSize = mFiles.get(i).getSize();
    				
        			if (tmp.lastIndexOf("\\") >= 0) {
        	        	tmp = tmp.substring(tmp.lastIndexOf("\\") + 1);
        	        }
        			fileExe = getFileExe(tmp);
        			
        			/**
        	         * 확장자가 유효한지 검사
        	         * */
        	        uploadExe = "";
        	        
        	        if (checkFileType(fileExe, uploadExes)) {
        	        	uploadExe = fileExe;
        	        } else {
        	        	throw new UnMatchedFileTypeException();
        	        }
        	        
        	        /**
        	         * 파일 사이즈 및 확장자가 만족해야 저장 list에 담는다
        	         * */
        	        
        	        if(mFiles.get(i).getSize() > upladMaxSize ){
        	        	throw new UnMatchedFileSizeException();
        			}else{
        	        	
        	        	vo = new EgovFormBasedFileVo();
        		        vo.setFileName(tmp);
        		        vo.setContentType(mFiles.get(i).getContentType());
        		        vo.setPhysicalPath(uploadDir);
        		        if("today".equals(isTodayFolderCreate)){
        		        	vo.setServerSubPath(getTodayString());
        		        }else if("todayDepth".equals(isTodayFolderCreate)){ //--> 20101 / 08 / 31 경로가 발생 
        		        	if(isLastFolder){
        		        		
        		        		subUploadDir = uploadDir.substring(uploadDir.lastIndexOf("/") + 1, uploadDir.length());
        		        		uploadDir = uploadDir.substring(0, uploadDir.lastIndexOf("/"));
        		        		vo.setServerSubPath(SEPERATOR + subUploadDir + SEPERATOR + EgovDateUtil.currentDate("yyyy") + SEPERATOR + EgovDateUtil.currentDate("MM") +  SEPERATOR + EgovDateUtil.currentDate("dd") + SEPERATOR);
        		        	}else{
        		        		vo.setServerSubPath(SEPERATOR + EgovDateUtil.currentDate("yyyy") + SEPERATOR + EgovDateUtil.currentDate("MM") +  SEPERATOR + EgovDateUtil.currentDate("dd") + SEPERATOR);
        		        	}
        		        	
        		        
        		        }else{
        		        	vo.setServerSubPath("");
        		        }
        		        vo.setPhysicalName(getPhysicalFileName());
        		        vo.setSize(tmp_fileSize);
        		        vo.setFileExt(fileExe);
        		        vo.setInputName(inputName);
        		        if (tmp.lastIndexOf(".") >= 0) {
        		   	 		vo.setPhysicalName(vo.getPhysicalName());	// 2012.11 KISA 보안조치
        		        }
        		        
        		        if (tmp_fileSize > 0) {
        		        	InputStream is = null;
        		        	
        		        	try {
        		        		is = mFiles.get(i).getInputStream();
        		        		if("today".equals(isTodayFolderCreate) || "todayDepth".equals(isTodayFolderCreate)) {
        		        			saveFile(is, new File(EgovWebUtil.filePathBlackList(uploadDir + vo.getServerSubPath() + vo.getPhysicalName())));
        		        		} else {
        		        			saveFile(is, new File(EgovWebUtil.filePathBlackList(uploadDir + SEPERATOR + vo.getPhysicalName())));
        		        		}

        		        	} finally {
        		        		if (is != null) {
        		        			is.close();
        		        		}
        		        	}
        		        	
        		        	
        		        	vo.setClassPath(EgovStringUtil.BASE64Encode(controllerPath));
        		        	vo.setWebSubPath(vo.getServerSubPath().replace("\\", "/"));
        		        	
        		        	list.add(vo);
        		        }
        		       
        	        }
    			}
    		}
    		
    	}

    	return list;
    }
    
    public static List<EgovFormBasedFileVo> uploadFiles(HttpServletRequest request, String controllerPath, String isTodayFolderCreate) throws Exception {
    	return uploadFiles(request, controllerPath, isTodayFolderCreate, false);
    }
    /**
     * 
     * @param request
     * @param controllerPath
     * @return
     * @throws Exception
     */
    public static List<EgovFormBasedFileVo> uploadFiles(HttpServletRequest request, String controllerPath) throws Exception {
    	return uploadFiles(request, controllerPath, "default", false);
    }
    
    private static boolean checkFileType(String fileType, String[] fileTypes) {
    	boolean result = false;
    	
    	for(int i = 0, j = fileTypes.length; i < j; i++){
        	if(fileTypes[i].equals(fileType)){
        		fileType = fileTypes[i];
        		result = true;
        		break;
        	}
        }
    	
    	return result;
    }
}
