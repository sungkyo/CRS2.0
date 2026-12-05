package egovframework.ionsoft.co.kr.system.service;

import java.io.Serializable;


/**
 * 프로젝트명 : hmc_crs
 * 패키지명 : egovframework.ionsoft.co.kr.system.service
 * 파일명 : CodeVo.java
 * 작성날짜 : 2016. 5. 31.
 * 처리업무 : 코드관리 
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */

public class CodeVO implements Serializable {
//public class CodeVO extends CommonVO implements Serializable {	
	private static final long serialVersionUID = 2408569431422220868L;

	/**num*/
	private String num = "";
		
    /**코드*/
    private String code = "";
	
	/*상위코드*/	
	private String upperCd = "";
	
	/**상위코드 이름*/	
	private String upperNm = "";
	
	/**코드*/
	private String cdName = "";
	
	/**코드레벨*/
	private String cdLvl = "";
	
	/**사용구분*/
	private String isuse = "";
	
	/**기타1*/
	private String etc1 = "";
	
	/**기타2*/
	private String etc2 = "";
	
	/**기타3*/
	private String etc3 = "";
	
	/**기타4*/
	private String etc4 = "";
	
	/**기타5*/
	private String etc5 = "";

	/**등록자ID*/
	private String fstId = "";
	
	/**등록자 이름*/
	private String fstNm = "";
	
	/**등록일자*/
	private String fstDt = "";
	
	/**수정자ID*/
	private String ltId = "";
	
	/**등록자 이름*/
	private String ltNm = "";
	
	/**수정일자*/
	private String ltDt = "";
	
	/**그리드저장시필요*/
	private String update_data;

	public String getNum() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(num);
	}

	public void setNum(String num) {
		this.num = num;
	}

	public String getCode() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(code);
	}

	public void setCode(String code) {
		this.code = code;
	}

	public String getUpperCd() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(upperCd);
	}

	public void setUpperCd(String upperCd) {
		this.upperCd = upperCd;
	}

	public String getUpperNm() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(upperNm);
	}

	public void setUpperNm(String upperNm) {
		this.upperNm = upperNm;
	}

	public String getCdName() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(cdName);
	}

	public void setCdName(String cdName) {
		this.cdName = cdName;
	}

	public String getCdLvl() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(cdLvl);
	}

	public void setCdLvl(String cdLvl) {
		this.cdLvl = cdLvl;
	}

	public String getIsuse() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(isuse);
	}

	public void setIsuse(String isuse) {
		this.isuse = isuse;
	}

	public String getEtc1() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(etc1);
	}

	public void setEtc1(String etc1) {
		this.etc1 = etc1;
	}

	public String getEtc2() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(etc2);
	}

	public void setEtc2(String etc2) {
		this.etc2 = etc2;
	}

	public String getEtc3() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(etc3);
	}

	public void setEtc3(String etc3) {
		this.etc3 = etc3;
	}

	public String getEtc4() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(etc4);
	}

	public void setEtc4(String etc4) {
		this.etc4 = etc4;
	}

	public String getEtc5() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(etc5);
	}

	public void setEtc5(String etc5) {
		this.etc5 = etc5;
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

	public String getLtNm() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(ltNm);
	}

	public void setLtNm(String ltNm) {
		this.ltNm = ltNm;
	}

	public String getLtDt() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(ltDt);
	}

	public void setLtDt(String ltDt) {
		this.ltDt = ltDt;
	}

	public String getUpdate_data() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(update_data);
	}

	public void setUpdate_data(String update_data) {
		this.update_data = update_data;
	}
	
}