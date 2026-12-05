package egovframework.ionsoft.co.kr.report.web;

import java.io.PrintWriter;
import java.util.ArrayList;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.apache.log4j.Logger;
import org.json.simple.JSONObject;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.ConvertEngUtill;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.FileUtil;
import egovframework.ionsoft.co.kr.cmm.util.JSONUtil;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.cmm.util.RMapUtil;
import egovframework.ionsoft.co.kr.core.Constants;
import egovframework.ionsoft.co.kr.core.MessageUtil;
import egovframework.ionsoft.co.kr.report.service.EngService;
import egovframework.ionsoft.co.kr.report.service.MakeService;
import egovframework.ionsoft.co.kr.report.service.impl.MakeDao;
import egovframework.ionsoft.co.kr.system.service.UserVO;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.report.web
 * 파일명 : AcntController.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :보고서 제출 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Controller
public class AcnoController {

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	

	/**자원연결*/
	@Autowired
	private EngService engService;
	@Autowired
	private MakeDao makeDao;
	
	
	/**
	 * 목록
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/acno/listAcno.do")
	public String list(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);

		//Param전달
		System.out.println("RMAP = "+rmap);
		model.addAttribute("rmap", rmap);
		
		return "report/acno/acno_list";
	}	
	

	/**
	 * 보고(개인) 영문 데이타 조회
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/acno/acnoList.do")
	@ResponseBody  
	public JSONObject psnrListData(HttpServletRequest request) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);		
		
		//데이타 조회
		UserVO loginVo = (UserVO)request.getSession().getAttribute(Constants.ADMIN_SESSION_KEY);
		String s_authrcd =  loginVo.getAuthrCd();
		String s_brchcd =  loginVo.getBrchCd();
		
		System.out.println("rMap = "+rmap);
		
		
		if("STF_BR".equals(s_authrcd) || "MNG_BR".equals(s_authrcd) || "STF_CM".equals(s_authrcd)){
			rmap.put("s_brch_cd", s_brchcd);
		}
		
		ArrayList<DMap> list = engService.selectRptSts(rmap);
		
		//Paging Json형태로 반환
		return JSONUtil.toPagingObject(list);
	}
	/**
	 * 영문주소 일괄 변경 
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/acno/convertEngArry.do")
	@ResponseBody  
	public JSONObject convertEngArry(HttpServletRequest request) {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);		
		DMap dmap = new DMap();
		try{
			
			//데이타 조회
			UserVO loginVo = (UserVO)request.getSession().getAttribute(Constants.ADMIN_SESSION_KEY);
			String s_authrcd =  loginVo.getAuthrCd();
			String s_brchcd =  loginVo.getBrchCd();
			
			
			if("STF_BR".equals(s_authrcd) || "MNG_BR".equals(s_authrcd) || "STF_CM".equals(s_authrcd)){
				rmap.put("s_brch_cd", s_brchcd);
			}
			// convertEngArry
			
			String act = rmap.getDate("act")==null?"":rmap.getDate("act")+"";
	
			ResultCodeUtilVO resultVo = new ResultCodeUtilVO();
			resultVo.setResultCode("false");		
	
			//그리드파싱
			ArrayList<DMap> list = rmap.parseGridJson("update_data");
			
			
		 
			//사용여부 변경
			for(DMap item : list){
				RMap mm = new RMap();
				mm.put("rpt_ym", item.getString("rpt_ym"));
				mm.put("cust_no", item.getString("cust_no"));
				mm.put("cntry_cd", item.getString("cntry_cd"));
				mm.put("rpt_trty_dscd", item.getString("rpt_trty_dscd"));//cust_knd
				mm.put("cust_knd", item.getString("cust_knd"));//cust_knd
				System.out.println(" osa_adr"+ ConvertEngUtill.toEng(item.getString("osa_adr")));
				if("convert".equals(act)) {
					mm.put("osa_adr", ConvertEngUtill.toEng(item.getString("osa_adr")));//cust_knd
					engService.updateOSA_ADR(mm);
				}
	
				if("sort".equals(act)) {
					mm.put("osa_adr", ConvertEngUtill.toSort(item.getString("osa_adr")));//cust_knd
					engService.updateOSA_ADR(mm);
				} 
				
				//이전실사제외신청 삭제
			//	targetDao.deleteXcnRqs(rmap);
				
				//실사제외신청 등록
				System.out.println("RMAP="+mm);
	
				//ConvertEngUtill.toEng(
				//실사대상 상태값 없데이트
				rmap.put("p_type", "XCN_INSERT");
				rmap.put("p_cust_no", rmap.getString("cust_no"));
				rmap.put("p_rpt_ym", rmap.getString("rpt_ym"));
			//	targetStateDao.updateDdlgState(rmap);
			}
	
			
			dmap.put("resultCode","true");
			return JSONUtil.getMapToJSONObject(dmap);
			//Paging Json형태로 반환
		}catch(Exception e) {
			e.printStackTrace();
			return null;
		}
	}	

	/**
	 * 보고(개인) 영문 수정화면
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/acno/docUpdate.do")
	public String psnrUpdate(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//조회
		DMap dmap = engService.selectXmlDoc(rmap);
		System.out.println("dmap="+dmap);
		//Param전달
		model.addAttribute("dmap", dmap);
		model.addAttribute("rmap", rmap);
		return "report/acno/acc_doc_update";
	}

	/**
	 * 보고번호, 보고문서 번호 수정/백업
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/acno/docUpdateExecute.do")
	@ResponseBody
	public ResultCodeUtilVO psnrUpdateExecute(HttpServletRequest request) throws Exception {

		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//수정
		ResultCodeUtilVO entity = engService.updateMSG_NO(rmap);
		return entity;	
	}

	/**
	 * 보고(개인) 영문 수정화면
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/acno/xmlValidationCheck.do")
	@ResponseBody  
	public JSONObject xmlValidationCheck(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//조회
	//	DMap dmap = engService.xmlValidationCheck(rmap);

		ArrayList<DMap> list = engService.selectXMLValidationCheck(rmap);  ;//xmlValidationCheck(rmap);
		
		// System.out.println("dmap="+dmap);
		//Param전달
	//	model.addAttribute("dmap", dmap);
	//	model.addAttribute("rmap", rmap);

	//	dmap.put("resultCode","true");
		//Paging Json형태로 반환
		return JSONUtil.toPagingObject(list);
	}
	

	/**
	 * 보고(개인) 영문 수정화면
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/report/acno/rptSendYn.do")
	@ResponseBody  
	public ResultCodeUtilVO rptSend(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);

		ResultCodeUtilVO entity = new ResultCodeUtilVO();
		entity.setResultCode("false");
		//조회
		DMap dmap = new DMap();

		//그리드파싱
		ArrayList<DMap> list = rmap.parseGridJson("update_data");
		
		
	 
		//사용여부 변경
		for(DMap item : list){
			RMap mm = new RMap();
			mm.put("rpt_ym", item.getString("rpt_ym"));
			mm.put("cust_no", item.getString("cust_no"));
			mm.put("cntry_cd", item.getString("cntry_cd"));
			mm.put("rpt_trty_dscd", item.getString("rpt_trty_dscd"));//cust_knd
			mm.put("cust_knd", item.getString("cust_knd"));//cust_knd
			mm.put("in_all_empno", rmap.get("in_all_empno"));
			makeDao.updateRprtRslStcd(mm);//DMap dmap = engService.selectEngPsnr(rmap);
		// System.out.println("dmap="+dmap);resultCode == "true"
		}
		//Param전달
		model.addAttribute("dmap", dmap);
		model.addAttribute("rmap", rmap);

		entity.setResultCode("true");
		return entity;
	}
}
