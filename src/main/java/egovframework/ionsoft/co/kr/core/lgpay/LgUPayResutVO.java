package egovframework.ionsoft.co.kr.core.lgpay;

import java.io.Serializable;

/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : winners.com.core.lgpay
 * 파일명 : LgUPayResutVO.java
 * 작성날짜 : 2015. 7. 2.
 * 처리업무 : LGU+  결재 모듈 결과값 VO
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.    
 */

@SuppressWarnings("serial")
public class LgUPayResutVO implements Serializable{
	
	/**lg유플러스 결제서비스 선택(test:테스트, service:서비스)*/
	private String cst_platform;
	
	/**lg유플러스으로 부터 발급받으신 상점아이디를 입력하세요.*/
	private String cst_mid;
	
	/**테스트 아이디는 't'를 제외하고 입력하세요.상점아이디(자동생성)*/
	private String lgd_mid;
	
	private String lgd_paykey;
	
	/**API 초기화 실패 화면처리*/
	private boolean isInitOk;
	
	/**API 초기화 실패 메세지*/
	private String isInitMsg;
	
	/**결제결과 화면처리(성공,실패 결과 처리를 하시기 바랍니다.)*/
	private boolean tx;
	
	/**거래번호*/
	private String lgd_tid =  "";
	
	/**상점주문번호*/
	private String lgd_oid =  "";
	
	/**결제금액*/
	private String lgd_amount =  "";
	
	/**TX 결제요청 Response_code*/
	private String szResCode =  "";
	
	/**TX 결제요청 Response_msg */
	private String szResMsg =  "";
	
	/**결과코드*/
	private String lgd_respcode =  "";
	
	/**결제수단코드*/
	private String lgd_paytype =  "";
	
	/**결제기관코드*/
	private String lgd_financecode =  "";
	
	/**결제기관 명칭*/
	private String lgd_financename =  "";
	
	/**결과메세지*/
	private String lgd_respmsg =  "";
	
	/**카드결제번호*/
	private String lgd_cardnum =  "";
	
	/**신용카드할부개월*/
	private String lgd_cardinstallmonth =  "";
	
	/**결제기관승인번호*/
	private String lgd_financeauthnum =  "";
	
	/**신용카드무이자여부
	 * 1: 무이자 0 : 일반
	 */
	private String lgd_cardnointyn =  "";

	/**현금영수증 승인번호*/
	private String lgd_cashreceiptnum =  "";
	
	private String lgd_casflag =  "";
	
	private String lgd_hashdata =  "";
	
	private String lgd_mertkey =  "";
	
	private String lgd_timestap =  "";
	
	private String lgd_paydate =  "";
	
	private String lgd_accountnum =  "";
	
	private String lgd_casseqno =  "";
	
	private String lgd_castamount =  "";
	
	private String lgd_cascamount =  "";
	
	private String lgd_payer =  "";
	
	private String lgd_buyer =  "";
	
	private String lgd_buyerphone =  "";
	
	private String result =  "";

	public String getCst_platform() {
		return cst_platform;
	}

	public void setCst_platform(String cst_platform) {
		this.cst_platform = cst_platform;
	}

	public String getCst_mid() {
		return cst_mid;
	}

	public void setCst_mid(String cst_mid) {
		this.cst_mid = cst_mid;
	}

	public String getLgd_mid() {
		return lgd_mid;
	}

	public void setLgd_mid(String lgd_mid) {
		this.lgd_mid = lgd_mid;
	}

	public String getLgd_paykey() {
		return lgd_paykey;
	}

	public void setLgd_paykey(String lgd_paykey) {
		this.lgd_paykey = lgd_paykey;
	}

	public boolean isInitOk() {
		return isInitOk;
	}

	public void setInitOk(boolean isInitOk) {
		this.isInitOk = isInitOk;
	}

	public String getIsInitMsg() {
		return isInitMsg;
	}

	public void setIsInitMsg(String isInitMsg) {
		this.isInitMsg = isInitMsg;
	}

	public boolean isTx() {
		return tx;
	}

	public void setTx(boolean tx) {
		this.tx = tx;
	}

	public String getLgd_tid() {
		return lgd_tid;
	}

	public void setLgd_tid(String lgd_tid) {
		this.lgd_tid = lgd_tid;
	}

	public String getLgd_oid() {
		return lgd_oid;
	}

	public void setLgd_oid(String lgd_oid) {
		this.lgd_oid = lgd_oid;
	}

	public String getLgd_amount() {
		return lgd_amount;
	}

	public void setLgd_amount(String lgd_amount) {
		this.lgd_amount = lgd_amount;
	}

	public String getSzResCode() {
		return szResCode;
	}

	public void setSzResCode(String szResCode) {
		this.szResCode = szResCode;
	}

