package egovframework.ionsoft.co.kr.core.lgpay;

import java.security.MessageDigest;

import egovframework.ionsoft.co.kr.core.EgovDateUtil;
import egovframework.ionsoft.co.kr.core.EgovProperties;
import lgdacom.XPayClient.XPayClient;


/**
 * 프로젝트명 : FATCA & CRS
 * 패키지명 : winners.com.core.lgpay
 * 파일명 : LgUPayUtil.java
 * 작성날짜 : 2015. 7. 2.
 * 처리업무 :LG U+ 결재 모듈
 * 수정내용 :
 
 * Copyright (c) 1999-2020 winners-Soft. Inc All Rights Reserved.    
 */
public class LgUPayUtil {
	
	/**
	 * LG U+ 결재 정보 세팅
	 * @param vo
	 * @return
	 * @throws Exception
	 */
	public LgUPaySetVO setLgUSecure(LgUPaySetVO vo) throws Exception{
		
		LgUPaySetVO pay = new LgUPaySetVO();
		
		try{
			
			String cst_platform = EgovProperties.getPathProperty("lgu.cst.platform");						//LG유플러스 결제서비스 선택(test:테스트, service:서비스)
			String cst_mid = EgovProperties.getPathProperty("lgu.cst.mid");									//LG유플러스으로 부터 발급받으신 상점아이디를 입력하세요.
			String lgd_mid = EgovProperties.getPathProperty("lgu.lgd.mid");									//테스트 아이디는 't'를 제외하고 입력하세요.
			String lgd_mertkey = EgovProperties.getPathProperty("lgu.lgd.mertkey");							//상점MertKey(mertkey는 상점관리자 -> 계약정보 -> 상점정보관리에서 확인하실수 있습니다)
			
			String lgd_custom_skin      = "red";                                                					//상점정의 결제창 스킨(red, purple, yellow)
			String lgd_window_ver       = "2.5";                                                					//결제창 버젼정보
			
			
			String custom_mertname = EgovProperties.getPathProperty("lgu.custom.mertname");					//상점정의상점명
			String custom_mertphone = EgovProperties.getPathProperty("lgu.custom.mertphone");				//상점정의상점전화번호
			String custom_businessnum = EgovProperties.getPathProperty("lgu.custom.businessnum");			//상점정의사업자번호
			String custom_ceoname = EgovProperties.getPathProperty("lgu.custom.ceoname");					//상점정의대표자명
			String custom_logo = EgovProperties.getPathProperty("lgu.custom.logo");							//상점정의로고
			
			/**
		     * 가상계좌(무통장) 결제 연동을 하시는 경우 아래 LGD_CASNOTEURL 을 설정하여 주시기 바랍니다. 
		     */    
		    String lgd_casnoteurl = EgovProperties.getPathProperty("lgu.note.url") + "/cas_noteurl.jsp";
		    
			/**
		     *************************************************
		     * 2. md5 해쉬암호화 (수정하지 마세요) - begin
		     *
		     * md5 해쉬암호화는 거래 위변조를 막기위한 방법입니다.
		     *************************************************
		     *
		     * 해쉬 암호화 적용( lgd_mid + lgd_oid + lgd_amount + lgd_timestamp + lgd_mertkey )
		     * lgd_mid          : 상점아이디
		     * lgd_oid          : 주문번호
		     * lgd_amount       : 금액
		     * lgd_timestamp    : 타임스탬프
		     * lgd_mertkey      : 상점mertkey (mertkey는 상점관리자 -> 계약정보 -> 상점정보관리에서 확인하실수 있습니다)
		     *
		     * md5 해쉬데이터 암호화 검증을 위해
		     * lg유플러스에서 발급한 상점키(mertkey)를 환경설정 파일(lgdacom/conf/mall.conf)에 반드시 입력하여 주시기 바랍니다.
		     */
	    
			String lgd_timestap = new EgovDateUtil().getNowDate("yyyyMMddHHmmssSSS");
		    StringBuffer sb = new StringBuffer();
		    sb.append(lgd_mid);
		    sb.append(vo.getLgd_oid());
		    sb.append(vo.getLgd_amount());
		    sb.append(lgd_timestap);
		    sb.append(lgd_mertkey);
		    	    
		    
		    byte[] bNoti = sb.toString().getBytes();
		    MessageDigest md = MessageDigest.getInstance("MD5");
		    byte[] digest = md.digest(bNoti);

		    StringBuffer strBuf = new StringBuffer();
		    for (int i=0 ; i < digest.length ; i++) {
		        int c = digest[i] & 0xff;
		        if (c <= 15){
		            strBuf.append("0");
		        }
		        strBuf.append(Integer.toHexString(c));
		    }

		    String lgd_hashdata = strBuf.toString();
		    String lgd_custom_processtype = "TWOTR";
		    
		    /**
		     *************************************************
		     * 2. MD5 해쉬암호화 (수정하지 마세요) - END
		     *************************************************
		     */
		    
		    /**
		     * 3. VO값을 세팅 
		     * */
		    pay.setCst_platform(cst_platform);
		    pay.setCst_mid(cst_mid);
		    pay.setLgd_mid(lgd_mid);
		    pay.setLgd_oid(vo.getLgd_oid());
		    pay.setLgd_custom_skin(lgd_custom_skin);
		    pay.setLgd_window_ver(lgd_window_ver);
		    pay.setLgd_custom_processtype(lgd_custom_processtype);
		    pay.setLgd_timestamp(lgd_timestap);
		    pay.setLgd_hashdata(lgd_hashdata);
		    pay.setLgd_buyerip(vo.getLgd_buyerip());
		    pay.setLgd_buyerid(vo.getLgd_buyerid());
		    pay.setLgd_casnoteurl(lgd_casnoteurl);
		    pay.setCustom_mertname(custom_mertname);
		    pay.setCustom_logo(custom_logo);
		    pay.setCustom_mertphone(custom_mertphone);
		    pay.setCustom_ceoname(custom_ceoname);
		    pay.setCustom_businessnum(custom_businessnum);
		    /**
		     *************************************************
		     * 3. VO값 세팅 - END
		     *************************************************
		     */
		    
		}catch (Exception e){
			e.printStackTrace();
		}
		return pay;
	}
	
