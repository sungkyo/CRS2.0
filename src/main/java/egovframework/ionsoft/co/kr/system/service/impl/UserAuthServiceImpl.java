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
 * 파일명 : UserAuthServiceImpl.java
 * 작성날짜 : 2016. 6. 13.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Service
public class UserAuthServiceImpl extends AbstractServiceImpl implements UserAuthService {

	@Autowired
	private UserAuthDAO userAuthDao;
	
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
	
	/**
	 * 사용자권한관리 목록
	 * @param vo(brchcd,athr_cd,bat_yn,usr_nm)
	 * @return
	 */
	public List<UserAuthVO> selectUserAuthList(UserAuthVO setVo)throws Exception{
		return userAuthDao.selectUserAuthList(setVo);
	}

	/**
	 * 사용자권한관리 등록페이지 목록
	 * @param vo(brchcd,athr_cd,bat_yn,usr_nm)
	 * @return
	 */
	public List<UserAuthVO> insertUserAuthList(UserAuthVO setVo)throws Exception{
		return userAuthDao.insertUserAuthList(setVo);
	}
	
	/**
	 * 사용자권한관리 수정
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO insertUserAuth(UserAuthVO vo)throws Exception{
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");
		
		userAuthDao.deleteUserAuth(vo);
		
		userAuthDao.insertUserAuth(vo);
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.insert"));
		return resultVo;
	} 
	
	/**
	 * 사용자권한관리 삭제
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO deleteUserAuth(UserAuthVO vo)throws Exception{
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");
		
		JSONParser parser = new JSONParser();
		
		Object objAll = parser.parse(vo.getUpdate_data().replaceAll("&quot;", "\""));
		JSONArray objList = (JSONArray) objAll;			
		
		String obj = (String) null;
		JSONObject objResult = null;		
		
		String deleteyn = null;			
		
		for(int i=0; i<objList.size(); i++){				
			
			obj = (String) objList.get(i).toString();
			objResult = (JSONObject)new JSONParser().parse(obj);
			
			//System.out.println("cd_name ["+i+"]= "+ (String)objResult.get("cd_name"));
			
			deleteyn = "N";
			
			JSONObject checkeOjb = (JSONObject) objResult.get("___checked");
			if(checkeOjb != null){					
				//System.out.println("___checked ["+i+"]= "+checkeOjb.get("5"));
				
				if ( null != checkeOjb.get("0") ) {
					if(checkeOjb.get("0").equals(true)){
						deleteyn = "Y";
					}					
				}
			} 
			
			if("Y".equals(deleteyn)){
				UserAuthVO vo2 = new UserAuthVO();
				vo2.setEmpNo((String)objResult.get("empNo"));										
				vo2.setAuthrCd((String)objResult.get("authrCd"));									
				
				userAuthDao.deleteUserAuth(vo2);
			}
		
		}
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.delete"));
			
		return resultVo;
	} 
}
