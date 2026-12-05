package egovframework.ionsoft.co.kr.report.service.impl;

import java.io.InputStream;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;

import javax.annotation.Resource;
import javax.servlet.http.HttpServletResponse;
import javax.xml.parsers.DocumentBuilder;
import javax.xml.parsers.DocumentBuilderFactory;
import javax.xml.xpath.XPath;
import javax.xml.xpath.XPathConstants;
import javax.xml.xpath.XPathFactory;

import org.apache.commons.lang3.time.DateFormatUtils;
import org.apache.log4j.Logger;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.web.servlet.ModelAndView;
import org.springframework.web.servlet.ModelAndViewDefiningException;
import org.w3c.dom.Document;
import org.w3c.dom.Node;
import org.w3c.dom.NodeList;

import egovframework.ionsoft.co.kr.cmm.EgovMessageSource;
import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.ConvertEngUtill;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.DateUtil;
import egovframework.ionsoft.co.kr.cmm.util.EncryptUtil;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.cmm.util.XMLUtils;
import egovframework.ionsoft.co.kr.report.service.MakeService;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.report.service.impl
 * 파일명 : MakeServiceImpl.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :보고서 제출 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Service
public class MakeServiceImpl implements MakeService {

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	/**자원연결*/
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
	
	@Autowired
	private MakeDao makeDao;
	
	private HashMap<String, ArrayList<DMap>> AccNoMap; 
	
	private String zipFileName;
	
	
	/**보고서 마감 여부 조회*/
	@Override
	public DMap selectRprtClsnYn(RMap rmap) throws Exception {
		DMap dmap = makeDao.selectRprtClsnYn(rmap);
		return dmap;
	}
	
	/**보고서 마감, 마감해제 수정 실행*/
	@Override
	public ResultCodeUtilVO updateRprtClsnYnData(RMap rmap) throws Exception {
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");		
		
		makeDao.updateRprtClsnYnData(rmap);
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.update"));
		return resultVo;
	}

