package egovframework.ionsoft.co.kr.cmm;

/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : winners.com.cmm
 * 파일명 : UnMatchedFileTypeException.java
 * 작성날짜 : 2015. 6. 30.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.    
 */
public class UnMatchedFileTypeException extends Exception{

	public UnMatchedFileTypeException() {
		super("정의되지 않은 파일 확장자 입니다. globals.properties에서 확장자를 확인해 주세요.");
	}
	
}
