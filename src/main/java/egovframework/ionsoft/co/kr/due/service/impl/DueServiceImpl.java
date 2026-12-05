package egovframework.ionsoft.co.kr.due.service.impl;

import java.util.ArrayList;

import javax.annotation.Resource;

import org.apache.log4j.Logger;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import egovframework.ionsoft.co.kr.cmm.EgovMessageSource;
import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.due.service.DueService;
import egovframework.ionsoft.co.kr.target.service.impl.TargetStateDao;

/********************************************************************
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.due.service.impl
 * 파일명 : DueServiceImpl.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :본인확인서 관리
 * 수정내용 :
 *************************************************************************
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Service
public class DueServiceImpl implements DueService {

	
	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	/**자원연결*/
	@Resource(name="egovMessageSource")
    EgovMessageSource egovMessageSource;
	
	@Autowired
	private DueDao dueDao;
	
	@Autowired
	private TargetStateDao targetStateDao;
	
	/**고객번호(계좌번호를 가지고 조회)*/
	@Override
	public DMap selectCustNo(RMap rmap) throws Exception {
		DMap dmap = dueDao.selectCustNo(rmap);
		return dmap;
	}

	/**고객정보*/
	@Override
	public DMap selectCustInfo(RMap rmap) throws Exception {
		DMap dmap = dueDao.selectCustInfo(rmap);
		//암호화컬럼 복호화
		if(dmap != null){
			dmap.castDecrypt("tel_no");			//전화번호
			dmap.castDecrypt("home_addr");		//주소
			dmap.castDecrypt("home_dtl_addr");	//상세주소
		}
		return dmap;
	}

	/**개인본인확인서 조회*/
	@Override
	public DMap selectPsnrDue(RMap rmap) throws Exception {
		DMap dmap = dueDao.selectPsnrDue(rmap);
		

		// common.searchPostData2 쿼리 구현 해야 함. 2020.06.15
		//암호화컬럼 복호화
		if(dmap != null){
			dmap.castDecrypt("base_addr");		//주소
			dmap.castDecrypt("dtl_addr");		//상세주소
			dmap.castDecrypt("tel_no");			//전화번호
			dmap.castDecrypt("res_base_addr");	//영문 주소
			dmap.castDecrypt("res_dtl_addr");	//영문 상세주소
		}
		
		return dmap;
	}


	/**개인본인확인서 등록*/
	@Override
	public ResultCodeUtilVO insertPsnrDue(RMap rmap) throws Exception {

		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");	
		
		
		//1 파라미터 이름 변경
		rmap.put("cust_no", rmap.getString("custNo"));
		rmap.put("cust_nm", rmap.getString("custNm"));
		rmap.put("birth_dt", rmap.getString("birthDt").replace("-", ""));
		rmap.put("post", rmap.getString("post"));
		rmap.put("base_addr", rmap.getEncrypt("baseAddr"));
		rmap.put("dtl_addr", rmap.getEncrypt("dtlAddr"));
		rmap.put("tel_no", rmap.getEncrypt("telNo"));
		rmap.put("us_live_knd", rmap.getString("usLiveKnd"));
		rmap.put("other_live_yn", rmap.getString("otherLiveYn"));
		rmap.put("not_live_yn", rmap.getString("notLiveYn"));
		rmap.put("cust_eng_nm", rmap.getString("custEngNm"));
		rmap.put("cust_fs_nm", rmap.getString("custFsNm"));
		rmap.put("cust_md_nm", rmap.getString("custMdNm"));
		rmap.put("cust_ls_nm", rmap.getString("custLsNm"));
		rmap.put("res_cntry_cd", rmap.getString("resCntryCd"));
		rmap.put("res_base_addr", rmap.getEncrypt("resBaseAddr"));
		rmap.put("res_dtl_addr", rmap.getEncrypt("resDtlAddr"));
		rmap.put("reprsnt_nm", rmap.getString("reprsntNm"));
		rmap.put("reprsnt_eng_nm", rmap.getString("reprsntEngNm"));
		rmap.put("reprsnt_fs_nm", rmap.getString("reprsntFsNm"));
		rmap.put("reprsnt_md_nm", rmap.getString("reprsntMdNm"));
		rmap.put("reprsnt_ls_nm", rmap.getString("reprsntLsNm"));
		
		//2.본인확인서 등록
		dueDao.insertPsnrDue(rmap);
	
		//3.조세목적상 거주지 삭제
		dueDao.deleteCntryDue(rmap);

		//4.조세목적상 거주지 등록
		int list_size = rmap.getInt("list_size", 0);
		for(int i = 0; i < list_size; i++){
			
			rmap.put("rl_seq", (i+1));
			rmap.put("tax_cntry_cd", rmap.getString("list_" + i + "_taxCntryCd"));
			rmap.put("tin_no", rmap.getString("list_" + i + "_tinNo"));
			rmap.put("unrpt_knd", rmap.getString("list_" + i + "_unrptKnd"));
			rmap.put("unrpt_rsn", rmap.getString("list_" + i + "_unrptRsn"));
			rmap.put("order_num", (i+1));

			//조세목적상 거주지 등록
			dueDao.insertCntryDue(rmap);
		}
		
		//5.실사대상 상태값 없데이트
		rmap.put("p_type", "DUE");
		rmap.put("p_cust_no", rmap.getString("cust_no"));
		rmap.put("p_rpt_ym", "000000");
		targetStateDao.updateDdlgState(rmap);
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.insert"));
		return resultVo;
	}


	/**개인본인확인서 수정*/
	@Override
	public ResultCodeUtilVO updatePsnrDue(RMap rmap) throws Exception {

		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");

		//1 파라미터 이름 변경
		rmap.put("cust_no", rmap.getString("custNo"));
		rmap.put("cust_nm", rmap.getString("custNm"));
		rmap.put("birth_dt", rmap.getString("birthDt").replace("-", ""));
		rmap.put("post", rmap.getString("post"));
		rmap.put("base_addr", rmap.getEncrypt("baseAddr"));
		rmap.put("dtl_addr", rmap.getEncrypt("dtlAddr"));
		rmap.put("tel_no", rmap.getEncrypt("telNo"));
		rmap.put("us_live_knd", rmap.getString("usLiveKnd"));
		rmap.put("other_live_yn", rmap.getString("otherLiveYn"));
		rmap.put("not_live_yn", rmap.getString("notLiveYn"));
		rmap.put("cust_eng_nm", rmap.getString("custEngNm"));
		rmap.put("cust_fs_nm", rmap.getString("custFsNm"));
		rmap.put("cust_md_nm", rmap.getString("custMdNm"));
		rmap.put("cust_ls_nm", rmap.getString("custLsNm"));
		rmap.put("res_cntry_cd", rmap.getString("resCntryCd"));
		rmap.put("res_base_addr", rmap.getEncrypt("resBaseAddr"));
		rmap.put("res_dtl_addr", rmap.getEncrypt("resDtlAddr"));
		rmap.put("reprsnt_nm", rmap.getString("reprsntNm"));
		rmap.put("reprsnt_eng_nm", rmap.getString("reprsntEngNm"));
		rmap.put("reprsnt_fs_nm", rmap.getString("reprsntFsNm"));
		rmap.put("reprsnt_md_nm", rmap.getString("reprsntMdNm"));
		rmap.put("reprsnt_ls_nm", rmap.getString("reprsntLsNm"));
		
		
		//2.본인확인서 로그 등록
		dueDao.insertPsnrDueLog(rmap);
		
		//3.조세목적상 거주지 로그 등록
		dueDao.insertPsnrCntryDueLog(rmap);
		
		//4.본인확인서 수정
		dueDao.updatePsnrDue(rmap);
		
		//5.조세목적상 거주지 삭제
		dueDao.deleteCntryDue(rmap);
		
		//6.조세목적상 거주지 등록
		int list_size = rmap.getInt("list_size", 0);
		for(int i = 0; i < list_size; i++){
			
			rmap.put("rl_seq", 0);
			rmap.put("tax_cntry_cd", rmap.getString("list_" + i + "_taxCntryCd"));
			rmap.put("tin_no", rmap.getString("list_" + i + "_tinNo"));
			rmap.put("unrpt_knd", rmap.getString("list_" + i + "_unrptKnd"));
			rmap.put("unrpt_rsn", rmap.getString("list_" + i + "_unrptRsn"));
			rmap.put("order_num", (i+1));

			//조세목적상 거주지 등록
			dueDao.insertCntryDue(rmap);
		}
		
		
		//7.실사대상 상태값 없데이트
		rmap.put("p_type", "DUE");
		rmap.put("p_cust_no", rmap.getString("cust_no"));
		rmap.put("p_rpt_ym", "000000");
		targetStateDao.updateDdlgState(rmap);
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.update"));
		return resultVo;
	}
	
	/**법인본인확인서 조회*/
	@Override
	public DMap selectCropDue(RMap rmap) throws Exception {
		DMap dmap = dueDao.selectCropDue(rmap);

		//암호화컬럼 복호화
		if(dmap != null){
			dmap.castDecrypt("base_addr");		//주소
			dmap.castDecrypt("dtl_addr");		//상세주소
		}
		
		return dmap;
	}

	/**법인본인확인서 등록*/
	@Override
	public ResultCodeUtilVO insertCropDue(RMap rmap) throws Exception {

		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");	
		
		//1 파라미터 이름 변경
		rmap.put("cust_no", rmap.getString("custNo"));
		rmap.put("cust_nm", rmap.getString("custNm"));
		rmap.put("cust_eng_nm", rmap.getString("custEngNm"));
		rmap.put("cntry_cd", rmap.getString("cntryCd0"));
		rmap.put("post", "");
		rmap.put("base_addr", rmap.getEncrypt("baseAddr"));
		rmap.put("dtl_addr", rmap.getEncrypt("dtlAddr"));
		rmap.put("res_us_yn", rmap.getString("resUsYn"));
		rmap.put("co_fin_yn", rmap.getString("coFinYn"));
		rmap.put("psv_unfin_yn", rmap.getString("psvUnfinYn"));
		rmap.put("res_fin_knd", rmap.getString("resFinKnd"));
		rmap.put("rl_rlr_yn", rmap.getString("rlRlrYn"));
		rmap.put("irs_rgs_yn", rmap.getString("irsRgsYn"));
		rmap.put("fatca_acc_hold", rmap.getString("fatcaAccHold"));
		rmap.put("crs_acc_hold", rmap.getString("crsAccHold"));
		rmap.put("intn_ftc_yn", rmap.getString("intnFtcYn"));
		
		
		//사업자 등록번호
		String rnm_no_1 = rmap.getString("rnmNo1");
		String rnm_no_2 = rmap.getString("rnmNo2");
		String rnm_no_3 = rmap.getString("rnmNo3");
		String rnm_no = rnm_no_1 + "-" + rnm_no_2 + "-" + rnm_no_3;
		rmap.put("rnm_no", rnm_no);
		
		//법인 등록번호
		String cpr_no_1 = rmap.getString("cprNo1");
		String cpr_no_2 = rmap.getString("cprNo2");
		String cpr_no = cpr_no_1 + "-" + cpr_no_2;
		rmap.put("cpr_no", cpr_no);
		
		//전화번호
		String tel_no_0 = rmap.getString("telNo0");
		String tel_no_1 = rmap.getString("telNo1");
		String tel_no_2 = rmap.getString("telNo2");
		String tel_no_3 = rmap.getString("telNo3");
		String tel_no = tel_no_0 + "-" + tel_no_1 + "-" + tel_no_2 + "-" + tel_no_3;
		rmap.put("tel_no", tel_no);
		
		
		//해당되지 않는 코드는 99번 해당없음을 넣음
		//나-3
		rmap.put("res_reprs_rpt_yn", rmap.getString("resReprsRptYn"));
		if(!rmap.getString("resReprsRptYn").equals("Y")){
			rmap.put("res_reprs_rpt_knd", "99");
		}else{
			rmap.put("res_reprs_rpt_knd", rmap.getString("resReprsRptKnd"));
		}
		
		//나-4
		rmap.put("atv_unfin_yn", rmap.getString("atvUnfinYn"));
		if(!rmap.getString("atvUnfinYn").equals("Y")){
			rmap.put("atv_unfin_knd", "99");
		}else{
			rmap.put("atv_unfin_knd", rmap.getString("atvUnfinKnd"));
		}
		
		//나-6
		rmap.put("rpt_unsub_yn", rmap.getString("rptUnsubYn"));
		if(!rmap.getString("rptUnsubYn").equals("Y")){
			rmap.put("rpt_unsub_knd", "99");
		}else{
			rmap.put("rpt_unsub_knd", rmap.getString("rptUnsubKnd"));
		}
		
		//나-7 글로벌금융회사등록번호(GIIN)
		String irs_giin_no = "";
		if(!rmap.getString("irsGiinNo1").equals("") &&
				!rmap.getString("irsGiinNo2").equals("") &&
				!rmap.getString("irsGiinNo3").equals("") &&
				!rmap.getString("irsGiinNo4").equals("") &&
				!rmap.getString("irsGiinNo5").equals("") &&
				!rmap.getString("irsGiinNo6").equals("") &&
				!rmap.getString("irsGiinNo7").equals("") &&
				!rmap.getString("irsGiinNo8").equals("") &&
				!rmap.getString("irsGiinNo9").equals("") &&
				!rmap.getString("irsGiinNo10").equals("") &&
				!rmap.getString("irsGiinNo11").equals("") &&
				!rmap.getString("irsGiinNo12").equals("") &&
				!rmap.getString("irsGiinNo13").equals("") &&
				!rmap.getString("irsGiinNo14").equals("") &&
				!rmap.getString("irsGiinNo15").equals("") &&
				!rmap.getString("irsGiinNo16").equals("")
				){
			String irs_giin_no_1 = rmap.getString("irsGiinNo1");
			String irs_giin_no_2 = rmap.getString("irsGiinNo2");
			String irs_giin_no_3 = rmap.getString("irsGiinNo3");
			String irs_giin_no_4 = rmap.getString("irsGiinNo4");
			String irs_giin_no_5 = rmap.getString("irsGiinNo5");
			String irs_giin_no_6 = rmap.getString("irsGiinNo6");
			String irs_giin_no_7 = rmap.getString("irsGiinNo7");
			String irs_giin_no_8 = rmap.getString("irsGiinNo8");
			String irs_giin_no_9 = rmap.getString("irsGiinNo9");
			String irs_giin_no_10 = rmap.getString("irsGiinNo10");
			String irs_giin_no_11 = rmap.getString("irsGiinNo11");
			String irs_giin_no_12 = rmap.getString("irsGiinNo12");
			String irs_giin_no_13 = rmap.getString("irsGiinNo13");
			String irs_giin_no_14 = rmap.getString("irsGiinNo14");
			String irs_giin_no_15 = rmap.getString("irsGiinNo15");
			String irs_giin_no_16 = rmap.getString("irsGiinNo16");
			
			irs_giin_no = irs_giin_no_1 + irs_giin_no_2 + irs_giin_no_3 + irs_giin_no_4 + irs_giin_no_5 + irs_giin_no_6 + ".";
			irs_giin_no += irs_giin_no_7 + irs_giin_no_8 + irs_giin_no_9 + irs_giin_no_10 + irs_giin_no_11 + ".";
			irs_giin_no += irs_giin_no_12 + irs_giin_no_13 + ".";
			irs_giin_no += irs_giin_no_14 + irs_giin_no_15 + irs_giin_no_16;
		}
		rmap.put("irs_giin_no", irs_giin_no);
		
		//B-6-e
		rmap.put("fatca_irs_unrpt_yn", rmap.getString("fatcaIrsUnrptYn"));
		if(!rmap.getString("fatcaIrsUnrptYn").equals("Y")){
			rmap.put("fatca_irs_unrpt_cd", "99");
		}else{
			rmap.put("fatca_irs_unrpt_cd", rmap.getString("fatcaIrsUnrptCd"));
		}
		
		//B-6-f
		rmap.put("crs_irs_unrpt_yn", rmap.getString("crsIrsUnrptYn"));
		if(!rmap.getString("crsIrsUnrptYn").equals("Y")){
			rmap.put("crs_irs_unrpt_cd", "99");
		}else{
			rmap.put("crs_irs_unrpt_cd", rmap.getString("crsIrsUnrptCd"));
		}
		
		//2.법인본인확인서 등록
		dueDao.insertCropDue(rmap);
		
		
		//3.조세목적상 거주지 삭제
		dueDao.deleteCntryDue(rmap);
		

		//4.법인 조세목적상 거주지 등록
		int order_due = 0;
		for(int i = 0; i < 3; i++){
			if(!rmap.getString("taxCntryCd0" + (i+1)).equals("")){
				order_due++;
				rmap.put("rl_seq", 0);	//법인은 "0"으로 등록
				rmap.put("tax_cntry_cd", rmap.getString("taxCntryCd0" + (i+1)));
				rmap.put("tin_no", rmap.getString("tinNo0" + (i+1)));
				rmap.put("unrpt_knd", rmap.getString("unrptKnd0" + (i+1)));
				rmap.put("unrpt_rsn", rmap.getString("unrptRsn0"));
				rmap.put("order_num", order_due);
				
				//조세목적상 거주지 등록
				dueDao.insertCntryDue(rmap);
			}
		}
		
		
		//5.실질적지배자 삭제
		dueDao.deleteCropRlDue(rmap);
		
		//6.실질적지배자 등록
		int order_rl = 0;
		for(int i = 0; i < 2; i++){
			if(!rmap.getString("custLsNm" + (i+1)).equals("")){
				order_rl++;
				rmap.put("rl_seq", order_rl);
				rmap.put("cust_nm", rmap.getString("custFsNm" + (i+1)) + " " +  rmap.getString("custLsNm" + (i+1)));
				rmap.put("birth_dt", rmap.getString("birthDt" + (i+1)).replace("-", ""));
				rmap.put("cust_eng_nm", rmap.getString("custFsNm" + (i+1)) + " " +  rmap.getString("custLsNm" + (i+1)));
				rmap.put("cust_fs_nm", rmap.getString("custFsNm" + (i+1)));
				rmap.put("cust_md_nm", rmap.getString("custMdNm" + (i+1)));
				rmap.put("cust_ls_nm", rmap.getString("custLsNm" + (i+1)));
				rmap.put("rl_owner_knd", "");
				rmap.put("cntry_cd", rmap.getString("cntryCd" + (i+1)));
				rmap.put("birth_cntry", rmap.getString("birthCntry" + (i+1)));
				rmap.put("base_addr", rmap.getEncrypt("baseAddr" + (i+1)));
				rmap.put("dtl_addr", rmap.getEncrypt("dtlAddr" + (i+1)));
				rmap.put("cust_knd", rmap.getString("custKnd" + (i+1)));
				
				//실질적지배자 등록
				dueDao.insertCropRlDue(rmap);
				
				
				//조세목적상 거주지 등록
				int order_cntry = 0;
				for(int j = 0; j < 2; j++){
					if(!rmap.getString("taxCntryCd" + (i+1) + "" + (j+1)).equals("")){
						order_cntry++;
						rmap.put("rl_seq", order_rl);
						rmap.put("tax_cntry_cd", rmap.getString("taxCntryCd" + (i+1) + "" + (j+1)));
						rmap.put("tin_no", rmap.getString("tinNo" + (i+1) + "" + (j+1)));
						rmap.put("unrpt_knd", rmap.getString("unrptKnd" + (i+1) + "" + (j+1)));
						rmap.put("unrpt_rsn", rmap.getString("unrptRsn" + (i+1)));
						rmap.put("order_num", order_cntry);
						
						//조세목적상 거주지 등록
						dueDao.insertCntryDue(rmap);
					}
				}
			}
		}
		

		
		
		//7.실사대상 상태값 없데이트
		rmap.put("p_type", "DUE");
		rmap.put("p_cust_no", rmap.getString("cust_no"));
		rmap.put("p_rpt_ym", "000000");
		targetStateDao.updateDdlgState(rmap);
		
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.insert"));
		return resultVo;
	}

	/**법인본인확인서 수정*/
	@Override
	public ResultCodeUtilVO updateCropDue(RMap rmap) throws Exception {

		ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
		resultVo.setResultCode("false");

		
		//1 파라미터 이름 변경
		rmap.put("cust_no", rmap.getString("custNo"));
		rmap.put("cust_nm", rmap.getString("custNm"));
		rmap.put("cust_eng_nm", rmap.getString("custEngNm"));
		rmap.put("cntry_cd", rmap.getString("cntryCd0"));
		rmap.put("post", "");
		rmap.put("base_addr", rmap.getEncrypt("baseAddr"));
		rmap.put("dtl_addr", rmap.getEncrypt("dtlAddr"));
		rmap.put("res_us_yn", rmap.getString("resUsYn"));
		rmap.put("co_fin_yn", rmap.getString("coFinYn"));
		rmap.put("psv_unfin_yn", rmap.getString("psvUnfinYn"));
		rmap.put("res_fin_knd", rmap.getString("resFinKnd"));
		rmap.put("rl_rlr_yn", rmap.getString("rlRlrYn"));
		rmap.put("irs_rgs_yn", rmap.getString("irsRgsYn"));
		rmap.put("fatca_acc_hold", rmap.getString("fatcaAccHold"));
		rmap.put("crs_acc_hold", rmap.getString("crsAccHold"));
		rmap.put("intn_ftc_yn", rmap.getString("intnFtcYn"));
		
		
		//사업자 등록번호
		String rnm_no_1 = rmap.getString("rnmNo1");
		String rnm_no_2 = rmap.getString("rnmNo2");
		String rnm_no_3 = rmap.getString("rnmNo3");
		String rnm_no = rnm_no_1 + "-" + rnm_no_2 + "-" + rnm_no_3;
		rmap.put("rnm_no", rnm_no);
		
		//법인 등록번호
		String cpr_no_1 = rmap.getString("cprNo1");
		String cpr_no_2 = rmap.getString("cprNo2");
		String cpr_no = cpr_no_1 + "-" + cpr_no_2;
		rmap.put("cpr_no", cpr_no);
		
		//전화번호
		String tel_no_0 = rmap.getString("telNo0");
		String tel_no_1 = rmap.getString("telNo1");
		String tel_no_2 = rmap.getString("telNo2");
		String tel_no_3 = rmap.getString("telNo3");
		String tel_no = tel_no_0 + "-" + tel_no_1 + "-" + tel_no_2 + "-" + tel_no_3;
		rmap.put("tel_no", tel_no);
		
		
		
		//해당되지 않는 코드는 99번 해당없음을 넣음
		//나-3
		rmap.put("res_reprs_rpt_yn", rmap.getString("resReprsRptYn"));
		if(!rmap.getString("resReprsRptYn").equals("Y")){
			rmap.put("res_reprs_rpt_knd", "99");
		}else{
			rmap.put("res_reprs_rpt_knd", rmap.getString("resReprsRptKnd"));
		}
		
		//나-4
		rmap.put("atv_unfin_yn", rmap.getString("atvUnfinYn"));
		if(!rmap.getString("atvUnfinYn").equals("Y")){
			rmap.put("atv_unfin_knd", "99");
		}else{
			rmap.put("atv_unfin_knd", rmap.getString("atvUnfinKnd"));
		}
		
		//나-6
		rmap.put("rpt_unsub_yn", rmap.getString("rptUnsubYn"));
		if(!rmap.getString("rptUnsubYn").equals("Y")){
			rmap.put("rpt_unsub_knd", "99");
		}else{
			rmap.put("rpt_unsub_knd", rmap.getString("rptUnsubKnd"));
		}
		
		//나-7 글로벌금융회사등록번호(GIIN)
		String irs_giin_no = "";
		if(!rmap.getString("irsGiinNo1").equals("") &&
				!rmap.getString("irsGiinNo2").equals("") &&
				!rmap.getString("irsGiinNo3").equals("") &&
				!rmap.getString("irsGiinNo4").equals("") &&
				!rmap.getString("irsGiinNo5").equals("") &&
				!rmap.getString("irsGiinNo6").equals("") &&
				!rmap.getString("irsGiinNo7").equals("") &&
				!rmap.getString("irsGiinNo8").equals("") &&
				!rmap.getString("irsGiinNo9").equals("") &&
				!rmap.getString("irsGiinNo10").equals("") &&
				!rmap.getString("irsGiinNo11").equals("") &&
				!rmap.getString("irsGiinNo12").equals("") &&
				!rmap.getString("irsGiinNo13").equals("") &&
				!rmap.getString("irsGiinNo14").equals("") &&
				!rmap.getString("irsGiinNo15").equals("") &&
				!rmap.getString("irsGiinNo16").equals("")
				){
			String irs_giin_no_1 = rmap.getString("irsGiinNo1");
			String irs_giin_no_2 = rmap.getString("irsGiinNo2");
			String irs_giin_no_3 = rmap.getString("irsGiinNo3");
			String irs_giin_no_4 = rmap.getString("irsGiinNo4");
			String irs_giin_no_5 = rmap.getString("irsGiinNo5");
			String irs_giin_no_6 = rmap.getString("irsGiinNo6");
			String irs_giin_no_7 = rmap.getString("irsGiinNo7");
			String irs_giin_no_8 = rmap.getString("irsGiinNo8");
			String irs_giin_no_9 = rmap.getString("irsGiinNo9");
			String irs_giin_no_10 = rmap.getString("irsGiinNo10");
			String irs_giin_no_11 = rmap.getString("irsGiinNo11");
			String irs_giin_no_12 = rmap.getString("irsGiinNo12");
			String irs_giin_no_13 = rmap.getString("irsGiinNo13");
			String irs_giin_no_14 = rmap.getString("irsGiinNo14");
			String irs_giin_no_15 = rmap.getString("irsGiinNo15");
			String irs_giin_no_16 = rmap.getString("irsGiinNo16");
			
			irs_giin_no = irs_giin_no_1 + irs_giin_no_2 + irs_giin_no_3 + irs_giin_no_4 + irs_giin_no_5 + irs_giin_no_6 + ".";
			irs_giin_no += irs_giin_no_7 + irs_giin_no_8 + irs_giin_no_9 + irs_giin_no_10 + irs_giin_no_11 + ".";
			irs_giin_no += irs_giin_no_12 + irs_giin_no_13 + ".";
			irs_giin_no += irs_giin_no_14 + irs_giin_no_15 + irs_giin_no_16;
		}
		rmap.put("irs_giin_no", irs_giin_no);
		
		//B-6-e
		rmap.put("fatca_irs_unrpt_yn", rmap.getString("fatcaIrsUnrptYn"));
		if(!rmap.getString("fatcaIrsUnrptYn").equals("Y")){
			rmap.put("fatca_irs_unrpt_cd", "99");
		}else{
			rmap.put("fatca_irs_unrpt_cd", rmap.getString("fatcaIrsUnrptCd"));
		}
		
		//B-6-f
		rmap.put("crs_irs_unrpt_yn", rmap.getString("crsIrsUnrptYn"));
		if(!rmap.getString("crsIrsUnrptYn").equals("Y")){
			rmap.put("crs_irs_unrpt_cd", "99");
		}else{
			rmap.put("crs_irs_unrpt_cd", rmap.getString("crsIrsUnrptCd"));
		}
		
		//2.법인본인확인서 수정
		dueDao.updateCropDue(rmap);
		
		
		//3.조세목적상 거주지 삭제
		dueDao.deleteCntryDue(rmap);
		

		//4.법인 조세목적상 거주지 등록
		int order_due = 0;
		for(int i = 0; i < 3; i++){
			if(!rmap.getString("taxCntryCd0" + (i+1)).equals("")){
				order_due++;
				rmap.put("rl_seq", 0);	//법인은 "0"으로 등록
				rmap.put("tax_cntry_cd", rmap.getString("taxCntryCd0" + (i+1)));
				rmap.put("tin_no", rmap.getString("tinNo0" + (i+1)));
				rmap.put("unrpt_knd", rmap.getString("unrptKnd0" + (i+1)));
				rmap.put("unrpt_rsn", rmap.getString("unrptRsn0"));
				rmap.put("order_num", order_due);
				
				//조세 목적상 거주지 등록
				dueDao.insertCntryDue(rmap);
			}
		}
		
		
		//5.실질적 지배자 삭제
		dueDao.deleteCropRlDue(rmap);
		
		//6.실질적 지배자 등록
		int order_rl = 0;
		for(int i = 0; i < 2; i++){
			if(!rmap.getString("custLsNm" + (i+1)).equals("")){
				order_rl++;
				rmap.put("rl_seq", order_rl);
				rmap.put("cust_nm", rmap.getString("custFsNm" + (i+1)) + " " +  rmap.getString("custLsNm" + (i+1)));
				rmap.put("birth_dt", rmap.getString("birthDt" + (i+1)).replace("-", ""));
				rmap.put("cust_eng_nm", rmap.getString("custFsNm" + (i+1)) + " " +  rmap.getString("custLsNm" + (i+1)));
				rmap.put("cust_fs_nm", rmap.getString("custFsNm" + (i+1)));
				rmap.put("cust_md_nm", rmap.getString("custMdNm" + (i+1)));
				rmap.put("cust_ls_nm", rmap.getString("custLsNm" + (i+1)));
				rmap.put("rl_owner_knd", "");
				rmap.put("cntry_cd", rmap.getString("cntryCd" + (i+1)));
				rmap.put("birth_cntry", rmap.getString("birthCntry" + (i+1)));
				rmap.put("base_addr", rmap.getEncrypt("baseAddr" + (i+1)));
				rmap.put("dtl_addr", rmap.getEncrypt("dtlAddr" + (i+1)));
				rmap.put("cust_knd", rmap.getString("custKnd" + (i+1)));
				rmap.put("birth_cntry", rmap.getString("birthCntry" + (i+1)));
				
				
				//실질적지배자 등록
				dueDao.insertCropRlDue(rmap);
				
				
				//조세목적상 거주지 등록
				int order_cntry = 0;
				for(int j = 0; j < 2; j++){
					if(!rmap.getString("taxCntryCd" + (i+1) + "" + (j+1)).equals("")){
						order_cntry++;
						rmap.put("rl_seq", order_rl);
						rmap.put("tax_cntry_cd", rmap.getString("taxCntryCd" + (i+1) + "" + (j+1)));
						rmap.put("tin_no", rmap.getString("tinNo" + (i+1) + "" + (j+1)));
						rmap.put("unrpt_knd", rmap.getString("unrptKnd" + (i+1) + "" + (j+1)));
						rmap.put("unrpt_rsn", rmap.getString("unrptRsn" + (i+1)));
						rmap.put("order_num", order_cntry);
						
						//조세목적상 거주지 등록
						dueDao.insertCntryDue(rmap);
					}
				}
			}
		}
		
		
		//7.실사 대상 상태값 없데이트
		rmap.put("p_type", "DUE");
		rmap.put("p_cust_no", rmap.getString("cust_no"));
		rmap.put("p_rpt_ym", "000000");
		targetStateDao.updateDdlgState(rmap);
		
		resultVo.setResultCode("true");
		resultVo.setResultMsg(egovMessageSource.getMessage("success.common.update"));
		return resultVo;
	}
	
	/**법인 실질적지배자 목록*/
	@Override
	public ArrayList<DMap> selectCropDueList(RMap rmap) throws Exception {
		
		ArrayList<DMap> list = dueDao.selectCropDueList(rmap);
		for(int i = 0; i < list.size(); i++){
			DMap tmp = list.get(i);
			tmp.castDecrypt("base_addr");
			tmp.castDecrypt("dtl_addr");
			list.set(i, tmp);
		}
		return list;
	}

	/**조세목적상 거주지 목록*/
	@Override
	public ArrayList<DMap> selectCntryDueList(RMap rmap) throws Exception {

		ArrayList<DMap> list = dueDao.selectCntryDueList(rmap);
		return list;
	}
}















