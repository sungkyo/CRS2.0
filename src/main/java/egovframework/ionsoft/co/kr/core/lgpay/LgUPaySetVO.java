package egovframework.ionsoft.co.kr.core.lgpay;

import java.io.Serializable;

/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : winners.com.core.lgpay
 * 파일명 : LgUPaySetVO.java
 * 작성날짜 : 2015. 7. 2.
 * 처리업무 : LGU+  결재 모듈 세팅 VO
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.    
 */
@SuppressWarnings("serial")
public class LgUPaySetVO implements Serializable{

	/**lg유플러스 결제서비스 선택(test:테스트, service:서비스)*/
	private String cst_platform;
	
	/**lg유플러스으로 부터 발급받으신 상점아이디를 입력하세요.*/
	private String cst_mid;
	
	/**테스트 아이디는 't'를 제외하고 입력하세요.상점아이디(자동생성)*/
	private String lgd_mid;
	
	/**주문번호(상점정의 유니크한 주문번호를 입력하세요)*/
	private String lgd_oid;
	
	/**결제금액("," 를 제외한 결제금액을 입력하세요)*/
	private long lgd_amount;
	
	/**상점mertkey(mertkey는 상점관리자 -> 계약정보 -> 상점정보관리에서 확인하실수 있습니다)*/
	private String lgd_mertkey;
	
	/**구매자명*/
	private String lgd_buyer;
	
	/**상품명*/
	private String lgd_productinfo;
	
	/**구매자 이메일*/
	private String lgd_buyeremail;
	
	/**타임스탬프*/
	private String lgd_timestamp;
	
	/**상점정의 결제창 스킨(red, purple, yellow)*/
	private String lgd_custom_skin;

	/**결제창 버젼정보*/
	private String lgd_window_ver;
	
	/**구매자 아이디*/
	private String lgd_buyerid;
	
	/**구매자ip*/
	private String lgd_buyerip;
	
	/**트랜잭션 처리방식**/
	private String lgd_custom_processtype;
	
	/**MD5 해쉬암호값*/
	private String lgd_hashdata;
	
	/**상계좌 NOTEURL*/
	private String lgd_casnoteurl;
	
	/**상점정의상점명*/
	private String custom_mertname;
	
	/**상점정의상점전화번호*/
	private String custom_mertphone;
	
	/**상점정의사업자번호*/
	private String custom_businessnum;
	
	/**상점정의대표자명*/
	private String custom_ceoname;
	
	/**상점정의로고*/
	private String custom_logo;
	
	private String lgd_respcode;
	
	private String lgd_respmsg;
	
	private String lgd_casflag;
	
	private String lgd_paytype;
	
	private String refer_url;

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

	public String getLgd_oid() {
		return lgd_oid;
	}

	public void setLgd_oid(String lgd_oid) {
		this.lgd_oid = lgd_oid;
	}

	public long getLgd_amount() {
		return lgd_amount;
	}

	public void setLgd_amount(long lgd_amount) {
		this.lgd_amount = lgd_amount;
	}

	public String getLgd_mertkey() {
		return lgd_mertkey;
	}

	public void setLgd_mertkey(String lgd_mertkey) {
		this.lgd_mertkey = lgd_mertkey;
	}

	public String getLgd_buyer() {
		return lgd_buyer;
	}

	public void setLgd_buyer(String lgd_buyer) {
		this.lgd_buyer = lgd_buyer;
	}

	public String getLgd_productinfo() {
		return lgd_productinfo;
	}

	public void setLgd_productinfo(String lgd_productinfo) {
		this.lgd_productinfo = lgd_productinfo;
	}

	public String getLgd_buyeremail() {
		return lgd_buyeremail;
	}

	public void setLgd_buyeremail(String lgd_buyeremail) {
		this.lgd_buyeremail = lgd_buyeremail;
	}

	public String getLgd_timestamp() {
		return lgd_timestamp;
	}

	public void setLgd_timestamp(String lgd_timestamp) {
		this.lgd_timestamp = lgd_timestamp;
	}

	public String getLgd_custom_skin() {
		return lgd_custom_skin;
	}

	public void setLgd_custom_skin(String lgd_custom_skin) {
		this.lgd_custom_skin = lgd_custom_skin;
	}

	public String getLgd_window_ver() {
		return lgd_window_ver;
	}

	public void setLgd_window_ver(String lgd_window_ver) {
		this.lgd_window_ver = lgd_window_ver;
	}

	public String getLgd_buyerid() {
		return lgd_buyerid;
	}

	public void setLgd_buyerid(String lgd_buyerid) {
		this.lgd_buyerid = lgd_buyerid;
	}

	public String getLgd_buyerip() {
		return lgd_buyerip;
	}

	public void setLgd_buyerip(String lgd_buyerip) {
		this.lgd_buyerip = lgd_buyerip;
	}

	public String getLgd_custom_processtype() {
		return lgd_custom_processtype;
	}

	public void setLgd_custom_processtype(String lgd_custom_processtype) {
		this.lgd_custom_processtype = lgd_custom_processtype;
	}

	public String getLgd_hashdata() {
		return lgd_hashdata;
	}

	public void setLgd_hashdata(String lgd_hashdata) {
		this.lgd_hashdata = lgd_hashdata;
	}

	public String getLgd_casnoteurl() {
		return lgd_casnoteurl;
	}

	public void setLgd_casnoteurl(String lgd_casnoteurl) {
		this.lgd_casnoteurl = lgd_casnoteurl;
	}

	public String getCustom_mertname() {
		return custom_mertname;
	}

	public void setCustom_mertname(String custom_mertname) {
		this.custom_mertname = custom_mertname;
	}

	public String getCustom_mertphone() {
		return custom_mertphone;
	}

	public void setCustom_mertphone(String custom_mertphone) {
		this.custom_mertphone = custom_mertphone;
	}

	public String getCustom_businessnum() {
		return custom_businessnum;
	}

	public void setCustom_businessnum(String custom_businessnum) {
		this.custom_businessnum = custom_businessnum;
	}

	public String getCustom_ceoname() {
		return custom_ceoname;
	}

	public void setCustom_ceoname(String custom_ceoname) {
		this.custom_ceoname = custom_ceoname;
	}

	public String getCustom_logo() {
		return custom_logo;
	}

	public void setCustom_logo(String custom_logo) {
		this.custom_logo = custom_logo;
	}

	public String getLgd_respcode() {
		return lgd_respcode;
	}

	public void setLgd_respcode(String lgd_respcode) {
		this.lgd_respcode = lgd_respcode;
	}

	public String getLgd_respmsg() {
		return lgd_respmsg;
	}

	public void setLgd_respmsg(String lgd_respmsg) {
		this.lgd_respmsg = lgd_respmsg;
	}

	public String getLgd_casflag() {
		return lgd_casflag;
	}

	public void setLgd_casflag(String lgd_casflag) {
		this.lgd_casflag = lgd_casflag;
	}

	public String getLgd_paytype() {
		return lgd_paytype;
	}

	public void setLgd_paytype(String lgd_paytype) {
		this.lgd_paytype = lgd_paytype;
	}

	public String getRefer_url() {
		return refer_url;
	}

	public void setRefer_url(String refer_url) {
		this.refer_url = refer_url;
	}
}