	/**
	 * 결재 처리 모듈
	 * @param vo
	 * @return
	 * @throws Exception
	 */
	public LgUPayResutVO lgUSecureresult(LgUPayResutVO vo) throws Exception{
		
		LgUPayResutVO pay = new LgUPayResutVO();
		
		try{
			String v_tx_msg = "";
			
			/**
			 * LG유플러스으로 부터 내려받은 LGD_PAYKEY(인증Key)를 가지고 최종 결제요청.(파라미터 전달시 POST를 사용하세요)
			 * */
			String cst_platform = EgovProperties.getPathProperty("lgu.cst.platform");					//LG유플러스 결제서비스 선택(test:테스트, service:서비스)
			String cst_mid = EgovProperties.getPathProperty("lgu.cst.mid");								//LG유플러스으로 부터 발급받으신 상점아이디를 입력하세요.
			String lgd_mid = EgovProperties.getPathProperty("lgu.lgd.mid");								//테스트 아이디는 't'를 제외하고 입력하세요.
			String lgd_pagykey = vo.getLgd_paykey();
			
			/**
			 *  ※ 중요
			 *  환경설정 파일의 경우 반드시 외부에서 접근이 가능한 경로에 두시면 안됩니다.
			 *  해당 환경파일이 외부에 노출이 되는 경우 해킹의 위험이 존재하므로 반드시 외부에서 접근이 불가능한 경로에 두시기 바랍니다. 
			 *  예) [Window 계열] C:\inetpub\wwwroot\lgdacom ==> 절대불가(웹 디렉토리)
			*/
			String configPath = EgovProperties.getPathProperty("lgu.key.path");//LG유플러스에서 제공한 환경파일("/conf/lgdacom.conf,/conf/mall.conf") 위치 지정.
			
			/**************************************************
			 * 1.최종결제 요청 - BEGIN
			 * (단, 최종 금액체크를 원하시는 경우 금액체크 부분 주석을 제거 하시면 됩니다.)
			 * */
			
			
			//해당 API를 사용하기 위해 WEB-INF/lib/XPayClient.jar 를 Classpath 로 등록하셔야 합니다.
			XPayClient xpay = new XPayClient();
			boolean isInitOK = xpay.Init(configPath, cst_platform);
			
			pay.setInitOk(isInitOK);
			
			if( !isInitOK ) {
//				pay.setIsInitMsg((String)EgovProperties.getPathProperty("lgu.isinit.ok.msg_1"));
				pay.setLgd_respmsg(EgovProperties.getPathProperty("lgu.isinit.ok.msg_1"));
				return pay;
			}else{
				try{
					/**
		   	   	     *************************************************
		   	   	     * 1.최종결제 요청(수정하지 마세요) - END
		   	   	     *************************************************
		   	   	     */
					
					xpay.Init_TX(lgd_mid);
			    	xpay.Set("LGD_TXNAME", "PaymentByKey");
			    	xpay.Set("LGD_PAYKEY", lgd_pagykey);
			    	
			    	//금액을 체크하시기 원하는 경우 아래 주석을 풀어서 이용하십시요.
			    	//String DB_AMOUNT = "DB나 세션에서 가져온 금액"; //반드시 위변조가 불가능한 곳(DB나 세션)에서 금액을 가져오십시요.
			    	xpay.Set("LGD_AMOUNTCHECKYN", "Y");
			    	xpay.Set("LGD_AMOUNT", vo.getLgd_amount());
				}catch(Exception e){
//					pay.setIsInitMsg((String)EgovProperties.getPathProperty("lgu.isinit.ok.msg_e"));
					pay.setLgd_respmsg(EgovProperties.getPathProperty("lgu.isinit.ok.msg_e"));
					e.getMessage();
					
					return pay;
				}
				
			}
			
	    	
			 /**
		     * 2. 최종결제 요청 결과처리
		     *
		     * 최종 결제요청 결과 리턴 파라미터는 연동메뉴얼을 참고하시기 바랍니다.
		     */
			if ( xpay.TX() ) {
				pay.setSzResCode(xpay.m_szResCode);
				pay.setSzResMsg(xpay.m_szResMsg);
				pay.setLgd_tid(xpay.Response("LGD_TID", 0));
				pay.setLgd_mid(xpay.Response("LGD_MID", 0));
				pay.setLgd_oid(xpay.Response("LGD_OID", 0));
				pay.setLgd_amount(xpay.Response("LGD_AMOUNT", 0));
				pay.setLgd_respcode(xpay.Response("LGD_RESPCODE", 0));
				pay.setLgd_respmsg(xpay.Response("LGD_RESPMSG", 0));
				pay.setLgd_cardnum(xpay.Response("LGD_CARDNUM", 0));
				pay.setLgd_paytype(xpay.Response("LGD_PAYTYPE", 0));
				pay.setLgd_cardinstallmonth(xpay.Response("LGD_CARDINSTALLMONTH", 0));
				pay.setLgd_financename(xpay.Response("LGD_FINANCENAME", 0));
				pay.setLgd_financecode(xpay.Response("LGD_FINANCECODE", 0));
				pay.setLgd_financeauthnum(xpay.Response("LGD_FINANCEAUTHNUM", 0));
				pay.setLgd_paydate(xpay.Response("LGD_TIMESTAMP", 0));
				for (int i = 0; i < xpay.ResponseNameCount(); i++)
				{
					System.out.println(xpay.ResponseName(i) + " = ");

					for (int j = 0; j < xpay.ResponseCount(); j++)
					{
						System.out.println("\t" + xpay.Response(xpay.ResponseName(i), j) + "<br>");
					}
				}
				
				
			}else{
				v_tx_msg = EgovProperties.getPathProperty("lgu.tx.msg");
				v_tx_msg += "TX 결제요청 Response_code = " + xpay.m_szResCode + "\n";
				v_tx_msg += "TX 결제요청 Response_code = " + xpay.m_szResMsg + "\n";
				pay.setLgd_respmsg(v_tx_msg);
			}
			
		}catch (Exception e){
			e.printStackTrace();
		}
		
		return pay;
	}
	
