package egovframework.ionsoft.co.kr.core;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.io.IOException;
import java.util.Properties;

import org.apache.log4j.Logger;

/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : egovframework.ionsoft.co.kr.core
 * 파일명 : EgovProperties.java
 * 작성날짜 : 2015. 7. 2.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 dmation-Soft. Inc All Rights Reserved.    
 */
public class EgovProperties {
	
	//프로퍼티값 로드시 에러발생하면 반환되는 에러문자열
	public static final String ERR_CODE =" EXCEPTION OCCURRED";
	public static final String ERR_CODE_FNFE =" EXCEPTION(FNFE) OCCURRED";
	public static final String ERR_CODE_IOE =" EXCEPTION(IOE) OCCURRED";
	
	private final Logger log = Logger.getLogger(this.getClass());
	
	//파일구분자
	static final char FILE_SEPARATOR     = File.separatorChar;
	
	public static final String RELATIVE_PATH_PREFIX = EgovProperties.class.getResource("").getPath().substring(0, EgovProperties.class.getResource("").getPath().replace('\\', '/').lastIndexOf("/egovframework/ionsoft/co/kr/core/") + 1);

	public static final String GLOBALS_PROPERTIES_FILE
	= RELATIVE_PATH_PREFIX + "dmation" + System.getProperty("file.separator") + "egovProps" + System.getProperty("file.separator") + "globals.properties";
	
	/**
	* 인자로 주어진 문자열을 Key값으로 하는 상대경로 프로퍼티 값을 절대경로로 반환한다(Globals.java 전용)
	* @param keyName String
	* @return String
	*/
	public static String getPathProperty(String keyName){
		
//		System.out.println("############# GLOBALS_PROPERTIES_FILE : " + GLOBALS_PROPERTIES_FILE);
		String value = ERR_CODE;
//		debug(GLOBALS_PROPERTIES_FILE + " : " + keyName);
		
		FileInputStream fis = null;
		try{
			Properties props = new Properties();
			fis = new FileInputStream(EgovWebUtil.filePathBlackList(GLOBALS_PROPERTIES_FILE));
			props.load(new java.io.BufferedInputStream(fis));
			value = props.getProperty(keyName).trim();
			//value = RELATIVE_PATH_PREFIX + "egovProps" + System.getProperty("file.separator") + value;
		}catch(FileNotFoundException fne){
			debug(fne);
		}catch(IOException ioe){
			debug(ioe);
		}catch(Exception e){
			debug(e);
		}finally{
			try {
					if (fis != null) fis.close();
			} catch (Exception ex) {
				//ex.printStackTrace();
				//System.out.println("IGNORE: " + ex);	// 2011.10.10 보안점검 후속조치
				Logger.getLogger(EgovProperties.class).debug("IGNORED: " + ex.getMessage());
			}
	
		}
		
		return value;
	}

	/**
	* 시스템 로그를 출력한다.
	* @param obj Object
	*/
	private static void debug(Object obj) {
		if (obj instanceof java.lang.Exception) {
			((Exception)obj).printStackTrace();
			System.out.println("DEBUG: " + obj);	// 2011.10.10 보안점검 후속조치
//			Logger.getLogger(EgovProperties.class).debug("IGNORED: " + ((Exception)obj).getMessage());
		}
	}

}
