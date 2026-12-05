package egovframework.ionsoft.co.kr.due.web;

import javax.servlet.http.HttpServletRequest;

import org.apache.log4j.Logger;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.RequestMapping;

import egovframework.ionsoft.co.kr.cmm.util.DMap;
import egovframework.ionsoft.co.kr.cmm.util.RMap;
import egovframework.ionsoft.co.kr.cmm.util.RMapUtil;
import egovframework.ionsoft.co.kr.due.service.DueService;

/**
 * 프로젝트명 : FATCA&CRS
 * 패키지명 : egovframework.ionsoft.co.kr.due.web
 * 파일명 : DueController.java
 * 작성날짜 : 2017. 10. 30.
 * 처리업무 :본인확인서 관리
 * 수정내용 :
 
 * Copyright (c) 1999-2020 DataMation. Inc All Rights Reserved.  
 */
@Controller
public class DueInterfaceController {

	/**로거*/
	private Logger log = Logger.getLogger(this.getClass());
	
	
	/**자원연결*/
	@Autowired
	private DueService dueService;
	
	

	/**
	 * 개인본인확인서 목록 (인터페이스 연동 RUI)
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/target/personalCert/add_psnr.do")
	public String add_psnr(HttpServletRequest request,  ModelMap model) throws Exception {
		return "redirect:/due/interface/psnrlist.do";
	}
	
	
	/**
	 * 개인본인확인서 목록
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/due/interface/psnrlist.do")
	public String psnrlist(HttpServletRequest request,  ModelMap model) throws Exception {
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
					
					//법인고객인경우
					rmap.put("s_due_state", "CUST_CROP");
				}
				
				//고객명 재지정
				rmap.put("s_cust_nm", cust.getString("cust_nm"));
			}
		}

		//Param전달
		model.addAttribute("rmap", rmap);
		return "due/due/interface_psnr_list";
	}

	

	
	

	

	/**
	 * 법인본인확인서 목록 (인터페이스 연동 RUI)
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/target/corporationCert/corporationCert_insert_page.do")
	public String corporationCert_insert_page(HttpServletRequest request,  ModelMap model) throws Exception {
		return "redirect:/due/interface/croplist.do";
	}
	
	/**
	 * 법인본인확인서 목록
	 * @param request
	 * @param model
	 * @return
	 * @throws Exception
	 */
	@RequestMapping(value="/due/interface/croplist.do")
	public String croplist(HttpServletRequest request,  ModelMap model) throws Exception {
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
				
				if(cust.getString("cust_knd").equals("2") || cust.getString("cust_knd").equals("4")){
					//법인고객
					if(cust.getInt("reprs_due_cnt", 0) > 0){
						//본인확인서 존재
						rmap.put("s_due_state", "CROP_DUE_UPDATE");
					}else{
						//본인확인서 미존재
						rmap.put("s_due_state", "CROP_DUE_INSERT");
					}
				}else{
					
					//개인고객인경우
					rmap.put("s_due_state", "CUST_PSNR");
				}
				
				//고객명 재지정
				rmap.put("s_cust_nm", cust.getString("cust_nm"));
			}
		}

		//Param전달
		model.addAttribute("rmap", rmap);
		return "due/due/interface_crop_list";
	}

	

	
	
	
}
