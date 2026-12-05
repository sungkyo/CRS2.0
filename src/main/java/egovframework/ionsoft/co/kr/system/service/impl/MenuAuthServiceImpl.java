package egovframework.ionsoft.co.kr.system.service.impl;

import java.util.List;

import javax.annotation.*;

import org.json.simple.*;
import org.json.simple.parser.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import egovframework.ionsoft.co.kr.cmm.*;
import egovframework.ionsoft.co.kr.system.service.*;
import egovframework.rte.fdl.cmmn.AbstractServiceImpl;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service.impl
 * 파일명 : MenuAuthServiceImpl.java
 * 작성날짜 : 2016. 5. 27.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Service
public class MenuAuthServiceImpl extends AbstractServiceImpl implements MenuAuthService {

	@Autowired
	private MenuAuthDAO menuAuthDao;
	
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
	
	/**
	 * 메뉴권한관리 목록
	 * @param vo(brchcd,athr_cd,bat_yn,usr_nm)
	 * @return
	 */
	public List<MenuAuthVO> selectMenuAuthList(MenuAuthVO setVo)throws Exception{
		return menuAuthDao.selectMenuAuthList(setVo);
	}

	/**
	 * 메뉴권한관리 수정
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO updateMenuAuth(MenuAuthVO vo)throws Exception{
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");
		
		JSONParser parser = new JSONParser();
		
		Object objAll = parser.parse(vo.getUpdate_data().replaceAll("&quot;", "\""));
		JSONArray objList = (JSONArray) objAll;			
		
		String obj = (String) null;
		JSONObject objResult = null;		
		
		String isuseyn = null;			
		String wrYn = null;			
		String dlYn = null;						
		String dwYn = null;
		
		for(int i=0; i<objList.size(); i++){				
			
			obj = (String) objList.get(i).toString();
			objResult = (JSONObject)new JSONParser().parse(obj);
			
			//System.out.println("cd_name ["+i+"]= "+ (String)objResult.get("cd_name"));
			
			isuseyn = "N";
			wrYn = "N";
			dlYn = "N";
			dwYn = "N";
			
			JSONObject checkeOjb = (JSONObject) objResult.get("___checked");
			if(checkeOjb != null){					
				//System.out.println("___checked ["+i+"]= "+checkeOjb.get("5"));
				
				if(checkeOjb.get("5")!=null){
					if(checkeOjb.get("5").equals(true)){
						isuseyn = "Y";
					}
				}
				if(checkeOjb.get("6")!=null){
					if(checkeOjb.get("6").equals(true)){
						wrYn = "Y";
					}
				}
				if(checkeOjb.get("7")!=null){
					if(checkeOjb.get("7").equals(true)){
						dlYn = "Y";
					}
				}
				if(checkeOjb.get("8")!=null){
					if(checkeOjb.get("8").equals(true)){
						dwYn = "Y";
					}
				}
			} 
			
			MenuAuthVO vo2 = new MenuAuthVO();
			vo2.setMenuCd((String)objResult.get("menuCd"));										
			vo2.setAuthrCd((String)objResult.get("authrCd"));				
			vo2.setIsuse(isuseyn);
			vo2.setWrYn(wrYn);
			vo2.setDlYn(dlYn);
			vo2.setDwYn(dwYn);
			vo2.setFstId(vo.getFstId());
			vo2.setLtId(vo.getLtId());
			
			menuAuthDao.updateMenuAuth(vo2);
		
		}	 
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.update"));
			
		return resultVo;
	} 
	
}