	/**보고서 제출 데이타 조회*/
	@Override
	public ArrayList<DMap> selectMakeList(RMap rmap) throws Exception {
		
		ArrayList<DMap> list = makeDao.selectMakeList(rmap);
		return list;
	}	
	
	
	/**Fatca xml 파일 생성*/
	public ResultCodeUtilVO makeReportFatcaXml(DMap repMap, RMap rmap, HttpServletResponse response) throws Exception {
		System.out.println("###TEST makeReportFatcaXml in !!");
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");
		
		//System.out.println("rmap ========= "+rmap);
		String trty_dscd = rmap.getDate("trty_dscd")==null?"": rmap.getDate("trty_dscd")+"";
		String filename = "";
		
		DocumentBuilderFactory dbf = DocumentBuilderFactory.newInstance();
		dbf.setNamespaceAware(true);
		DocumentBuilder builder = null;
		InputStream is = null;
		Document document = null;
		
		String xml = null;
		//DMap repMap= makeDao.selectMsgNo(rmap);
		
		String messageRefId = repMap.getString("msg_no");
		String amn_msg_no = "";//AMN_DCM_NO
		String amn_dcm_no = "";
		messageRefId=messageRefId.replaceAll("_", "-");
		
		String docRefId0 = messageRefId + "-FIDoc001";
		DMap commonVO = null;
		DMap accNoVO = null;
		try {
			System.out.println("###TEST makeReportFatcaXml in step01 !! " + "messageRefId : " +messageRefId + " docRefId0 : " + docRefId0);
			builder = dbf.newDocumentBuilder();
			is = this.getClass().getResourceAsStream("/dmation/report/fatca.xml");
			document = builder.parse(is);
			
			Node node0 = null;
			node0 = XMLUtils.getNode(document, "/*[local-name()='FATCA_OECD']/*[local-name()='MessageSpec']/*[local-name()='MessageRefId']");
			node0.setTextContent(messageRefId);
			
			amn_msg_no = repMap.getString("amn_msg_no")==null?"":repMap.getString("amn_msg_no")+"";
			amn_dcm_no = repMap.getString("amn_dcm_no")==null?"":repMap.getString("amn_dcm_no")+"";
			amn_msg_no=amn_msg_no.replaceAll("_", "-");
			amn_dcm_no=amn_dcm_no.replaceAll("_", "-");
			if("02".equals(trty_dscd)) {
				node0 = XMLUtils.getNode(document, "/*[local-name()='FATCA_OECD']/*[local-name()='MessageSpec']/*[local-name()='CorrMessageRefId']");
				node0.setTextContent(amn_msg_no);//AMN_DCM_NO
			}
			System.out.println("###TEST makeReportFatcaXml in step02");
			node0 = XMLUtils.getNode(document, "/*[local-name()='FATCA_OECD']/*[local-name()='MessageSpec']/*[local-name()='ReportingPeriod']");
			node0.setTextContent(repMap.getString("rmnd_bs_dt"));
			System.out.println("###TEST makeReportFatcaXml in step03");
			node0 = XMLUtils.getNode(document, "/*[local-name()='FATCA_OECD']/*[local-name()='MessageSpec']/*[local-name()='Contact']");
			node0.setTextContent(repMap.getString("prch_tlnm"));
			System.out.println("###TEST makeReportFatcaXml in step04");
			node0 = XMLUtils.getNode(document, "/*[local-name()='FATCA_OECD']/*[local-name()='MessageSpec']/*[local-name()='Timestamp']");
			node0.setTextContent(DateFormatUtils.format(System.currentTimeMillis(), "yyyy-MM-dd'T'HH:mm:ss"));
			
//			// ReportingFI > ResCountryCode
//			node0 = XMLUtils.getNode(document, "/*[local-name()='FATCA_OECD']/*[local-name()='FATCA']/*[local-name()='ReportingFI']/*[local-name()='ResCountryCode']");
//			node0.setTextContent(repMap.getString("cntry_cd"));
			
			// ReportingFI > TIN
			node0 = XMLUtils.getNode(document, "/*[local-name()='FATCA_OECD']/*[local-name()='FATCA']/*[local-name()='ReportingFI']/*[local-name()='TIN']");
			node0.setTextContent(repMap.getString("irs_giin_cd"));
			System.out.println("###TEST makeReportFatcaXml in step05");
			// ReportingFI > Name
			node0 = XMLUtils.getNode(document, "/*[local-name()='FATCA_OECD']/*[local-name()='FATCA']/*[local-name()='ReportingFI']/*[local-name()='Name']");
			node0.setTextContent(repMap.getString("brdp_eng_nm"));
			System.out.println("###TEST makeReportFatcaXml in step06");
			// ReportingFI > Address > AddressFree
			node0 = XMLUtils.getNode(document, "/*[local-name()='FATCA_OECD']/*[local-name()='FATCA']/*[local-name()='ReportingFI']/*[local-name()='Address']/*[local-name()='AddressFree']");
			node0.setTextContent(repMap.getString("brdp_eng_adr"));
			System.out.println("###TEST makeReportFatcaXml in step07");
			// ReportingFI > DocSpec > DocRefId
			node0 = XMLUtils.getNode(document, "/*[local-name()='FATCA_OECD']/*[local-name()='FATCA']/*[local-name()='ReportingFI']/*[local-name()='DocSpec']/*[local-name()='DocRefId']");
			node0.setTextContent(docRefId0);
			if("02".equals(trty_dscd)) {
				System.out.println("amn_msg_no="+amn_msg_no+"\n amn_dcm_no="+amn_dcm_no);
				node0 = XMLUtils.getNode(document, "/*[local-name()='FATCA_OECD']/*[local-name()='FATCA']/*[local-name()='ReportingFI']/*[local-name()='DocSpec']/*[local-name()='CorrMessageRefId']");
				node0.setTextContent(amn_msg_no);//AMN_DCM_NO
				node0 = XMLUtils.getNode(document, "/*[local-name()='FATCA_OECD']/*[local-name()='FATCA']/*[local-name()='ReportingFI']/*[local-name()='DocSpec']/*[local-name()='CorrDocRefId']");
				node0.setTextContent(amn_dcm_no);
			}
			System.out.println("###TEST makeReportFatcaXml in step08");
			XPath xpath = XPathFactory.newInstance().newXPath();
			String expression = "/*[local-name()='FATCA_OECD']/*[local-name()='FATCA']/*[local-name()='ReportingGroup']";
			NodeList nodeList = (NodeList) xpath.compile(expression).evaluate(document, XPathConstants.NODESET);
			Node reportingGroupNode = nodeList.item(0);
			System.out.println("###TEST makeReportFatcaXml in step09");
			
			Iterator<String> keys = AccNoMap.keySet().iterator();
			String k = "";
			Object v = null;
			
			String docRefId1 =  "";
			
			Node orgNode = null;
			System.out.println("###TEST makeReportFatcaXml in step10");
			//실질적 지배자
			Node nOwner 	=  null;
			Node nOwnerNew = null;
			
			Node n1 = null;
			Node n2 = null;
			int ii = 0;
			if(keys != null){
				while(keys.hasNext()){
					System.out.println("###TEST makeReportFatcaXml in step11 ii="+ii);
					k = keys.next();
					v = AccNoMap.get(k);
					
					
					if(AccNoMap.get(k).size() > 0){
						System.out.println("###TEST makeReportFatcaXml in step12");
						
						accNoVO = AccNoMap.get(k).get(0);
						
						if("1".equals(accNoVO.getString("cust_knd")) || "3".equals(accNoVO.getString("cust_knd"))){	
							System.out.println("###TEST1");
							System.out.println("###TEST1");
							System.out.println("###TEST1");
							orgNode = XMLUtils.getFatcaElement("AccountReportIndividual");
						}else{
							System.out.println("###TEST2");
							System.out.println("###TEST2");
							System.out.println("###TEST2");
							orgNode = XMLUtils.getFatcaElement("AccountReportOrganisation");
						}
						
						docRefId1 = docRefId0 + "-" + accNoVO.getString("act_idno");
						String amnDocRefId1 = docRefId0 + "-" + accNoVO.getString("amn_act_idno");
						amnDocRefId1=amnDocRefId1.replaceAll("_", "-");
						XMLUtils.getNode(orgNode, "*[local-name()='DocSpec']/*[local-name()='DocRefId']").setTextContent(docRefId1);

						XMLUtils.getNode(orgNode, "*[local-name()='AccountNumber']").setTextContent(accNoVO.getString("acc_no"));

						if("02".equals(trty_dscd)) { // 정정보고
							XMLUtils.getNode(orgNode, "*[local-name()='DocSpec']/*[local-name()='CorrMessageRefId']").setTextContent(amn_msg_no); 
							XMLUtils.getNode(orgNode, "*[local-name()='DocSpec']/*[local-name()='CorrDocRefId']").setTextContent(amnDocRefId1); 
						}
						System.out.println("###TEST makeReportFatcaXml in step13");
						/**
						 * 계좌상태 0:정상, 나머지는 해지
						 * */
						if("0".equals(accNoVO.getString("acc_stat"))){
							XMLUtils.getNode(orgNode, "*[local-name()='AccountClosed']").setTextContent("false");
						}else{
							XMLUtils.getNode(orgNode, "*[local-name()='AccountClosed']").setTextContent("true");
						}
						String osa_adr = "";
						osa_adr = EncryptUtil.decryptHmc(accNoVO.getString("osa_adr"));
						if(osa_adr.matches(".*[ㄱ-ㅎㅏ-ㅣ가-힝]+.*") ){
							osa_adr = ConvertEngUtill.toEng(osa_adr);
						}
						osa_adr = ConvertEngUtill.toSort(osa_adr);
						
						if("1".equals(accNoVO.getString("cust_knd")) || "3".equals(accNoVO.getString("cust_knd"))){	
							/*============================================개인 시작============================================*/
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Individual']/*[local-name()='ResCountryCode']").setTextContent(accNoVO.getString("cntry_cd"));
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Individual']/*[local-name()='TIN']").getAttributes().getNamedItem("issuedBy").setNodeValue(accNoVO.getString("cntry_cd"));
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Individual']/*[local-name()='TIN']").setTextContent(accNoVO.getString("tin_no"));
							if("".equals(accNoVO.getString("cust_fs_nm"))){
								XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Individual']/*[local-name()='Name']/*[local-name()='FirstName']").setTextContent("NFN");
							}else{
								System.out.println("###TEST makeReportFatcaXml in step13-1 accNoVO = " + accNoVO.toString());
								System.out.println("###TEST makeReportFatcaXml in step13-1 cust_fs_nm = " + accNoVO.getString("cust_fs_nm"));
								XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Individual']/*[local-name()='Name']/*[local-name()='FirstName']").setTextContent(ConvertEngUtill.toEng(accNoVO.getString("cust_fs_nm")));
							}
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Individual']/*[local-name()='Name']/*[local-name()='LastName']").setTextContent(ConvertEngUtill.toEng(accNoVO.getString("cust_ls_nm")));
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Individual']/*[local-name()='Address']/*[local-name()='CountryCode']").setTextContent(accNoVO.getString("osa_adr_cntry_cd"));

							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Individual']/*[local-name()='Address']/*[local-name()='AddressFree']").setTextContent(osa_adr);
							
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Individual']/*[local-name()='BirthInfo']/*[local-name()='BirthDate']").setTextContent(accNoVO.getString("birth_dt").substring(0,4)+"-"+accNoVO.getString("birth_dt").substring(4,6)+"-"+accNoVO.getString("birth_dt").substring(6,8));
							/*============================================개인 끝============================================*/
							System.out.println("###TEST makeReportFatcaXml in step13-99-1");
						}else{
							System.out.println("###TEST makeReportFatcaXml in step13-99-2");
							/*============================================법인 시작============================================*/	
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Organisation']/*[local-name()='ResCountryCode']").setTextContent(accNoVO.getString("cntry_cd"));
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Organisation']/*[local-name()='TIN']").getAttributes().getNamedItem("issuedBy").setNodeValue(accNoVO.getString("cntry_cd"));
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Organisation']/*[local-name()='TIN']").setTextContent(accNoVO.getString("tin_no"));
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Organisation']/*[local-name()='Name']").setTextContent(ConvertEngUtill.toEng(accNoVO.getString("cust_eng_nm")));
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Organisation']/*[local-name()='Address']/*[local-name()='CountryCode']").setTextContent(accNoVO.getString("osa_adr_cntry_cd"));
							
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Organisation']/*[local-name()='Address']/*[local-name()='AddressFree']").setTextContent(osa_adr);
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='AcctHolderType']").setTextContent(accNoVO.getString("crp_dscd"));	//AccHolderType => AcctHolderType.
							/*============================================법인 끝============================================*/	
						}
						System.out.println("###TEST makeReportFatcaXml in step14");
						for (int i=0, j = AccNoMap.get(k).size(); i < j; i++) {
							commonVO = AccNoMap.get(k).get(i);
							if("Y".equals(commonVO.getString("tcntry_yn"))){
								nOwner 	= XMLUtils.getNode(orgNode, "*[local-name()='SubstantialOwner']");
								nOwnerNew = nOwner.cloneNode(true);
								orgNode.appendChild(nOwnerNew);
								String osa_adr2 = 	EncryptUtil.decryptHmc(commonVO.getString("o_base_addr")) + " " + EncryptUtil.decryptHmc(commonVO.getString("o_dtl_addr"));
								if(osa_adr2.matches(".*[ㄱ-ㅎㅏ-ㅣ가-힝]+.*") ){
									osa_adr2 = ConvertEngUtill.toEng(osa_adr2);
								}
								osa_adr2 = ConvertEngUtill.toSort(osa_adr2);
								
								if("1".equals(commonVO.getString("o_cust_knd")) || "3".equals(commonVO.getString("o_cust_knd"))){
									System.out.println("###TEST makeReportFatcaXml in step13-99-3");
									XMLUtils.getNode(nOwnerNew, "*[local-name()='Individual']/*[local-name()='ResCountryCode']").setTextContent(commonVO.getString("o_tax_cntry_cd"));	
									XMLUtils.getNode(nOwnerNew, "*[local-name()='Individual']/*[local-name()='TIN']").getAttributes().getNamedItem("issuedBy").setNodeValue(commonVO.getString("o_tax_cntry_cd"));
									XMLUtils.getNode(nOwnerNew, "*[local-name()='Individual']/*[local-name()='TIN']").setTextContent(commonVO.getString("o_tin_no"));
									XMLUtils.getNode(nOwnerNew, "*[local-name()='Individual']/*[local-name()='Name']/*[local-name()='FirstName']").setTextContent(ConvertEngUtill.toEng(commonVO.getString("o_cust_fs_nm")));
									XMLUtils.getNode(nOwnerNew, "*[local-name()='Individual']/*[local-name()='Name']/*[local-name()='LastName']").setTextContent(ConvertEngUtill.toEng(commonVO.getString("o_cust_ls_nm")));											
									XMLUtils.getNode(nOwnerNew, "*[local-name()='Individual']/*[local-name()='Address']/*[local-name()='CountryCode']").setTextContent(commonVO.getString("o_cntry_cd"));
									XMLUtils.getNode(nOwnerNew, "*[local-name()='Individual']/*[local-name()='Address']/*[local-name()='AddressFree']").setTextContent(osa_adr2);
									if("".equals(commonVO.getString("o_birth_dt"))){
										XMLUtils.getNode(nOwnerNew, "*[local-name()='Individual']/*[local-name()='BirthInfo']/*[local-name()='BirthDate']").setTextContent("");
									}else{
										XMLUtils.getNode(nOwnerNew, "*[local-name()='Individual']/*[local-name()='BirthInfo']/*[local-name()='BirthDate']").setTextContent(commonVO.getString("o_birth_dt").substring(0,4)+"-"+commonVO.getString("o_birth_dt").substring(4,6)+"-"+commonVO.getString("o_birth_dt").substring(6,8));
									}
									
									//법인 실질적 지배자 노드 삭제
									XMLUtils.getNode(nOwnerNew, "*[local-name()='Organisation']").getParentNode().removeChild(XMLUtils.getNode(nOwnerNew, "*[local-name()='Organisation']"));
									
								}else{
									System.out.println("###TEST makeReportFatcaXml in step13-99-4");
									XMLUtils.getNode(nOwnerNew, "*[local-name()='Organisation']/*[local-name()='ResCountryCode']").setTextContent(commonVO.getString("o_tax_cntry_cd"));											
									XMLUtils.getNode(nOwnerNew, "*[local-name()='Organisation']/*[local-name()='TIN']").getAttributes().getNamedItem("issuedBy").setNodeValue(commonVO.getString("o_tax_cntry_cd"));
									XMLUtils.getNode(nOwnerNew, "*[local-name()='Organisation']/*[local-name()='TIN']").setTextContent(commonVO.getString("o_tin_no"));
									XMLUtils.getNode(nOwnerNew, "*[local-name()='Organisation']/*[local-name()='Name']").setTextContent(ConvertEngUtill.toEng(commonVO.getString("o_cust_eng_nm")));											
									XMLUtils.getNode(nOwnerNew, "*[local-name()='Organisation']/*[local-name()='Address']/*[local-name()='CountryCode']").setTextContent(commonVO.getString("o_cntry_cd"));
									XMLUtils.getNode(nOwnerNew, "*[local-name()='Organisation']/*[local-name()='Address']/*[local-name()='AddressFree']").setTextContent(osa_adr2);
									
									//개인 실질적 지배자 노드 삭제
									XMLUtils.getNode(nOwnerNew, "*[local-name()='Individual']").getParentNode().removeChild(XMLUtils.getNode(nOwnerNew, "*[local-name()='Individual']"));
								}
								
								if(i == (j - 1)){
									//마지막 실행 후 첫번째 노드 삭제
									nOwner.getParentNode().removeChild(nOwner);	
								}	
							}
						}
						
						System.out.println("###TEST makeReportFatcaXml in step15");
						XMLUtils.getNode(orgNode, "*[local-name()='AccountBalance']").getAttributes().getNamedItem("currCode").setNodeValue(accNoVO.getString("crcd"));
						XMLUtils.getNode(orgNode, "*[local-name()='AccountBalance']").setTextContent(accNoVO.getString("act_evl_frcr_rmnd"));
						System.out.println("###TEST makeReportFatcaXml in step13-99-5");
						n1 = XMLUtils.getNode(orgNode, "*[local-name()='AccountBalance']");													
						Node Balance = n1.cloneNode(true);
						orgNode.appendChild(Balance);													
						n1.getParentNode().removeChild(n1);
						
						//지급 유형 (FATCA501:배당 FATCA502:이자 FATCA503:총거래가액/상환액 FATCA504:기타 )
						n2 = XMLUtils.getNode(orgNode, "*[local-name()='Payment']");
						
						
						//FATCA501:배당
						//if(accNoVO.getInt("dvd_ern_frcr_amt") > 0 ){
							Node n501 = n2.cloneNode(true);
							orgNode.appendChild(n501);
							XMLUtils.getNode(n501, "*[local-name()='Type']").setTextContent("FATCA501");
							XMLUtils.getNode(n501, "*[local-name()='PaymentAmnt']").getAttributes().getNamedItem("currCode").setNodeValue(accNoVO.getString("crcd"));
							XMLUtils.getNode(n501, "*[local-name()='PaymentAmnt']").setTextContent(accNoVO.getString("dvd_ern_frcr_amt"));
						//}
						
							//FATCA502:이자
							//if(accNoVO.getInt("int_ern_frcr_amt") > 0 ){
							Node n502 = n2.cloneNode(true);
							orgNode.appendChild(n502);
							XMLUtils.getNode(n502, "*[local-name()='Type']").setTextContent("FATCA502");
							XMLUtils.getNode(n502, "*[local-name()='PaymentAmnt']").getAttributes().getNamedItem("currCode").setNodeValue(accNoVO.getString("crcd"));
							XMLUtils.getNode(n502, "*[local-name()='PaymentAmnt']").setTextContent(accNoVO.getString("int_ern_frcr_amt"));
						//}
							//FATCA503:총거래가액/상환액
							//if(accNoVO.getInt("asst_sln_rdp_frcr_amt") > 0 ){
							Node n503 = n2.cloneNode(true);
							orgNode.appendChild(n503);
							XMLUtils.getNode(n503, "*[local-name()='Type']").setTextContent("FATCA503");
							XMLUtils.getNode(n503, "*[local-name()='PaymentAmnt']").getAttributes().getNamedItem("currCode").setNodeValue(accNoVO.getString("crcd"));
							XMLUtils.getNode(n503, "*[local-name()='PaymentAmnt']").setTextContent(accNoVO.getString("asst_sln_rdp_frcr_amt"));
						//}
						//FATCA504:기타
						//if(accNoVO.getInt("etc_ern_frcr_amt") > 0 ){
							Node n504 = n2.cloneNode(true);
							orgNode.appendChild(n504);
							XMLUtils.getNode(n504, "*[local-name()='Type']").setTextContent("FATCA504");
							XMLUtils.getNode(n504, "*[local-name()='PaymentAmnt']").getAttributes().getNamedItem("currCode").setNodeValue(accNoVO.getString("crcd"));
							XMLUtils.getNode(n504, "*[local-name()='PaymentAmnt']").setTextContent(accNoVO.getString("etc_ern_frcr_amt"));
						//}
						n2.getParentNode().removeChild(n2);
						reportingGroupNode.appendChild(document.importNode(orgNode, true));
						System.out.println("###TEST makeReportFatcaXml in step13-99-6");
					}
				}
			}
			System.out.println("###TEST makeReportFatcaXml in step13-99-7");
			System.out.println("###TEST makeReportFatcaXml in step16 document = " + document);
			XMLUtils.removeAllComments(document);	
			xml = XMLUtils.printXML(document);
			xml = XMLUtils.formatXML(xml);
			
		}catch (Exception e) {
			e.printStackTrace();
			//System.out.println(e.getMessage()); 
			ModelAndView modelAndView = new ModelAndView("redirect:/utl/web/filenotfound.do");			
			throw new ModelAndViewDefiningException(modelAndView);
		}
		System.out.println("###TEST makeReportFatcaXml in step17");
		filename = String.format("fatca_%s.xml", rmap.getString("rpt_Ym"));
		System.out.println("###TEST makeReportFatcaXml in step18");
		XMLUtils.downloadXML(filename, xml, response);
		resultVo.setResultCode("true");
		System.out.println("###TEST makeReportFatcaXml in step19");
		
