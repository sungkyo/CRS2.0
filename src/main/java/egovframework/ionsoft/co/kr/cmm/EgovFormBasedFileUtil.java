package egovframework.ionsoft.co.kr.cmm;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;

import egovframework.ionsoft.co.kr.core.EgovDateUtil;
import egovframework.ionsoft.co.kr.core.EgovProperties;
import egovframework.ionsoft.co.kr.core.EgovStringUtil;

/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : egovframework.ionsoft.co.kr.cmm
 * 파일명 : EgovFormBasedFileUtil.java
 * 작성날짜 : 2015. 6. 30.
 * 처리업무 : Form-based File Upload 유틸리티
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.    
 */
public class EgovFormBasedFileUtil {
	/** Buffer size */
    public static final int BUFFER_SIZE = 8192;

    public static final String SEPERATOR = File.separator;

    /**
     * 오늘 날짜 문자열 취득.
     * ex) 20090101
     * @return
     */
    public static String getTodayString() {
    	return EgovDateUtil.currentDate("yyyyMMdd");
    }

    /**
     * 물리적 파일명 생성.
     * @return
     */
    public static String getPhysicalFileName() {
    	return EgovFormBasedUUID.randomUUID().toString().replaceAll("-", "").toUpperCase();
    }

    /**
     * 파일명 변환.
     * @param filename String
     * @return
     * @throws Exception
     */
    protected static String convert(String filename) throws Exception {
		
    	return java.net.URLEncoder.encode(filename, "utf-8");
		//return filename;
    }

    /**
     * Stream으로부터 파일을 저장함.
     * @param is InputStream
     * @param file File
     * @throws IOException
     */
    public static long saveFile(InputStream is, File file) throws IOException {
		// 디렉토리 생성
		if (! file.getParentFile().exists()) {
		    file.getParentFile().mkdirs();
		}
	
		OutputStream os = null;
		long size = 0L;
	
		try {
		    os = new FileOutputStream(file);
	
		    int bytesRead = 0;
		    byte[] buffer = new byte[BUFFER_SIZE];
	
		    while ((bytesRead = is.read(buffer, 0, BUFFER_SIZE)) != -1) {
			size += bytesRead;
			os.write(buffer, 0, bytesRead);
		    }
		} finally {
		    if (os != null) {
			os.close();
		    }
		}

		return size;
    }

    /**
     * 컨트롤러 명칭을 얻어온다.
     * @param controllerPath
     * @return
     */
    public static String getConrollerName(String controllerPath) {
    	
    	String returnNm = "";
    	
    	if ( "egovwebeditorimage".equals(controllerPath) ) {
    		returnNm = "egovwebeditorimage";
    	} else {
    		returnNm = controllerPath.substring(controllerPath.lastIndexOf(".") +1, controllerPath.lastIndexOf("Controller")).toLowerCase();
    	}
    	
    	return returnNm;
    }
    
    protected static String getFileExe(String fineName) {
    	return fineName.substring(fineName.lastIndexOf(".") +1, fineName.length()).toLowerCase();
    }
    
    /**
     * 시스템 환경설정 config 파일(globals.properties)의 설정값중에서 파일이 업로드되는 디렉토리명을 String type 으로 리턴한다.
     * @param keyName
     * @param controllerName
     * @return
     */
    public static String getDirKey(String keyName, String controllerName){
    	
    	String[] keyList = EgovStringUtil.split((String)EgovProperties.getPathProperty(keyName), ";");
    	String dirKey = "";
    	
    	for(int i = 0, j = keyList.length; i < j; i++){
    		if(keyList[i].equals(controllerName))
    		{
    			dirKey = keyList[i];
    			break;
    		}
    	}
    	
    	if("".equals(dirKey)){
    		dirKey = "default";
    	}
    	return dirKey;	
    }
    
    /**
	 * 파일 삭제
	 * @param controllerName
	 * @param p_savenm
	 * @throws Exception
	 */
	public static void deleteFile(String controllerPath, String subPath, String p_savenm, String isLastFolder) throws Exception { 
		try{
			
			String controllerName = getConrollerName(controllerPath);
			String getDirKey = getDirKey("dir.upload", controllerName);
			String uploadDir = "";
			
			
			if("true".equals(isLastFolder)){
				uploadDir = EgovProperties.getPathProperty("dir.upload." + getDirKey);
				uploadDir = uploadDir.substring(0, uploadDir.lastIndexOf("/"));
				uploadDir = uploadDir + subPath;
			}else{
				uploadDir = EgovProperties.getPathProperty("dir.upload." + getDirKey) + subPath;
			}
			if(p_savenm != null && !"".equals(p_savenm)){
				
				File f = new File(uploadDir, p_savenm);
				if (f.exists()){
					f.delete();
				}
			}
		}catch ( Exception ex ){
			
		}
	}
	
	/**
	 * 파일 복사
	 * @param sourceName
	 * @param targetName
	 * @throws Exception
	 */
	public static void copyFile(String controllerPath, String subPath, String sourceName, String new_subPath, String targetName, String isLastFolder) throws Exception  {
		InputStream inputStream = null;
		FileOutputStream fileOutputStream = null;
		
		try{
			
			String controllerName = getConrollerName(controllerPath);
			String getDirKey = getDirKey("dir.upload", controllerName);
			String uploadDir = EgovProperties.getPathProperty("dir.upload." + getDirKey);
			
			if("true".equals(isLastFolder)){
				uploadDir = uploadDir.substring(0, uploadDir.lastIndexOf("/"));
			}
			
			sourceName = uploadDir + subPath + sourceName;
			targetName = uploadDir + new_subPath + targetName;
			
			if (!new File(targetName).getParentFile().exists()) {
				new File(targetName).getParentFile().mkdirs();
			}
				
			File myFile = new File(targetName);
			
			if(!myFile.exists()){
				inputStream = new FileInputStream(new File(sourceName));
				fileOutputStream = new FileOutputStream(new File(targetName));

				int data = 0;
				while ((data = inputStream.read()) != -1) {
					fileOutputStream.write(data);
				}
				fileOutputStream.close();
				inputStream.close();
			}
			
			
		}catch(Exception e){
			throw e;
		}finally{
			if(fileOutputStream != null) { try { fileOutputStream.close(); } catch(Exception ex) {} }
			if(inputStream != null) { try { inputStream.close(); } catch(Exception ex) {} }
		}
	}
}
