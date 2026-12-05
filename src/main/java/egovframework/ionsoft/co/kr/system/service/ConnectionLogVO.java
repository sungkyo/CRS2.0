package egovframework.ionsoft.co.kr.system.service;

import java.io.Serializable;

import org.apache.commons.lang.builder.ToStringBuilder;
import org.apache.commons.lang.builder.ToStringStyle;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service
 * 파일명 : ConnectionLogVO.java
 * 작성날짜 : 2016. 6. 7.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public class ConnectionLogVO implements Serializable {
	private static final long serialVersionUID = 1943412471365646316L;

	public String toString() {
		return ToStringBuilder.reflectionToString(ToStringStyle.DEFAULT_STYLE);
	}

	/** 로그인상세일시 */
	private String loginDtlDtti = "";
	/** 접속자행번 */
	private String empNo = "";
	/** 사용자명 */
	private String userNm = "";
	/** 로그인IP주소 */
	private String loginIpAddr = "";
	/** 로그인로그아웃구분코드 (egovframework.ionsoft.co.kr.core.Constants.LOGIN_LOGOUT_IN, egovframework.ionsoft.co.kr.core.Constants.LOGIN_LOGOUT_OUT) */
	private String loginLogoutDvcd = "";
	/** 최초등록자 */
	private String fstId = "";
	/** 최초등록일자 */
	private String fstDt = "";
	

	public String getLoginDtlDtti() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(loginDtlDtti);
	}
	public void setLoginDtlDtti(String loginDtlDtti) {
		this.loginDtlDtti = loginDtlDtti;
	}
	public String getEmpNo() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(empNo);
	}
	public void setEmpNo(String empNo) {
		this.empNo = empNo;
	}
	public String getUserNm() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(userNm);
	}
	public void setUserNm(String userNm) {
		this.userNm = userNm;
	}
	public String getLoginIpAddr() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(loginIpAddr);
	}
	public void setLoginIpAddr(String loginIpAddr) {
		this.loginIpAddr = loginIpAddr;
	}
	public String getLoginLogoutDvcd() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(loginLogoutDvcd);
	}
	public void setLoginLogoutDvcd(String loginLogoutDvcd) {
		this.loginLogoutDvcd = loginLogoutDvcd;
	}
	public String getFstId() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(fstId);
	}
	public void setFstId(String fstId) {
		this.fstId = fstId;
	}
	public String getFstDt() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(fstDt);
	}
	public void setFstDt(String fstDt) {
		this.fstDt = fstDt;
	}
}