package egovframework.ionsoft.co.kr.core;

import java.util.Observable;
import java.util.Observer;

/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : winners.com.core
 * 파일명 : Constants.java
 * 작성날짜 : 2015. 6. 30.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.    
 */
public class Constants implements Observer{

	public void update(Observable o, Object obj) {}
	
	public static final String ADMIN_SESSION_KEY = "ADMIN_SESSION";
	
	public static final String USER_SESSION_KEY = "USER_SESSION";
	
	/** 로그인 */
	public static final String LOGIN_LOGOUT_IN = "I";
	/** 로그아웃 */
	public static final String LOGIN_LOGOUT_OUT = "O";
	
	/** 권한:  */
	public static final String AUTHR_MASTER = "총괄관리자";
	/** 권한: IT담당자 */
	public static final String AUTHR_STF_IT = "STF_IT";
	/** 권한: 보고책임자 */
	public static final String AUTHR_MNG_RP = "MNG_RP";
	/** 권한: 보고담당자 */
	public static final String AUTHR_STF_RP = "STF_RP";
	/** 권한: 지점고객관리자 */
	public static final String AUTHR_MNG_BR = "MNG_BR";
	/** 권한: 지점CS담당자 */
	public static final String AUTHR_STF_BR = "STF_BR";
	
	/** 개인법인구분:개인 */
	public static final String CUST_KND_PSNR = "01";
	/** 개인법인구분:법인 */
	public static final String CUST_KND_CORP = "02";
	/** 개인법인구분:개인사업자 */
	public static final String CUST_KND_ETC = "03";
	
	/** 처리상태 : 신규 */
	public static final String CUST_STAT_NEW = "A";
	/** 처리상태 : 실사대상확정 */
	public static final String CUST_STAT_CONFIRM = "C";
	/** 처리상태 : 실사완료 */
	public static final String CUST_STAT_DONE = "D";
	/** 처리상태 : 실사미대상확정 */
	public static final String CUST_STAT_EXCEPT = "E";
	/** 처리상태 : 비협조자 */
	public static final String CUST_STAT_NOCO = "F";
	
	/** 등록지시스템 : CRS&FATCA */
	public static final String FATCA_CRS = "FC";
	
	// FATCA XML 파일 생성을 위한 상수
	public static final String FATCA_SENDING_COMPANY_IN = EgovProperties.getPathProperty("fatca.SendingCompanyIN");
	public static final String FATCA_TRANSMITTING_COUNTRY = EgovProperties.getPathProperty("fatca.TransmittingCountry");
	public static final String FATCA_RECEIVING_COUNTRY = EgovProperties.getPathProperty("fatca.ReceivingCountry");
	public static final String FATCA_MESSAGE_TYPE = EgovProperties.getPathProperty("fatca.MessageType");
	public static final String FATCA_WARNING = EgovProperties.getPathProperty("fatca.Warning");
	public static final String FATCA_CONTACT = EgovProperties.getPathProperty("fatca.Contact");
	
	public static final String REPORT_TYPE_FATCA = "F";
	public static final String REPORT_TYPE_CRS = "C";
	
	public static final String FATCA_REPORT_TARGET_PERSONAL = EgovProperties.getPathProperty("fatca.reportTarget.personal");
	public static final String FATCA_REPORT_TARGET_COMPANY = EgovProperties.getPathProperty("fatca.reportTarget.company");
	public static final String FATCA_ACC_TYPE_OLD = EgovProperties.getPathProperty("fatca.accType.old");
	public static final String FATCA_ACC_TYPE_NEW = EgovProperties.getPathProperty("fatca.accType.new");
	public static final String FATCA_AMOUNT_SMALL = EgovProperties.getPathProperty("fatca.amount.small");
	public static final String FATCA_AMOUNT_LARGE = EgovProperties.getPathProperty("fatca.amount.large");
	
	// FATCA 보고대상 최소 금액
	public static final long FATCA_LOWEST_PSNR = 50000;
	public static final long FATCA_LOWEST_CORP = 250000;
	
	// CRS 보고대상 최소 금액
	public static final long CRS_LOWEST_PSNR = 0;
	public static final long CRS_LOWEST_CORP = 250000;
	
	public static final String REPORT_AMOUNT_CODE_FATCA = "745";
	public static final String REPORT_AMOUNT_CODE_CRS = "746";
}
