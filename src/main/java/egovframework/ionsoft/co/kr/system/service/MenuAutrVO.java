package egovframework.ionsoft.co.kr.system.service;

import java.io.Serializable;

import org.apache.commons.lang.builder.ToStringBuilder;
import org.apache.commons.lang.builder.ToStringStyle;

/**
 * 
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service
 * 파일명 : MenuAutrVO.java
 * 작성날짜 : 2016. 6. 3.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.
 */
public class MenuAutrVO implements Serializable {
	private static final long serialVersionUID = -8864525441937194848L;

	public String toString() {
		return ToStringBuilder.reflectionToString(ToStringStyle.DEFAULT_STYLE);
	}

	/** 메뉴코드 */
	private String menuCd = "";
	/** 권한코드 */
	private String authrCd = "";
	/** 사용구분 */
	private String isuse = "";
	/** 쓰기권한 */
	private String wrYn = "";
	/** 삭제권한 */
	private String dlYn = "";
	/** 다운권한 */
	private String dwYn = "";
	/** 최초등록자 */
	private String fstId = "";
	/** 최초등록일자 */
	private String fstDt = "";
	/** 최종수정자 */
	private String ltId = "";
	/** 최종수정일자 */
	private String ltDt = "";
	
	/** 상위메뉴코드 */
	private String upperCd = "";
	/** 메뉴명 */
	private String menuNm = "";
	/** 레벨 */
	private int menuLvl;
	/** 메뉴URL */
	private String menuUrl = "";
	/** 메뉴PREFIX */
	private String menuPrefix = "";
	/** 메뉴순서 */
	private int menuNo;
	

	public String getMenuCd() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(menuCd);
	}
	public void setMenuCd(String menuCd) {
		this.menuCd = menuCd;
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
	public String getFstDt() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(fstDt);
	}
	public void setFstDt(String fstDt) {
		this.fstDt = fstDt;
	}
	public String getLtId() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(ltId);
	}
	public void setLtId(String ltId) {
		this.ltId = ltId;
	}
	public String getLtDt() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(ltDt);
	}
	public void setLtDt(String ltDt) {
		this.ltDt = ltDt;
	}
	public String getUpperCd() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(upperCd);
	}
	public void setUpperCd(String upperCd) {
		this.upperCd = upperCd;
	}
	public String getMenuNm() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(menuNm);
	}
	public void setMenuNm(String menuNm) {
		this.menuNm = menuNm;
	}
	public int getMenuLvl() {
		return menuLvl;
	}
	public void setMenuLvl(int menuLvl) {
		this.menuLvl = menuLvl;
	}
	public String getMenuUrl() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(menuUrl);
	}
	public void setMenuUrl(String menuUrl) {
		this.menuUrl = menuUrl;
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
}