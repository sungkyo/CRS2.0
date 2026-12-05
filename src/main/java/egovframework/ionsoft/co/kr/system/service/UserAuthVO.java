package egovframework.ionsoft.co.kr.system.service;

import java.io.Serializable;

import egovframework.ionsoft.co.kr.core.Pagination;


/**
 * 프로젝트명 : hmc_crs
 * 패키지명 : egovframework.ionsoft.co.kr.sys.service
 * 파일명 : UserAuthVO.java
 * 작성날짜 : 2016. 6. 13.
 * 처리업무 : 사용자 권한 관리 목록
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public class UserAuthVO implements Serializable {	
	private static final long serialVersionUID = 5942909703080241412L;

	/**지점코드*/
	private String brchCd = "";
	
	/**지점명*/
	private String brchNm = "";
	
	/**권한코드*/
	private String authrCd = "";
	
	/**권한명*/
	private String authrNm = "";
	
	/**사번*/
	private String empNo = "";
	
	/**사원명*/
	private String empNm = "";
	
	/**등록일*/
	private String fstDt = "";
	
	/**등록아이디*/
	private String fstId = "";
	
	/**등록자*/
	private String fstNm = "";
	
	/**수정아이디*/
	private String ltId = "";

	/**그리드저장시필요*/
	private String update_data;
	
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
	public String getAuthrCd() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(authrCd);
	}
	public void setAuthrCd(String authrCd) {
		this.authrCd = authrCd;
	}
	public String getAuthrNm() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(authrNm);
	}
	public void setAuthrNm(String authrNm) {
		this.authrNm = authrNm;
	}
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
	public String getFstDt() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(fstDt);
	}
	public void setFstDt(String fstDt) {
		this.fstDt = fstDt;
	}
	public String getFstId() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(fstId);
	}
	public void setFstId(String fstId) {
		this.fstId = fstId;
	}
	public String getFstNm() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(fstNm);
	}
	public void setFstNm(String fstNm) {
		this.fstNm = fstNm;
	}
	public String getLtId() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(ltId);
	}
	public void setLtId(String ltId) {
		this.ltId = ltId;
	}
	public String getUpdate_data() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(update_data);
	}
	public void setUpdate_data(String update_data) {
		this.update_data = update_data;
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