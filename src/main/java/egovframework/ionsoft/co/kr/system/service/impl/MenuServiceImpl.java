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
 * 파일명 : MenuServiceImpl.java
 * 작성날짜 : 2016. 5. 27.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Service
public class MenuServiceImpl extends AbstractServiceImpl implements MenuService {

	@Autowired
	private MenuDAO menuDao;
	
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
	
	/**
	 * 메뉴관리 목록
	 * @param vo(brchcd,athr_cd,bat_yn,usr_nm)
	 * @return
	 */
	public List<MenuVO> selectMenuList(MenuVO setVo)throws Exception{
		return menuDao.selectMenuList(setVo);
	}

	/**
	 * 메뉴관리 수정
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO updateMenu(MenuVO vo)throws Exception{
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");
		
		JSONParser parser = new JSONParser();
		
		Object objAll = parser.parse(vo.getUpdate_data().replaceAll("&quot;", "\""));
		JSONArray objList = (JSONArray) objAll;			
		
		String obj = (String) null;
		JSONObject objResult = null;		
		
		String isuseyn = null;
		
		for(int i=0; i<objList.size(); i++){				
			
			obj = (String) objList.get(i).toString();
			objResult = (JSONObject)new JSONParser().parse(obj);
			
			//System.out.println("cd_name ["+i+"]= "+ (String)objResult.get("cd_name"));
			
			isuseyn = "N";
			JSONObject checkeOjb = (JSONObject) objResult.get("___checked");
			if(checkeOjb != null){
				//System.out.println("___checked ["+i+"]= "+checkeOjb.get("3"));					
				if(checkeOjb.get("5").equals(true)){
					isuseyn = "Y";
				}
			} 
			
			MenuVO vo2 = new MenuVO();
			vo2.setMenuCd((String)objResult.get("menuCd"));										
			vo2.setIsuse(isuseyn);
			vo2.setLtId(vo.getLtId());
			
			menuDao.updateMenu(vo2);
		
		}
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.update"));
		
		return resultVo;
	} 
	
}
