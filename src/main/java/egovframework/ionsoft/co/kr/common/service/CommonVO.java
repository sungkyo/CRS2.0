package egovframework.ionsoft.co.kr.common.service;

import java.io.Serializable;
import java.util.List;

import egovframework.ionsoft.co.kr.core.EgovBaseVO;

/**
 * 프로젝트명 : hmc_crs
 * 패키지명 : egovframework.ionsoft.co.kr.common.service
 * 파일명 : CommonVO.java
 * 작성날짜 : 2016. 5. 30.
 * 처리업무 : 공통코드 목록
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
public class CommonVO extends EgovBaseVO implements Serializable {	
	private static final long serialVersionUID = 5026951703266098598L;

	/**코드구분*/
	private String pVal;
	
	/**권한코드*/
	private String authrCd;
	
	/**권한명*/
	private String authrNm;
	
	/**지점코드*/
	private String brchCd;
	
	/**지점명*/
	private String brchNm;
	
	/**기준년월*/
	private String rptYm;
	
	/**기준년월표시*/
	private String rptYmNm;
	
	/**코드*/
	private String code;
	
	/**코드명*/
	private String cdName;
	
	/**상위코드*/
	private String upperCd;
	
	/**기타1*/
	private String etc1 = "";
	

	/** 국가코드 */
	private String cntryCd = "";
	
	/** 국가명 */
	private String cntryCdNm = "";
	
	/** 우편번호 관련 속성*/
	private String addrType = "";
	private String zip = "";
	private String seq = "";
	private String doNm = "";
	private String cityNm = "";
	private String dongNm = "";
	private String adrAdrs = "";
	private String engAdrs = "";
	
    public String getEngAdrs() {
		return engAdrs;
	}

	public void setEngAdrs(String engAdrs) {
		this.engAdrs = engAdrs;
	}

	/** SMS 메시지내용 */
    private String sndMsg = "";
    /** SMS Key : CUST_NO */
    private String schKey1 = "";
    /** SMS Key : RPT_YM */
    private String schKey2 = "";
    /** 발송번호 */
    private String sendNo = "";
    /** 매체유형 */
    private String smsCompany = "";
    /** email */
    private String email = "";
    /** 메일내용 */
    private String contents = "";
    /** sms 발송 대상자*/
    private String tempCust = "";
    /** 등록자 사번*/
    private String fstEmpno = "";
    /** 메일 제목 */
    private String title = "";
    /** 메일 발송일 */
    private String regDtm = "";
    /** SMS 발송일 */
    private String fstDt = "";
    /** 관리지점코드 */
    private String mgBrchCd = "";
    /** 관리지점 전화번호 */
    private String mgBrchTel = "";
    /** 관리사원명 */
    private String mgEmpNm = "";
    /** 고객명 */
    private String custNm = "";
    /** 휴대전화번호 */
    private String mblNo = "";
    /** 전화번호 */
    private String telNo = "";
    /** 고객번호 */
    private int custNo = 0;
    /** 일련번호 */
    private int sno = 0;
	

	public String getMgBrchCd() {
        return mgBrchCd;
    }

    public void setMgBrchCd(String mgBrchCd) {
        this.mgBrchCd = mgBrchCd;
    }

    public int getCustNo() {
        return custNo;
    }

    public void setCustNo(int custNo) {
        this.custNo = custNo;
    }

    public String getCustNm() {
        return custNm;
    }

    public void setCustNm(String custNm) {
        this.custNm = custNm;
    }

    public String getMblNo() {
        return mblNo;
    }

    public void setMblNo(String mblNo) {
        this.mblNo = mblNo;
    }

    public int getSno() {
        return sno;
    }

    public void setSno(int sno) {
        this.sno = sno;
    }

    public String getpVal() {
		return pVal;
	}

	public void setpVal(String pVal) {
		this.pVal = pVal;
	}

	public String getAuthrCd() {
		return authrCd;
	}

	public void setAuthrCd(String authrCd) {
		this.authrCd = authrCd;
	}

	public String getAuthrNm() {
		return authrNm;
	}

	public void setAuthrNm(String authrNm) {
		this.authrNm = authrNm;
	}

	public String getBrchCd() {
		return brchCd;
	}

	public void setBrchCd(String brchCd) {
		this.brchCd = brchCd;
	}

	public String getBrchNm() {
		return brchNm;
	}

	public void setBrchNm(String brchNm) {
		this.brchNm = brchNm;
	}

	public String getRptYm() {
		return rptYm;
	}

	public void setRptYm(String rptYm) {
		this.rptYm = rptYm;
	}

	public String getRptYmNm() {
		return rptYmNm;
	}

	public void setRptYmNm(String rptYmNm) {
		this.rptYmNm = rptYmNm;
	}

	public String getCode() {
		return code;
	}

	public void setCode(String code) {
		this.code = code;
	}

	public String getCdName() {
		return cdName;
	}

	public void setCdName(String cdName) {
		this.cdName = cdName;
	}

	public String getUpperCd() {
		return upperCd;
	}

	public void setUpperCd(String upperCd) {
		this.upperCd = upperCd;
	}

	public String getEtc1() {
		return etc1;
	}

	public void setEtc1(String etc1) {
		this.etc1 = etc1;
	}

	public String getCntryCd() {
		return cntryCd;
	}
	
	public void setCntryCd(String cntryCd) {
		this.cntryCd = cntryCd;
	}
	
	public String getCntryCdNm() {
		return cntryCdNm;
	}
	
	public void setCntryCdNm(String cntryCdNm) {
		this.cntryCdNm = cntryCdNm;
	}

	public String getDoNm() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(doNm);
	}
	
	public void setDoNm(String doNm) {
		this.doNm = doNm;
	}
	
	public String getCityNm() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(cityNm);
	}
	
	public void setCityNm(String cityNm) {
		this.cityNm = cityNm;
	}
	
	public String getZip() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(zip);
	}
	
	public void setZip(String zip) {
		this.zip = zip;
	}
	
	public String getSeq() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(seq);
	}
	
	public void setSeq(String seq) {
		this.seq = seq;
	}
	
	public String getMgBrchTel() {
        return mgBrchTel;
    }

    public void setMgBrchTel(String mgBrchTel) {
        this.mgBrchTel = mgBrchTel;
    }

    public String getDongNm() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(dongNm);
	}
	
	public void setDongNm(String dongNm) {
		this.dongNm = dongNm;
	}
	
	public String getAdrAdrs() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(adrAdrs);
	}
	
	public void setAdrAdrs(String adrAdrs) {
		this.adrAdrs = adrAdrs;
	}
	
	public String getAddrType() {
		return egovframework.ionsoft.co.kr.core.EgovWebUtil.defaultValue(addrType);
	}
	
	public void setAddrType(String addrType) {
		this.addrType = addrType;
	}

    public String getSndMsg() {
        return sndMsg;
    }

    public void setSndMsg(String sndMsg) {
        this.sndMsg = sndMsg;
    }

    public String getSchKey1() {
        return schKey1;
    }

    public void setSchKey1(String schKey1) {
        this.schKey1 = schKey1;
    }

    public String getSchKey2() {
        return schKey2;
    }

    public void setSchKey2(String schKey2) {
        this.schKey2 = schKey2;
    }

    public String getSendNo() {
        return sendNo;
    }

    public void setSendNo(String sendNo) {
        this.sendNo = sendNo;
    }

    public String getSmsCompany() {
        return smsCompany;
    }

    public void setSmsCompany(String smsCompany) {
        this.smsCompany = smsCompany;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getContents() {
        return contents;
    }

    public void setContents(String contents) {
        this.contents = contents;
    }

    public String getTempCust() {
        return tempCust;
    }

    public void setTempCust(String tempCust) {
        this.tempCust = tempCust;
    }

    public String getFstEmpno() {
        return fstEmpno;
    }

    public void setFstEmpno(String fstEmpno) {
        this.fstEmpno = fstEmpno;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getRegDtm() {
        return regDtm;
    }

    public void setRegDtm(String regDtm) {
        this.regDtm = regDtm;
    }

    public String getFstDt() {
        return fstDt;
    }

    public void setFstDt(String fstDt) {
        this.fstDt = fstDt;
    }

    public String getMgEmpNm() {
        return mgEmpNm;
    }

    public void setMgEmpNm(String mgEmpNm) {
        this.mgEmpNm = mgEmpNm;
    }

	public String getTelNo() {
		return telNo;
	}
	
	public void setTelNo(String telNo) {
        this.telNo = telNo;
    }
	
	
}