		return resultVo;
	}
	

	/**Crs xml 파일 생성*/
	public ResultCodeUtilVO makeReportCrsXml(DMap repMap, RMap rmap, HttpServletResponse response) throws Exception {
		System.out.println("###TEST makeReportCrsXml in !! ");
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");
		
		//System.out.println("rmap ========= "+rmap);
		
		String filename = "";
		String trty_dscd = rmap.getDate("trty_dscd")==null?"": rmap.getDate("trty_dscd")+"";
		
		DocumentBuilderFactory dbf = DocumentBuilderFactory.newInstance();
		dbf.setNamespaceAware(true);
		DocumentBuilder builder = null;
		InputStream is = null;
		Document document = null;
		
		String xml = null;
		//DMap repMap= makeDao.selectMsgNo(rmap);
		
		String messageRefId = repMap.getString("msg_no");
		messageRefId=messageRefId.replaceAll("_", "-");
		String docRefId0 = messageRefId + "-FIDoc001";
		DMap commonVO = null;
		DMap accNoVO = null;
		try {
			System.out.println("###TEST03");
			System.out.println("###TEST03");
			System.out.println("###TEST03");
			builder = dbf.newDocumentBuilder();
			is = this.getClass().getResourceAsStream("/dmation/report/crs.xml");
			document = builder.parse(is);
			
			Node node0 = null;
			System.out.println("###TEST04.1");
			System.out.println("###TEST04.1");
			System.out.println("###TEST04.1");			
			//2017-06-04 수정
			node0 = XMLUtils.getNode(document, "/*[local-name()='CRS_OECD']/*[local-name()='MessageSpec']/*[local-name()='ReceivingCountry']");
			node0.setTextContent(repMap.getString("cntry_cd"));
			//2017-06-04 종료
			
			node0 = XMLUtils.getNode(document, "/*[local-name()='CRS_OECD']/*[local-name()='MessageSpec']/*[local-name()='MessageRefId']");
			node0.setTextContent(messageRefId);

			String amn_msg_no = repMap.getString("amn_msg_no")==null?"":repMap.getString("amn_msg_no")+"";
			String amn_dcm_no = repMap.getString("amn_dcm_no")==null?"":repMap.getString("amn_dcm_no")+"";
			amn_msg_no=amn_msg_no.replaceAll("_", "-");
			amn_dcm_no=amn_dcm_no.replaceAll("_", "-");
			if("02".equals(trty_dscd)) {
				node0 = XMLUtils.getNode(document, "/*[local-name()='CRS_OECD']/*[local-name()='MessageSpec']/*[local-name()='CorrMessageRefId']");
				node0.setTextContent(amn_msg_no);//AMN_DCM_NO
			}
			node0 = XMLUtils.getNode(document, "/*[local-name()='CRS_OECD']/*[local-name()='MessageSpec']/*[local-name()='ReportingPeriod']");
			node0.setTextContent(repMap.getString("rmnd_bs_dt"));
			
			node0 = XMLUtils.getNode(document, "/*[local-name()='CRS_OECD']/*[local-name()='MessageSpec']/*[local-name()='Timestamp']");
			node0.setTextContent(DateFormatUtils.format(System.currentTimeMillis(), "yyyy-MM-dd'T'HH:mm:ss"));
			
			// ReportingFI > ResCountryCode
//			node0 = XMLUtils.getNode(document, "/*[local-name()='CRS_OECD']/*[local-name()='CrsBody']/*[local-name()='ReportingFI']/*[local-name()='ResCountryCode']");
//			node0.setTextContent(repMap.getString("cntry_cd"));
			
			// ReportingFI > IN
			node0 = XMLUtils.getNode(document, "/*[local-name()='CRS_OECD']/*[local-name()='CrsBody']/*[local-name()='ReportingFI']/*[local-name()='IN']");
			node0.setTextContent(repMap.getString("irs_giin_cd"));
			
			// ReportingFI > Name
			node0 = XMLUtils.getNode(document, "/*[local-name()='CRS_OECD']/*[local-name()='CrsBody']/*[local-name()='ReportingFI']/*[local-name()='Name']");
			node0.setTextContent(repMap.getString("brdp_eng_nm"));

			// ReportingFI > Address > AddressFree
			node0 = XMLUtils.getNode(document, "/*[local-name()='CRS_OECD']/*[local-name()='CrsBody']/*[local-name()='ReportingFI']/*[local-name()='Address']/*[local-name()='AddressFree']");
			node0.setTextContent(repMap.getString("brdp_eng_adr"));

			
			// ReportingFI > DocSpec > DocRefId
			node0 = XMLUtils.getNode(document, "/*[local-name()='CRS_OECD']/*[local-name()='CrsBody']/*[local-name()='ReportingFI']/*[local-name()='DocSpec']/*[local-name()='DocRefId']");
			node0.setTextContent(docRefId0);	
			if("02".equals(trty_dscd)) {
				System.out.println("amn_msg_no="+amn_msg_no+"\n amn_dcm_no="+amn_dcm_no);
				node0 = XMLUtils.getNode(document, "/*[local-name()='CRS_OECD']/*[local-name()='CrsBody']/*[local-name()='ReportingFI']/*[local-name()='DocSpec']/*[local-name()='CorrMessageRefId']");
				node0.setTextContent(amn_msg_no);//AMN_DCM_NO
				node0 = XMLUtils.getNode(document, "/*[local-name()='CRS_OECD']/*[local-name()='CrsBody']/*[local-name()='ReportingFI']/*[local-name()='DocSpec']/*[local-name()='CorrDocRefId']");
				node0.setTextContent(amn_dcm_no);
			}
			
			XPath xpath = XPathFactory.newInstance().newXPath();
			String expression = "/*[local-name()='CRS_OECD']/*[local-name()='CrsBody']/*[local-name()='ReportingGroup']";
			NodeList nodeList = (NodeList) xpath.compile(expression).evaluate(document, XPathConstants.NODESET);
			Node reportingGroupNode = nodeList.item(0);
			System.out.println("###TEST04");
			System.out.println("###TEST04");
			System.out.println("###TEST04");
			Iterator<String> keys = AccNoMap.keySet().iterator();
			String k = "";
			Object v = null;
			
			String docRefId1 =  "";
			
			Node orgNode = null;
			
			//실질적 지배자
			Node nOwner 	=  null;
			Node nOwnerNew = null;
			
			Node n1 = null;
			Node n2 = null;
			if(keys != null){
				while(keys.hasNext()){
					k = keys.next();
					v = AccNoMap.get(k);
					
					
					if(AccNoMap.get(k).size() > 0){
						
						accNoVO = AccNoMap.get(k).get(0);
						
						if("1".equals(accNoVO.getString("cust_knd")) || "3".equals(accNoVO.getString("cust_knd"))){	
							System.out.println("###TEST06");
							System.out.println("###TEST06");
							System.out.println("###TEST06");
							orgNode = XMLUtils.getCrsElement("AccountReportIndividual");
						}else{
							System.out.println("###TEST07");
							System.out.println("###TEST07");
							System.out.println("###TEST07");							
							orgNode = XMLUtils.getCrsElement("AccountReportOrganisation");
						}
						
						docRefId1 = docRefId0 + "-" + accNoVO.getString("act_idno");
						String amnDocRefId1 = docRefId0 + "-" + accNoVO.getString("amn_act_idno");
						
						XMLUtils.getNode(orgNode, "*[local-name()='DocSpec']/*[local-name()='DocRefId']").setTextContent(docRefId1);

						if("02".equals(trty_dscd)) { // 정정보고
							XMLUtils.getNode(orgNode, "*[local-name()='DocSpec']/*[local-name()='CorrMessageRefId']").setTextContent(amn_msg_no); 
							XMLUtils.getNode(orgNode, "*[local-name()='DocSpec']/*[local-name()='CorrDocRefId']").setTextContent(amnDocRefId1); 
						}
						XMLUtils.getNode(orgNode, "*[local-name()='AccountNumber']").setTextContent(accNoVO.getString("acc_no"));
						
						XMLUtils.getNode(orgNode, "*[local-name()='AccountNumber']").getAttributes().getNamedItem("ClosedAccount").setNodeValue(accNoVO.getString("acc_stat"));
						XMLUtils.getNode(orgNode, "*[local-name()='AccountNumber']").getAttributes().getNamedItem("DormantAccount").setNodeValue("0");
						String 
						osa_adr = EncryptUtil.decryptHmc(accNoVO.getString("osa_adr"));
						osa_adr = ConvertEngUtill.toSort(osa_adr);
						
						
						
						if("1".equals(accNoVO.getString("cust_knd")) || "3".equals(accNoVO.getString("cust_knd"))){	
							/*============================================개인 시작============================================*/
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Individual']/*[local-name()='ResCountryCode']").setTextContent(accNoVO.getString("cntry_cd"));
							if(!"".equals(accNoVO.getString("tin_no"))){
								//2017-06-04 추가
								XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Individual']/*[local-name()='TIN']").getAttributes().getNamedItem("issuedBy").setNodeValue(accNoVO.getString("cntry_cd"));
								//2017-06-04 종료
								XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Individual']/*[local-name()='TIN']").setTextContent(accNoVO.getString("tin_no"));	
							}else{
								//2017-06-04 추가
								XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Individual']").removeChild(XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Individual']/*[local-name()='TIN']"));
							}
							//2017-06-04 추가
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Individual']/*[local-name()='Name']").getAttributes().getNamedItem("nameType").setNodeValue("OECD202"); //개인
							//2017-06-04 종료
							if("".equals(accNoVO.getString("cust_fs_nm"))){
								XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Individual']/*[local-name()='Name']/*[local-name()='FirstName']").setTextContent("NFN");
							}else{
								XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Individual']/*[local-name()='Name']/*[local-name()='FirstName']").setTextContent(ConvertEngUtill.toEng(accNoVO.getString("cust_fs_nm")));
							}
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Individual']/*[local-name()='Name']/*[local-name()='LastName']").setTextContent(ConvertEngUtill.toEng(accNoVO.getString("cust_ls_nm")));
							//2017-06-04 추가
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Individual']/*[local-name()='Address']").getAttributes().getNamedItem("legalAddressType").setNodeValue("OECD301");
							//2017-06-04 추가
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Individual']/*[local-name()='Address']/*[local-name()='CountryCode']").setTextContent(accNoVO.getString("osa_adr_cntry_cd"));
							//XMLUtils.getNode(indNode, "*[local-name()='AccountHolder']/*[local-name()='Individual']/*[local-name()='Address']/*[local-name()='AddressFree']").setTextContent(ConvertEngUtill.toEng(EncryptUtil.decryptHmc(accNoVO.getString("osa_adr"))));
						
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Individual']/*[local-name()='Address']/*[local-name()='AddressFree']").setTextContent(osa_adr);
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Individual']/*[local-name()='BirthInfo']/*[local-name()='BirthDate']").setTextContent(accNoVO.getString("birth_dt").substring(0,4)+"-"+accNoVO.getString("birth_dt").substring(4,6)+"-"+accNoVO.getString("birth_dt").substring(6,8));								
							/*============================================개인 끝============================================*/
						}else{
							/*============================================법인 시작============================================*/	
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Organisation']/*[local-name()='ResCountryCode']").setTextContent(accNoVO.getString("cntry_cd"));
							
							if(!"".equals(commonVO.getString("tin_no"))){
								//2017-06-04 추가
								XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Organisation']/*[local-name()='IN']").getAttributes().getNamedItem("issuedBy").setNodeValue(accNoVO.getString("cntry_cd"));
								//2017-06-04 종료
								XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Organisation']/*[local-name()='IN']").setTextContent(accNoVO.getString("tin_no"));	
							}else{
								XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Organisation']").removeChild(XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Organisation']/*[local-name()='IN']"));
							}
							
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Organisation']/*[local-name()='Name']").getAttributes().getNamedItem("nameType").setNodeValue("OECD202");
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Organisation']/*[local-name()='Name']").setTextContent(ConvertEngUtill.toEng(accNoVO.getString("cust_eng_nm")));
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Organisation']/*[local-name()='Address']").getAttributes().getNamedItem("legalAddressType").setNodeValue("OECD301");
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Organisation']/*[local-name()='Address']/*[local-name()='CountryCode']").setTextContent(accNoVO.getString("osa_adr_cntry_cd"));
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='Organisation']/*[local-name()='Address']/*[local-name()='AddressFree']").setTextContent(osa_adr);
							XMLUtils.getNode(orgNode, "*[local-name()='AccountHolder']/*[local-name()='AcctHolderType']").setTextContent(accNoVO.getString("crp_dscd"));	//AccHolderType => AcctHolderType
							/*============================================법인 끝============================================*/	
						}
						for (int i=0, j = AccNoMap.get(k).size(); i < j; i++) {
							commonVO = AccNoMap.get(k).get(i);
							if("Y".equals(commonVO.getString("tcntry_yn"))){
								
								nOwner 	= XMLUtils.getNode(orgNode, "*[local-name()='ControllingPerson']");
								nOwnerNew = nOwner.cloneNode(true);
								orgNode.appendChild(nOwnerNew);
								
								XMLUtils.getNode(nOwnerNew, "*[local-name()='Individual']/*[local-name()='ResCountryCode']").setTextContent(commonVO.getString("o_tax_cntry_cd"));											
								String osa_adr2 = 	EncryptUtil.decryptHmc(commonVO.getString("o_base_addr")==null?"":commonVO.getString("o_base_addr")+"");//
								osa_adr2 += (" " + commonVO.getString("o_dtl_addr")==null?"":commonVO.getString("o_dtl_addr"));
								osa_adr2 = EncryptUtil.decryptHmc(osa_adr2);		
								osa_adr2 = ConvertEngUtill.toSort(osa_adr2);
								if(!"".equals(commonVO.getString("o_tin_no"))){
									//2017-06-04 추가
									XMLUtils.getNode(nOwnerNew, "*[local-name()='Individual']/*[local-name()='TIN']").getAttributes().getNamedItem("issuedBy").setNodeValue(commonVO.getString("o_tax_cntry_cd"));
									//2017-06-04 종료
									XMLUtils.getNode(nOwnerNew, "*[local-name()='Individual']/*[local-name()='TIN']").setTextContent(commonVO.getString("o_tin_no"));	
								}else{
									XMLUtils.getNode(nOwnerNew, "*[local-name()='Individual']").removeChild(XMLUtils.getNode(nOwnerNew, "*[local-name()='Individual']/*[local-name()='TIN']"));
								}
								XMLUtils.getNode(nOwnerNew, "*[local-name()='Individual']/*[local-name()='Name']").getAttributes().getNamedItem("nameType").setNodeValue("OECD202");
								XMLUtils.getNode(nOwnerNew, "*[local-name()='Individual']/*[local-name()='Name']/*[local-name()='FirstName']").setTextContent(ConvertEngUtill.toEng(commonVO.getString("o_cust_fs_nm")));
								XMLUtils.getNode(nOwnerNew, "*[local-name()='Individual']/*[local-name()='Name']/*[local-name()='LastName']").setTextContent(ConvertEngUtill.toEng(commonVO.getString("o_cust_ls_nm")));
								XMLUtils.getNode(nOwnerNew, "*[local-name()='Individual']/*[local-name()='Address']").getAttributes().getNamedItem("legalAddressType").setNodeValue("OECD301");
								XMLUtils.getNode(nOwnerNew, "*[local-name()='Individual']/*[local-name()='Address']/*[local-name()='CountryCode']").setTextContent(commonVO.getString("o_cntry_cd"));
								XMLUtils.getNode(nOwnerNew, "*[local-name()='Individual']/*[local-name()='Address']/*[local-name()='AddressFree']").setTextContent(osa_adr2);
								
								if("".equals(commonVO.getString("o_birth_dt"))){
									Node nOwnerPrvBt = XMLUtils.getNode(nOwnerNew, "*[local-name()='Individual']/*[local-name()='BirthInfo']");
									nOwnerPrvBt.getParentNode().removeChild(nOwnerPrvBt);
								}else{
									XMLUtils.getNode(nOwnerNew, "*[local-name()='Individual']/*[local-name()='BirthInfo']/*[local-name()='BirthDate']").setTextContent(commonVO.getString("o_birth_dt").substring(0,4)+"-"+commonVO.getString("o_birth_dt").substring(4,6)+"-"+commonVO.getString("o_birth_dt").substring(6,8));
								}								
								XMLUtils.getNode(nOwnerNew, "*[local-name()='CtrlgPersonType']").setTextContent("CRS801");
								
								if(i == (j - 1)){
									//마지막 실행 후 첫번째 노드 삭제
									nOwner.getParentNode().removeChild(nOwner);	
								}	
							}
						}
						
						XMLUtils.getNode(orgNode, "*[local-name()='AccountBalance']").getAttributes().getNamedItem("currCode").setNodeValue(commonVO.getString("crcd"));
						if("0".equals(accNoVO.getString("acc_stat"))){
							XMLUtils.getNode(orgNode, "*[local-name()='AccountBalance']").setTextContent(commonVO.getString("act_evl_frcr_rmnd"));
						}else{
							XMLUtils.getNode(orgNode, "*[local-name()='AccountBalance']").setTextContent("0");
						}
						
						
						n1 = XMLUtils.getNode(orgNode, "*[local-name()='AccountBalance']");													
						Node Balance = n1.cloneNode(true);
						orgNode.appendChild(Balance);													
						n1.getParentNode().removeChild(n1);
						
						//지급 유형 (CRS501:배당 CRS501:이자 CRS501503:총거래가액/상환액 CRS501504:기타 )
						n2 = XMLUtils.getNode(orgNode, "*[local-name()='Payment']");
						
						/**
						 * crs의 경우 해지 계좌는 잔액을 0으로 보고 함.
						 * */
						if("0".equals(accNoVO.getString("acc_stat"))){
							//CRS501:배당
							//if(accNoVO.getInt("dvd_ern_frcr_amt") > 0 ){
								Node n501 = n2.cloneNode(true);
								orgNode.appendChild(n501);
								XMLUtils.getNode(n501, "*[local-name()='Type']").setTextContent("CRS501");
								XMLUtils.getNode(n501, "*[local-name()='PaymentAmnt']").getAttributes().getNamedItem("currCode").setNodeValue(accNoVO.getString("crcd"));
								XMLUtils.getNode(n501, "*[local-name()='PaymentAmnt']").setTextContent(accNoVO.getString("dvd_ern_frcr_amt"));
							//}
							
							//CRS502:이자
							//if(accNoVO.getInt("int_ern_frcr_amt") > 0 ){
								Node n502 = n2.cloneNode(true);
								orgNode.appendChild(n502);
								XMLUtils.getNode(n502, "*[local-name()='Type']").setTextContent("CRS502");
								XMLUtils.getNode(n502, "*[local-name()='PaymentAmnt']").getAttributes().getNamedItem("currCode").setNodeValue(accNoVO.getString("crcd"));
								XMLUtils.getNode(n502, "*[local-name()='PaymentAmnt']").setTextContent(accNoVO.getString("int_ern_frcr_amt"));
							//}
							//CRS503:총거래가액/상환액
							//if(accNoVO.getInt("asst_sln_rdp_frcr_amt") > 0 ){
								Node n503 = n2.cloneNode(true);
								orgNode.appendChild(n503);
								XMLUtils.getNode(n503, "*[local-name()='Type']").setTextContent("CRS503");
								XMLUtils.getNode(n503, "*[local-name()='PaymentAmnt']").getAttributes().getNamedItem("currCode").setNodeValue(accNoVO.getString("crcd"));
								XMLUtils.getNode(n503, "*[local-name()='PaymentAmnt']").setTextContent(accNoVO.getString("asst_sln_rdp_frcr_amt"));
							//}
							//CRS504:기타
							//if(accNoVO.getInt("etc_ern_frcr_amt") > 0 ){
								Node n504 = n2.cloneNode(true);
								orgNode.appendChild(n504);
								XMLUtils.getNode(n504, "*[local-name()='Type']").setTextContent("CRS504");
								XMLUtils.getNode(n504, "*[local-name()='PaymentAmnt']").getAttributes().getNamedItem("currCode").setNodeValue(accNoVO.getString("crcd"));
								XMLUtils.getNode(n504, "*[local-name()='PaymentAmnt']").setTextContent(accNoVO.getString("etc_ern_frcr_amt"));
							//}
						}else{
							//CRS501:배당
							//if(accNoVO.getInt("dvd_ern_frcr_amt") > 0 ){
								Node n501 = n2.cloneNode(true);
								orgNode.appendChild(n501);
								XMLUtils.getNode(n501, "*[local-name()='Type']").setTextContent("CRS501");
								XMLUtils.getNode(n501, "*[local-name()='PaymentAmnt']").getAttributes().getNamedItem("currCode").setNodeValue(accNoVO.getString("crcd"));
								XMLUtils.getNode(n501, "*[local-name()='PaymentAmnt']").setTextContent("0");
							//}
							
							//CRS502:이자
							//if(accNoVO.getInt("int_ern_frcr_amt") > 0 ){
								Node n502 = n2.cloneNode(true);
								orgNode.appendChild(n502);
								XMLUtils.getNode(n502, "*[local-name()='Type']").setTextContent("CRS502");
								XMLUtils.getNode(n502, "*[local-name()='PaymentAmnt']").getAttributes().getNamedItem("currCode").setNodeValue(accNoVO.getString("crcd"));
								XMLUtils.getNode(n502, "*[local-name()='PaymentAmnt']").setTextContent("0");
							//}
							//CRS503:총거래가액/상환액
							//if(accNoVO.getInt("asst_sln_rdp_frcr_amt") > 0 ){
								Node n503 = n2.cloneNode(true);
								orgNode.appendChild(n503);
								XMLUtils.getNode(n503, "*[local-name()='Type']").setTextContent("CRS503");
								XMLUtils.getNode(n503, "*[local-name()='PaymentAmnt']").getAttributes().getNamedItem("currCode").setNodeValue(accNoVO.getString("crcd"));
								XMLUtils.getNode(n503, "*[local-name()='PaymentAmnt']").setTextContent("0");
							//}
							//CRS504:기타
							//if(accNoVO.getInt("etc_ern_frcr_amt") > 0 ){
								Node n504 = n2.cloneNode(true);
								orgNode.appendChild(n504);
								XMLUtils.getNode(n504, "*[local-name()='Type']").setTextContent("CRS504");
								XMLUtils.getNode(n504, "*[local-name()='PaymentAmnt']").getAttributes().getNamedItem("currCode").setNodeValue(accNoVO.getString("crcd"));
								XMLUtils.getNode(n504, "*[local-name()='PaymentAmnt']").setTextContent("0");
							//}
						}
						
						n2.getParentNode().removeChild(n2);
						reportingGroupNode.appendChild(document.importNode(orgNode, true));
						
					}
				}
			}
			
			XMLUtils.removeAllComments(document);	
			xml = XMLUtils.printXML(document);
			xml = XMLUtils.formatXML(xml);
			
		}catch (Exception e) {
			//System.out.println(e.getMessage()); 
			e.printStackTrace();
			ModelAndView modelAndView = new ModelAndView("redirect:/utl/web/filenotfound.do");			
			throw new ModelAndViewDefiningException(modelAndView);
		}
		
		filename = String.format("crs_%s_%s.xml", rmap.getString("rpt_Ym"), rmap.getString("cntry_cd"));
		XMLUtils.downloadXML(filename, xml, response);
		resultVo.setResultCode("true");
		
		return resultVo;
	}
	
	
	/**
	 * 보고서 데이터 생성
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	@Override
	public ResultCodeUtilVO insertCreateRportData(RMap rmap) throws Exception {
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");		
		System.out.println("###TEST insertCreateRportData in !!");
		System.out.println("###TEST insertCreateRportData in !!");
		System.out.println("###TEST insertCreateRportData in !!");
		//그리드파싱
		
		/*
		 * 
		 * 
		 * 정정보고 프로세스 만들어야 함
		 * 
		 * 
		 * */
		ArrayList<DMap> list = rmap.parseGridJson("update_data");
		
		//수정건이 존재 하는지 확인
		if(list == null || list.size() < 1){
			resultVo.setResultMsg(egovMessageSource.getMessage("fail.common.update"));
			return resultVo;
		}
		
		//선택한 국가별 보고서 데이터 생성
		for(DMap item : list){
			System.out.println("###TEST item = " + item.toString());
			rmap.put("rpt_trty_dscd", item.getString("rpt_trty_dscd"));
			rmap.put("cntry_cd", item.getString("cntry_cd"));
			
			//저장
			if("01".equals(rmap.getDate("rpt_trty_dscd"))){
				rmap.put("n", "3");
				rmap.put("msgTp", "FATCA");
				rmap.put("dcmTpDscd", "FATCA1");
			}else{
				rmap.put("n", "4");
				rmap.put("msgTp", "CRS");
				rmap.put("dcmTpDscd", "OECD1");
			}			


			System.out.println("###TEST step ready 00 ");
			makeDao.deleteTB_GD_M_RPT_RSL(rmap);
			makeDao.deleteTB_GD_M_RPT_RSL_CUST(rmap);
			makeDao.deleteTB_GD_M_RPT_ACNO(rmap);
			String trty_dscd = rmap.get("trty_dscd")==null?"":rmap.get("trty_dscd")+"";
			
			rmap.put("CurrentDate", DateUtil.getCurrentDateStr());
			
			DMap dmap = makeDao.selectMsgNoSeq(rmap);

			rmap.put("msgSeq", dmap.getDate("msg_seq"));
			
			rmap.put("trnCntryCd", "KR");			
			
			
			System.out.println("###TEST step 01 ");
			//보고서 결과 기본 등록
			
			if("02".equals(trty_dscd)) {// 정정보고 셋팅 
				makeDao.insertRptRslRe(rmap);
			}else {
				makeDao.insertRptRsl(rmap);
			}

			System.out.println("###TEST step 02 ");
			//보고서 결과 고객 등록
			

			if("02".equals(trty_dscd)) {// 정정보고 셋팅 
				makeDao.insertRptCustRe(rmap);
			}else {
				makeDao.insertRptCust(rmap);
			}

			System.out.println("###TEST step 03 ");
			//보고서 결과 계좌 등록
			if("02".equals(trty_dscd)) {// 정정보고 셋팅 
				makeDao.insertRptAcnoRe(rmap);
			}else {
				makeDao.insertRptAcno(rmap);//
			}
			
			System.out.println("###TEST step 04 ");
			
		}
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.insert"));
		return resultVo;
	}
	
	/**보고서 다운*/
	@Override
	public ResultCodeUtilVO makeReport(RMap rmap, HttpServletResponse response) throws Exception {
		System.out.println("###TEST### 01 makeReport IN !! ");
		
		ResultCodeUtilVO entity = new ResultCodeUtilVO();
		entity.setResultCode("false");
		
		DMap repMap= makeDao.selectMsgNo(rmap);
		if(repMap == null){
			entity.setResultMsg("보고서 생성을 먼저 해주세요.");
			return entity;
		}
		
		System.out.println("###TEST### 01 makeReport IN repMap = !!  " + repMap.toString());
		
		
		System.out.println("###TEST makeReport IN step 001");
		//개인
		ArrayList<DMap> listPrv = makeDao.selectMakeReportPrv(rmap);
		
		System.out.println("###TEST makeReport IN step 002");
		//법인
		ArrayList<DMap> listCorp = makeDao.selectMakeReportCorp(rmap);		
		
		System.out.println("###TEST makeReport IN step 003");
		
		AccNoMap = new HashMap<String, ArrayList<DMap>>();
		
		ArrayList<DMap> plist = new ArrayList<DMap>();
		String acc_no = "";
		DMap commonVO = null;
		
		
		System.out.println("###TEST makeReport IN step 004");
		for (int i=0; i<listPrv.size(); i++) {
			System.out.println("###TEST makeReport IN step 005 listPrv.size() = " +  listPrv.size() + " i = " + i);
			commonVO = listPrv.get(i);
			acc_no = commonVO.getString("acc_no");
			
			if(!AccNoMap.containsKey(acc_no)){
				plist = new ArrayList<DMap>();
				plist.add(commonVO);
				
				AccNoMap.put(acc_no, plist);
			}else{
				AccNoMap.get(acc_no).add(commonVO);
			}		
		}
		
		if(listCorp!=null) {
		
			for (int i=0; i<listCorp.size(); i++) {
				System.out.println("###TEST makeReport IN step 005 listCorp.size() = " +  listCorp.size() + " i = " + i);
				commonVO = listCorp.get(i);			
				acc_no = commonVO.getString("acc_no");
				
				if(!AccNoMap.containsKey(acc_no)){
					plist = new ArrayList<DMap>();
					plist.add(commonVO);
					AccNoMap.put(acc_no, plist);
				}else{
					AccNoMap.get(acc_no).add(commonVO);
				}	
			}
		}
		
		if("01".equals(rmap.getString("rpt_trty_dscd"))){
			System.out.println("###TEST makeReport IN step 006 ");
			entity = makeReportFatcaXml(repMap, rmap, response);
			System.out.println("###TEST makeReport IN step 006 end");
		}else{
			System.out.println("###TEST makeReport IN step 007 ");
			entity = makeReportCrsXml(repMap, rmap, response);
			System.out.println("###TEST makeReport IN step 007 end");
		}
		
		//다운로드 상태값
		try {
		//	makeDao.updateRprtRslStcd(rmap);
		}catch(Exception e) {
			e.printStackTrace();
		}
		return entity;
		
	}
	
}
