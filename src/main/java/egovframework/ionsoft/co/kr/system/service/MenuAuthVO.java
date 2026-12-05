package egovframework.ionsoft.co.kr.system.service;

import java.io.Serializable;


/**
 * 프로젝트명 : hmc_crs
 * 패키지명 : egovframework.ionsoft.co.kr.sys.service
 * 파일명 : MenuAuthVO.java
 * 작성날짜 : 2016. 5. 31.
 * 처리업무 : 메뉴권한관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public class MenuAuthVO implements Serializable {	
	private static final long serialVersionUID = -1413632414907548668L;

	/**메뉴코드*/
	private String menuCd = "";
		
    /**대분류*/
    private String menuNm = "";
	
	/**중분류*/	
	private String menuNm2 = "";
	
	/**소분류*/	
	private String menuNm3 = "";
	
	/**메뉴URL*/
	private String menuUrl = "";
	
	/**권한코드*/
	private String authrCd = "";
	
	/**사용구분*/
	private String isuse = "";
	
	/**쓰기*/
	private String wrYn = "";
	
	/**삭제*/
	private String dlYn = "";
	
	/**다운*/
	private String dwYn = "";
	
	/**등록자ID*/
	private String fstId = "";
	
	/**수정자ID*/
	private String ltId = "";

	/**그리드저장시필요*/
	private String update_data;
	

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

	public String getMenuNm2() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(menuNm2);
	}

	public void setMenuNm2(String menuNm2) {
		this.menuNm2 = menuNm2;
	}

	public String getMenuNm3() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(menuNm3);
	}

	public void setMenuNm3(String menuNm3) {
		this.menuNm3 = menuNm3;
	}

	public String getMenuUrl() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(menuUrl);
	}

	public void setMenuUrl(String menuUrl) {
		this.menuUrl = menuUrl;
	}

	public String getAuthrCd() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(authrCd);
	}

	public void setAuthrCd(String authrCd) {
		this.authrCd = authrCd;
	}

	public String getIsuse() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(isuse);
	}

	public void setIsuse(String isuse) {
		this.isuse = isuse;
	}

	public String getWrYn() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(wrYn);
	}

	public void setWrYn(String wrYn) {
		this.wrYn = wrYn;
	}

	public String getDlYn() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(dlYn);
	}

	public void setDlYn(String dlYn) {
		this.dlYn = dlYn;
	}

	public String getDwYn() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(dwYn);
	}

	public void setDwYn(String dwYn) {
		this.dwYn = dwYn;
	}

	public String getFstId() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(fstId);
	}

	public void setFstId(String fstId) {
		this.fstId = fstId;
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
}