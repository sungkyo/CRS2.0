package egovframework.ionsoft.co.kr.cmm;

import java.io.Serializable;

import egovframework.ionsoft.co.kr.core.EgovStringUtil;

/**
 * 프로젝트명 : benz_aml
 * 패키지명 : egovframework.ionsoft.co.kr.cmm
 * 파일명 : ResultCodeUtilVO.java
 * 작성날짜 : 2015. 9. 16.
 * 처리업무 : insert 및 update 삭제 시 에러 메세지 vo
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.  
 */
@SuppressWarnings("serial")
public class ResultCodeUtilVO implements Serializable{
	
	/**결과코드*/
	private String resultCode = "";
	
	/**결과 메세지*/
	private String resultMsg = "";

	public String getResultCode() {
		return  EgovStringUtil.nullChk(resultCode);
	}

	public void setResultCode(String resultCode) {
		this.resultCode = resultCode;
	}

	public String getResultMsg() {
		return  EgovStringUtil.nullChk(resultMsg);
	}

	public void setResultMsg(String resultMsg) {
		this.resultMsg = resultMsg;
	}
	
	
}