	/**
	 * 결제취소 요청
	 * @param vo
	 * @return
	 * @throws Exception
	 */
	public LgUPayResutVO lguCancel(LgUPayResutVO vo) throws Exception{
		LgUPayResutVO pay = new LgUPayResutVO();
		
		try{
			
			/**
		     * [결제취소 요청 페이지]
		     *
		     * LG유플러스으로 부터 내려받은 거래번호(LGD_TID)를 가지고 취소 요청을 합니다.(파라미터 전달시 POST를 사용하세요)
		     * (승인시 LG유플러스으로 부터 내려받은 PAYKEY와 혼동하지 마세요.)
		     */
			String cst_platform = EgovProperties.getPathProperty("lgu.cst.platform");					//LG유플러스 결제서비스 선택(test:테스트, service:서비스)
			String cst_mid = EgovProperties.getPathProperty("lgu.cst.mid");								//LG유플러스으로 부터 발급받으신 상점아이디를 입력하세요.
			String lgd_mid = EgovProperties.getPathProperty("lgu.lgd.mid");								//테스트 아이디는 't'를 제외하고 입력하세요.
			
			String LGD_TID = vo.getLgd_tid();                      												//LG유플러스으로 부터 내려받은 거래번호(LGD_TID)
			
			/**
			 * ※ 중요
			 * 환경설정 파일의 경우 반드시 외부에서 접근이 가능한 경로에 두시면 안됩니다.
			 * 해당 환경파일이 외부에 노출이 되는 경우 해킹의 위험이 존재하므로 반드시 외부에서 접근이 불가능한 경로에 두시기 바랍니다. 
			 * 예) [Window 계열] C:\inetpub\wwwroot\lgdacom ==> 절대불가(웹 디렉토리)
			*/
			String configPath = EgovProperties.getPathProperty("lgu.key.path");;  										//LG유플러스에서 제공한 환경파일("/conf/lgdacom.conf") 위치
			
			LGD_TID = ( LGD_TID == null )?"":LGD_TID; 
			
			XPayClient xpay = new XPayClient();
		    xpay.Init(configPath, cst_platform);
		    xpay.Init_TX(lgd_mid);
		    xpay.Set("LGD_TXNAME", "Cancel");
		    xpay.Set("LGD_TID", LGD_TID);
		    
		    /**
		     * 1. 결제취소 요청 결과처리
		     *
		     * 취소결과 리턴 파라미터는 연동메뉴얼을 참고하시기 바랍니다.
			 *
			 * [[[중요]]] 고객사에서 정상취소 처리해야할 응답코드
			 * 1. 신용카드 : 0000, AV11  
			 * 2. 계좌이체 : 0000, RF00, RF10, RF09, RF15, RF19, RF23, RF25 (환불진행중 응답건-> 환불결과코드.xls 참고)
			 * 3. 나머지 결제수단의 경우 0000(성공) 만 취소성공 처리
			 *
		     */
		    
		    if (xpay.TX()) {
		        //1)결제취소결과 화면처리(성공,실패 결과 처리를 하시기 바랍니다.)
		        System.out.println("결제 취소요청이 완료되었습니다.  <br>");
		        System.out.println( "TX Response_code = " + xpay.m_szResCode + "<br>");
		        System.out.println( "TX Response_msg = " + xpay.m_szResMsg + "<p>");
		    }else {
		        //2)API 요청 실패 화면처리
		    	System.out.println("결제 취소요청이 실패하였습니다.  <br>");
		    	System.out.println( "TX Response_code = " + xpay.m_szResCode + "<br>");
		    	System.out.println( "TX Response_msg = " + xpay.m_szResMsg + "<p>");
		    }
		    
		    pay.setSzResCode(xpay.m_szResCode);
			pay.setSzResMsg(xpay.m_szResMsg);
		    
		}catch (Exception e){
			e.printStackTrace();
		}
		return pay;
	}
	
