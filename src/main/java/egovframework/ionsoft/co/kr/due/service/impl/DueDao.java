package egovframework.ionsoft.co.kr.due.service.impl;

import java.util.ArrayList;

import org.apache.log4j.Logger;
import org.springframework.stereotype.Repository;

import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.core.EgovMybatisAbstractDAO;

/*********************************************************************************
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.due.service.impl
 * 파일명 : DueDao.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :본인확인서 관리
 * 수정내용 :
 **************************************************************************************
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Repository
public class DueDao extends EgovMybatisAbstractDAO{

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	/**
	 * 고객 번호(계좌번호를 가지고 조회)
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public DMap selectCustNo(RMap rmap) throws Exception{
		DMap dmap = selectOne("due.selectCustNo", rmap);
		return dmap;
	}
	
	/**
	 * 고객정보
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public DMap selectCustInfo(RMap rmap) throws Exception{
		DMap dmap = selectOne("due.selectCustInfo", rmap);
		return dmap;
	}
	
	/**
	 * 개인본인확인서조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public DMap selectPsnrDue(RMap rmap) throws Exception{
		DMap dmap = selectOne("due.selectPsnrDue", rmap);
		return dmap;
	}


	/**
	 * 개인본인확인서 등록
	 * @param vo
	 */
	public void insertPsnrDue(RMap rmap) throws Exception{
		insert("due.insertPsnrDue", rmap);
	}
	

	/**
	 * 개인본인확인서 수정
	 * @param rmap
	 * @throws Exception
	 */
	public void updatePsnrDue(RMap rmap) throws Exception{
		update("due.updatePsnrDue", rmap);
	}
	
	/**
	 * 개인본인확인서 로그등록
	 * @param vo
	 */
	public void insertPsnrDueLog(RMap rmap) throws Exception{
		insert("due.insertPsnrDueLog", rmap);
	}
	
	/**
	 * 개인 조세목적상 거주지 로그등록
	 * @param vo
	 */
	public void insertPsnrCntryDueLog(RMap rmap) throws Exception{
		insert("due.insertPsnrCntryDueLog", rmap);
	}

	/**
	 * 법인본인확인서 조회
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public DMap selectCropDue(RMap rmap) throws Exception{
		DMap dmap = selectOne("due.selectCropDue", rmap);
		return dmap;
	}


	/**
	 * 법인본인확인서 등록
	 * @param vo
	 */
	public void insertCropDue(RMap rmap) throws Exception{
		insert("due.insertCropDue", rmap);
	}
	

	/**
	 * 법인본인확인서 수정
	 * @param rmap
	 * @throws Exception
	 */
	public void updateCropDue(RMap rmap) throws Exception{
		update("due.updateCropDue", rmap);
	}
	
	
	
	/**
	 * 법인 실질적지배자 목록
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectCropDueList(RMap rmap) throws Exception{
		
		ArrayList<DMap> list = (ArrayList<DMap>) selectList("due.selectCropDueList", rmap);
		return list;
	}
	

	/**
	 * 법인 실질적지배자 등록
	 * @param rmap
	 * @throws Exception
	 */
	public void insertCropRlDue(RMap rmap) throws Exception{
		update("due.insertCropRlDue", rmap);
	}
	

	/**
	 * 법인 실질적지배자 삭제
	 * @param rmap
	 * @throws Exception
	 */
	public void deleteCropRlDue(RMap rmap) throws Exception{
		update("due.deleteCropRlDue", rmap);
	}
	
	
	
	
	

	/**
	 * 조세목적상 거주지 목록
	 * @param rmap
	 * @return
	 * @throws Exception
	 */
	public ArrayList<DMap> selectCntryDueList(RMap rmap) throws Exception{
		
		ArrayList<DMap> list  =  (ArrayList<DMap>) selectList("due.selectCntryDueList", rmap);
		return list;
	}
	
	/**
	 * 조세목적상 거주지 등록
	 * @param rmap
	 * @throws Exception
	 */
	public void insertCntryDue(RMap rmap) throws Exception{
		
		update("due.insertCntryDue", rmap);
	}
	
	/**
	 * 조세목적상 거주지 삭제
	 * @param rmap
	 * @throws Exception
	 */
	public void deleteCntryDue(RMap rmap) throws Exception{
		
		update("due.deleteCntryDue", rmap);
	}
}
