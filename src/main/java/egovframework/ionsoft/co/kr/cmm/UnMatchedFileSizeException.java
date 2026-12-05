/**
 * 
 */
package egovframework.ionsoft.co.kr.cmm;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : winners.com.cmm
 * 파일명 : UnMatchedFileSizeException.java
 * 작성날짜 : 2016. 3. 2.
 * 처리업무 :
 * 수정내용 :UnMatchedFileSizeException
 
 * Copyright (c) 2013-2020 Winers-Soft. Inc All Rights Reserved.    
 */
public class UnMatchedFileSizeException extends Exception{
	public UnMatchedFileSizeException() {
		super("파일 사이즈가 초과 되었습니다. globals.properties에서 사이즈를 확인해 주세요.");
	}
}