	/**
	 * 무통장입금 결재 처리
	 * @param vo
	 * @return
	 * @throws Exception
	 */
	public LgUPayResutVO setbankAccount(LgUPayResutVO vo) throws Exception{
		try{
			
			String lgd_mid = vo.getLgd_mid();									//테스트 아이디는 't'를 제외하고 입력하세요.
			String lgd_mertkey = EgovProperties.getPathProperty("lgu.lgd.mertkey");							//상점MertKey(mertkey는 상점관리자 -> 계약정보 -> 상점정보관리에서 확인하실수 있습니다)
			String lgd_timestap = vo.getLgd_timestap();

			StringBuffer sb = new StringBuffer();

			sb.append(lgd_mid);
			sb.append(vo.getLgd_oid());
			sb.append(vo.getLgd_amount());
			sb.append(vo.getLgd_respcode());
			sb.append(lgd_timestap);
			sb.append(lgd_mertkey);



			byte[] bNoti = sb.toString().getBytes();

			MessageDigest md = MessageDigest.getInstance("MD5");

			byte[] digest = md.digest(bNoti);



			StringBuffer strBuf = new StringBuffer();
			for (int i=0 ; i < digest.length ; i++) {
			int c = digest[i] & 0xff;
			if (c <= 15){
			strBuf.append("0");
			}
			strBuf.append(Integer.toHexString(c));
			}

			String lgd_hashdata = strBuf.toString();  //상점검증 해쉬값  
			
//			StringBuffer sb = new StringBuffer();
//		    sb.append(lgd_mid);
//		    sb.append(vo.getLgd_oid());
//		    sb.append(vo.getLgd_amount());
//		    sb.append(lgd_timestap);
//		    sb.append(lgd_mertkey);
//
//		    byte[] bNoti = sb.toString().getBytes();
//		    MessageDigest md = MessageDigest.getInstance("MD5");
//		    byte[] digest = md.digest(bNoti);
//
//		    StringBuffer strBuf = new StringBuffer();
//		    for (int i=0 ; i < digest.length ; i++) {
//		        int c = digest[i] & 0xff;
//		        if (c <= 15){
//		            strBuf.append("0");
//		        }
//		        strBuf.append(Integer.toHexString(c));
//		    }
//
//		    String lgd_hashdata = strBuf.toString();
			
			 /**
		     * 상점 처리결과 리턴메세지
		     *
		     * OK  : 상점 처리결과 성공
		     * 그외 : 상점 처리결과 실패
		     *
		     * ※ 주의사항 : 성공시 'OK' 문자이외의 다른문자열이 포함되면 실패처리 되오니 주의하시기 바랍니다.
		     */
		    String resultMSG = "결제결과 상점 DB처리(LGD_CASNOTEURL) 결과값을 입력해 주시기 바랍니다.";  
		    if(lgd_hashdata.equals(vo.getLgd_hashdata())){
			    System.out.println("setbankAccount() lgd_hashdata == vo.getLgd_hashdata() !!!!!!!!!!!");

		    }else{
		    	resultMSG = "결제결과 상점 DB처리(LGD_CASNOTEURL) 해쉬값 검증이 실패하였습니다.";
		    	vo.setLgd_respcode("hasherror");

		    
			    System.out.println("setbankAccount() lgd_hashdata: "+ lgd_hashdata);
			    System.out.println("setbankAccount() vo.getLgd_hashdata(): "+ vo.getLgd_hashdata());

			    System.out.println("setbankAccount() resultMSG: "+ resultMSG);
		    }
		    
		    
		    vo.setLgd_respmsg(resultMSG);
		}catch (Exception e){
			e.printStackTrace();
		}
		
		return vo;
	}
}
