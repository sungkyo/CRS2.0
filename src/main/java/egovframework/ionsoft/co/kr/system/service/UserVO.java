package egovframework.ionsoft.co.kr.system.service;

import java.io.Serializable;

import org.apache.commons.lang.builder.ToStringBuilder;
import org.apache.commons.lang.builder.ToStringStyle;

/**
 * 프로젝트명 : hmc_crs
 * 패키지명 : egovframework.ionsoft.co.kr.system.service
 * 파일명 : UserVO.java
 * 작성날짜 : 2016. 5. 30.
 * 처리업무 : 사용자 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public class UserVO implements Serializable {
	private static final long serialVersionUID = 1465986772413474242L;
	
	public String toString() {
		return ToStringBuilder.reflectionToString(this, ToStringStyle.SHORT_PREFIX_STYLE);
	}
	
	/** 사원번호 */
	private String empNo;
	/** 사원명 */
	private String empNm;
	/** 비밀번호 */
	private String loginPwd;
	/** 부서코드 */
	private String deptCd;
	/** 지점코드 */
	private String brchCd;
	/** 재직구분(00:재직, 10:휴직, 20:퇴직, 99:기타) */
	private String empStat;
	private String empStatNm;
	/** 핸드폰번호 */
	private String hdpNo;
	/** 이메일주소 */
	private String email;
	/** 로그인회수 */
	private int loginCnt;
	/** 로그인실패건수 */
	private String failCnt;
	
	/** 로그인일자 */
	private String loginDt;
	/** 비밀번호변경일자 */
	private String pwdDt;
	/** 최초등록자 */
	private String fstId;
	/** 최종수정자 */
	private String ltId;
	/** 최초등록일자 */
	private String fstDt;
	/** 최종수정일자 */
	private String ltDt;
	
	/** 권한그룹 */
	private String authrCd;
	
	/** 권한그룹(권한수정용) */
	private String oriAuthrCd;
	
	/** 부서명 */
	private String brchNm;

	/**그리드저장시필요*/
	private String update_data;

	private String telNo ;
	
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

	public String getLoginPwd() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(loginPwd);
	}

	public void setLoginPwd(String loginPwd) {
		this.loginPwd = loginPwd;
	}

	public String getDeptCd() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(deptCd);
	}

	public void setDeptCd(String deptCd) {
		this.deptCd = deptCd;
	}

	public String getBrchCd() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(brchCd);
	}

	public void setBrchCd(String brchCd) {
		this.brchCd = brchCd;
	}

	public String getEmpStat() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(empStat);
	}

	public void setEmpStat(String empStat) {
		this.empStat = empStat;
	}

	public String getEmpStatNm() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(empStatNm);
	}

	public void setEmpStatNm(String empStatNm) {
		this.empStatNm = empStatNm;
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

	public int getLoginCnt() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(loginCnt);
	}

	public void setLoginCnt(int loginCnt) {
		this.loginCnt = loginCnt;
	}

	public String getFailCnt() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(failCnt);
	}

	public void setFailCnt(String failCnt) {
		this.failCnt = failCnt;
	}

	public String getLoginDt() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(loginDt);
	}

	public void setLoginDt(String loginDt) {
		this.loginDt = loginDt;
	}

	public String getPwdDt() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(pwdDt);
	}

	public void setPwdDt(String pwdDt) {
		this.pwdDt = pwdDt;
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

	public String getAuthrCd() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(authrCd);
	}

	public void setAuthrCd(String authrCd) {
		this.authrCd = authrCd;
	}

	public String getBrchNm() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(brchNm);
	}

	public void setBrchNm(String brchNm) {
		this.brchNm = brchNm;
	}

	public String getUpdate_data() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(update_data);
	}

	public void setUpdate_data(String update_data) {
		this.update_data = update_data;
	}

	public String getOriAuthrCd() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(oriAuthrCd);
	}

	public void setOriAuthrCd(String oriAuthrCd) {
		this.oriAuthrCd = oriAuthrCd;
	}

	public String getTelNo() {
		return telNo;
	}

	public void setTelNo(String telNo) {
		this.telNo = egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(telNo);
	}
	
}