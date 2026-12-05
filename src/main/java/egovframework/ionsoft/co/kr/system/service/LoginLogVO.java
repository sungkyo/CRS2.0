package egovframework.ionsoft.co.kr.system.service;

import java.io.Serializable;

import egovframework.ionsoft.co.kr.core.Pagination;


/**
 * 프로젝트명 : hmc_crs
 * 패키지명 : egovframework.ionsoft.co.kr.system.service
 * 파일명 : LoginLogVO.java
 * 작성날짜 : 2016. 6. 7.
 * 처리업무 : 로그인로그관리 목록
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */

public class LoginLogVO implements Serializable {	
	private static final long serialVersionUID = 6927172029410525935L;

	/**사번*/
    private String empNo = "";
	
	/**이름*/	
	private String empNm = "";
	
	/**지점코드*/	
	private String brchCd = "";
	
	/**지점명*/	
	private String brchNm = "";
	
	/**핸드폰번호*/
	private String hdpNo = "";
	
	/**이메일*/
	private String email = "";
	
	/**가입일*/
	private String fstDt = "";

	/**로그인수*/
	private String logcnt = "";
	
	/**로그인아이피*/
	private String loginIpAddr = "";
	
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
	public String getBrchCd() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(brchCd);
	}
	public void setBrchCd(String brchCd) {
		this.brchCd = brchCd;
	}
	public String getBrchNm() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(brchNm);
	}
	public void setBrchNm(String brchNm) {
		this.brchNm = brchNm;
	}
	public String getHdpNo() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(hdpNo);
	}
	public void setHdpNo(String hdpNo) {
		this.hdpNo = hdpNo;
	}
	public String getEmail() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(email);
	}
	public void setEmail(String email) {
		this.email = email;
	}
	public String getFstDt() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(fstDt);
	}
	public void setFstDt(String fstDt) {
		this.fstDt = fstDt;
	}
	public String getLogcnt() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(logcnt);
	}
	public void setLogcnt(String logcnt) {
		this.logcnt = logcnt;
	}
	public String getLoginIpAddr() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(loginIpAddr);
	}
	public void setLoginIpAddr(String loginIpAddr) {
		this.loginIpAddr = loginIpAddr;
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
}