	public String getSzResMsg() {
		return szResMsg;
	}

	public void setSzResMsg(String szResMsg) {
		this.szResMsg = szResMsg;
	}

	public String getLgd_respcode() {
		return lgd_respcode;
	}

	public void setLgd_respcode(String lgd_respcode) {
		this.lgd_respcode = lgd_respcode;
	}

	public String getLgd_paytype() {
		return lgd_paytype;
	}

	public void setLgd_paytype(String lgd_paytype) {
		this.lgd_paytype = lgd_paytype;
	}

	public String getLgd_financecode() {
		return lgd_financecode;
	}

	public void setLgd_financecode(String lgd_financecode) {
		this.lgd_financecode = lgd_financecode;
	}

	public String getLgd_financename() {
		return lgd_financename;
	}

	public void setLgd_financename(String lgd_financename) {
		this.lgd_financename = lgd_financename;
	}

	public String getLgd_respmsg() {
		return lgd_respmsg;
	}

	public void setLgd_respmsg(String lgd_respmsg) {
		this.lgd_respmsg = lgd_respmsg;
	}

	public String getLgd_cardnum() {
		return lgd_cardnum;
	}

	public void setLgd_cardnum(String lgd_cardnum) {
		this.lgd_cardnum = lgd_cardnum;
	}

	public String getLgd_cardinstallmonth() {
		return lgd_cardinstallmonth;
	}

	public void setLgd_cardinstallmonth(String lgd_cardinstallmonth) {
		this.lgd_cardinstallmonth = lgd_cardinstallmonth;
	}

	public String getLgd_financeauthnum() {
		return lgd_financeauthnum;
	}

	public void setLgd_financeauthnum(String lgd_financeauthnum) {
		this.lgd_financeauthnum = lgd_financeauthnum;
	}

	public String getLgd_cardnointyn() {
		return lgd_cardnointyn;
	}

	public void setLgd_cardnointyn(String lgd_cardnointyn) {
		this.lgd_cardnointyn = lgd_cardnointyn;
	}

	public String getLgd_cashreceiptnum() {
		return lgd_cashreceiptnum;
	}

	public void setLgd_cashreceiptnum(String lgd_cashreceiptnum) {
		this.lgd_cashreceiptnum = lgd_cashreceiptnum;
	}

	public String getLgd_casflag() {
		return lgd_casflag;
	}

	public void setLgd_casflag(String lgd_casflag) {
		this.lgd_casflag = lgd_casflag;
	}

	public String getLgd_hashdata() {
		return lgd_hashdata;
	}

	public void setLgd_hashdata(String lgd_hashdata) {
		this.lgd_hashdata = lgd_hashdata;
	}

	public String getLgd_mertkey() {
		return lgd_mertkey;
	}

	public void setLgd_mertkey(String lgd_mertkey) {
		this.lgd_mertkey = lgd_mertkey;
	}

	public String getLgd_timestap() {
		return lgd_timestap;
	}

	public void setLgd_timestap(String lgd_timestap) {
		this.lgd_timestap = lgd_timestap;
	}

	public String getLgd_paydate() {
		return lgd_paydate;
	}

	public void setLgd_paydate(String lgd_paydate) {
		this.lgd_paydate = lgd_paydate;
	}

	public String getLgd_accountnum() {
		return lgd_accountnum;
	}

	public void setLgd_accountnum(String lgd_accountnum) {
		this.lgd_accountnum = lgd_accountnum;
	}

	public String getLgd_casseqno() {
		return lgd_casseqno;
	}

	public void setLgd_casseqno(String lgd_casseqno) {
		this.lgd_casseqno = lgd_casseqno;
	}

	public String getLgd_castamount() {
		return lgd_castamount;
	}

	public void setLgd_castamount(String lgd_castamount) {
		this.lgd_castamount = lgd_castamount;
	}

	public String getLgd_cascamount() {
		return lgd_cascamount;
	}

	public void setLgd_cascamount(String lgd_cascamount) {
		this.lgd_cascamount = lgd_cascamount;
	}

	public String getLgd_payer() {
		return lgd_payer;
	}

	public void setLgd_payer(String lgd_payer) {
		this.lgd_payer = lgd_payer;
	}

	public String getLgd_buyer() {
		return lgd_buyer;
	}

	public void setLgd_buyer(String lgd_buyer) {
		this.lgd_buyer = lgd_buyer;
	}

	public String getLgd_buyerphone() {
		return lgd_buyerphone;
	}

	public void setLgd_buyerphone(String lgd_buyerphone) {
		this.lgd_buyerphone = lgd_buyerphone;
	}

	public String getResult() {
		return result;
	}

	public void setResult(String result) {
		this.result = result;
	}
}
