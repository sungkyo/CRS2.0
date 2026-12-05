package egovframework.ionsoft.co.kr.common.service.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.annotation.Resource;

import org.apache.commons.lang.StringUtils;
import org.json.simple.JSONObject;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.stereotype.Service;

import egovframework.ionsoft.co.kr.cmm.EgovMessageSource;
import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.EncryptUtil;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.common.service.CommonService;
import egovframework.ionsoft.co.kr.common.service.CommonVO;
import egovframework.ionsoft.co.kr.system.service.CodeVO;
import egovframework.rte.fdl.cmmn.AbstractServiceImpl;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : winners.com.common.service.impl
 * 파일명 : CommonerviceImpl.java
 * 작성날짜 : 2016. 3. 15.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Service
public class CommonServiceImpl extends AbstractServiceImpl implements CommonService {
	@Autowired
	private CommonDAO commonDAO;
	
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;

	/**
	 * 공통코드
	 */
	@Cacheable(value="code", key="#vo.upperCd")
	public List<CommonVO> selectComCodeList(CommonVO vo) throws Exception{
		return commonDAO.selectComCodeList(vo);
	}
	
	/**
	 * 권한코드
	 */
	@Override
	public List<CommonVO> selectAuthAXList() throws Exception{
		return commonDAO.selectAuthAXList();
	}

	/**
	 * 지점코드
	 */
	@Override
	public List<CommonVO> selectBrchAXList() throws Exception{
		return commonDAO.selectBrchAXList();
	}
	
	/**
	 * 기준년월
	 */
	public List<CommonVO> selectRptYmAXList() throws Exception{
		return commonDAO.selectRptYmAXList();
	}

	/**
	 * 국가코드
	 */
	@Override
	public List<CommonVO> selectNationList(CommonVO vo) throws Exception {
		return commonDAO.selectNationList(vo);
	}
	

	/**고객목록*/
	@Override
	public ArrayList<DMap> selectCustList(RMap rmap) throws Exception {

		ArrayList<DMap> list = commonDAO.selectCustList(rmap);
		return list;
	}
	
	/**직원목록*/
	@Override
	public ArrayList<DMap> selectEmpList(RMap rmap) throws Exception {
		
		ArrayList<DMap> list = commonDAO.selectEmpList(rmap);
		return list;
	}
	
	/**
	 * 국가번호 검색 
	 */
	public List<CommonVO> selectNationNumList(CommonVO vo) throws Exception{
		return commonDAO.selectNationNumList(vo);
	}
	
	/**우편번호 검색*/
	public JSONObject searchPostSidoData(CommonVO vo) throws Exception{
		JSONObject resultMap = new JSONObject();
		
		List doList = commonDAO.selectPostDo(vo);
		List siList = commonDAO.selectPostSi(vo);
		resultMap.put("doList", doList);
		resultMap.put("siList", siList);
		
		List doListDoro = commonDAO.selectPostDoDoro(vo);
		List siListDoro = commonDAO.selectPostSiDoro(vo);
		resultMap.put("doListDoro", doListDoro);
		resultMap.put("siListDoro", siListDoro);
		
		return resultMap;
	}
	
	/**우편번호 검색*/
	public JSONObject searchPostData(CommonVO vo) throws Exception{
		JSONObject resultMap = new JSONObject();
		
		List list = null;
		
		if (StringUtils.equalsIgnoreCase(vo.getAddrType(), "j") == true) {
			list = commonDAO.selectPostJibun(vo);
		} else if (StringUtils.equalsIgnoreCase(vo.getAddrType(), "d") == true) {
			list = commonDAO.selectPostDoro(vo);
		}
		resultMap.put("list", list);
		
		return resultMap;
	}
	
