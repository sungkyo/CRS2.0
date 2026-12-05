package egovframework.ionsoft.co.kr.report.service.impl;


import egovframework.ionsoft.co.kr.core.CustKnd;
import java.util.ArrayList;

import javax.annotation.Resource;

import org.apache.log4j.Logger;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import egovframework.ionsoft.co.kr.cmm.EgovMessageSource;
import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.ConvertEngUtill;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.report.service.EngService;
import java.util.regex.Pattern;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.report.service.impl
 * 파일명 : EngServiceImpl.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :보고고객 영문정보 입력 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Service
public class EngServiceImpl implements EngService {

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	/**자원연결*/
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
	
	@Autowired
	private EngDao engDao;
	
	

	/**보고(개인) 영문 데이타 조회*/
	@Override
	public ArrayList<DMap> selectEngPsnrList(RMap rmap) throws Exception {
		
		ArrayList<DMap> list = engDao.selectEngPsnrList(rmap);
		ArrayList<DMap> rows = new ArrayList<DMap>();
		int ii = 1;
		for(int i=0; i<list.size(); i++){			
			DMap tmp = list.get(i);
			 
			tmp.castDecrypt("home_addr");			
			tmp.castDecrypt("osa_adr"); 		
			String	osaAdr	= tmp.get("osa_adr")==null?"":tmp.get("osa_adr")+"";			
			String	custNm	= tmp.get("cust_fs_nm")==null?"":tmp.get("cust_fs_nm")+"";	
			custNm	+= tmp.get("cust_ls_nm")==null?"":tmp.get("cust_ls_nm")+"";
			String su = tmp.get("rn")==null?"0":tmp.get("rn")+"";
			String tin_no =  tmp.get("tin_no")==null?"":tmp.get("tin_no")+"";	
			
			//System.out.println("cust_no="+tmp.getDate("cust_no") +" TIN_NO   rn="+tmp.get("rn")+"     chkValidYn="+("Y".equals(rmap.get("chkValidYn")+"")));
			
			if("Y".equals(rmap.get("chkValidYn")+"")) {
				//int rn = Integer.parseInt(su);
				String adrFirst = osaAdr.substring(0, 1);
				String pattern = ".*[0-9].*";
				System.out.println("cust_no="+tmp.getDate("cust_no")+"     "+
							(osaAdr.matches(".*[ㄱ-ㅎㅏ-ㅣ가-힝]+.*")||(osaAdr.length()<=10)||(osaAdr.length()>170) 
						||(custNm.length()<=2) ||custNm.matches(".*[ㄱ-ㅎㅏ-ㅣ가-힝]+.*") )
							+"   tin_no len="+(tin_no.length()<4)
							+"   adr_first_특수값("+adrFirst+") ="+adrFirst.matches(pattern));
				if(osaAdr.matches(".*[ㄱ-ㅎㅏ-ㅣ가-힝]+.*")||(osaAdr.length()<=10)||(osaAdr.length()>170) 
						||(custNm.length()<=2) ||custNm.matches(".*[ㄱ-ㅎㅏ-ㅣ가-힝]+.*")
						||(tin_no.length()<4)
						||adrFirst.matches(pattern)){
					
					
					System.out.println("cust_no="+tmp.getDate("cust_no") + "   adr_length="+osaAdr.matches(".*[ㄱ-ㅎㅏ-ㅣ가-힝]+.*")+"||"+(osaAdr.length()<=10)+"||"+(osaAdr.length()>170) 
							+"||"+(custNm.length()<=2)+"||"+custNm.matches(".*[ㄱ-ㅎㅏ-ㅣ가-힝]+.*")
							+"  \n tin_no len="+(tin_no.length()<4)
							+"  \\n adr_first_특수값("+adrFirst+") ="+adrFirst.matches(pattern));
					
					
					tmp.put("rn",ii+"");
					list.set(i, tmp);
					rows.add(tmp);
					ii++;
				}else {
					System.out.println("skip="+tmp.getDate("cust_no"));
				}
			}else {
				list.set(i, tmp);
				rows.add(tmp);
			}
		}
		//return list;
		return rows;
		
	}
	
	/**보고(법인) 영문 데이타 조회*/
	@Override
	public ArrayList<DMap> selectEngCorpList(RMap rmap) throws Exception {
		
		ArrayList<DMap> list = engDao.selectEngCorpList(rmap);
		for(int i=0; i<list.size(); i++){			
			DMap tmp = list.get(i);
			tmp.castDecrypt("office_addr");	
			tmp.castDecrypt("office_dtl_addr");	
			tmp.castDecrypt("osa_adr");
			list.set(i, tmp);
		}
		return list;
	}
	
