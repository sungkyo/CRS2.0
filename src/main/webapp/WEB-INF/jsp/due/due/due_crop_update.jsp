<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>


	<!-- Page Script 영역 -->
	<script type="text/javascript">
		

		var _MODAL1 = new AXModal();
	
		//JQuery Ready
		$(document).ready(function() {
			//console.log("JQuery Ready!");
			
			//이벤트저장
			initEvent();
			
			//고객기본정보 지정
			initCustInfo();
			
		});
		
		//고객기본정보 지정
		function initCustInfo(){
			
			//고객번호
			var custNo = $.trim($("#custNo").val());
			if(custNo == ""){
				return;
			}
			
			
			//고객기본정보 조회
			$.ajax({
				url: '/due/due/dueCorpData.do'
				, type: 'post'
				, data: "s_cust_no=" + custNo
            	, async: false
                , dataType: 'JSON'
				, success: function(cust) {

   					if (cust != null && (typeof cust.cust_no != 'undefined')) {
   						
   						var custNo = cust.cust_no;
   						var custNm = cust.cust_nm;
   						var custEngNm = cust.cust_eng_nm;
   						var cntryCd0 = cust.cntry_cd;
   						var cntryCdNm0 = cust.cntry_cd_nm;
   						var baseAddr = cust.base_addr;
   						var dtlAddr = cust.dtl_addr;
   						
   						var rnmNo = cust.rnm_no;
						var rnmNo1 = '';
						var rnmNo2 = '';
						var rnmNo3 = '';
						
						var cprNo = cust.cpr_no;
						var cprNo1 = '';
						var cprNo2 = '';
						
   						var telNo = cust.tel_no;
   						var telNo0 = '';
   						var telNo1 = '';
   						var telNo2 = '';
   						var telNo3 = '';
   						
   						if (rnmNo != null && rnmNo != '' && rnmNo.split('-').length == 3) {
							rnmNo1 = rnmNo.split('-')[0];
							rnmNo2 = rnmNo.split('-')[1];
							rnmNo3 = rnmNo.split('-')[2];
						}
   						
   						if (cprNo != null && cprNo != '' && cprNo.split('-').length == 2) {
   							cprNo1 = cprNo.split('-')[0];
   							cprNo2 = cprNo.split('-')[1];
						}
   						
   						if (telNo != null && telNo != '' && telNo.split('-').length == 4) {
   							telNo0 = telNo.split('-')[0];
   							telNo1 = telNo.split('-')[1];
   							telNo2 = telNo.split('-')[2];
   							telNo3 = telNo.split('-')[3];
   						}
   						
   						if (telNo != null && telNo != '' && telNo.split('-').length == 3) {			
   							telNo1 = telNo.split('-')[0];
   							telNo2 = telNo.split('-')[1];
   							telNo3 = telNo.split('-')[2];
   						}
   						
   						$('#custNo').val(custNo);
   						$('#custNm').val(custNm);
   						$('#custEngNm').val(custEngNm);
   						$('#rnmNo1').val(rnmNo1);
   						$('#rnmNo2').val(rnmNo2);
   						$('#rnmNo3').val(rnmNo3);
   						$('#cprNo1').val(cprNo1);
   						$('#cprNo2').val(cprNo2);
   						$('#telNo0').val(telNo0);
   						$('#telNo1').val(telNo1);
   						$('#telNo2').val(telNo2);
   						$('#telNo3').val(telNo3);
   						$('#cntryCd0').val(cntryCd0);
   						$('#cntryCdNm0').val(cntryCdNm0);
   						$('#baseAddr').val(baseAddr);
   						$('#dtlAddr').val(dtlAddr);
   						
   						
   						//$('#fatca_Acc_Hold').val(cust.fatca_acc_hold);
   						//$('#crs_Acc_Hold').val(cust.crs_acc_hold);
   						
   						//다-1
   						$('input[name=resUsYn][value="' + cust.res_us_yn + '"]').prop('checked', true);
   						checkNa1();
   						//다-2
   						$('input[name=coFinYn][value="' + cust.co_fin_yn + '"]').prop('checked', true);
   						checkNa2();
   						//다-3
   						$('input[name=resReprsRptYn][value="' + cust.res_reprs_rpt_yn + '"]').prop('checked', true);
   						$('input[name=resReprsRptKnd][value="' + cust.res_reprs_rpt_knd + '"]').prop('checked', true);
   						checkNa3();
   						//다-4
   						$('input[name=atvUnfinYn][value="' + cust.atv_unfin_yn + '"]').prop('checked', true);
   						$('input[name=atvUnfinKnd][value="' + cust.atv_unfin_knd + '"]').prop('checked', true);
   						checkNa4();
   						//다-5
   						$('input[name=psvUnfinYn][value="' + cust.psv_unfin_yn + '"]').prop('checked', true);
   						checkNa5();
   						//다-6
   						$('input[name=rptUnsubYn][value="' + cust.rpt_unsub_yn + '"]').prop('checked', true);
   						$('input[name=rptUnsubKnd][value="' + cust.rpt_unsub_knd + '"]').prop('checked', true);		
   						checkNa6();
   						
   						//다-7
   						$('input[name=resFinKnd][value="' + cust.res_fin_knd + '"]').prop('checked', true);
   						//다-7-a
   						$('input[name=rlRlrYn][value="' + cust.rl_rlr_yn + '"]').prop('checked', true);
   						checkNa5();
   						//다-7-b
   						$('input[name=irsRgsYn][value="' + cust.irs_rgs_yn + '"]').prop('checked', true);
   						

   						//다-7-c
   						var irsGiinNo = cust.irs_giin_no;
   						if(irsGiinNo != null && irsGiinNo != ""){					
   							if(irsGiinNo.length==19){
   								$("#irsGiinNo1").val(irsGiinNo.charAt(0));
   								$("#irsGiinNo2").val(irsGiinNo.charAt(1));
   								$("#irsGiinNo3").val(irsGiinNo.charAt(2));
   								$("#irsGiinNo4").val(irsGiinNo.charAt(3));				
   								$("#irsGiinNo5").val(irsGiinNo.charAt(4));
   								$("#irsGiinNo6").val(irsGiinNo.charAt(5));
   								$("#irsGiinNo7").val(irsGiinNo.charAt(7));
   								$("#irsGiinNo8").val(irsGiinNo.charAt(8));				
   								$("#irsGiinNo9").val(irsGiinNo.charAt(9));
   								$("#irsGiinNo10").val(irsGiinNo.charAt(10));
   								$("#irsGiinNo11").val(irsGiinNo.charAt(11));
   								$("#irsGiinNo12").val(irsGiinNo.charAt(13));				
   								$("#irsGiinNo13").val(irsGiinNo.charAt(14));
   								$("#irsGiinNo14").val(irsGiinNo.charAt(16));
   								$("#irsGiinNo15").val(irsGiinNo.charAt(17));
   								$("#irsGiinNo16").val(irsGiinNo.charAt(18));
   							}
   						}	
   						//다-7-e
   						$('input[name=fatcaIrsUnrptYn][value="' + cust.fatca_irs_unrpt_yn + '"]').prop('checked', true);
   						$('input[name=fatcaIrsUnrptCd][value="' + cust.fatca_irs_unrpt_cd + '"]').prop('checked', true);
   						checkNa71();
   						
   						//다-7-f
   						$('input[name=crsIrsUnrptYn][value="' + cust.crs_irs_unrpt_yn + '"]').prop('checked', true);
   						$('input[name=crsIrsUnrptCd][value="' + cust.crs_irs_unrpt_cd + '"]').prop('checked', true);
   						checkNa72();
   						
   						
   						//조세목적상 거주지 1
   						if(typeof cust.list_0_1 != 'undefined'){
   							$("#taxCntryCd01").val(cust.list_0_1.tax_cntry_cd);
   							$("#taxCntryCdNm01").val(cust.list_0_1.tax_cntry_cd_nm);
   							$("#tinNo01").val(cust.list_0_1.tin_no);

							if(typeof cust.list_0_1.unrpt_knd != 'undefined'){
								$('input[name=unrptKnd01][value="' + cust.list_0_1.unrpt_knd + '"]').prop('checked', true);
							}
   							$("#unrptRsn0").val(cust.list_0_1.unrpt_rsn);
   						}
   						
   						//조세목적상 거주지 2
   						if(typeof cust.list_0_2 != 'undefined'){
   							$("#taxCntryCd02").val(cust.list_0_2.tax_cntry_cd);
   							$("#taxCntryCdNm02").val(cust.list_0_2.tax_cntry_cd_nm);
   							$("#tinNo02").val(cust.list_0_2.tin_no);

   							if(typeof cust.list_0_2.unrpt_knd != 'undefined'){
   								$('input[name=unrptKnd02][value="' + cust.list_0_2.unrpt_knd + '"]').prop('checked', true);
							}
   						}
   						
   						//조세목적상 거주지 3
   						if(typeof cust.list_0_3 != 'undefined'){
   							$("#taxCntryCd03").val(cust.list_0_3.tax_cntry_cd);
   							$("#taxCntryCdNm03").val(cust.list_0_3.tax_cntry_cd_nm);
   							$("#tinNo03").val(cust.list_0_3.tin_no);

   							if(typeof cust.list_0_3.unrpt_knd != 'undefined'){
   								$('input[name=unrptKnd03][value="' + cust.list_0_3.unrpt_knd + '"]').prop('checked', true);
							}
   						}
   						

   						//실질적지배자
   						if(typeof cust.list_due_1 != 'undefined'){
	   						if( (typeof cust.list_due_1.cust_no != 'undefined') && cust.list_due_1.cust_no != ""){
	   							$("#custFsNm1").val(cust.list_due_1.cust_fs_nm);
	   							$("#custLsNm1").val(cust.list_due_1.cust_ls_nm);
	   							$("#birthDt1").val(cust.list_due_1.birth_dt);
	   							$("#cntryCd1").val(cust.list_due_1.cntry_cd);
	   							$("#cntryCdNm1").val(cust.list_due_1.cntry_cd_nm);
	   							$("#birthCntry1").val(cust.list_due_1.birth_cntry);
	   							$("#birthCntryNm1").val(cust.list_due_1.birth_cntry_nm);
	   							$("#baseAddr1").val(cust.list_due_1.base_addr);
	   							$("#dtlAddr1").val(cust.list_due_1.dtl_addr);
	   	   						$('input[name=custKnd1][value="' + cust.list_due_1.cust_knd + '"]').prop('checked', true);

	   							if($("#birthDt1").val()!=""){
		   				    		$("#birthDt1").val(dateFormat($("#birthDt1").val()));
		   				    	}
	   							
	   							
	   							//조세목적상 거주지 1
	   	   						if(typeof cust.list_1_1 != 'undefined'){
	   	   							$("#taxCntryCd11").val(cust.list_1_1.tax_cntry_cd);
	   	   							$("#taxCntryCdNm11").val(cust.list_1_1.tax_cntry_cd_nm);
	   	   							$("#tinNo11").val(cust.list_1_1.tin_no);

	   								if(typeof cust.list_1_1.unrpt_knd != 'undefined'){
	   									$('input[name=unrptKnd11][value="' + cust.list_1_1.unrpt_knd + '"]').prop('checked', true);
	   								}
	   	   							$("#unrptRsn1").val(cust.list_1_1.unrpt_rsn);
	   	   						}
	   	   						
	   	   						//조세목적상 거주지 2
	   	   						if(typeof cust.list_1_2 != 'undefined'){
	   	   							$("#taxCntryCd12").val(cust.list_1_2.tax_cntry_cd);
	   	   							$("#taxCntryCdNm12").val(cust.list_1_2.tax_cntry_cd_nm);
	   	   							$("#tinNo12").val(cust.list_1_2.tin_no);

	   	   							if(typeof cust.list_1_2.unrpt_knd != 'undefined'){
	   	   								$('input[name=unrptKnd12][value="' + cust.list_1_2.unrpt_knd + '"]').prop('checked', true);
	   								}
	   	   						}
	   						}
   						}

   						if(typeof cust.list_due_2 != 'undefined'){
	   						if( (typeof cust.list_due_2.cust_no != 'undefined') && cust.list_due_2.cust_no != ""){
	   							$("#custFsNm2").val(cust.list_due_2.cust_fs_nm);
	   							$("#custLsNm2").val(cust.list_due_2.cust_ls_nm);
	   							$("#birthDt2").val(cust.list_due_2.birth_dt);
	   							$("#cntryCd2").val(cust.list_due_2.cntry_cd);
	   							$("#cntryCdNm2").val(cust.list_due_2.cntry_cd_nm);
	   							$("#birthCntry2").val(cust.list_due_2.birth_cntry);
	   							$("#birthCntryNm2").val(cust.list_due_2.birth_cntry_nm);
	   							$("#baseAddr2").val(cust.list_due_2.base_addr);
	   							$("#dtlAddr2").val(cust.list_due_2.dtl_addr);
	   	   						$('input[name=custKnd2][value="' + cust.list_due_2.cust_knd + '"]').prop('checked', true);

	   							if($("#birthDt2").val()!=""){
		   				    		$("#birthDt2").val(dateFormat($("#birthDt2").val()));
		   				    	}
	   							

	   							
	   							
	   							//조세목적상 거주지 1
	   	   						if(typeof cust.list_2_1 != 'undefined'){
	   	   							$("#taxCntryCd21").val(cust.list_2_1.tax_cntry_cd);
	   	   							$("#taxCntryCdNm21").val(cust.list_2_1.tax_cntry_cd_nm);
	   	   							$("#tinNo21").val(cust.list_2_1.tin_no);

	   								if(typeof cust.list_2_1.unrpt_knd != 'undefined'){
	   									$('input[name=unrptKnd21][value="' + cust.list_2_1.unrpt_knd + '"]').prop('checked', true);
	   								}
	   	   							$("#unrptRsn2").val(cust.list_2_1.unrpt_rsn);
	   	   						}
	   	   						
	   	   						//조세목적상 거주지 2
	   	   						if(typeof cust.list_2_2 != 'undefined'){
	   	   							$("#taxCntryCd22").val(cust.list_2_2.tax_cntry_cd);
	   	   							$("#taxCntryCdNm22").val(cust.list_2_2.tax_cntry_cd_nm);
	   	   							$("#tinNo22").val(cust.list_2_2.tin_no);

	   	   							if(typeof cust.list_2_2.unrpt_knd != 'undefined'){
	   	   								$('input[name=unrptKnd22][value="' + cust.list_2_2.unrpt_knd + '"]').prop('checked', true);
	   								}
	   	   						}
	   						}
   						}
  		
   					}else{
	            		alert("해당 고객이 존재 하지 않습니다.");
   					}
					
				}	
				, error: function(data) {
					alert("서버접속이 원활 하지 않습니다!");
				}	
			});
		}
		
		
		//이벤트 지정
		function initEvent() {
			
			//달력
			$("#birthDt1").bindDate({align:"left", valign:"top", separator:"-", selectType:"d"});
	        $("#birthDt2").bindDate({align:"left", valign:"top", separator:"-", selectType:"d"});
	        
	        $(".na-1").prop("disabled", true);
	    	$(".na-2").prop("disabled", true);
	    	$(".na-2-1").prop("disabled", true);
	    	$(".na-3").prop("disabled", true);
	    	$(".na-3-1").prop("disabled", true);
	    	$(".na-4").prop("disabled", true);
	    	$(".na-4-1").prop("disabled", true);
	    	$(".na-5").prop("disabled", true);
	    	$(".na-6").prop("disabled", true);    	    	
	    	$(".na-7-1").prop("disabled", true);
	    	$(".na-7-2").prop("disabled", true);
	    	$(".na-7-3").prop("disabled", true);
	    	
	    	
	    	$(document).on("keyup", "#rnmNo1", function(){
	        	var val = $(this).val();
	        	if(val.length==3){
	        		$("#rnmNo2").focus();
	        	}
	    	});
	    	
	    	$(document).on("keyup", "#rnmNo2", function(){
	        	var val = $(this).val();
	        	if(val.length==2){
	        		$("#rnmNo3").focus();
	        	}
	    	});
	    	
	    	$(document).on("keyup", "#cprNo1", function(){
	        	var val = $(this).val();
	        	if(val.length==6){
	        		$("#cprNo2").focus();
	        	}
	    	});
	    	
	    	$(document).on("keyup", "#irsGiinNo1", function(){
	        	var val = $(this).val();
	        	if(val.length==1){
	        		$("#irsGiinNo2").focus();
	        	}
	    	});
	    	
	    	$(document).on("keyup", "#irsGiinNo2", function(){
	        	var val = $(this).val();
	        	if(val.length==1){
	        		$("#irsGiinNo3").focus();
	        	}
	    	});
	    	
	    	$(document).on("keyup", "#irsGiinNo3", function(){
	        	var val = $(this).val();
	        	if(val.length==1){
	        		$("#irsGiinNo4").focus();
	        	}
	    	});
	    	
	    	$(document).on("keyup", "#irsGiinNo4", function(){
	        	var val = $(this).val();
	        	if(val.length==1){
	        		$("#irsGiinNo5").focus();
	        	}
	    	});
	    	
	    	$(document).on("keyup", "#irsGiinNo5", function(){
	        	var val = $(this).val();
	        	if(val.length==1){
	        		$("#irsGiinNo6").focus();
	        	}
	    	});
	    	
	    	$(document).on("keyup", "#irsGiinNo6", function(){
	        	var val = $(this).val();
	        	if(val.length==1){
	        		$("#irsGiinNo7").focus();
	        	}
	    	});
	    	
	    	$(document).on("keyup", "#irsGiinNo7", function(){
	        	var val = $(this).val();
	        	if(val.length==1){
	        		$("#irsGiinNo8").focus();
	        	}
	    	});
	    	
	    	$(document).on("keyup", "#irsGiinNo8", function(){
	        	var val = $(this).val();
	        	if(val.length==1){
	        		$("#irsGiinNo9").focus();
	        	}
	    	});
	    	
	    	$(document).on("keyup", "#irsGiinNo9", function(){
	        	var val = $(this).val();
	        	if(val.length==1){
	        		$("#irsGiinNo10").focus();
	        	}
	    	});
	    	
	    	$(document).on("keyup", "#irsGiinNo10", function(){
	        	var val = $(this).val();
	        	if(val.length==1){
	        		$("#irsGiinNo11").focus();
	        	}
	    	});
	    	
	    	$(document).on("keyup", "#irsGiinNo11", function(){
	        	var val = $(this).val();
	        	if(val.length==1){
	        		$("#irsGiinNo12").focus();
	        	}
	    	});
	    	
	    	$(document).on("keyup", "#irsGiinNo12", function(){
	        	var val = $(this).val();
	        	if(val.length==1){
	        		$("#irsGiinNo13").focus();
	        	}
	    	});
	    	
	    	$(document).on("keyup", "#irsGiinNo13", function(){
	        	var val = $(this).val();
	        	if(val.length==1){
	        		$("#irsGiinNo14").focus();
	        	}
	    	});
	    	
	    	$(document).on("keyup", "#irsGiinNo14", function(){
	        	var val = $(this).val();
	        	if(val.length==1){
	        		$("#irsGiinNo15").focus();
	        	}
	    	});
	    	
	    	$(document).on("keyup", "#irsGiinNo15", function(){
	        	var val = $(this).val();
	        	if(val.length==1){
	        		$("#irsGiinNo16").focus();
	        	}
	    	});
		}
		
		
		//다-1 문제 선택시 
		function checkNa1(){				
			var val = $('input[name="resUsYn"]:checked').val();
			
			if(val=="Y"){
				$(".na-1").prop("disabled", false);
				$(".na-6").prop("disabled", true);
			}else{
				$(".na-1").prop("disabled", true);
				$(".na-6").prop("disabled", true);
				$('input[name="rptUnsubYn"]').removeAttr('checked');
				$('input[name="rptUnsubKnd"]').removeAttr('checked');
			}	
			
			checkNa2();
		}
		
		//다-2 문제 선택시 
		function checkNa2(){		
			var val = $('input[name="coFinYn"]:checked').val();
			
			if(val=="Y"){
				$(".na-2").prop("disabled", false);
				$(".na-2-1").prop("disabled", true);
				$(".na-7-2").prop("disabled", false);
				$('input[name="resReprsRptYn"]').removeAttr('checked');			
			}else if(val=="N"){	
				$(".na-2").prop("disabled", true);
				$(".na-7-2").prop("disabled", true);
				$(".na-2-1").prop("disabled", false);
				$('input[name="resFinKnd"]').removeAttr('checked');
				$('input[name="rlRlrYn"]').removeAttr('checked');
				$('input[name="intnFtcYn"]').removeAttr('checked');
				$('input[name="irsRgsYn"]').removeAttr('checked');			
				$("#irsGiinNo1").val("");
				$("#irsGiinNo2").val("");
				$("#irsGiinNo3").val("");
				$("#irsGiinNo4").val("");
				$("#irsGiinNo5").val("");
				$("#irsGiinNo6").val("");
				$("#irsGiinNo7").val("");
				$("#irsGiinNo8").val("");
				$("#irsGiinNo9").val("");
				$("#irsGiinNo10").val("");
				$("#irsGiinNo11").val("");
				$("#irsGiinNo12").val("");
				$("#irsGiinNo13").val("");
				$("#irsGiinNo14").val("");
				$("#irsGiinNo15").val("");
				$("#irsGiinNo16").val("");			
				$('input[name="fatcaIrsUnrptYn"]').removeAttr('checked');
				$('input[name="fatcaIrsUnrptCd"]').removeAttr('checked');
				$('input[name="crsIrsUnrptYn"]').removeAttr('checked');
				$('input[name="crsIrsUnrptCd"]').removeAttr('checked');
			}else{
				$(".na-2").prop("disabled", true);
				$(".na-7-2").prop("disabled", true);
				$(".na-2-1").prop("disabled", true);
				$('input[name="resFinKnd"]').removeAttr('checked');
				$('input[name="rlRlrYn"]').removeAttr('checked');
				$('input[name="intnFtcYn"]').removeAttr('checked');	
				$('input[name="irsRgsYn"]').removeAttr('checked');			
				$("#irsGiinNo1").val("");
				$("#irsGiinNo2").val("");
				$("#irsGiinNo3").val("");
				$("#irsGiinNo4").val("");
				$("#irsGiinNo5").val("");
				$("#irsGiinNo6").val("");
				$("#irsGiinNo7").val("");
				$("#irsGiinNo8").val("");
				$("#irsGiinNo9").val("");
				$("#irsGiinNo10").val("");
				$("#irsGiinNo11").val("");
				$("#irsGiinNo12").val("");
				$("#irsGiinNo13").val("");
				$("#irsGiinNo14").val("");
				$("#irsGiinNo15").val("");
				$("#irsGiinNo16").val("");									
				$('input[name="fatcaIrsUnrptYn"]').removeAttr('checked');
				$('input[name="fatcaIrsUnrptCd"]').removeAttr('checked');
				$('input[name="crsIrsUnrptYn"]').removeAttr('checked');
				$('input[name="crsIrsUnrptCd"]').removeAttr('checked');
				
				$('input[name="resReprsRptYn"]').removeAttr('checked');
			}	
			checkNa3();
		}
		
		//다-3 문제 선택시 
		function checkNa3(){		
			var val = $('input[name="resReprsRptYn"]:checked').val();
			
			var val="N";  // 다-2 항목 체크 여부에 관계없이 오픈. 
			
			if(val=="Y"){
				$(".na-3").prop("disabled", false);
				$(".na-3-1").prop("disabled", true);
				$('input[name="atvUnfinYn"]').removeAttr('checked');
			}else if(val=="N"){
				$(".na-3").prop("disabled", true);
				$(".na-3-1").prop("disabled", false);
				$('input[name="resReprsRptKnd"]').removeAttr('checked');
			}else{
				$(".na-3").prop("disabled", true);
				$(".na-3-1").prop("disabled", true);
				$('input[name="atvUnfinYn"]').removeAttr('checked');
				$('input[name="resReprsRptKnd"]').removeAttr('checked');
			}		
			
			checkNa4();
		}
		
		//다-4 문제 선택시 
		function checkNa4(){	
			var val = $('input[name="atvUnfinYn"]:checked').val();
			
			if(val=="Y"){
				$(".na-3").prop("disabled", false);
				
				$(".na-4").prop("disabled", false);
				$(".na-4-1").prop("disabled", true);
				$('input[name="psvUnfinYn"]').removeAttr('checked');
			}else if(val=="N"){
				$(".na-3").prop("disabled", true);
				$('input[name="resReprsRptKnd"]').removeAttr('checked');
				
				$(".na-4").prop("disabled", true);
				$(".na-4-1").prop("disabled", false);		
				$('input[name="atvUnfinKnd"]').removeAttr('checked');
			}else{
				$(".na-3").prop("disabled", true);
				$('input[name="resReprsRptKnd"]').removeAttr('checked');
				
				$(".na-4").prop("disabled", true);
				$(".na-4-1").prop("disabled", true);		
				$('input[name="psvUnfinYn"]').removeAttr('checked');
				$('input[name="atvUnfinKnd"]').removeAttr('checked');
			}		
			
			checkNa5();
		}
		
		//다-5 또는 B-7-a 문제 선택시
		function checkNa5(){		
			var val = $('input[name="psvUnfinYn"]:checked').val();
			var val2 = $('input[name="rlRlrYn"]:checked').val();  
			
			if(val=="Y"||val2=="Y"){
				$(".na-5").prop("disabled", false);
			}else{
				$(".na-5").prop("disabled", true);
				
				/** 실질적 지배자 값 초기화 */
				$("#custLsNm1").val("");
				$("#custFsNm1").val("");
				$("#birthDt1").val("");
				$("#cntryCd1").val("");
				$("#cntryCdNm1").val("");
				
				$("#birthCntry1").val("");
				$("#birthCntryNm1").val("");
				
				$("#baseAddr1").val("");
				$("#dtlAddr1").val("");
				$("#taxCntryCd11").val("");
				$("#taxCntryCdNm11").val("");
				$("#tinNo11").val("");
				$('input[name="unrptKnd11"]').removeAttr('checked');
				$("#taxCntryCd12").val("");
				$("#taxCntryCdNm12").val("");
				$("#tinNo12").val("");
				$('input[name="unrptKnd12"]').removeAttr('checked');
				$('input[name="custKnd1"]').removeAttr('checked');
				
				$("#custLsNm2").val("");
				$("#custFrNm2").val("");
				$("#birthDt2").val("");
				$("#cntryCd2").val("");
				$("#cntryCdNm2").val("");
				$("#birthCntry2").val("");
				$("#birthCntryNm2").val("");
				$("#baseAddr2").val("");
				$("#dtlAddr2").val("");
				$("#taxCntryCd21").val("");
				$("#taxCntryCdNm21").val("");
				$("#tinNo21").val("");
				$('input[name="unrptKnd21"]').removeAttr('checked');
				$("#taxCntryCd22").val("");
				$("#taxCntryCdNm22").val("");
				$("#tinNo22").val("");
				$('input[name="unrptKnd22"]').removeAttr('checked');
				$('input[name="custKnd2"]').removeAttr('checked');
			}
		}
		
		
		//다-6, A  
		function checkNa6(){		
			var val = $('input[name="rptUnsubYn"]:checked').val();
			
			if(val=="Y"){
				$(".na-6").prop("disabled", false);
			}else{
				$(".na-6").prop("disabled", true);
				$('input[name="rptUnsubKnd"]').removeAttr('checked');
			}
		}
				
		
		//다-7, e
		function checkNa71(){		
			var val = $('input[name="fatcaIrsUnrptYn"]:checked').val();
			
			if(val=="Y"){
				$(".na-7-3").prop("disabled", false);
				$(".na-7-1").prop("disabled", true);
				$(".na-7-1").removeAttr('checked');
				$('input[name="crsIrsUnrptYn"]').removeAttr('checked');
			}else if(val=="N"){
				$(".na-7-3").prop("disabled", true);
				$(".na-7-1").prop("disabled", false);
				$(".na-7-3").removeAttr('checked');
			}
			checkNa72();
		}
		
		
		//다-7, f
		function checkNa72(){
			var val = $('input[name="crsIrsUnrptYn"]:checked').val();
			
			if(val=="Y"){
				$(".na-7-1").prop("disabled", false);
				$(".na-7-3").prop("disabled", true);
				$(".na-7-3").removeAttr('checked');
				$('input[name="fatcaIrsUnrptYn"]').removeAttr('checked');
			}else if(val=="N"){
				$(".na-7-1").prop("disabled", true);
				$(".na-7-3").prop("disabled", false);
				$(".na-7-1").removeAttr('checked');
			}		
		}
			
		
		//국가선택 팝업
		function popupSearchNation(gubun){		 
			$("#pVal").val(gubun);		
			if (gubun=="0"){
				$("#sCntryCdNm").val($("#cntryCdNm0").val());
			}else if (gubun=="01"){
				$("#sCntryCdNm").val($("#taxCntryCdNm01").val());
			}else if (gubun=="02"){
				$("#sCntryCdNm").val($("#taxCntryCdNm02").val());
			}else if (gubun=="03"){
				$("#sCntryCdNm").val($("#taxCntryCdNm03").val());
			}else if (gubun=="1"){
				$("#sCntryCdNm").val($("#cntryCdNm1").val());	
			}else if (gubun=="11"){
				$("#sCntryCdNm").val($("#taxCntryCdNm11").val());
			}else if (gubun=="12"){
				$("#sCntryCdNm").val($("#taxCntryCdNm12").val());
			}else if (gubun=="2"){
				$("#sCntryCdNm").val($("#cntryCdNm2").val());	
			}else if (gubun=="21"){
				$("#sCntryCdNm").val($("#taxCntryCdNm21").val());
			}else if (gubun=="22"){
				$("#sCntryCdNm").val($("#taxCntryCdNm22").val());	
			}else if (gubun=="31"){
				$("#sCntryCdNm").val($("#birthCntryNm1").val());	
			}else if (gubun=="32"){
				$("#sCntryCdNm").val($("#birthCntryNm2").val());	
			}
			
			$("#sCntryCdNm").val("");
			//파라미터추출
			var param = FormParam($("#searchForm"));
			//모달생성 및 오픈
			_MODAL1.open({				
				url:"/mng/common/search_nation_page.do",
				pars:param.queryToObject(),
				method:"post",
				width:500,
				closeByEscKey:true
			});
		}
		
		//국가선택 팝업에서 국가 선택 이벤트 처리
		function goSelectNation(nationInfo, gubun) {
			
			if(gubun == "01" || gubun == "02" || gubun == "03"){
				var cntry = nationInfo.cntryCd;
				var cntry1 = $("#taxCntryCd01").val();
				var cntry2 = $("#taxCntryCd01").val();
				var cntry3 = $("#taxCntryCd01").val();
				
				if(cntry == cntry1 || cntry == cntry2 || cntry == cntry3){
					alert("이미 동일한 국가가 선택되어 있습니다.");
					return;
				}
			}else if(gubun == "11" || gubun == "12"){
				var cntry = nationInfo.cntryCd;
				var cntry1 = $("#taxCntryCd11").val();
				var cntry2 = $("#taxCntryCd12").val();
				
				if(cntry == cntry1 || cntry == cntry2){
					alert("이미 동일한 국가가 선택되어 있습니다.");
					return;
				}
			}else if(gubun == "21" || gubun == "22"){
				var cntry = nationInfo.cntryCd;
				var cntry1 = $("#taxCntryCd21").val();
				var cntry2 = $("#taxCntryCd22").val();
				
				if(cntry == cntry1 || cntry == cntry2){
					alert("이미 동일한 국가가 선택되어 있습니다.");
					return;
				}
			}
			
			
			if (gubun=="0"){
				$("#cntryCd0").val(nationInfo.cntryCd);
				$("#cntryCdNm0").val(nationInfo.cntryCdNm);
			}else if (gubun=="01"){
				$("#taxCntryCd01").val(nationInfo.cntryCd);
				$("#taxCntryCdNm01").val(nationInfo.cntryCdNm);
			}else if (gubun=="02"){
				$("#taxCntryCd02").val(nationInfo.cntryCd);
				$("#taxCntryCdNm02").val(nationInfo.cntryCdNm);
			}else if (gubun=="03"){
				$("#taxCntryCd03").val(nationInfo.cntryCd);
				$("#taxCntryCdNm03").val(nationInfo.cntryCdNm);
			}else if (gubun=="1"){
				$("#cntryCd1").val(nationInfo.cntryCd);
				$("#cntryCdNm1").val(nationInfo.cntryCdNm);	
			}else if (gubun=="11"){
				$("#taxCntryCd11").val(nationInfo.cntryCd);
				$("#taxCntryCdNm11").val(nationInfo.cntryCdNm);
			}else if (gubun=="12"){
				$("#taxCntryCd12").val(nationInfo.cntryCd);
				$("#taxCntryCdNm12").val(nationInfo.cntryCdNm);
			}else if (gubun=="2"){
				$("#cntryCd2").val(nationInfo.cntryCd);
				$("#cntryCdNm2").val(nationInfo.cntryCdNm);	
			}else if (gubun=="21"){
				$("#taxCntryCd21").val(nationInfo.cntryCd);
				$("#taxCntryCdNm21").val(nationInfo.cntryCdNm);
			}else if (gubun=="22"){
				$("#taxCntryCd22").val(nationInfo.cntryCd);
				$("#taxCntryCdNm22").val(nationInfo.cntryCdNm);	
			}else if (gubun=="31"){
				$("#birthCntry1").val(nationInfo.cntryCd);
				$("#birthCntryNm1").val(nationInfo.cntryCdNm);	
			}else if (gubun=="32"){
				$("#birthCntry2").val(nationInfo.cntryCd);
				$("#birthCntryNm2").val(nationInfo.cntryCdNm);	
			}			
		}
		
		
		//선택된 국가코드 및 국가명 삭제
		function deleteNation(gubun) {
			if (gubun=="0"){
				$("#cntryCd0").val("");
				$("#cntryCdNm0").val("");
			}else if (gubun=="01"){
				$("#taxCntryCd01").val("");
				$("#taxCntryCdNm01").val("");
			}else if (gubun=="02"){
				$("#taxCntryCd02").val("");
				$("#taxCntryCdNm02").val("");
			}else if (gubun=="03"){
				$("#taxCntryCd03").val("");
				$("#taxCntryCdNm03").val("");
			}else if (gubun=="1"){
				$("#cntryCd1").val("");
				$("#cntryCdNm1").val("");	
			}else if (gubun=="11"){
				$("#taxCntryCd11").val("");
				$("#taxCntryCdNm11").val("");
			}else if (gubun=="12"){
				$("#taxCntryCd12").val("");
				$("#taxCntryCdNm12").val("");
			}else if (gubun=="2"){
				$("#cntryCd2").val("");
				$("#cntryCdNm2").val("");	
			}else if (gubun=="21"){
				$("#taxCntryCd21").val("");
				$("#taxCntryCdNm21").val("");
			}else if (gubun=="22"){
				$("#taxCntryCd22").val("");
				$("#taxCntryCdNm22").val("");	
			}else if (gubun=="31"){
				$("#birthCntry1").val("");
				$("#birthCntryNm1").val("");	
			}else if (gubun=="32"){
				$("#birthCntry2").val("");
				$("#birthCntryNm2").val("");	
			}
		}
		
		
		//국가번호 팝업
		function popupSearchNationNum(gubun){	
			
			$("#etc1").val($("#telNo0").val());	
			/**
			var win = window.open('', 'searchnationnum', 'width=500, height=550, location=no, menubar=no, resizable=no, toolbar=no');
			
			$("#searchForm2").attr({
				action 	: "/mng/common/search_nationnum_page.do",
				target	: "searchnationnum",
				method	: "post"
			}).submit();
			*/
			
			//var win = window.open('/mng/common/search_nationnum_page.do?pop=Y&etc1=' + $("#telNo0").val(), 'searchnationnum', 'width=500, height=550, location=no, menubar=no, resizable=no, toolbar=no');
			//win.focus();
			
			//파라미터추출
			var param = FormParam($("#searchForm2"));
			//모달생성 및 오픈
			_MODAL1.open({				
				url:"/mng/common/search_nationnum_page.do",
				pars:param.queryToObject(),
				method:"post",
				width:500,
				closeByEscKey:true
			});	
		}
		
		
		//국가번호 팝업에서 국가 번호 이벤트 처리
		function goSelectNationNum(nationInfo, gubun) {		
			$("#telNo0").val(nationInfo.etc1);		
		}
		
		
		//영문주소 변경
		function convertEng(targetIds){
			
			//변경대상 파라미터 (파라미터name prefix가 반드시 _eng_로 시작되어야 함)
			var param = "";
			var tartidArr = targetIds.split(":");
			if(tartidArr != null && tartidArr.length > 0){
				for(var i = 0; i < tartidArr.length; i++){
					param += "_eng_" + tartidArr[i] + "=" + $("#" + tartidArr[i]).val() + "&";
				}
				param = param.substring(0, param.length -1);
				
				$.ajax({
					url: '/mng/common/convert_hangultoeng.do'
					, type: 'post'
					, data: param
					, success: function(data) {
						 
							var ii = 0;
							$.each(data, function(key, value){
								
								ii++;
								key = key.replace("_eng_", "");
								if(value!=""&&key!=""){
									try{
										var engAry=value.split(" ");
										var engV = "";
										if(engAry.length>0){
											for(var ii=(engAry.length-1);ii>-1;ii--){
												
												engV += ii==(engAry.length-1)?""+engAry[ii]:" "+engAry[ii];
											}
										} 
									}catch(err){
										alert(err);
									}
								//	$("#" + key).val(value);
									$("#" + key).val(engV);
									
								}
							});
						
					}	
					, error: function(data) {
						alert("서버접속이 원활 하지 않습니다!");
					}	
				});
			}
		}

		function convertSort(targetIds){

			var tartidArr = targetIds.split(":");
			
			if(tartidArr != null && tartidArr.length > 0){

				for(var i = 0; i < tartidArr.length; i++){
					if(isKoarean($("#" + tartidArr[i]).val())){
						alert("한글이 포함되어 있습니다.\n영문으로 변경후 정렬변경 하여 주십시오.");
						return false;
					};
				}
				for(var i=0;i<tartidArr.length;i++){
					var arg = $("#" + tartidArr[i]).val();
					
					var engAry=arg.split(" ");
					var engV = "";
	
					if(engAry!=null&&engAry.length>0){ 
						for(var ii=(engAry.length-1);ii>-1;ii--){
							
							engV += ii==(engAry.length-1)?""+engAry[ii]:" "+engAry[ii];
						}
						$("#" + tartidArr[i]).val(engV)
					}
				}
			}
		}
		function isKoarean(arg){
			if(arg!=""&&arg!=null){
				var chkHangul = /[ㄱ-ㅎ|ㅏ-ㅣ|가-힝]/;
				if(chkHangul.test(arg)){
					return true;
				}
				else{
					return false;
				}
			}
		}
		
		
		//폼 입력값 유효성 검사
		function validateForm() {
			var uscnt = 0;
			var cntrycnt = 0;

			if(isValidById("custNm", "법인명(한글)") == false) return false;		
			if(isValidById("custEngNm", "법인명(영문)") == false) return false;
			
			if(isValidById("rnmNo1", "사업자등록번호") == false) return false;
			if(isValidById("rnmNo2", "사업자등록번호") == false) return false;
			if(isValidById("rnmNo3", "사업자등록번호") == false) return false;
			
			if(isValidById("cprNo1", "법인등록번호") == false) return false;
			if(isValidById("cprNo1", "법인등록번호") == false) return false;
			
			if(isValidById("telNo0", "국가번호") == false) return false;
			if(isValidById("telNo1", "전화번호") == false) return false;
			if(isValidById("telNo2", "전화번호") == false) return false;
			if(isValidById("telNo3", "전화번호") == false) return false;
			
			if(isValidById("cntryCd0", "국가코드") == false) return false;
			if(isValidById("baseAddr", "주소") == false) return false;
			if(isValidById("dtlAddr", "상세주소") == false) return false;
			
			if($("#taxCntryCd01").val()==""){
				alert("조세목적상 거주지를 입력해주세요.");
				$("#taxCntryCdNm01").focus();
				return false;
			}
			
			if($("#taxCntryCd01").val()=="US"){
				if($('input[name="unrptKnd01"]:checked').length>0){
					alert("미국은 미제출이 불가능합니다. 납세자번호를 입력해주세요");
					$('input[name="unrptKnd01"]').removeAttr('checked');
					$("#tinNo01").focus();
					return false;
				}
				
				if(isValidById("tinNo01", "납세자번호") == false) return false;
								
				uscnt = uscnt + 1;			
			}else{			
				if($("#tinNo01").val()==""&&$('input[name="unrptKnd01"]:checked').length==0){
					alert("납세자번호 또는 미제출 사유를 입력해주세요");
					$("#tinNo01").focus();
					return false;
				}
				
				if($("#taxCntryCd01").val() != "KR"){
					cntrycnt = cntrycnt + 1;
				}
			}	
			
			if($("#taxCntryCd02").val()!=""){
				if($("#taxCntryCd02").val()=="US"){
					if($('input[name="unrptKnd02"]:checked').length>0){
						alert("미국은 미제출이 불가능합니다");
						$('input[name="unrptKnd02"]').removeAttr('checked');
						$("#tinNo02").focus();
						return false;
					}
					
					if(isValidById("tinNo02", "납세자번호") == false) return false;
					
					uscnt = uscnt + 1;
				}else{
					if($("#tinNo02").val()==""&&$('input[name="unrptKnd02"]:checked').length==0){
						alert("납세자번호 또는 미제출 사유를 입력해주세요");
						$("#tinNo02").focus();
						return false;
					}
					
					if($("#taxCntryCd02").val() != "KR"){
						cntrycnt = cntrycnt + 1;
					}
				}	
			}
			
			if($("#taxCntryCd03").val()!=""){
				if($("#taxCntryCd03").val()=="US"){
					if($('input[name="unrptKnd03"]:checked').length>0){
						alert("미국은 미제출이 불가능합니다");
						$('input[name="unrptKnd03"]').removeAttr('checked');
						$("#tinNo03").focus();
						return false;
					}
					
					if(isValidById("tinNo03", "납세자번호") == false) return false;
							
					uscnt = uscnt + 1;
				}else{
					if($("#tinNo03").val()==""&&$('input[name="unrptKnd03"]:checked').length==0){
						alert("납세자번호 또는 미제출 사유를 입력해주세요");
						$("#tinNo03").focus();
						return false;
					}
					
					if($("#taxCntryCd03").val() != "KR"){
						cntrycnt = cntrycnt + 1;
					}
				}	
			}
			
			/** 미국이 한개라도 있으면 */
			//if(uscnt>0){
			//	if(isValidById("fatca_Acc_Hold", "FATCA 계좌보유자유형") == false) return false;	
			//}
			
			/** 미국외 국가가 한개라도 있으면 */
			//if(cntrycnt>0){	
			//	if(isValidById("crs_Acc_Hold", "CRS 계좌보유자유형") == false) return false;
			//}	
		
			/** 나 -1 (Y -> 다-6 체크) */
			if($('input[name="resUsYn"]:checked').val()==undefined){
				alert("다-①을 입력해주세요");
				$("#resUsYn1").focus();
	    		return false;
	    	
			}else if($('input[name="resUsYn"]:checked').val()=="Y"){
				/** 다-6 (Y -> 다-6 체크)*/
				if($('input[name="rptUnsubYn"]:checked').val()==undefined){
					alert("다-⑤을 입력해주세요");
					$("#rptUnsubYn1").focus();
		    		return false;
				}else if($('input[name="rptUnsubYn"]:checked').val()=="Y"){
					/** 다-6 */
					if($('input[name="rptUnsubKnd"]:checked').length==0){
						alert("다-⑤의 해당하는 유형을 체크(√)해주세요");
						$("#rptUnsubKnd1").focus();
			    		return false;
					}
				}
			}
			
			/** 다-2 (Y -> 다-7, N -> 다-3 체크) */
			if($('input[name="coFinYn"]:checked').val()==undefined){
				alert("다-②을 입력해주세요");
				$("#coFinYn1").focus();
	    		return false;
			}else if($('input[name="coFinYn"]:checked').val()=="Y"){
				/** 다-7 */
				/** if($('input[name="resFinKnd"]:checked').length==0){
					alert("다-⑥의 해당하는 유형을 체크(√)해주세요");
					$("#resFinKnd1").focus();
		    		return false;
				} */
				/** 다-7-a */
				/** if($('input[name="rlRlrYn"]:checked').val()==undefined){
					alert("다-⑥-a를 입력해주세요");
					$("#rlRlrYn1").focus();
		    		return false;
				}else if($('input[name="rlRlrYn"]:checked').val()=="Y"){ */
				if($('input[name="rlRlrYn"]:checked').val()=="Y"){					
					/**다-8 */		
					if (isValidById("custLsNm1", "성(Sur Name)") == false) return false;
					if (isValidById("custFsNm1", "명(Given Name)") == false) return false;
					if (isValidById("birthDt1", "생년월일") == false) return false;
					if (isValidById("birthCntry1", "출생국가") == false) return false;
					
					if (isValidById("cntryCd1", "국가코드") == false) return false;
					if (isValidById("baseAddr1", "주소") == false) return false;
					if (isValidById("dtlAddr1", "상세주소") == false) return false;
					
					if($('input[name="custKnd1"]:checked').length==0){
						alert("개인법인구분을 선택해 주세요.");
						$("#custKnd1_1").focus();
						return false;
					}
					

					//내국법인의 경우 국가코드가 한국일 경우 조세목적상 거주지 체크 제거
					if($('#telNo0').val()!="" && $('#telNo0').val()!="82"){
						if($("#taxCntryCd11").val()==""){
							alert("조세목적상 거주지를 입력해주세요.");
							$("#taxCntryCdNm11").focus();
							return false;
						}
					}
					
					
					if($("#taxCntryCd11").val()=="US"){
						if($('input[name="unrptKnd11"]:checked').length>0){
							alert("미국은 미제출이 불가능합니다");
							$('input[name="unrptKnd11"]').removeAttr('checked');
							$("#tinNo11").focus();
							return false;
						}
						
						if (isValidById("tinNo11", "납세자번호") == false) return false;
										
					}else{
						if($("#tinNo11").val()==""&&$('input[name="unrptKnd11"]:checked').length==0){
							alert("납세자번호 또는 미제출 사유를 입력해주세요");
							$("#tinNo11").focus();
							return false;
						}
					}	
					
					if($("#taxCntryCd12").val()!=""){
						if($("#taxCntryCd12").val()=="US"){
							if($('input[name="unrptKnd12"]:checked').length>0){
								alert("미국은 미제출이 불가능합니다");
								$('input[name="unrptKnd12"]').removeAttr('checked');
								$("#tinNo12").focus();
								return false;
							}
							
							if (isValidById("tinNo12", "납세자번호") == false) return false;
											
						}else{
							if($("#tinNo12").val()==""&&$('input[name="unrptKnd12"]:checked').length==0){
								alert("납세자번호 또는 미제출 사유를 입력해주세요");
								$("#tinNo12").focus();
								return false;
							}
						}	
					}
					
					if($("#taxCntryCd21").val()!=""){
						if($("#taxCntryCd21").val()=="US"){
							if($('input[name="unrptKnd21"]:checked').length>0){
								alert("미국은 미제출이 불가능합니다");
								$('input[name="unrptKnd21"]').removeAttr('checked');
								$("#tinNo21").focus();
								return false;
							}
							
							if (isValidById("tinNo21", "납세자번호") == false) return false;
											
						}else{
							if($("#tinNo21").val()==""&&$('input[name="unrptKnd21"]:checked').length==0){
								alert("납세자번호 또는 미제출 사유를 입력해주세요");
								$("#tinNo21").focus();
								return false;
							}
						}	
					}
				
					if($("#taxCntryCd22").val()!=""){
						if($("#taxCntryCd22").val()=="US"){
							if($('input[name="unrptKnd22"]:checked').length>0){
								alert("미국은 미제출이 불가능합니다");
								$('input[name="unrptKnd22"]').removeAttr('checked');
								$("#tinNo22").focus();
								return false;
							}
							
							if (isValidById("tinNo22", "납세자번호") == false) return false;
											
						}else{
							if($("#tinNo22").val()==""&&$('input[name="unrptKnd22"]:checked').length==0){
								alert("납세자번호 또는 미제출 사유를 입력해주세요");
								$("#tinNo22").focus();
								return false;
							}
						}	
					}
				}
				
				/** 다-7-b */
				if($('input[name="intnFtcYn"]:checked').val()==undefined){
					alert("다-⑥-b를 입력해주세요");
					$("#intnFtcYn1").focus();
		    		return false;
				}
				
				/** 다-7-b */
				if($('input[name="irsRgsYn"]:checked').val()==undefined){
					alert("다-⑥-c를 입력해주세요");
					$("#irsRgsYn1").focus();
		    		return false;
				}
				
				
				/** 다-7-c (등록이 되어있지 않으면 d~e 체크) */
				if($("#irsGiinNo1").val()==""&&$("#irsGiinNo2").val()==""&&$("#irsGiinNo3").val()==""&&$("#irsGiinNo4").val()==""
					&&$("#irsGiinNo5").val()==""&&$("#irsGiinNo6").val()==""&&$("#irsGiinNo7").val()==""&&$("#irsGiinNo8").val()==""
					&&$("#irsGiinNo9").val()==""&&$("#irsGiinNo10").val()==""&&$("#irsGiinNo11").val()==""&&$("#irsGiinNo12").val()==""
					&&$("#irsGiinNo13").val()==""&&$("#irsGiinNo14").val()==""&&$("#irsGiinNo15").val()==""&&$("#irsGiinNo16").val()==""
					){
					/** 다-7-d (Y -> 다-7-d-1 N-> 다-7-e 체크)*/
					if($('input[name="fatcaIrsUnrptYn"]:checked').val()==undefined){
						alert("글로벌금융회사등록번호(GIIN)이나 다-⑥-e를 입력해주세요");
						$("#fatcaIrsUnrptYn1").focus();
			    		return false;
					}else if($('input[name="fatcaIrsUnrptYn"]:checked').val()=="Y"){
						/** 다-7-d */
						if($('input[name="fatcaIrsUnrptCd"]:checked').length==0){
							alert("다-⑥-e의 해당하는 유형을 체크(√)해주세요");
							$("#fatcaIrsUnrptCd1").focus();
				    		return false;
						}	
					}else if($('input[name="fatcaIrsUnrptYn"]:checked').val()=="N"){
						/** 다-7-e (Y -> 다-7-e-1, 다-7-e-2 체크) */
						if($('input[name="crsIrsUnrptYn"]:checked').val()==undefined){
							alert("다-⑥-f를 입력해주세요");
							$("#crsIrsUnrptYn1").focus();
				    		return false;
						}else if($('input[name="crsIrsUnrptYn"]:checked').val()=="Y"){
							/** 다-7-e */
							if($('input[name="crsIrsUnrptCd"]:checked').length==0){
								alert("다-⑥-f의 해당하는 유형을 체크(√)해주세요");
								$("#crsIrsUnrptCd1").focus();
					    		return false;
							}					
						}
					}
				}
				
			}else if($('input[name="coFinYn"]:checked').val()=="N"){
				/** 다-3 (Y -> 다-3 N -> 다-4 체크)*/
				/** if($('input[name="resReprsRptYn"]:checked').val()==undefined){
					alert("다-③을 입력해주세요");
					$("#resReprsRptYn1").focus();
		    		return false;
				}else if($('input[name="resReprsRptYn"]:checked').val()=="Y"){	
					/** 다-3 
					if($('input[name="resReprsRptKnd"]:checked').length==0){
						alert("다-③의 해당하는 유형을 체크(√)해주세요");
						$("#resReprsRptKnd1").focus();
			    		return false;
					}				
				}else if($('input[name="resReprsRptYn"]:checked').val()=="N"){ */
				if($('input[name="resReprsRptYn"]:checked').val()=="N"){					
					/** 다-4 (Y -> 다-4 N-> 다-5 체크) */
					if($('input[name="atvUnfinYn"]:checked').val()==undefined){
						alert("다-③의 입력해주세요");
						$("#atvUnfinYn1").focus();
			    		return false;
					}else if($('input[name="atvUnfinYn"]:checked').val()=="Y"){
						/** 다-4 */
						if($('input[name="atvUnfinKnd"]:checked').length==0){
							alert("다-③의 해당하는 유형을 체크(√)해주세요");
							$("#atvUnfinKnd1").focus();
				    		return false;
						}
					}else if($('input[name="atvUnfinYn"]:checked').val()=="N"){	
						/** 다-5 (Y -> 다-8 체크) */
						if($('input[name="psvUnfinYn"]:checked').val()==undefined){
							alert("다-④의 입력해주세요");
							$("#psvUnfinYn1").focus();
				    		return false;
						}else if($('input[name="psvUnfinYn"]:checked').val()=="Y"){
							/**다-8 */		
							if (isValidById("custLsNm1", "성(Sur Name)") == false) return false;
							if (isValidById("custFsNm1", "명(Given Name)") == false) return false;
							if (isValidById("birthDt1", "생년월일") == false) return false;
							if (isValidById("birthCntry1", "출생국가") == false) return false;
							
							if (isValidById("cntryCd1", "국가코드") == false) return false;
							if (isValidById("baseAddr1", "주소") == false) return false;
							if (isValidById("dtlAddr1", "상세주소") == false) return false;
							
							if($('input[name="custKnd1"]:checked').length==0){
								alert("개인법인구분을 선택해 주세요.");
								$("#custKnd1_1").focus();
								return false;
							}
							
							
							if($("#taxCntryCd11").val()==""){
								alert("조세목적상 거주지를 입력해주세요.");
								$("#taxCntryCdNm11").focus();
								return false;
							}
							
							if($("#taxCntryCd11").val()=="US"){
								if($('input[name="unrptKnd11"]:checked').length>0){
									alert("미국은 미제출이 불가능합니다");
									$('input[name="unrptKnd11"]').removeAttr('checked');
									$("#tinNo11").focus();
									return false;
								}
								
								if (isValidById("tinNo11", "납세자번호") == false) return false;
												
							}else{
								if($("#tinNo11").val()==""&&$('input[name="unrptKnd11"]:checked').length==0){
									alert("납세자번호 또는 미제출 사유를 입력해주세요");
									$("#tinNo11").focus();
									return false;
								}
							}	
							
							if(common.string.isEngEmpty($("#baseAddr2")) == false){
								alert("현재 거주지 주소는 영문 또는 숫자만 입력 가능 합니다.");
								$("#baseAddr2").focus();
								return false;
							}
							if(common.string.isEngEmpty($("#dtlAddr2")) == false){
								alert("현재 거주지 주소는 영문 또는 숫자만 입력 가능 합니다.");
								$("#dtlAddr2").focus();
								return false;
							}
							if($("#taxCntryCd12").val()!=""){
								if($("#taxCntryCd12").val()=="US"){
									if($('input[name="unrptKnd12"]:checked').length>0){
										alert("미국은 미제출이 불가능합니다");
										$('input[name="unrptKnd12"]').removeAttr('checked');
										$("#tinNo12").focus();
										return false;
									}
									
									if (isValidById("tinNo12", "납세자번호") == false) return false;
													
								}else{
									if($("#tinNo12").val()==""&&$('input[name="unrptKnd12"]:checked').length==0){
										alert("납세자번호 또는 미제출 사유를 입력해주세요");
										$("#tinNo12").focus();
										return false;
									}
								}	
							}
							
							if($("#taxCntryCd21").val()!=""){
								if($("#taxCntryCd21").val()=="US"){
									if($('input[name="unrptKnd21"]:checked').length>0){
										alert("미국은 미제출이 불가능합니다");
										$('input[name="unrptKnd21"]').removeAttr('checked');
										$("#tinNo21").focus();
										return false;
									}
									
									if (isValidById("tinNo21", "납세자번호") == false) return false;
													
								}else{
									if($("#tinNo21").val()==""&&$('input[name="unrptKnd21"]:checked').length==0){
										alert("납세자번호 또는 미제출 사유를 입력해주세요");
										$("#tinNo21").focus();
										return false;
									}
								}	
							}
						
							if($("#taxCntryCd22").val()!=""){
								if($("#taxCntryCd22").val()=="US"){
									if($('input[name="unrptKnd22"]:checked').length>0){
										alert("미국은 미제출이 불가능합니다");
										$('input[name="unrptKnd22"]').removeAttr('checked');
										$("#tinNo22").focus();
										return false;
									}
									
									if (isValidById("tinNo22", "납세자번호") == false) return false;
													
								}else{
									if($("#tinNo22").val()==""&&$('input[name="unrptKnd22"]:checked').length==0){
										alert("납세자번호 또는 미제출 사유를 입력해주세요");
										$("#tinNo22").focus();
										return false;
									}
								}	
							}	
						}
					}
				}
			}
			
		
		}

		//입력항목 검사
		function isValidById(id, label, length) {
			var val = $('#'+id).val();
			if (val == '') {
				alert(label + '을(를) 입력하세요.');
				$('#'+id).focus();
				return false;
			}
			
			if ((typeof length != 'undefined') && isNaN(length) == false) {
				if (val.length != length) {
					alert(label + '을(를) 정확히 입력하세요.');
					$('#'+id).focus();
					return false;
				}
			}
			return true;
		}
		
		
		function whenSave(){
			//유효성 검사
			if (validateForm() == false) {
				return;
			}
			
			//저장 확인
			if(!confirm("본인확인서를 저장 하시겠습니까?")){
				return;
			}
			
			
			//폼복사
			var form = $('#writeForm').clone();
			

			//저장대상자 재지정
			$("#s_cust_no").val($.trim($("#custNo").val()));
			$("#s_cust_nm").val($.trim($("#custNm").val()));
			
			//저장
			$.ajax({
				url: "/due/due/crop/updateExecute.do",
				type : "post",
				dataType : "json",
				data : form.serialize(),
				timeout : 10000,
				success : function(result){

					if(result.resultCode == "true"){
    					//성공
						alert('저장되었습니다.');
    					
    					
    					//재조회
    					whenSubmit();
    				}else{
    					//실패
						alert('저장 중 오류가 발생했습니다.');
    				}
					
				},
				error:function(request, status, error){
					alert("code:"+request.status+"\n"+"message:"+request.responseText+"\n"+"error:"+error);				
				}
			});		
		}
		
	</script>

	<div class="dueContent" style="margin: 20px;">
		
		<!-- 단락간격 -->
		<div class="mt20" style="clear: both;"></div>
		
		<form name="viewForm" id="viewForm" method="post" action="/target/corporationCert/corporationCert_view.do">
			<input type="hidden" name="custNo" id="viewcustNo" value=""/>
			<input type="hidden" name="rptYm" id="viewrptYm" value=""/>
			<input type="hidden" name="isNotView" id="isNotView" value=""/>
		</form>
		
		<form name="searchForm" id="searchForm" method="post" action="/mng/common/search_nation_page.do">
			<input type="hidden" name="pop" id="pop" value="N"/>		
			<input type="hidden" name="pVal" id="pVal" value=""/>
			<input type="hidden" name="modal_name" id="modal_name" value="_MODAL1"/>
		    <input type="hidden" name="cntryCdNm" id="sCntryCdNm" value=""/>
		</form>
		
		<form name="searchForm2" id="searchForm2" method="post" action="/mng/common/search_nationnum_page.do">
			<input type="hidden" name="pop" id="pop" value="N"/>		
			<input type="hidden" name="pVal" id="pVal" value=""/>
			<input type="hidden" name="modal_name" id="modal_name" value="_MODAL1"/>
			<input type="hidden" name="etc1" id="etc1" value=""/>
		</form>
		
		<form name="writeForm" id="writeForm" method="post" action="/due/due/crop/insert.do">		
			<input type="hidden" name="custNo" id="custNo" value="${rmap.param.s_cust_no }"/>
			<input type="hidden" name="fatcaAccHold" id="fatcaAccHold" value=""/>
			<input type="hidden" name="crsAccHold" id="crsAccHold" value=""/>
			<input type="hidden" name="dueSts" id="dueSts" value=""/>
			
			<!-- /subTitle -->
			<div>
				<ul><li class="txt"><b>▶본 확인서는 상호주의에 따른 정기적인 금융정보의 교환을 위한 조세조약의 이행과 관련하여 
				「국제조세조정에 관한 법률」 제 31조 및 같은 법 시행령 제 47조에 의거한 「정기 금융정보 자동교환을 위한 조세조약 이행규정」에 의하여 작성이 요구되는 필수서식입니다.</b></li></ul>
			</div>
			
			<!-- /subTitle -->
			<div class="subTitle">
				<ul><li class="txt">가. 고객 정보</li></ul>
			</div>
			<!-- //subTitle -->				
			<!-- /tableWrap -->
			<table class="tableWrap">
				<colgroup>
					<col width="10%" /><col width="10%" /><col width="30%" /><col width="20%" /><col width="30%" />
				</colgroup>
				<tbody>	
					<tr>
						<th style="text-align:center;" colspan="2" rowspan="2">법인명</th>
						<td>(한글)
							<input type="text" name="custNm" id="custNm" value="" class="AXInput W140" />						
						</td>		
						<th style="text-align:center;" rowspan="2">전화번호</th>
						<td rowspan="2">
							국가번호 : <input type="text" name="telNo0" id="telNo0" value="" numberOnly="true" maxlength="3" class="AXInput W50" />
							<a href="javascript:popupSearchNationNum('0')"><img src="/images/common/btn_search.gif"></a>
							<br/><br/><input type="text" name="telNo1" id="telNo1" value="" numberOnly="true" maxlength="3" class="AXInput W30" /> - <input type="text" name="telNo2" id="telNo2" value="" numberOnly="true"  maxlength="4" class="AXInput W50" /> - <input type="text" name="telNo3" id="telNo3" value="" numberOnly="true"  maxlength="4" class="AXInput W50" />
						</td>									
					</tr>
					
					<tr>
						<td>(영문)
						<input type="text" name="custEngNm" id="custEngNm" value="" class="AXInput W140" />
							<button class="AXButtonSmall Gray" type="button" id="btn_search" onclick="convertEng('custEngNm:');return false;">영문변환</button>	
						</td>
					</tr>
					
					<tr>
						<th style="text-align:center;" colspan="2" >법인등록번호</th>
						<td>
							<input type="text" name="cprNo1" id="cprNo1" value="" numberOnly="true" maxlength="6" class="AXInput W80" /> - <input type="text" name="cprNo2" id="cprNo2" value="" numberOnly="true" maxlength="7" class="AXInput W80" />
						</td>			
						<th style="text-align:center;">사업자등록번호</th>
						<td>							
							<input type="text" name="rnmNo1" id="rnmNo1" value="" numberOnly="true" maxlength="3" class="AXInput W50" /> - <input type="text" name="rnmNo2" id="rnmNo2" value="" numberOnly="true" maxlength="2" class="AXInput W50" /> - <input type="text" name="rnmNo3" id="rnmNo3" value="" numberOnly="true" maxlength="5" class="AXInput W50" />							 					
						</td>		
					</tr>
					
					<tr>
						<th style="text-align:center;" rowspan="3">거주지 주소<br/>(본사 주소)</th>
						<th style="text-align:center;">국가코드</th>						
						<td colspan="3">							
							<input type="text" name="cntryCd0" id="cntryCd0" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="cntryCdNm0" id="cntryCdNm0" value="" class="AXInput W150" readonly/>&nbsp;
							<a href="javascript:popupSearchNation('0')"><img src="/images/common/btn_search.gif"></a>&nbsp;
							<button class="AXButtonSmall Gray" type="button" id="btn_search" onclick="deleteNation('0');">삭제</button>&nbsp;
							※한국이 아닌 경우 주소를 영어로 작성해 주시기 바랍니다.			
						</td>			
					</tr>
					<tr>						
						<th style="text-align:center;">주소</th>						
						<td colspan="3">
							<input type="text" name="baseAddr" id="baseAddr" value="" alphaOnly="true" class="AXInput" style="width:80%"/>						
						</td>			
					</tr>
					<tr>						
						<th style="text-align:center;">상세주소</th>						
						<td colspan="3">
							<input type="text" name="dtlAddr" id="dtlAddr" value="" class="AXInput" style="width:80%"/>
							<button class="AXButtonSmall Gray" type="button" id="btn_search" onclick="convertEng('baseAddr:dtlAddr');return false;">영문변환</button>								
						</td>			
					</tr>					
				</tbody>
			</table>
			
			<div class="subTitle">
				<ul><li class="txt">나. 조세목적상 거주지국 확인(한국인 경우 기재 생략)</li></ul>
			</div>
			
			
			<table class="tableWrap">
				<tbody>					
					<tr>
						<th colspan="4" style="text-align:center;border-top-style:hidden;">본사 설립지국 등(조세목적상 거주지국)</th>					
						<th style="text-align:center;border-top-style:hidden;">납세자번호(TIN)</th>
						<th colspan="2" style="text-align:center;border-top-style:hidden;">납세자번호 미기재 사유 선택(√)</th>		
						
					</tr>
					<tr>
						<td style="text-align:center;"><b>1</b></td>					
						<td colspan="3">
							<input type="text" name="taxCntryCd01" id="taxCntryCd01" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="taxCntryCdNm01" id="taxCntryCdNm01" value="" class="AXInput W100" readonly/>&nbsp;
							<a href="javascript:popupSearchNation('01')"><img src="/images/common/btn_search.gif"></a>&nbsp;
							<button class="AXButtonSmall Gray" type="button" id="btn_search" onclick="deleteNation('01');">삭제</button>	
						</td>
						<td style="text-align:center;">
							<input type="text" name="tinNo01" id="tinNo01" value="" numberAlpha="true" class="AXInput W200"  maxlength="30" />						
						</td>
						<td colspan="2" style="text-align:center;">
							<input type="radio" id="unrptKnd011" name="unrptKnd01" class="unselectableRadio" style="" value="01"   /><label for="unrptKnd011" class="labelNone">미발급 국가</label>&nbsp;
							<input type="radio" id="unrptKnd012" name="unrptKnd01" class="unselectableRadio" style="" value="02"   /><label for="unrptKnd012" class="labelNone">조세당국이 요구하지 않음</label>&nbsp;
							<input type="radio" id="unrptKnd013" name="unrptKnd01" class="unselectableRadio" style="" value="03"   /><label for="unrptKnd013" class="labelNone">미취득</label>							
						</td>							
					</tr>
					<tr>
						<td style="text-align:center;"><b>2</b></td>					
						<td colspan="3">
							<input type="text" name="taxCntryCd02" id="taxCntryCd02" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="taxCntryCdNm02" id="taxCntryCdNm02" value="" class="AXInput W100" readonly/>&nbsp;
							<a href="javascript:popupSearchNation('02')"><img src="/images/common/btn_search.gif"></a>&nbsp;
							<button class="AXButtonSmall Gray" type="button" id="btn_search" onclick="deleteNation('02');">삭제</button>			
						</td>
						<td style="text-align:center;">
							<input type="text" name="tinNo02" id="tinNo02" value="" numberAlpha="true" class="AXInput W200" maxlength="30" />						
						</td>
						<td colspan="2" style="text-align:center;">
							<input type="radio" id="unrptKnd021" name="unrptKnd02" class="unselectableRadio" style="" value="01"   /><label for="unrptKnd021" class="labelNone">미발급 국가</label>&nbsp;
							<input type="radio" id="unrptKnd022" name="unrptKnd02" class="unselectableRadio" style="" value="02"   /><label for="unrptKnd022" class="labelNone">조세당국이 요구하지 않음</label>&nbsp;
							<input type="radio" id="unrptKnd023" name="unrptKnd02" class="unselectableRadio" style="" value="03"   /><label for="unrptKnd023" class="labelNone">미취득</label>									
						</td>						
					</tr>
					<tr>
						<td style="text-align:center;"><b>3</b></td>					
						<td colspan="3">
							<input type="text" name="taxCntryCd03" id="taxCntryCd03" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="taxCntryCdNm03" id="taxCntryCdNm03" value="" class="AXInput W100" readonly/>&nbsp;
							<a href="javascript:popupSearchNation('03')"><img src="/images/common/btn_search.gif"></a>&nbsp;
							<button class="AXButtonSmall Gray" type="button" id="btn_search" onclick="deleteNation('03');">삭제</button>				
						</td>
						<td style="text-align:center;">
							<input type="text" name="tinNo03" id="tinNo03" value="" numberAlpha="true" class="AXInput W200" maxlength="30" />						
						</td>
						<td colspan="2" style="text-align:center;">
							<input type="radio" id="unrptKnd031" name="unrptKnd03" class="unselectableRadio" style="" value="01"   /><label for="unrptKnd031" class="labelNone">미발급 국가</label>&nbsp;
							<input type="radio" id="unrptKnd032" name="unrptKnd03" class="unselectableRadio" style="" value="02"   /><label for="unrptKnd032" class="labelNone">조세당국이 요구하지 않음</label>&nbsp;
							<input type="radio" id="unrptKnd033" name="unrptKnd03" class="unselectableRadio" style="" value="03"   /><label for="unrptKnd033" class="labelNone">미취득</label>							
						</td>						
					</tr>
					<tr>
						<td colspan="4" style="text-align:center;"><b>미기재 사유가 '미취득'인 경우<br/> 사유를 기재하여 주십시오</b></td>					
						<td colspan="3">
							<input type="text" name="unrptRsn0" id="unrptRsn0" value="" class="AXInput" style="width:550px"/>						
						</td>											
					</tr>
				</tbody>
			</table>	


			<div class="subTitle">
				<ul><li class="txt">다. 확인사항</li></ul>
			</div>


			<table class="tableWrap">
				<colgroup>
					<col width="5%" /><col width="75%" /><col width="20%" />
				</colgroup>
				<tbody>		
					<tr>
						<th colspan="3">■ 아래 질문 ①~④ 질문에 순차적으로 답변해 주시기 바랍니다.<br/>
						■ 용어 설명 및 상세한 작성방법은 [본인확인서(법인용)설명서]를 참조하시기 바랍니다.
						</th>														
					</tr>															
					<tr>
						<td style="text-align:center;">① </td>
						<td>귀 법인은 <b>조세목적상 미국법인 또는 미국기관</b> 등에 해당하십니까?<br/>[예]를 선택한 경우 뒷면 ⑤항을 작성하시고, 아래 ②항으로 이동<br/>[아니오]를 선택한 경우, 아래 ②항으로 이동 </td>
						<td style="text-align:center;">							
							<input type="radio" name="resUsYn" id="resUsYn1" value="Y" onClick="checkNa1();">예&nbsp;&nbsp;						
							<input type="radio" name="resUsYn" id="resUsYn2" value="N" onClick="checkNa1();" >아니요												
						</td>							
					</tr>
					<tr>
						<td style="text-align:center;">②</td>
						<td>귀 법인은 <b>예금기관, 수탁기관, 투자법인 또는 특정보험회사(이하 "금융회사")</b>에 해당하십니까?<br/>[예]를 선택한 경우 아래 항목은 답변하실 필요 없이 뒷면 ⑥항 및 「라.본인확인」작성 후 완료<br/>[아니오]를 선택한 경우 질문 ③항으로 이동</td>
						<td style="text-align:center;">
							<input type="radio" name="coFinYn" id="coFinYn1" value="Y" onClick="checkNa2();">예&nbsp;&nbsp;						
							<input type="radio" name="coFinYn" id="coFinYn2" value="N" onClick="checkNa2();">아니요							
						</td>							
					</tr>
					<tr>
						<td rowspan="2" style="text-align:center;">③</td>
						<td>귀 법인은 다음의 <b>능동적 비금융법인</b> 중 하나에 해당하십니까?<br/>[예]를 선택한 경우 다음 중 해당하는 유형에 체크(√)하고「라.본인확인」작성 후 완료, [아니오]를 선택한 경우 아래 ④항으로 이동</td>
						<td style="text-align:center;">
							<input type="radio" name="atvUnfinYn" id="atvUnfinYn1" value="Y" onClick="checkNa4();" class="na-3-1">예&nbsp;&nbsp;						
							<input type="radio" name="atvUnfinYn" id="atvUnfinYn2" value="N" onClick="checkNa4();" class="na-3-1">아니요							
						</td>							
					</tr>	
					<tr>						
						<td colspan="2">
							<table class="tableWrap" width="100%">
								<colgroup>
									<col width="40%" /><col width="60%" />
								</colgroup>
								<tbody>	
									<tr>						
										<td colspan="4" style="border-style:hidden;">
											<input type="radio" id="atvUnfinKnd2" name="atvUnfinKnd" class="unselectableRadio na-4" style="" value="02"/><label for="atvUnfinKnd1" class="labelNone">01.능동적 일반법인</label>: 직전 연도 총 수입의 50% 미만이 수동적 수입이고, 직전 연도의 보유 자산 중 50%미만이 수동적 수입을 창출하거나 수동적 수입의 창출을 위하여 보유된 경우  						 
										</td>	
									</tr>
									<tr>
										<td style="border-style:hidden;">	
											<input type="radio" id="atvUnfinKnd9" name="atvUnfinKnd" class="unselectableRadio na-3" style="" value="09"/><label for="atvUnfinKnd1" class="labelNone">02.주권상장법인</label>			 													
										</td>		
										<td style="border-style:hidden;">				 									
				 							<input type="radio" id="atvUnfinKnd1" name="atvUnfinKnd" class="unselectableRadio na-4" style="" value="01"/><label for="atvUnfinKnd1" class="labelNone">08.신생 비금융외국법인</label>		 
										</td>	
									</tr>
									<tr>
										<td style="border-style:hidden;">
											<input type="radio" id="atvUnfinKnd10" name="atvUnfinKnd" class="unselectableRadio na-3" style="" value="10"/><label for="atvUnfinKnd10" class="labelNone">03.주권상장법인의 특수관계법인</label>
										</td>
										<td style="border-style:hidden;">	
											<input type="radio" id="atvUnfinKnd3" name="atvUnfinKnd" class="unselectableRadio na-4" style="" value="03"/><label for="atvUnfinKnd3" class="labelNone">09.청산 또는 조직 변경 중인 비금융 법인</label>			 							
										</td>	
									</tr>
									<tr>										
										<td style="border-style:hidden;">				 									
				 							<input type="radio" id="atvUnfinKnd7" name="atvUnfinKnd" class="unselectableRadio na-4" style="" value="07"/><label for="atvUnfinKnd7" class="labelNone">04.미국령 소재 법인</label>			 
										</td>			
										<td style="border-style:hidden;">		
											<input type="radio" id="atvUnfinKnd6" name="atvUnfinKnd" class="unselectableRadio na-4" style="" value="06"/><label for="atvUnfinKnd6" class="labelNone">10.비금융그룹</label>			 							
										</td>										
									</tr>
									<tr>										
										<td style="border-style:hidden;">	
											<input type="radio" id="atvUnfinKnd5" name="atvUnfinKnd" class="unselectableRadio na-4" style="" value="05"/><label for="atvUnfinKnd5" class="labelNone">05.지주회사/재무센터/전속금융회사</label>						 			 							
										</td>							
										<td style="border-style:hidden;">				 							
				 							<input type="radio" id="atvUnfinKnd8" name="atvUnfinKnd" class="unselectableRadio na-4" style="" value="08"/><label for="atvUnfinKnd8" class="labelNone">11.미국연방세법 제501(C)법인</label>						 
										</td>					
									</tr>
									<tr>
										<td style="border-style:hidden;">
											<input type="radio" id="atvUnfinKnd11" name="atvUnfinKnd" class="unselectableRadio na-3" style="" value="11"/><label for="atvUnfinKnd11" class="labelNone">06.정부기관(정부소유 법인 포함)</label>
										</td>
										<td style="border-style:hidden;">
											<input type="radio" id="atvUnfinKnd12" name="atvUnfinKnd" class="unselectableRadio na-3" style="" value="12"/><label for="atvUnfinKnd12" class="labelNone">12.중앙은행</label>
										</td>
									</tr>
									<tr>
										<td style="border-style:hidden;">
											<input type="radio" id="atvUnfinKnd13" name="atvUnfinKnd" class="unselectableRadio na-3" style="" value="13"/><label for="atvUnfinKnd13" class="labelNone">07.국제기구</label>
										</td>												
										<td style="border-style:hidden;">	
											<input type="radio" id="atvUnfinKnd4" name="atvUnfinKnd" class="unselectableRadio na-4" style="" value="04"/><label for="atvUnfinKnd4" class="labelNone">13.공익적 법인</label>			 								
										</td>		
									</tr>					
									<tr>
										<td colspan ="4" style="border-style:hidden;">
											<table class="tableWrap" width="90%">
												<colgroup>
													<col width="100%" />
												</colgroup>
												<tbody>						
													<tr>	
														<td>▶ 수동적 수입이란 이자, 배당, 임대료, 수동적 자산 매각이익 등에서 발생한 수입을 의미하며, 적극적인 영업활동에 의한 임대료는 제외한다.</td>
													</tr>
												</tbody>
											</table>		  						 
										</td>			
									</tr>
								</tbody>
							</table>								
						</td>							
					</tr>
					<tr>
						<td rowspan="2" style="text-align:center;">④</td>
						<td>②~③ 질문에 모두 [아니오]로 답변하신 귀 법인은 <b>수동적 비금융법인</b>에 해당합니다.<br/>귀 법인에 실질적인 지배력(25%초과 지분 직·간접적 보유 포함)을 행사하는 해외 납세자가 있으십니까?<br/>
							[예]를 선택한 경우, 뒷면 ⑦항 및 「라.본인확인」작성 후 완료<br/>[아니오]를 선택한 경우, 「라.본인확인」작성 후 완료
						</td>
						<td style="text-align:center;">
							<input type="radio" name="psvUnfinYn" id="psvUnfinYn1" value="Y" onClick="checkNa5();" class="na-4-1">예&nbsp;&nbsp;						
							<input type="radio" name="psvUnfinYn" id="psvUnfinYn2" value="N" onClick="checkNa5();" class="na-4-1">아니요							
						</td>							
					</tr>	
					<tr>						
						<td colspan="2"><b>▶ "수동적 비금융법인"</b>이란 직전 연도 <b>총 수입의 50% 이상이 수동적 수입</b>에 해당하고, 직전 연도의 보유 자산 중 50% 이상이 수동적 수입을<br/>창출하거나 수동적 수입의 창출을 위하여 보유되는 법인을 의미합니다.
						</td>
					</tr>	
				</tbody>
			</table>	
			<br/>		
			<table class="tableWrap">
				<colgroup>
					<col width="100%" />
				</colgroup>
				<tbody>	
					<tr>
						<th style="text-align:center;">추가 확인 사항</th>
					</tr>	 
					<tr>
						<td>본 페이지에서는 본인확인서(법인용) 앞면의 다. 확인사항에 귀 법인이 기재하신 내용 중 [예]라고 표기한 사항에 대하여 추가로 확인하고자 합니다.<br/>
							해당 항목에 대한 답변을 기재한 후 앞면의 라.본인 확인란을 작성하셔서 당사에 제출해 주시기 바랍니다.
						</td>
					</tr>
				</tbody>
			</table>	


			<div class="subTitle">
				<ul><li class="txt">A. FATCA 보고제외(다-① 질문에 [예]를 선택한 경우)</li></ul>
			</div>


			<table class="tableWrap">
				<colgroup>
					<col width="5%" /><col width="70%" /><col width="25%" />
				</colgroup>
				<tbody>							
					<tr>
						<td rowspan="2" style="text-align:center;">⑤</td>
						<td><b>미국법인 또는 미국기관 등에 해당하는 경우</b> - 다음의 보고 제외 미국법인 유형중 해당하십니까?<br/>[예]를 선택한 경우 다음 중 해당하는 유형에 체크(√)하시기 바랍니다.</td>
						<td style="text-align:center;">
							<input type="radio" name="rptUnsubYn" id="rptUnsubYn1" value="Y" onClick="checkNa6();" class="na-1">예&nbsp;&nbsp;						
							<input type="radio" name="rptUnsubYn" id="rptUnsubYn2" value="N" onClick="checkNa6();" class="na-1">아니요							
						</td>							
					</tr>	
					<tr>						
						<td colspan="2">
							<table class="tableWrap" width="100%">
								<colgroup>
									<col width="30%" /><col width="40%" /><col width="30%" />
								</colgroup>
								<tbody>						
									<tr>										
										<td style="border-style:hidden;">				 
											<input type="radio" id="rptUnsubKnd1" name="rptUnsubKnd" class="unselectableRadio na-6" style="" value="01"/><label for="rptUnsubKnd1" class="labelNone">01.주권상장법인</label>									
										</td>	
										<td style="border-style:hidden;">				 
											<input type="radio" id="rptUnsubKnd2" name="rptUnsubKnd" class="unselectableRadio na-6" style="" value="02"/><label for="rptUnsubKnd2" class="labelNone">05.미국 세법에 따른 면세기구 또는 퇴직연금</label>									
										</td>	
										<td style="border-style:hidden;">				 							
				 							<input type="radio" id="rptUnsubKnd3" name="rptUnsubKnd" class="unselectableRadio na-6" style="" value="03"/><label for="rptUnsubKnd3" class="labelNone">09.미국 소재 공통투자신탁펀드</label>					 
										</td>			
									</tr>									
									<tr>										
										<td style="border-style:hidden;">		
											<input type="radio" id="rptUnsubKnd4" name="rptUnsubKnd" class="unselectableRadio na-6" style="" value="04"/><label for="rptUnsubKnd4" class="labelNone">02.주권상장법인의 특수관계법인</label>		 								
										</td>	
										<td style="border-style:hidden;">	
											<input type="radio" id="rptUnsubKnd5" name="rptUnsubKnd" class="unselectableRadio na-6" style="" value="05"/><label for="rptUnsubKnd5" class="labelNone">06.미국 소재 은행</label>				 													
										</td>	
										<td style="border-style:hidden;">				 							
											<input type="radio" id="rptUnsubKnd6" name="rptUnsubKnd" class="unselectableRadio na-6" style="" value="06"/><label for="rptUnsubKnd6" class="labelNone">10.미국 소재 특정 면세 신탁 등</label>
										</td>			
									</tr>
									<tr>										
										<td style="border-style:hidden;">				 						
											<input type="radio" id="rptUnsubKnd7" name="rptUnsubKnd" class="unselectableRadio na-6" style="" value="07"/><label for="rptUnsubKnd7" class="labelNone">03.미국 정부기관 등</label>	
										</td>	
										<td style="border-style:hidden;">				 							
											<input type="radio" id="rptUnsubKnd8" name="rptUnsubKnd" class="unselectableRadio na-6" style="" value="08"/><label for="rptUnsubKnd8" class="labelNone">07.미국 세법에 따른 부동산 투자신탁</label>
										</td>	
										<td style="border-style:hidden;">				 							
											<input type="radio" id="rptUnsubKnd9" name="rptUnsubKnd" class="unselectableRadio na-6" style="" value="09"/><label for="rptUnsubKnd9" class="labelNone">11.미국 소재 특정 금융상품 딜러</label>
										</td>			
									</tr>
									<tr>										
										<td style="border-style:hidden;">				 							
											<input type="radio" id="rptUnsubKnd10" name="rptUnsubKnd" class="unselectableRadio na-6" style="" value="10"/><label for="rptUnsubKnd10" class="labelNone">04.미국령 지역 관할정부(기관) 등</label>
										</td>	
										<td style="border-style:hidden;">
											<input type="radio" id="rptUnsubKnd11" name="rptUnsubKnd" class="unselectableRadio na-6" style="" value="11"/><label for="rptUnsubKnd11" class="labelNone">08.미국 소재 특정 규제 대상 투자회사 등</label>
										</td>	
										<td style="border-style:hidden;">
											<input type="radio" id="rptUnsubKnd12" name="rptUnsubKnd" class="unselectableRadio na-6" style="" value="12"/><label for="rptUnsubKnd12" class="labelNone">12.미국 소재 특정 중개인</label>
										</td>			
									</tr>
								</tbody>
							</table>								
						</td>							
					</tr>					
				</tbody>
			</table>


			<div class="subTitle">
				<ul><li class="txt">B. 금융회사(다-② 질문에 [예]를 선택한 경우)</li></ul>
			</div>


			<table class="tableWrap">
				<colgroup>
					<col width="5%" /><col width="5%" /><col width="15%" /><col width="50%" /><col width="25%" />
				</colgroup>
				<tbody>								
					<tr>
						<td rowspan="14" style="text-align:center;">⑥</td>
						<td colspan="4">금융회사에 해당하면 a,b,c,d(e,f) 항목 모두 작성해 주시기 바랍니다.<br/>▶ 금융지주회사 및 여신전문 금융회사(신용카드회사, 캐피탈 등)는 금융회사로 분류하지 않습니다.</td>
					</tr>	
					<tr>
						<td style="text-align:center;">a</td>
						<td colspan="2">CRS 협력관할권이 아닌 국가 또는 지역에 소재하며, 다른 금융회사가 지분을 수요하는 투자법인으로 실질지배자가 있습니까? [예]를 선택한 경우 ⑦항을 작성하시기 바랍니다.</td>
						<td style="text-align:center;">
							<input type="radio" name="rlRlrYn" id="rlRlrYn1" value="Y" onClick="checkNa5();" class="na-2">예&nbsp;&nbsp;						
							<input type="radio" name="rlRlrYn" id="rlRlrYn2" value="N" onClick="checkNa5();" class="na-2">아니요							
						</td>								
					</tr>	
					<tr>
						<td style="text-align:center;">b</td>
						<td colspan="2">국내 금융회사 또는 FATCA협정 체결국 금융회사입니까?</td>
						<td style="text-align:center;">
							<input type="radio" name="intnFtcYn" id="intnFtcYn1" value="Y" class="na-2">예&nbsp;&nbsp;						
							<input type="radio" name="intnFtcYn" id="intnFtcYn2" value="N" class="na-2">아니요							
						</td>								
					</tr>	
					<tr>
						<td style="text-align:center;">c</td>
						<td colspan="2">FATCA에 참여하지 않거나 미국국세청(IRS)으로부터 비참여 금융회사로 분류되어 있습니까?</td>
						<td style="text-align:center;">
							<input type="radio" name="irsRgsYn" id="irsRgsYn1" value="Y" class="na-2">예&nbsp;&nbsp;						
							<input type="radio" name="irsRgsYn" id="irsRgsYn2" value="N" class="na-2">아니요							
						</td>								
					</tr>			
					<tr>
						<td rowspan="2"style="text-align:center;">d</td>
						<td colspan="3">미국국세청(IRS)에 글로벌금융회사등록번호(GIIN)가 등록되어 있으면 d항목을 작성하고, 그렇지 않으면 e항목과 f항목을 작성해 주시기 바랍니다.</td>														
					</tr>
					<tr>
						<td colspan="3">
							<table class="tableWrap" width="100%">
								<colgroup>
									<col width="20%" /><col width="80%" />								
								</colgroup>
								<tbody>						
									<tr>										
										<td style="text-align:center;">
				 							GIIN						 
										</td>	
										<td style="text-align:center;">
				 							<input type="text" name="irsGiinNo1" id="irsGiinNo1" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 										
				 							<input type="text" name="irsGiinNo2" id="irsGiinNo2" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 										
				 							<input type="text" name="irsGiinNo3" id="irsGiinNo3" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 										
				 							<input type="text" name="irsGiinNo4" id="irsGiinNo4" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 										
				 							<input type="text" name="irsGiinNo5" id="irsGiinNo5" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 										
				 							<input type="text" name="irsGiinNo6" id="irsGiinNo6" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 										
				 							· 
				 							<input type="text" name="irsGiinNo7" id="irsGiinNo7" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 										
				 							<input type="text" name="irsGiinNo8" id="irsGiinNo8" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 										
				 							<input type="text" name="irsGiinNo9" id="irsGiinNo9" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 										
				 							<input type="text" name="irsGiinNo10" id="irsGiinNo10" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 										
				 							<input type="text" name="irsGiinNo11" id="irsGiinNo11" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />
				 							·							 
				 							<input type="text" name="irsGiinNo12" id="irsGiinNo12" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 														 														 										             
				 							<input type="text" name="irsGiinNo13" id="irsGiinNo13" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 										
				 							·
				 							<input type="text" name="irsGiinNo14" id="irsGiinNo14" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 														 														 										             
				 							<input type="text" name="irsGiinNo15" id="irsGiinNo15" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 										
				 							<input type="text" name="irsGiinNo16" id="irsGiinNo16" value="" numberAlpha="true" maxlength="1" class="AXInput W10 na-2" />							 				 							
										</td>										
									</tr>																										
								</tbody>
							</table>
						</td>
					</tr>	
					<tr>
						<td rowspan="2" style="text-align:center;">e</td>
						<td colspan="2">글로벌금융회사등록번호(GIIN)가 없는 경우, 다음 중 해당하는 금융회사 유형이 있습니까?<br/>[예]를 선택한 경우 다음 중 해당하는 유형에 체크(√)하시기 바랍니다.<b>[FATCA비보고 대상유형 선택]</b></td>
						<td style="text-align:center;">
							<input type="radio" name="fatcaIrsUnrptYn" id="fatcaIrsUnrptYn1" value="Y" class="na-2" onClick="checkNa71();">예&nbsp;&nbsp;						
							<input type="radio" name="fatcaIrsUnrptYn" id="fatcaIrsUnrptYn2" value="N" class="na-2" onClick="checkNa71();">아니요							
						</td>								
					</tr>		
					<tr>						
							<td colspan="3">
								<table class="tableWrap" width="100%">
									<colgroup>
										<col width="30%" /><col width="40%" /><col width="30%" />
									</colgroup>
								<tbody>						
					<tr>					
							<td style="border-style:hidden;">		
								<input type="radio" id="fatcaIrsUnrptCd1" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="01"/><label for="fatcaIrsUnrptCd1" class="labelNone">01.지역고객 기반 금융회사</label>		 								
							</td>	
							<td style="border-style:hidden;">
								<input type="radio" id="fatcaIrsUnrptCd2" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="06"/><label for="fatcaIrsUnrptCd2" class="labelNone">07.피지배 외국회사</label>
							</td>
							<td style="border-style:hidden;">	
								<input type="radio" id="fatcaIrsUnrptCd3" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="11"/><label for="fatcaIrsUnrptCd3" class="labelNone">12.적격 퇴직연기금</label>			 							
							</td>																							
					</tr>									
					<tr>										
							<td style="border-style:hidden;">
								<input type="radio" id="fatcaIrsUnrptCd4" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="02"/><label for="fatcaIrsUnrptCd4" class="labelNone">02.지역은행</label>
							</td>	
							<td style="border-style:hidden;">	
								<input type="radio" id="fatcaIrsUnrptCd5" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="07"/><label for="fatcaIrsUnrptCd5" class="labelNone">08.피후원 폐쇄형 투자기구</label>			 							
							</td>						
							<td style="border-style:hidden;">
								<input type="radio" id="fatcaIrsUnrptCd6" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="12"/><label for="fatcaIrsUnrptCd6" class="labelNone">13.다수참여 퇴직펀드</label>				 							
							</td>
					</tr>									
					<tr>										
							<td style="border-style:hidden;">			
								<input type="radio" id="fatcaIrsUnrptCd7" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="03"/><label for="fatcaIrsUnrptCd7" class="labelNone">03.소액계좌 금융회사</label>	 							
							</td>	
							<td style="border-style:hidden;">
								<input type="radio" id="fatcaIrsUnrptCd8" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="08"/><label for="fatcaIrsUnrptCd8" class="labelNone">09.금융회사 자료제출형 투자법인</label>				 											
							</td>				
							<td style="border-style:hidden;">
								<input type="radio" id="fatcaIrsUnrptCd9" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="13"/><label for="fatcaIrsUnrptCd9" class="labelNone">14.소수참여 퇴직펀드</label>
							</td>	
					</tr>
					<tr>	
							<td style="border-style:hidden;">			
								<input type="radio" id="fatcaIrsUnrptCd10" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="04"/><label for="fatcaIrsUnrptCd10" class="labelNone">04.수탁자 자료제출형 신탁</label>	 												
							</td>		
							<td style="border-style:hidden;">
								<input type="radio" id="fatcaIrsUnrptCd11" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="09"/><label for="fatcaIrsUnrptCd11" class="labelNone">10.국내설립 면제집합투자기구</label>
							</td>					
							<td style="border-style:hidden;">
								<input type="radio" id="fatcaIrsUnrptCd12" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="14"/><label for="fatcaIrsUnrptCd12" class="labelNone">15.정부단체 등의 연금펀드</label>
							</td>		
					</tr>
					<tr>
							<td style="border-style:hidden;">
								<input type="radio" id="fatcaIrsUnrptCd13" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="05"/><label for="fatcaIrsUnrptCd13" class="labelNone">05.피후원 투자기구</label>
							</td>		
							<td style="border-style:hidden;">
								<input type="radio" id="fatcaIrsUnrptCd14" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="10"/><label for="fatcaIrsUnrptCd14" class="labelNone">11.한시적 채권발행 투자기구</label>
							</td>
							<td style="border-style:hidden;">	
								<input type="radio" id="fatcaIrsUnrptCd15" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="15"/><label for="fatcaIrsUnrptCd15" class="labelNone">16.특정 투자법인</label>			 							
							</td>				
					</tr>									
					<tr>											
							<td style="border-style:hidden;">	
								<input type="radio" id="fatcaIrsUnrptCd16" name="fatcaIrsUnrptCd" class="unselectableRadio na-7-3" style="" value="16"/><label for="fatcaIrsUnrptCd16" class="labelNone">06.별정우체국 연금관리단</label>				 							
							</td>	
					</tr>				 				
					</tbody>
					</table>							
					</td>								
					</tr>				
					<tr>
						<td rowspan="3" style="text-align:center;">f</td>						
						<td colspan="2">글로벌금융회사등록번호(GIIN)가 없는 경우, 다음 중 해당하는 금융회사 유형이 있습니까?<br/>[예]를 선택한 경우 다음 중 해당하는 유형에 체크(√)하시기 바랍니다.<b>[CRS비보고 대상유형 선택]</b></td>
						<td style="text-align:center;">
							<input type="radio" name="crsIrsUnrptYn" id="crsIrsUnrptYn1" value="Y" class="na-7-2" onClick="checkNa72();">예&nbsp;&nbsp;						
							<input type="radio" name="crsIrsUnrptYn" id="crsIrsUnrptYn2" value="N" class="na-7-2" onClick="checkNa72();">아니요							
						</td>											
					</tr>
					<tr>
					<td colspan="3">
							<table class="tableWrap" width="100%">
								<colgroup>
									<col width="30%" /><col width="40%" /><col width="30%" />
								</colgroup>
								<tbody>		
									<tr>										
										<td style="border-style:hidden;">	
											<input type="radio" id="crsIrsUnrptCd1" name="crsIrsUnrptCd" class="unselectableRadio na-7-1" style="" value="01"/><label for="crsIrsUnrptCd1" class="labelNone">17.국내지점전용 금융회사</label>			 												
										</td>
										<td style="border-style:hidden;">	
											<input type="radio" id="crsIrsUnrptCd2" name="crsIrsUnrptCd" class="unselectableRadio na-7-1" style="" value="04"/><label for="crsIrsUnrptCd2" class="labelNone">20.금융회사 자료제출형 투자법인</label>			 											
										</td>	
										<td style="border-style:hidden;">
											<input type="radio" id="crsIrsUnrptCd3" name="crsIrsUnrptCd" class="unselectableRadio na-7-1" style="" value="07"/><label for="crsIrsUnrptCd3" class="labelNone">23.소수참여 퇴직펀드</label>
										</td>																									
									</tr>		
									<tr>	
										<td style="border-style:hidden;">
											<input type="radio" id="crsIrsUnrptCd4" name="crsIrsUnrptCd" class="unselectableRadio na-7-1" style="" value="02"/><label for="crsIrsUnrptCd4" class="labelNone">18.금융위원회 인정 금융회사</label>
										</td>	
										<td style="border-style:hidden;">
											<input type="radio" id="crsIrsUnrptCd5" name="crsIrsUnrptCd" class="unselectableRadio na-7-1" style="" value="05"/><label for="crsIrsUnrptCd5" class="labelNone">21.면제집합투자기구</label>				 							
										</td>	
										<td style="border-style:hidden;">
											<input type="radio" id="crsIrsUnrptCd6" name="crsIrsUnrptCd" class="unselectableRadio na-7-1" style="" value="08"/><label for="crsIrsUnrptCd6" class="labelNone">24.정부단체 등의 연금펀드</label>
										</td>																										
									</tr>									
									<tr>										
										<td style="border-style:hidden;">			
											<input type="radio" id="crsIrsUnrptCd7" name="crsIrsUnrptCd" class="unselectableRadio na-7-1" style="" value="03"/><label for="crsIrsUnrptCd7" class="labelNone">19.수탁자 자료 제출형 신탁</label>	 												
										</td>											
										<td style="border-style:hidden;">		
											<input type="radio" id="crsIrsUnrptCd8" name="crsIrsUnrptCd" class="unselectableRadio na-7-1" style="" value="06"/><label for="crsIrsUnrptCd8" class="labelNone">22.다수참여 퇴직펀드</label>		 							
										</td>	
										<td style="border-style:hidden;">	
											<input type="radio" id="crsIrsUnrptCd9" name="crsIrsUnrptCd" class="unselectableRadio na-7-1" style="" value="09"/><label for="crsIrsUnrptCd9" class="labelNone">25.별정우체국 연금관리단</label>			 							
										</td>
									</tr>									
								</tbody>
							</table>							
						</td>
					</tr>	
				</tbody>
			</table>
									
								
			<div class="subTitle">
				<ul><li class="txt">C. 실질적 지배자(다-④ 질문에 [예]를 선택한 경우 또는 B-⑥-a 질문에 [예]를 선택한 경우)</li></ul>
			</div>


			<table class="tableWrap">
				<colgroup>
					<col width="5%" />
					<col width="5%" />
					<col width="13%" />
					<col width="5%" />
					<col width="5%" />
					<col width="13%" />
					<col width="10%" />
					<col width="15%" />
					<col width="40%" />
				</colgroup>
				<tbody>	
					<tr>
						<td rowspan="21" style="text-align:center;">⑦</td>
						<td colspan="8">귀 법인에 실질적인 지배력(25% 초과 지분 직간접적 보유 포함)을 행사하는 해외 납세자의 성명, 출생국가, 생년월일, 주소 및 납세자등록번호<br>(SSN-Social Security Number 또는 ITIN-Individual Tax Identification Number)를 빠짐없이 기재하여 주시기 바랍니다.</td>
					</tr>					
					<tr>
						<th rowspan="2" colspan="2" style="text-align:center;">영문성명<br/>(대문자)</th>
						<th style="text-align:center;">성<br/>(Family Name)</th>
						<td colspan="3">
 							<input type="text" name="custLsNm1" id="custLsNm1" value="" alphaOnly="true" class="AXInput W200 na-5" />						 
						</td>	
						<th style="text-align:center;">출생국가(영문)</th>														
						<td>							
							<input type="text" name="birthCntry1" id="birthCntry1" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="birthCntryNm1" id="birthCntryNm1" value="" class="AXInput W80 na-5" readonly/>&nbsp;
							<a href="javascript:popupSearchNation('31')"><img src="/images/common/btn_search.gif"></a>&nbsp;
							<button class="AXButtonSmall Gray" type="button" id="btn_search" onclick="deleteNation('31');" >삭제</button>						
						</td>															
					</tr>
					<tr>												
						<th style="text-align:center;">명<br/>(Given Name)</th>
						<td colspan="3">
 							<input type="text" name="custFsNm1" id="custFsNm1" value="" alphaOnly="true" class="AXInput W200 na-5" />						 
						</td>							
						<th style="text-align:center;">생년월일</th>		
						<td>
							<div style="position:relative;" >
								<input type="text" name="birthDt1" id="birthDt1" value="" numberOnly="true" class="AXInput W200 na-5" />
							</div>						
						</td>			
					</tr>
					<tr>
						<th rowspan="3" colspan="2" style="text-align:center;">현재 거주지<br/>주소 (영문)</th>					
						<th style="text-align:center;">국가코드</th>
						<td colspan="5">							
							<input type="text" name="cntryCd1" id="cntryCd1" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="cntryCdNm1" id="cntryCdNm1" value="" class="AXInput W150 na-5" readonly/>&nbsp;
							<a href="javascript:popupSearchNation('1')"><img src="/images/common/btn_search.gif"></a>&nbsp;
							<button class="AXButtonSmall Gray" type="button" id="btn_search" onclick="deleteNation('1');">삭제</button>						
						</td>							
					</tr>				
					<tr>										
						<th style="text-align:center;">주소</th>
						<td colspan="5">
							<input type="text" name="baseAddr1" id="baseAddr1" value="" class="AXInput na-5" style="width:80%"/>						
						</td>							
					</tr>
					<tr>										
						<th style="text-align:center;">상세주소</th>
						<td colspan="5">
							<input type="text" name="dtlAddr1" id="dtlAddr1" value="" class="AXInput na-5" style="width:80%"/>
							<button class="AXButtonSmall Gray" type="button" id="btn_search" onclick="convertEng('baseAddr1:dtlAddr1');return false;">영문변환</button>						
						</td>							
					</tr>		
					<!-- <tr>										
						<th colspan="3">개인법인 구분</th>
						<td colspan="5">
							<input name="custKnd1" class="unselectableRadio na-5" id="custKnd1_1" type="radio" value="1"><label class="labelNone" for="custKnd1_1">개인</label>&nbsp;
							<input name="custKnd1" class="unselectableRadio na-5" id="custKnd1_2" type="radio" value="2"><label class="labelNone" for="custKnd1_2">법인</label>
						</td>							
					</tr> -->
					<tr>
						<th colspan="4" style="text-align:center;">조세목적상 거주지국(영문)</th>					
						<th colspan="2" style="text-align:center;">납세자번호(TIN: SSN 또는 ITIN)</th>
						<th colspan="2" style="text-align:center;">납세자번호 미기재 사유 선택(√)</th>						
					</tr>
					<tr>
						<td style="text-align:center;"><b>1</b></td>					
						<td colspan="3">
							<input type="text" name="taxCntryCd11" id="taxCntryCd11" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="taxCntryCdNm11" id="taxCntryCdNm11" value="" class="AXInput W80 na-5" readonly/>&nbsp;
							<a href="javascript:popupSearchNation('11')"><img src="/images/common/btn_search.gif"></a>&nbsp;
							<button class="AXButtonSmall Gray" type="button" id="btn_search" onclick="deleteNation('11');">삭제</button>				
						</td>
						<td colspan="2" style="text-align:center;">
							<input type="text" name="tinNo11" id="tinNo11" value="" numberAlpha="true" class="AXInput W200 na-5" maxlength="30" />						
						</td>
						<td colspan="2"  style="text-align:center;">							
							<input type="radio" id="unrptKnd111" name="unrptKnd11" class="unselectableRadio na-5" style="" value="01"   /><label for="unrptKnd111" class="labelNone">미발급 국가</label>&nbsp;
							<input type="radio" id="unrptKnd112" name="unrptKnd11" class="unselectableRadio na-5" style="" value="02"   /><label for="unrptKnd112" class="labelNone">조세당국이 요구하지 않음</label>&nbsp;
							<input type="radio" id="unrptKnd113" name="unrptKnd11" class="unselectableRadio na-5" style="" value="03"   /><label for="unrptKnd113" class="labelNone">미취득</label>
						</td>						
					</tr>					
					<tr>
						<td style="text-align:center;"><b>2</b></td>					
						<td colspan="3">
							<input type="text" name="taxCntryCd12" id="taxCntryCd12" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="taxCntryCdNm12" id="taxCntryCdNm12" value="" class="AXInput W80 na-5" readonly/>&nbsp;
							<a href="javascript:popupSearchNation('12')"><img src="/images/common/btn_search.gif"></a>&nbsp;
							<button class="AXButtonSmall Gray" type="button" id="btn_search" onclick="deleteNation('12');">삭제</button>				
						</td>
						<td colspan="2" style="text-align:center;">
							<input type="text" name="tinNo12" id="tinNo12" value="" numberAlpha="true" class="AXInput W200 na-5" maxlength="30" />						
						</td>
						<td colspan="2"  style="text-align:center;">							
							<input type="radio" id="unrptKnd121" name="unrptKnd12" class="unselectableRadio na-5" style="" value="01"   /><label for="unrptKnd121" class="labelNone">미발급 국가</label>&nbsp;
							<input type="radio" id="unrptKnd122" name="unrptKnd12" class="unselectableRadio na-5" style="" value="02"   /><label for="unrptKnd122" class="labelNone">조세당국이 요구하지 않음</label>&nbsp;
							<input type="radio" id="unrptKnd123" name="unrptKnd12" class="unselectableRadio na-5" style="" value="03"   /><label for="unrptKnd123" class="labelNone">미취득</label>
						</td>							
					</tr>					
					<tr>
						<td colspan="4" style="text-align:center;"><b>미기재 사유가 '미취득'인 경우<br/> 사유를 기재하여 주십시오</b></td>					
						<td colspan="4">
							<input type="text" name="unrptRsn1" id="unrptRsn1" value="" class="AXInput na-5" style="width:450px"/>						
						</td>											
					</tr>		
					
					<tr>
						<th rowspan="2" colspan="2" style="text-align:center;">영문성명<br/>(대문자)</th>
						<th style="text-align:center;">성<br/>(Family Name)</th>
						<td colspan="3">
 							<input type="text" name="custLsNm2" id="custLsNm2" value="" alphaOnly="true" class="AXInput W200 na-5" />	
 											 					 
						</td>	
						<th style="text-align:center;">출생국가(영문)</th>														
						<td>							
							<input type="text" name="birthCntry2" id="birthCntry2" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="birthCntryNm2" id="birthCntryNm2" value="" class="AXInput W80 na-5" readonly/>&nbsp;
							<a href="javascript:popupSearchNation('32')"><img src="/images/common/btn_search.gif"></a>&nbsp;
							<button class="AXButtonSmall Gray" type="button" id="btn_search" onclick="deleteNation('32');" >삭제</button>						
						</td>													
					</tr>
					<tr>												
						<th style="text-align:center;">명<br/>(Given Name)</th>
						<td colspan="3">
 							<input type="text" name="custFsNm2" id="custFsNm2" value="" alphaOnly="true" class="AXInput W200 na-5" />						 
						</td>							
						<th style="text-align:center;">생년월일</th>		
						<td>
							<div style="position:relative;" >
								<input type="text" name="birthDt2" id="birthDt2" value="" numberOnly="true" class="AXInput W200 na-5" />
							</div>							
						</td>			
					</tr>
					<tr>
						<th rowspan="3" colspan="2" style="text-align:center;">현재 거주지<br/>주소 (영문)</th>					
						<th style="text-align:center;">국가코드</th>
						<td colspan="5">							
							<input type="text" name="cntryCd2" id="cntryCd2" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="cntryCdNm2" id="cntryCdNm2" value="" class="AXInput W150 na-5" readonly/>&nbsp;
							<a href="javascript:popupSearchNation('2')"><img src="/images/common/btn_search.gif"></a>&nbsp;
							<button class="AXButtonSmall Gray" type="button" id="btn_search" onclick="deleteNation('2');">삭제</button>						
						</td>							
					</tr>				
					<tr>										
						<th style="text-align:center;">주소</th>
						<td colspan="5">
							<input type="text" name="baseAddr2" id="baseAddr2" value="" class="AXInput na-5" style="width:80%"/>						
						</td>							
					</tr>
					<tr>										
						<th style="text-align:center;">상세주소</th>
						<td colspan="5">
							<input type="text" name="dtlAddr2" id="dtlAddr2" value="" class="AXInput na-5" style="width:80%"/>
							<button class="AXButtonSmall Gray" type="button" id="btn_search" onclick="convertEng('baseAddr2:dtlAddr2');return false;">영문변환</button>						
						</td>							
					</tr>
					<!-- <tr>										
						<th colspan="3">개인법인 구분</th>
						<td colspan="5">
							<input name="custKnd2"  class="unselectableRadio na-5" id="custKnd2_1" type="radio" value="1"><label class="labelNone" for="custKnd2_1">개인</label>&nbsp;
							<input name="custKnd2" class="unselectableRadio na-5" id="custKnd2_2" type="radio" value="2"><label class="labelNone" for="custKnd2_2">법인</label>
						</td>							
					</tr> -->
					<tr>
						<th colspan="4" style="text-align:center;">조세목적상 거주지국(영문)</th>					
						<th colspan="2" style="text-align:center;">납세자번호(TIN: SSN 또는 ITIN)</th>
						<th colspan="2" style="text-align:center;">납세자번호 미기재 사유 선택(√)</th>							
					</tr>
					<tr>
						<td style="text-align:center;"><b>1</b></td>					
						<td colspan="3">
							<input type="text" name="taxCntryCd21" id="taxCntryCd21" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="taxCntryCdNm21" id="taxCntryCdNm21" value="" class="AXInput W80 na-5" readonly/>&nbsp;
							<a href="javascript:popupSearchNation('21')"><img src="/images/common/btn_search.gif"></a>&nbsp;
							<button class="AXButtonSmall Gray" type="button" id="btn_search" onclick="deleteNation('21');">삭제</button>					
						</td>
						<td colspan="2" style="text-align:center;">
							<input type="text" name="tinNo21" id="tinNo21" value="" numberAlpha="true" class="AXInput W200 na-5" maxlength="30" />						
						</td>
						<td colspan="2" style="text-align:center;">							
							<input type="radio" id="unrptKnd211" name="unrptKnd21" class="unselectableRadio na-5" style="" value="01"   /><label for="unrptKnd211" class="labelNone">미발급 국가</label>&nbsp;
							<input type="radio" id="unrptKnd212" name="unrptKnd21" class="unselectableRadio na-5" style="" value="02"   /><label for="unrptKnd212" class="labelNone">조세당국이 요구하지 않음</label>&nbsp;
							<input type="radio" id="unrptKnd213" name="unrptKnd21" class="unselectableRadio na-5" style="" value="03"   /><label for="unrptKnd213" class="labelNone">미취득</label>
						</td>						
					</tr>					
					<tr>
						<td style="text-align:center;"><b>2</b></td>					
						<td colspan="3">
							<input type="text" name="taxCntryCd22" id="taxCntryCd22" value="" class="AXInput W50" readonly/>&nbsp;
							<input type="text" name="taxCntryCdNm22" id="taxCntryCdNm22" value="" class="AXInput W80 na-5" readonly/>&nbsp;
							<a href="javascript:popupSearchNation('22')"><img src="/images/common/btn_search.gif"></a>&nbsp;
							<button class="AXButtonSmall Gray" type="button" id="btn_search" onclick="deleteNation('22');">삭제</button>		
						</td>
						<td colspan="2" style="text-align:center;">
							<input type="text" name="tinNo22" id="tinNo22" value="" numberAlpha="true" class="AXInput W200 na-5" maxlength="30" />						
						</td>
						<td colspan="2" style="text-align:center;">
							<input type="radio" id="unrptKnd221" name="unrptKnd22" class="unselectableRadio na-5" style="" value="01"   /><label for="unrptKnd221" class="labelNone">미발급 국가</label>&nbsp;
							<input type="radio" id="unrptKnd222" name="unrptKnd22" class="unselectableRadio na-5" style="" value="02"   /><label for="unrptKnd222" class="labelNone">조세당국이 요구하지 않음</label>&nbsp;
							<input type="radio" id="unrptKnd223" name="unrptKnd22" class="unselectableRadio na-5" style="" value="03"   /><label for="unrptKnd223" class="labelNone">미취득</label>							
						</td>							
					</tr>			
					<tr>
						<td colspan="4" style="text-align:center;"><b>미기재 사유가 '미취득'인 경우<br/> 사유를 기재하여 주십시오</b></td>					
						<td colspan="4">
							<input type="text" name="unrptRsn2" id="unrptRsn2" value="" class="AXInput na-5" style="width:450px"/>						
						</td>											
					</tr>										
				</tbody>
			</table>	
		
		</form>
	
		<div class="mt40" style="clear: both;"></div>
	</div>