	/**우편번호로 검색
	 * 상세우편번호 검색
	 * */
	public JSONObject searchPostData2(CommonVO  vo) throws Exception{
		JSONObject resultMap = new JSONObject();
		
		List list = null;
		 
		list = commonDAO.selectPostDoro2(vo);// 로직은 짜 놓고 연동은 안시킴 2020.06.15
		resultMap.put("list", list);
		
		return resultMap;
	}   
    /**
     * SMS 발송 및 로그 저장
     * @param vo
     * @return
     * @throws Exception 
     */
    public ResultCodeUtilVO smsSend(CommonVO vo) throws Exception{
        
        ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
        resultVo.setResultCode("false");
        
        String[] arr_cust = vo.getTempCust().toString().split("%2C");
        
        for (int i=0; i<arr_cust.length; i++) {
            
            String schKey = arr_cust[i];
            
            vo.setSchKey1(schKey.split("%7C%7C")[0]);   // CUST_NO
            vo.setSchKey2(schKey.split("%7C%7C")[1]);   // RPT_YM
            
            //고객접촉내역 등록
            commonDAO.insertCustomerConnect(vo);
            
            CommonVO smsInfo = commonDAO.selectSMSendInfo(vo);
            
            smsInfo.setSendNo(vo.getSendNo());  // 발송번호
            smsInfo.setSndMsg(vo.getSndMsg());  // 보낼 메세지
            smsInfo.setSmsCompany(vo.getSmsCompany());  // 매체번호 (01)
            smsInfo.setFstEmpno(vo.getFstEmpno());  // 사원번호
            
            commonDAO.smsSendLog(smsInfo);
            
//            EncryptUtil.decrypt(smsInfo);
            commonDAO.smsSend(smsInfo);
        }
        
        resultVo.setResultCode("true");
        resultVo.setResultMsg(egovMessageSource.getMessage("success.common.insert"));
        return resultVo;
    }
    
    /**
     * EMAIL 발송 및 로그 저장
     * @param vo
     * @return
     * @throws Exception 
     */
    public ResultCodeUtilVO mailSend(CommonVO vo) throws Exception{
        
        ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
        resultVo.setResultCode("false");
        
        String[] arr_cust = vo.getTempCust().toString().split("%2C");
        
        for (int i=0; i<arr_cust.length; i++) {
            
            String schKey = arr_cust[i];
            
            vo.setSchKey1(schKey.split("%7C%7C")[0]);   // CUST_NO
            vo.setSchKey2(schKey.split("%7C%7C")[1]);   // RPT_YM
            
            //고객접촉내역 등록
            commonDAO.insertCustomerConnect(vo);
            
            CommonVO smsInfo = commonDAO.selectSMSendInfo(vo);
            
            smsInfo.setTitle(vo.getTitle());        // 타이틀
            smsInfo.setContents(vo.getContents());  // 보낼 내용
            smsInfo.setFstEmpno(vo.getFstEmpno());  // 사원번호
            

            commonDAO.mailSendLog(smsInfo);
            
            commonDAO.mailSend(smsInfo);
        }
        
        resultVo.setResultCode("true");
        resultVo.setResultMsg(egovMessageSource.getMessage("success.common.insert"));
        return resultVo;
    }

    @Override
    public List<CommonVO> selectSMSendList(CommonVO vo) throws Exception {
        Map<String,Object> hmap = new HashMap<String,Object>();
        ArrayList<String> custList = new ArrayList<String>();
        
        String[] arr_cust = vo.getTempCust().toString().split("%2C");
        
        for (String pCustNo : arr_cust) {
            custList.add(pCustNo.split("%7C%7C")[0]);
        }
        
        hmap.put("custList", custList);
        
        List<CommonVO> list = commonDAO.selectSMSendList(hmap);
        
        if (list == null) list = new ArrayList<CommonVO>();
        
        for(int i=0; i<list.size(); i++){			
        	CommonVO tmp = list.get(i);
			
        	tmp.setMblNo(EncryptUtil.decryptHmc(tmp.getMblNo()));
        	tmp.setEmail(EncryptUtil.decryptHmc(tmp.getEmail()));
			
			list.set(i, tmp);
		}
        
        return list;
    }

    @Override
    public List<CommonVO> smsHistoryListData(CommonVO vo) throws Exception {
        List<CommonVO> list = commonDAO.smsHistoryListData(vo);
        
        return list;
    }

    @Override
    public List<CommonVO> mailHistoryListData(CommonVO vo) throws Exception {
        List<CommonVO> list = commonDAO.mailHistoryListData(vo);
        
        return list;
    }

	@Override
	public int searchNm(RMap rmap) throws Exception {
		int result = commonDAO.searchNm(rmap);
		return result;
	}
}