	/**보고(개인) 영문 데이타 수정 조회*/
	@Override
	public DMap selectEngPsnr(RMap rmap) throws Exception {
		 
		DMap dmap = engDao.selectEngPsnr(rmap);

		dmap.castDecrypt("osa_adr");
		//dmap.castDecrypt("home_addr");
		dmap.castDecrypt("home_dtl_addr");
		dmap.put("home_dtl_addr",ConvertEngUtill.toEng(dmap.getDate("home_dtl_addr")));
		 
		return dmap;
	}
	
	/**보고(법인) 영문 데이타 수정 조회*/
	@Override
	public DMap selectEngCorp(RMap rmap) throws Exception {
		DMap dmap = engDao.selectEngCorp(rmap);

		dmap.castDecrypt("osa_adr"); 
		return dmap;
	}
	
	/**보고(개인) 영문 데이타 수정 실행*/
	@Override
	public ResultCodeUtilVO updateEngPsnrData(RMap rmap) throws Exception {
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");		
		
	//	rmap.put("custFsNm", ConvertEngUtill.toEng(rmap.getDate("custFsNm")));
	//	rmap.put("custLsNm", ConvertEngUtill.toEng(rmap.getDate("custLsNm")));
	//	rmap.put("osaAdr", ConvertEngUtill.toEng(rmap.getDate("osaAdr")));
		rmap.castEncrypt("osaAdr");
		
		engDao.updateEngPsnrData(rmap);
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.update"));
		return resultVo;
	}
	
	/**보고(법인) 영문 데이타 수정 실행*/
	@Override
	public ResultCodeUtilVO updateEngCorpData(RMap rmap) throws Exception {
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");		
		
		rmap.put("custEngNm", ConvertEngUtill.toEng(rmap.getDate("custEngNm")));
		rmap.put("osaAdr", ConvertEngUtill.toEng(rmap.getDate("osaAdr")));
		rmap.castEncrypt("osaAdr");
		engDao.updateEngCorpData(rmap);
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.update"));
		return resultVo;
	}

	/**보고현황(계좌)
	 * 2020.06.18
	 *  */
	@Override
	public ArrayList<DMap> selectRptSts(RMap rmap) throws Exception {
		
		ArrayList<DMap> list = engDao.selectRptSts(rmap);
		for(int i=0; i<list.size(); i++){			
			DMap tmp = list.get(i);
			tmp.castDecrypt("home_addr");			
			tmp.castDecrypt("osa_adr");
			list.set(i, tmp);
		}
		return list;
	}

	/**보고(법인) 영문 데이타 수정 실행*/
	@Override
	public ResultCodeUtilVO updateOSA_ADR(RMap rmap){
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");		
		 try {
			rmap.castEncrypt("osa_adr");
			
			if(CustKnd.isPerson(rmap.get("cust_knd")==null?"":rmap.get("cust_knd")+"")) {
				
				engDao.updatePRV_OSA_ADR(rmap);
			}else if(CustKnd.isCorp(rmap.get("cust_knd")==null?"":rmap.get("cust_knd")+"")){
				engDao.updateCRP_OSA_ADR(rmap);
				
			}

			resultVo.setResultCode("true");
			resultVo.setResultMsg(egovMessageSource.getMessage("success.common.update"));
		 }catch(Exception e) {
			 e.printStackTrace();
		 }
		return resultVo;
	}
	

	/**보고(법인) 영문 데이타 수정 실행*/
	@Override
	public ResultCodeUtilVO updateMSG_NO(RMap rmap){
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");		
		 try { 
				engDao.updateMSG_NO(rmap); 
				//engDao.updateACT_IDNO_ACT_ACT_IDNO(rmap); 

			resultVo.setResultCode("true");
			resultVo.setResultMsg(egovMessageSource.getMessage("success.common.update"));
		 }catch(Exception e) {
			 e.printStackTrace();
		 }//DMap dmap = engDao.selectEngPsnr(rmap); 
		return resultVo;
	}

	/**보고 번호, 보고문서 번호, 계좌식별번호 수정*/
	@Override
	public DMap selectXmlDoc(RMap rmap) throws Exception {
		 /*
		DMap dmap = engDao.selectXmlDoc(rmap);
		 
		dmap.castDecrypt("osa_adr");
		//dmap.castDecrypt("home_addr");
		dmap.castDecrypt("home_dtl_addr");
		dmap.put("home_dtl_addr",ConvertEngUtill.toEng(dmap.getDate("home_dtl_addr")));
		 */
		return engDao.selectXmlDoc(rmap);
	}
	/** 유효값 체크  */
	@Override
	public ArrayList<DMap> selectXMLValidationCheck(RMap rmap) throws Exception {

		ArrayList<DMap> list = engDao.selectRptSts(rmap);
		for(int i=0; i<list.size(); i++){			
			DMap tmp = list.get(i);
			tmp.castDecrypt("home_addr");			
			tmp.castDecrypt("osa_adr");
			list.set(i, tmp);
		}
		return list; 
	}
}
