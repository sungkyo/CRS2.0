package egovframework.ionsoft.co.kr.system.service;

import java.io.Serializable;

import egovframework.ionsoft.co.kr.core.Pagination;


/**
 * 프로젝트명 : hmc_crs
 * 패키지명 : egovframework.ionsoft.co.kr.system.service
 * 파일명 : PerDataLogVO.java
 * 작성날짜 : 2016. 6. 7.
 * 처리업무 : 개인정보조회이력관리 목록
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */

public class PerDataLogVO implements Serializable {	
	private static final long serialVersionUID = 6227598345227067998L;

	/**사번*/
    private String empNo = "";
	
	/**이름*/	
	private String empNm = "";
	
	/**메뉴URL*/	
	private String menuUrl = "";
	
	/**파라미터*/
	private String queryParam = "";
	
	/**조회건수*/
	private String recordCnt = "";
	
	/**검색일*/
	private String custDt = "";

	/**검색시작일*/
	private String fromDt = "";
	
	/**검색종료일*/
	private String toDt = "";
	
	/** --------------- 페이지처리 관련 */
	private Pagination pagination;
	//토탈페이지
	private String totalPages = "";
	///**페이지 번호*/
	private String pageNo = "1";
	// 전체 카운트*/
	private String rowcount 	= "0";
	//역순 보여주는 번호*/
	private String dispnum 	= "0";
	//로우번호*/
	private String num		= "0";
	
	/** 메뉴코드 */
	private String menuCd = "";
	/** 메뉴이름 */
	private String menuNm = "";
	
	
	public String getEmpNo() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(empNo);
	}
	public void setEmpNo(String empNo) {
		this.empNo = empNo;
	}
	public String getEmpNm() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(empNm);
	}
	public void setEmpNm(String empNm) {
		this.empNm = empNm;
	}
	public String getMenuUrl() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(menuUrl);
	}
	public void setMenuUrl(String menuUrl) {
		this.menuUrl = menuUrl;
	}
	public String getQueryParam() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(queryParam);
	}
	public void setQueryParam(String queryParam) {
		this.queryParam = queryParam;
	}
	public String getRecordCnt() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(recordCnt);
	}
	public void setRecordCnt(String recordCnt) {
		this.recordCnt = recordCnt;
	}
	public String getCustDt() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(custDt);
	}
	public void setCustDt(String custDt) {
		this.custDt = custDt;
	}
	public String getFromDt() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(fromDt);
	}
	public void setFromDt(String fromDt) {
		this.fromDt = fromDt;
	}
	public String getToDt() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(toDt);
	}
	public void setToDt(String toDt) {
		this.toDt = toDt;
	}
	public Pagination getPagination() {
		return pagination;
	}
	public void setPagination(Pagination pagination) {
		this.pagination = pagination;
	}
	public String getTotalPages() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(totalPages);
	}
	public void setTotalPages(String totalPages) {
		this.totalPages = totalPages;
	}
	public String getPageNo() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(pageNo);
	}
	public void setPageNo(String pageNo) {
		this.pageNo = pageNo;
	}
	public String getRowcount() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(rowcount);
	}
	public void setRowcount(String rowcount) {
		this.rowcount = rowcount;
	}
	public String getDispnum() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(dispnum);
	}
	public void setDispnum(String dispnum) {
		this.dispnum = dispnum;
	}
	public String getNum() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(num);
	}
	public void setNum(String num) {
		this.num = num;
	}
	public String getMenuCd() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(menuCd);
	}
	public void setMenuCd(String menuCd) {
		this.menuCd = menuCd;
	}
	public String getMenuNm() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(menuNm);
	}
	public void setMenuNm(String menuNm) {
		this.menuNm = menuNm;
	}
}