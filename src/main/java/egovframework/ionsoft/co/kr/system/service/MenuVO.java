package egovframework.ionsoft.co.kr.system.service;

import java.io.Serializable;


/**
 * 프로젝트명 : hmc_crs
 * 패키지명 : egovframework.ionsoft.co.kr.sys.service
 * 파일명 : MenuVO.java
 * 작성날짜 : 2016. 5. 31.
 * 처리업무 : 메뉴 목록
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public class MenuVO implements Serializable {	
	private static final long serialVersionUID = 4740163205942597944L;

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
	
	/**사용구분*/
	private String isuse = "";
	
	/**수정자ID*/
	private String ltId = "";

	/**그리드저장시필요*/
	private String update_data;
	
	/** 상위메뉴코드 */
	private String upperCd = "";
	/** 레벨 */
	private int menuLvl;
	/** 메뉴PREFIX */
	private String menuPrefix = "";
	/** 메뉴순서 */
	private int menuNo;
	/** 최초등록자 */
	private String fstId = "";
	/** 최초등록일자 */
	private String fstDt = "";
	/** 최종수정일자 */
	private String ltDt = "";
	
	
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
	public String getIsuse() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(isuse);
	}
	public void setIsuse(String isuse) {
		this.isuse = isuse;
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
	public String getUpperCd() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(upperCd);
	}
	public void setUpperCd(String upperCd) {
		this.upperCd = upperCd;
	}
	public int getMenuLvl() {
		return menuLvl;
	}
	public void setMenuLvl(int menuLvl) {
		this.menuLvl = menuLvl;
	}
	public String getMenuPrefix() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(menuPrefix);
	}
	public void setMenuPrefix(String menuPrefix) {
		this.menuPrefix = menuPrefix;
	}
	public int getMenuNo() {
		return menuNo;
	}
	public void setMenuNo(int menuNo) {
		this.menuNo = menuNo;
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
	public String getLtDt() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(ltDt);
	}
	public void setLtDt(String ltDt) {
		this.ltDt = ltDt;
	}
}