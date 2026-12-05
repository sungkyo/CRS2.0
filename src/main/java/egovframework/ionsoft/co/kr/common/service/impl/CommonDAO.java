package egovframework.ionsoft.co.kr.common.service.impl;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import org.springframework.stereotype.Repository;

import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.common.service.CommonVO;
import egovframework.ionsoft.co.kr.core.EgovMybatisAbstractDAO;

/**
 * 프로젝트명 : capital_aml
 * 패키지명 : egovframework.ionsoft.co.kr.common.service.impl
 * 파일명 : CommonDAO.java
 * 작성날짜 : 2016. 6. 1.
 * 처리업무 :
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.
 */
@Repository
public class CommonDAO extends EgovMybatisAbstractDAO {
	
	/**
	 * 공통코드
	 * @param 
	 * @return
	 */					
	@SuppressWarnings("unchecked")
	public List<CommonVO> selectComCodeList(CommonVO vo) throws Exception{
		return selectList("common.selectComCodeList", vo);
	}
	
	/**
	 * 권한코드
	 * @param 
	 * @return
	 */					
	@SuppressWarnings("unchecked")
	public List<CommonVO> selectAuthAXList() throws Exception{
		return selectList("common.selectAuthAXList");
	}
	
	/**
	 * 지점코드
	 * @param 
	 * @return
	 */					
	@SuppressWarnings("unchecked")
	public List<CommonVO> selectBrchAXList() throws Exception{
		return selectList("common.selectBrchAXList");
	}
	
	/**
	 * 기준년월
	 * @param 
	 * @return
	 */					
	@SuppressWarnings("unchecked")
	public List<CommonVO> selectRptYmAXList() throws Exception{
		return selectList("common.selectRptYmAXList");
	}
	
	/**
	 * 국가코드 검색
	 * @param 
	 * @return
	 */					
	@SuppressWarnings("unchecked")
	public List<CommonVO> selectNationList(CommonVO vo) throws Exception{
		return selectList("common.selectNationList", vo);
	}
	
	/**
	 * 고객목록
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectCustList(RMap rmap) throws Exception{
		
		ArrayList<DMap> list = (ArrayList<DMap>) selectList("common.selectCustList", rmap);
		return list;
	}
	
	/**
	 * 직원목록
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectEmpList(RMap rmap) throws Exception{
		
		ArrayList<DMap> list = (ArrayList<DMap>) selectList("common.selectEmpList", rmap);
		return list;
	}
	
	/**
	 * 국가번호 검색
	 * @param 
	 * @return
	 */					
	@SuppressWarnings("unchecked")
	public List<CommonVO> selectNationNumList(CommonVO vo) throws Exception{
		return selectList("common.selectNationNumList", vo);
	}

	/**
	 * 우편번호 조회 (도)
	 * @param vo
	 * @return
	 * @throws Exception
	 */
	public List<CommonVO> selectPostDo(CommonVO vo) throws Exception{
		return selectList("common.selectPostDo", vo);
	}

	
	/**
	 * 우편번호 조회 (시)
	 * @param vo
	 * @return
	 * @throws Exception
	 */
	public List<CommonVO> selectPostSi(CommonVO vo) throws Exception{
		return selectList("common.selectPostSi", vo);
	}
	
	/**
	 * 우편번호 조회 (지번)
	 * @param vo
	 * @return
	 * @throws Exception
	 */
	public List<CommonVO> selectPostJibun(CommonVO vo) throws Exception{
		return selectList("common.selectPostJibun", vo);
	}
	
	/**
	 * 우편번호 조회 (도 도로)
	 * @param vo
	 * @return
	 * @throws Exception
	 */
	
	public List<CommonVO> selectPostDoDoro(CommonVO vo) throws Exception{
		return selectList("common.selectPostDoDoro", vo);
	}
	
	/**
	 * 우편번호 조회 (시 도로)
	 * @param vo
	 * @return
	 * @throws Exception
	 */
	public List<CommonVO> selectPostSiDoro(CommonVO vo) throws Exception{
		return selectList("common.selectPostSiDoro", vo);
	}
	
	/**
	 * 우편번호 조회 (도로)
	 * @param vo
	 * @return
	 * @throws Exception
	 */
	public List<CommonVO> selectPostDoro(CommonVO vo) throws Exception{
		return selectList("common.selectPostDoro", vo);
	}

	public List<CommonVO> selectPostDoro2(CommonVO vo) throws Exception{
		return selectList("common.selectPostDoro", vo);
	}
    /**
     * SMS or EMAL 발송대상자 List
     * @param 
     * @return
     */                 
    @SuppressWarnings("unchecked")
    public List<CommonVO> selectSMSendList(Map<String,Object> hmap) throws Exception{
        return selectList("common.selectSMSendList", hmap);
    }
    
    /**
     * SMS or 메일 발송 대상자 상세 정보
     * @param vo
     * @return
     */
    public CommonVO selectSMSendInfo(CommonVO vo) throws Exception{
        return selectOne("common.selectSMSendInfo", vo);
    }
    
    /**
     * SMS 발송
     * @param vo
     */
    public void smsSend(CommonVO vo){       
        update("common.smsSend", vo);
    }
    
    /**
     * SMS 발송 로그
     * @param vo
     */
    public void smsSendLog(CommonVO vo){        
        insert("common.smsSendLog", vo);
    }
    
    /**
     * EMAIL 발송
     * @param vo
     */
    public void mailSend(CommonVO vo){      
        insert("common.mailSend", vo);
    }
    
    /**
     * EMAIL 발송 로그
     * @param vo
     */
    public void mailSendLog(CommonVO vo) throws Exception {
        insert("common.mailSendLog", vo);
        
    }
    
    /**
     * SMS 발송이력 리스트
     * @param 
     * @return
     */                 
    @SuppressWarnings("unchecked")
    public List<CommonVO> smsHistoryListData(CommonVO vo) throws Exception{
        return selectList("common.smsHistoryListData", vo);
    }
    
    /**
     * 메일 발송이력 리스트
     * @param 
     * @return
     */                 
    @SuppressWarnings("unchecked")
    public List<CommonVO> mailHistoryListData(CommonVO vo) throws Exception{
        return selectList("common.mailHistoryListData", vo);
    }

    /**
     * 실사고객접촉내역 등록
     * @param 
     * @return
     */  
    public void insertCustomerConnect(CommonVO vo) {
        
        insert("common.insertCustomerConnect", vo);
    }

    /**
     * 동명이인 조회
     * @param 
     * @return
     */  
	public int searchNm(RMap rmap) throws Exception {
		return selectOne("common.searchNm", rmap);
	}
	
}