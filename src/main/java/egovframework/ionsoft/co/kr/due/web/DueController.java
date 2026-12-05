package egovframework.ionsoft.co.kr.due.web;

import java.util.ArrayList;

import javax.servlet.http.HttpServletRequest;

import org.apache.log4j.Logger;
import org.json.simple.JSONObject;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;

import egovframework.ionsoft.co.kr.cmm.ResultCodeUtilVO;
import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.JSONUtil;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.cmm.util.RMapUtil;
import egovframework.ionsoft.co.kr.due.service.DueService;

/************************************************************************************************
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.due.web
 * 파일명 : DueController.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :본인확인서 관리
 * 수정내용 :                                   
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Controller
public class DueController {

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	/**자원연결*/
	@Autowired
	private DueService dueService;
	
	/**
	 * 고객번호 조회
	 * @param request
	 * @return                             
	 * @throws Exception
	 */
	@RequestMapping(value="/due/due/selectCustNo.do")
	@ResponseBody  
	public JSONObject selectCustNo(HttpServletRequest request) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		DMap dmap = null;
		//고객번호가 없고 계좌번호만 있는경우
		if(!rmap.getString("s_ac_no").equals("")){
			
			//계좌번호초기화
			rmap.put("s_cust_no", "");
			
			//계좌번호를 가지고 고객번호 조회
			dmap = dueService.selectCustNo(rmap);
			
			//고객번호가 없는경우
			if(dmap == null || dmap.getString("cust_no").equals("")){
				dmap = new DMap();
				dmap.put("cust_no", "");
			}
		}
		
		//Json형태로 반환
		return JSONUtil.getMapToJSONObject(dmap);
	}
	
	
	/**
	 * 개인본인확인서
	 * @param request
	 * @param model
	 * @return                                    
	 * @throws Exception
	 */
	@RequestMapping(value="/due/duepsnr/list.do")
	public String list(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//고객번호가 있는경우
		if(!rmap.getString("s_cust_no").equals("")){
			
			//고객조회
			DMap cust = dueService.selectCustInfo(rmap);
			
			if(cust == null || cust.getString("cust_no").equals("")){
				//고객이 존재하지 않는경우
				rmap.put("s_due_state", "CUST_EMPTY");
			}else{
				
				if(cust.getString("cust_knd").equals("1") || cust.getString("cust_knd").equals("3")){
					//개인고객 
					if(cust.getInt("cust_due_cnt", 0) > 0){
						//본인확인서 존재
						rmap.put("s_due_state", "PSNR_DUE_UPDATE");
					}else{
						//본인확인서 미존재
						rmap.put("s_due_state", "PSNR_DUE_INSERT");
					}
				}else{
					//법인고객
					if(cust.getInt("reprs_due_cnt", 0) > 0){
						//본인확인서 존재
						rmap.put("s_due_state", "CROP_DUE_UPDATE");
					}else{
						//본인확인서 미존재
						rmap.put("s_due_state", "CROP_DUE_INSERT");
					}
				}
				
				//고객명재지정
				rmap.put("s_cust_nm", cust.getString("cust_nm"));
			}
		}


		//Param전달
		model.addAttribute("rmap", rmap);
		return "due/due/duepsnr_list";
	}
	
	/**
	 * 법인본인확인서
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/due/duecrop/list.do")
	public String list2(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//고객번호가 있는경우
		if(!rmap.getString("s_cust_no").equals("")){
			
			//고객조회
			DMap cust = dueService.selectCustInfo(rmap);
			System.out.println("cust="+cust);
			if(cust == null || cust.getString("cust_no").equals("")){
				//고객이 존재하지 않는경우
				rmap.put("s_due_state", "CUST_EMPTY");
			}else{
				
				if(cust.getString("cust_knd").equals("1") || cust.getString("cust_knd").equals("3")){
					//개인고객                                
					if(cust.getInt("cust_due_cnt", 0) > 0){
						//본인확인서 존재                 
						rmap.put("s_due_state", "PSNR_DUE_UPDATE");
					}else{
						//본인확인서 미존재                      
						rmap.put("s_due_state", "PSNR_DUE_INSERT");
					}
				}else{
					//법인고객
					if(cust.getInt("reprs_due_cnt", 0) > 0){
						//본인확인서 존재
						rmap.put("s_due_state", "CROP_DUE_UPDATE");
					}else{
						//본인확인서 미존재
						rmap.put("s_due_state", "CROP_DUE_INSERT");
					}
				}
				
				//고객명 재지정
				rmap.put("s_cust_nm", cust.getString("cust_nm"));
			}
		}
		
		System.out.println("test");
		//Param전달                 
		model.addAttribute("rmap", rmap);
		return "due/due/duecrop_list";
	}
	
	
	/**
	 * 본인확인서 임시화면
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/due/due/psnrblank.do")
	public String psnrblank(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//Param전달
		model.addAttribute("rmap", rmap);
		return "due/due/due_psnr_blank";
	}
	
	/**
	 * 법인 본인확인서 임시화면
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/due/due/cropblank.do")
	public String cropblank(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//Param전달
		model.addAttribute("rmap", rmap);
		return "due/due/due_crop_blank";
	}
	
	
	/**
	 * 개인본인확인서 등록페이지
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/due/due/psnr/insert.do")
	public String psnrInsert(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//Param전달
		model.addAttribute("rmap", rmap);
		return "due/due/due_psnr_insert";
	}
	
	
	/**
	 * 개인본인확인서 등록
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/due/due/psnr/insertExecute.do")
	@ResponseBody
	public ResultCodeUtilVO psnrInsertExecute(HttpServletRequest request) throws Exception {

		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//수정
		ResultCodeUtilVO entity = dueService.insertPsnrDue(rmap);
		return entity;	
	}
	

	/**
	 * 개인본인확인서 수정페이지
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/due/due/psnr/update.do")
	public String psnrUpdate(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		
		//Param전달
		model.addAttribute("rmap", rmap);
		return "due/due/due_psnr_update";
	}
	
	
	/**
	 * 개인본인확인서 정보 조회
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/due/due/duePsnrData.do")
	@ResponseBody  
	public JSONObject duePsnrData(HttpServletRequest request) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);

		//고객조회
		DMap cust = dueService.selectPsnrDue(rmap);
		
		//조세목적상 거주지 조회
		ArrayList<DMap> list = dueService.selectCntryDueList(rmap);
		if(list != null){
			for(int i = 0; i < list.size(); i++){
				cust.put("list_" + (i+1), list.get(i));
			}
		}
		
		//Json형태로 반환
		return JSONUtil.getMapToJSONObject(cust);
	}
	
	
	/**
	 * 개인본인확인서 수정
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/due/due/psnr/updateExecute.do")
	@ResponseBody
	public ResultCodeUtilVO psnrUpdateExecute(HttpServletRequest request) throws Exception {

		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//수정
		ResultCodeUtilVO entity = dueService.updatePsnrDue(rmap);
		return entity;	
	}
	
	/**
	 * 법인본인확인서 등록페이지
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/due/due/crop/insert.do")
	public String cropInsert(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//Param전달
		model.addAttribute("rmap", rmap);
		return "due/due/due_crop_insert";
	}
	
	
	/**
	 * 법인본인확인서 등록
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/due/due/crop/insertExecute.do")
	@ResponseBody
	public ResultCodeUtilVO cropInsertExecute(HttpServletRequest request) throws Exception {

		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//수정
		ResultCodeUtilVO entity = dueService.insertCropDue(rmap);
		return entity;	
	}
	

	/**
	 * 법인본인확인서 수정페이지
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/due/due/crop/update.do")
	public String cropUpdate(HttpServletRequest request,  ModelMap model) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		
		//Param전달
		model.addAttribute("rmap", rmap);
		return "due/due/due_crop_update";
	}
	
	
	/**
	 * 법인본인확인서 정보 조회
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/due/due/dueCorpData.do")
	@ResponseBody  
	public JSONObject dueCorpData(HttpServletRequest request) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);

		//본인확인서
		DMap cust = dueService.selectCropDue(rmap);
		
		//조세목적상 거주지 조회
		ArrayList<DMap> list = null;
		rmap.put("s_rl_seq", "0");
		list = dueService.selectCntryDueList(rmap);
		if(list != null){
			for(int i = 0; i < list.size(); i++){
				cust.put("list_0_" + (i+1), list.get(i));
			}
		}
		
		//실질적지배자
		ArrayList<DMap> list_due = dueService.selectCropDueList(rmap);
		if(list_due != null){
			for(int i = 0; i < list_due.size(); i++){
				cust.put("list_due_" + (i+1), list_due.get(i));
				
				//조세목적상 거주지
				DMap dmap = list_due.get(i);
				String rl_sql = dmap.getString("rl_seq");
				rmap.put("s_rl_seq", rl_sql);
				list = dueService.selectCntryDueList(rmap);
				if(list != null){
					for(int j = 0; j < list.size(); j++){
						cust.put("list_"+ rl_sql +"_" + (j+1), list.get(j));
					}
				}
			}
		}

		
		
		//Json형태로 반환
		return JSONUtil.getMapToJSONObject(cust);
	}
	
	
	/**
	 * 법인본인확인서 수정
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/due/due/crop/updateExecute.do")
	@ResponseBody
	public ResultCodeUtilVO cropUpdateExecute(HttpServletRequest request) throws Exception {

		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);
		
		//수정
		ResultCodeUtilVO entity = dueService.updateCropDue(rmap);
		return entity;	
	}
	
	

	
	
	
	
	
	
	
	/**
	 * 고객 기본정보 조회
	 * @param request
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/due/due/custInfoData.do")
	@ResponseBody  
	public JSONObject custInfoData(HttpServletRequest request) throws Exception {
		/**Request 파라미터 맵 생성*/
		RMap rmap = RMapUtil.getRMap(request);

		//고객조회
		DMap cust = dueService.selectCustInfo(rmap);
		
		//Json형태로 반환
		return JSONUtil.getMapToJSONObject(cust);
	}
}
