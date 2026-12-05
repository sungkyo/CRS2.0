package egovframework.ionsoft.co.kr.report.service.impl;

import java.util.ArrayList;

import javax.annotation.Resource;

import org.apache.log4j.Logger;
import org.json.simple.JSONArray;
import org.json.simple.JSONObject;
import org.json.simple.parser.JSONParser;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import egovframework.ionsoft.co.kr.cmm.EgovMessageSource;
import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.report.service.ExpCorpService;
import egovframework.ionsoft.co.kr.system.service.MenuVO;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.report.service.impl
 * 파일명 : ExpCorpServiceImpl.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :보고예외법인 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Service
public class ExpCorpServiceImpl implements ExpCorpService {

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	/**자원연결*/
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
	
	@Autowired
	private ExpCorpDao expCorpDao;	

	
	/**보고(개인) 데이타 조회*/
	@Override
	public ArrayList<DMap> selectPsnrList(RMap rmap) throws Exception {
		
		ArrayList<DMap> list = expCorpDao.selectPsnrList(rmap);
		for(int i=0; i<list.size(); i++){			
			DMap tmp = list.get(i);
			
			tmp.castDecrypt("mbl_no");
			tmp.castDecrypt("email");
			//tmp.castDecrypt("home_post");
			tmp.castDecrypt("home_addr");			
			
			list.set(i, tmp);
		}
		return list;
	}
	
	/**보고(법인) 데이타 조회*/
	@Override
	public ArrayList<DMap> selectCorpList(RMap rmap) throws Exception {
		
		ArrayList<DMap> list = expCorpDao.selectCorpList(rmap);
		return list;
	}
	
	
	/**보고(개인) 제외여부 수정*/
	@Override
	public ResultCodeUtilVO updatePsnrData(RMap rmap) throws Exception {		
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");
		
		JSONParser parser = new JSONParser();

		Object objAll = parser.parse(rmap.getDate("update_data").replaceAll("&quot;", "\""));
		JSONArray objList = (JSONArray) objAll;			
		
		String obj = (String) null;
		JSONObject objResult = null;		
		
		String isuseyn = null;
		
		for(int i=0; i<objList.size(); i++){				
			
			obj = (String) objList.get(i).toString();
			objResult = (JSONObject)new JSONParser().parse(obj);
			isuseyn = "N";
			JSONObject checkeOjb = (JSONObject) objResult.get("___checked");
			if(checkeOjb != null){	
				if(checkeOjb.get("12")==null?false:checkeOjb.get("12").equals(true)){ 
					System.out.println("rmk="+objResult.get("rmk"));
					rmap.put("rmk", objResult.get("rmk")==null?"":objResult.get("rmk")+"");
					isuseyn = "Y";
				}
			}else {
				rmap.put("rmk", "");
			}
			
			rmap.put("cust_no", (String)objResult.get("cust_no"));
			rmap.put("rpt_ym", 	(String)objResult.get("rpt_ym"));
			rmap.put("rpt_xcn_yn", isuseyn);
			
			expCorpDao.updatePsnrData(rmap);
		
		}
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.update"));
		
		return resultVo;
	}
	
	/**보고(법인) 제외여부 수정*/
	@Override
	public ResultCodeUtilVO updateCorpData(RMap rmap) throws Exception {		
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");
		
		JSONParser parser = new JSONParser();

		Object objAll = parser.parse(rmap.getDate("update_data").replaceAll("&quot;", "\""));
		JSONArray objList = (JSONArray) objAll;			
		
		String obj = (String) null;
		JSONObject objResult = null;		
		
		String isuseyn = null;
		
		for(int i=0; i<objList.size(); i++){				
			
			obj = (String) objList.get(i).toString();
			objResult = (JSONObject)new JSONParser().parse(obj);
			
			isuseyn = "N";
			JSONObject checkeOjb = (JSONObject) objResult.get("___checked");
			
			if(checkeOjb != null){					
				if(checkeOjb.get("12").equals(true)){
					isuseyn = "Y";
				}
			}

			rmap.put("cust_no", (String)objResult.get("cust_no"));
			rmap.put("rpt_ym", 	(String)objResult.get("rpt_ym"));
			rmap.put("rpt_xcn_yn", isuseyn);
			
			expCorpDao.updateCorpData(rmap);
		
		}
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.update"));
		
		return resultVo;
	}
}
