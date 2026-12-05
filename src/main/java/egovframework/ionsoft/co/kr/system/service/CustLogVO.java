package egovframework.ionsoft.co.kr.system.service;

import java.io.Serializable;

import org.apache.commons.lang.builder.ToStringBuilder;
import org.apache.commons.lang.builder.ToStringStyle;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service
 * 파일명 : CustLogVO.java
 * 작성날짜 : 2016. 6. 3.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public class CustLogVO implements Serializable {
	private static final long serialVersionUID = 2628755721924247602L;
	
	public String toString() {
		return ToStringBuilder.reflectionToString(ToStringStyle.DEFAULT_STYLE);
	}
	private long logSeq = 0;
	
	/** 조회상세일시 */
	private String custDtlDtti;
	/** 조회자행번 */
	private String empNo = "";
	/** 메뉴 prefix */
	private String menuPrefix = "";

	/** 메뉴 URL */
	private String menuUrl = "";
	/** 쿼리 */
	private String queryTxt;
	/** 쿼리 파라미터 */
	private String queryParam = "";
	/** 결과 레코드 수 */
	private long recordCnt;
	/** 최초등록자 */
	private String fstId = "";
	/** 최초등록일자 */
	private String fstDt = "";
	/** Menu Code */
	private String menuCd = "";
	

	public String getCustDtlDtti() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(custDtlDtti);
	}
	public void setCustDtlDtti(String custDtlDtti) {
		this.custDtlDtti = custDtlDtti;
	}
	public String getEmpNo() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(empNo);
	}
	public void setEmpNo(String empNo) {
		this.empNo = empNo;
	}
	public String getMenuPrefix() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(menuPrefix);
	}
	public void setMenuPrefix(String menuPrefix) {
		this.menuPrefix = menuPrefix;
	}
	public String getMenuUrl() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(menuUrl);
	}
	public void setMenuUrl(String menuUrl) {
		this.menuUrl = menuUrl;
	}
	public String getQueryTxt() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(queryTxt);
	}
	public void setQueryTxt(String queryTxt) {
		this.queryTxt = queryTxt;
	}
	public String getQueryParam() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(queryParam);
	}
	public void setQueryParam(String queryParam) {
		this.queryParam = queryParam;
	}
	public long getRecordCnt() {
		return recordCnt;
	}
	public void setRecordCnt(long recordCnt) {
		this.recordCnt = recordCnt;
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
	public String getMenuCd() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(menuCd);
	}
	public void setMenuCd(String menuCd) {
		this.menuCd = menuCd;
	}
	public long getLogSeq() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(logSeq);
	}
	public void setLogSeq(long logSeq) {
		this.logSeq = logSeq;
	}
}