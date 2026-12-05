package egovframework.ionsoft.co.kr.system.service.impl;

import java.util.List;

import javax.annotation.Resource;

import org.json.simple.JSONArray;
import org.json.simple.JSONObject;
import org.json.simple.parser.JSONParser;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import egovframework.ionsoft.co.kr.cmm.EgovMessageSource;
import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.EncryptUtil;
import egovframework.ionsoft.co.kr.system.service.UserAuthVO;
import egovframework.ionsoft.co.kr.system.service.UserService;
import egovframework.ionsoft.co.kr.system.service.UserVO;
import egovframework.rte.fdl.cmmn.AbstractServiceImpl;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.system.service.impl
 * 파일명 : UserServiceImpl.java
 * 작성날짜 : 2016. 8. 11.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Service
public class UserServiceImpl extends AbstractServiceImpl implements UserService {

	@Autowired
	private UserDAO userDao;
	
	@Autowired
	private UserAuthDAO userAuthDao;
	
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
	
	/**
	 * 사용자등록관리 목록
	 * @param vo(brchcd,athr_cd,bat_yn,usr_nm)
	 * @return
	 */
	public List<UserVO> selectUserListData(UserVO setVo)throws Exception{
		return userDao.selectUserListData(setVo);
	}

	/**
	 * 사용자등록관리 사원 조회
	 * @param vo(brchcd,athr_cd,bat_yn,usr_nm)
	 * @return
	 */
	public List<UserVO> selectEmpData(UserVO setVo)throws Exception{
		return userDao.selectEmpData(setVo);
	}
	
	/**
	 * 사용자등록관리 등록
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO insertUser(UserVO vo)throws Exception{
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");
		
		int empCnt = userDao.selectEmpnoCnt(vo);
		
		if(empCnt>0){
			resultVo.setResultCode("same");
			resultVo.setResultMsg("이미 등록 된 사번입니다.");
		}else{
			userDao.insertUser(vo);
			
			UserAuthVO uaVo = new UserAuthVO();
			uaVo.setEmpNo(vo.getEmpNo());
			uaVo.setAuthrCd(vo.getAuthrCd());
			uaVo.setFstId(vo.getFstId());
			uaVo.setLtId(vo.getLtId());
			userAuthDao.insertUserAuth(uaVo);
			
			resultVo.setResultCode("true");
			resultVo.setResultMsg(egovMessageSource.getMessage("success.common.insert"));
		}	
		
		return resultVo;
	} 
	
	/**
	 * 사용자등록관리 삭제
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO deleteUser(UserVO vo)throws Exception{
		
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
				UserVO vo2 = new UserVO();
				vo2.setEmpNo((String)objResult.get("empNo"));										
				
				userDao.deleteUser(vo2);
				userDao.deleteUserAuthAll(vo2);
			}
		
		}
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.delete"));
			
		return resultVo;
	} 
	
	/**
	 * 사용자등록관리 수정 데이터
	 * @param 
	 * @return
	 */			
	@SuppressWarnings("unchecked")
	public JSONObject selectUserData(UserVO vo) throws Exception{
		JSONObject resultMap = new JSONObject();
		
		UserVO userVO = userDao.selectUserData(vo);
		
		if (userVO == null) {
			resultMap.put("result", "fail");
			resultMap.put("message", "사원 정보를 찾을 수 없습니다.");
			return resultMap;
		}else{
			
			userVO.setLoginPwd(EncryptUtil.decryptHmc(userVO.getLoginPwd()));
			
			resultMap.put("result", "success");
			resultMap.put("vo", userVO);
		}
		
		return resultMap;
	}
	
	/**
	 * 사용자등록관리 수정
	 * @param vo
	 * @return
	 */
	public ResultCodeUtilVO updateUser(UserVO vo)throws Exception{
		
		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");
		
		userDao.updateUser(vo);
		
		/**
		 * 권한 삭제 후 Insert
		 */
		UserAuthVO uaVo = new UserAuthVO();
		uaVo.setEmpNo(vo.getEmpNo());
		uaVo.setAuthrCd(vo.getOriAuthrCd());
		uaVo.setFstId(vo.getFstId());
		uaVo.setLtId(vo.getLtId());
		
		userAuthDao.deleteUserAuth(uaVo);
		
		uaVo.setAuthrCd(vo.getAuthrCd());
		userAuthDao.insertUserAuth(uaVo);
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.update"));
		
		return resultVo;
	} 
	
}
