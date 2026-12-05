<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<meta property="og:image" content="/images/hmc_logo.png" />
<meta property="og:site_name" content="<%=sulutionOwnerName%> FATCA&CRS 시스템" />
<meta property="og:description" id="meta_description" content="<%=sulutionOwnerName%> FATCA&CRS 시스템" />
<title><%=sulutionOwnerName%> FATCA&nbsp;CRS 통합관리 시스템</title>

<!-- icon block -->
<link rel="shortcut icon" href="/images/hmc_logo.ico" type="image/x-icon" />
<link rel="icon" href="/images/hmc_logo.ico" type="image/x-icon" />
<link rel="apple-touch-icon-precomposed" sizes="114x114" href="/images/hmc_logo.png" />
<link rel="apple-touch-icon-precomposed" href="/images/hmc_logo.png" />

<!-- css block -->
<link rel="stylesheet" type="text/css" href="/css/common.css">
<link rel="stylesheet" type="text/css" href="/css/jquery-ui.css">
<link rel="stylesheet" type="text/css" href="/axisj-1.1.2/ui/arongi/page.css">
<link rel="stylesheet" type="text/css" href="/axisj-1.1.2/ui/arongi/AXJ.min.css" />
<link rel="stylesheet" type="text/css" href="/axisj-1.1.2/ui/arongi/AXButton.css" />
<link rel="stylesheet" type="text/css" href="/axisj-1.1.2/styles/prettify-tomorrow.css">
<style type="text/css">
.gridBodyTable tr.noListTr td {
	background: #fff !important;
	border-bottom: 0px !important;
}
</style>

<!-- js block -->
<script type="text/javascript" src="/script/jquery-1.11.3.min.js"></script>
<script type="text/javascript" src="/script/jquery-ui.js"></script>
<script type="text/javascript" src="/script/jquery.form.js"></script>
<script type="text/javascript" src="/script/moment.js"></script>
<script type="text/javascript" src="/axisj-1.1.2/dist/AXJ.all.js"></script>
<script type="text/javascript" src="/axisj-1.1.2/lib/AXGrid.js"></script>
<script type="text/javascript" src="/axisj-1.1.2/lib/AXModal.js"></script>

<!-- prettify block -->
<script type="text/javascript" src="/script/prettify/prettify.js"></script>
<script type="text/javascript" src="/script/prettify/lang-css.js"></script>


<!-- Init Script -->
<script type="text/javascript">
	//common.js 에 넘겨 주기 위한 메시지 변수.
	var globalNoDataMsg = "<spring:message code='info.nodata.msg' />";
</script>
<script type="text/javascript" src="/script/common.js"></script>

<script type="text/javascript">
	//JQuery Ready
	$(document).ready(function() {
	    $(document).on("keyup", "input:text[numberOnly]", function(){
	    	// 숫자만
	    	$(this).val($(this).val().replace(/[^0-9]/gi, ""));
		});        
	    $(document).on("keyup", "input:text[numberAlpha]", function(){
	    	// 영문숫자만
	    	$(this).val($(this).val().replace(/[^a-z0-9]/gi, ""))
		});
	    
	    $(document).on("keyup", "input:text[alphaOnly]", function(){	
	    	// 한글 입력 제외
	    	$(this).val($(this).val().replace(/[ㄱ-ㅎ|ㅏ-ㅣ|가-힝]/gi, ""));
		});
		
		
		$('.height100p').each(function(e) {
			$(this).css('height', 'auto');
			$(this).height(this.scrollHeight);
		});
		
		$(document).on('mouseover', 'tr.gridBodyTr > td.bodyTd > div.bodyTdText', function() {
			if ($(this).html().indexOf('<input') >= 0) return;
			$(this).attr('title', $(this).text());
		});
		
		$(document).bind('ajaxSend', function(e, xhr, options) {
			//debugger;
			xhr.setRequestHeader('X-AJAX', 'Y');
		});
		$(document).bind('ajaxSuccess', function(e, xhr, options, data) {
			//debugger;
		});
		
		$(document).bind('ajaxError', function(e, xhr, options, data) {
			if (!!xhr.responseJSON) {
				alert(xhr.responseJSON.message);
				top.location.href = '/';
			}
		});
		
		// 선택해제 가능한 라디오 버튼
		$(document).on('click', '.unselectableRadio', function(e) {
			if ($(this).attr('type') != 'radio') return;
			
			if ($(this).data('checked') == true) {
				$(this).prop('checked', false);
			}
			
			$('input[type=radio][name="' + $(this).attr('name') + '"]').data('checked', false);
			
			$(this).data('checked', $(this).prop('checked'));
		});
		
		$(document).tooltip({
			   track : true
		});
		
		
		
		
		
	});
	
	//국가코드 공통조회처리
	var _MODAL_FOR_CNTRY = new AXModal();
	function searchComCntry(ispopup){
		
		//파라미터정의
		if(typeof(ispopup) == 'undefined'){
			var param = {cntryCdNm:$("#s_cntry_nm").val()};
			//모달생성 및 오픈
			_MODAL_FOR_CNTRY.open({				
				url:"/mng/common/search_nation_page.do",
				pars:param,
				method:"post",
				width:530,
				closeByEscKey:true
			});
		}else{
			
			window.open('', 'searchComCntry','width=600, height=550, location=no, menubar=no, resizable=no, toolbar=no');
			
			var form = $("<form></form>");
			form.attr("name", "searchComCntryForm");
			form.attr("action", "/mng/common/search_nation_page.do");
			form.attr("method", "post");
			form.attr("target", "searchComCntry");
			
			var cntry_nm = "<input name='cntryCdNm' value='"+ $("#s_cntry_nm").val() +"' />";
			var pop = "<input name='pop' value='Y' />";
			form.appendTo("body");
			form.append(cntry_nm);
			form.append(pop);
			form.submit();
		}
		
		
	}
	
	//국가코드 지정
	function goSelectNation(nationInfo, gubun) {
		
		$("#s_cntry_cd").val(nationInfo.cntryCd);
		$("#s_cntry_nm").val(nationInfo.cntryCdNm);
		$("#s_cntry_nm1").val(nationInfo.cntryCdNm);	
		_MODAL_FOR_CNTRY.close();
	}

	//국가코드 공통 우편번호 조회처리
	var _MODAL_FOR_ZIP = new AXModal();
	function searchComZip(ispopup){
		
		//파라미터정의
		if(typeof(ispopup) == 'undefined'){
			var param = {cntryCdNm:$("#s_cntry_nm").val()};
			//모달생성 및 오픈
			_MODAL_FOR_ZIP.open({				
				url:"/mng/common/search_post_page.do",
				pars:param,
				method:"post",
				width:530,
				closeByEscKey:true
			});
		}else{
			
			window.open('', 'searchComCntry','width=700, height=600, location=no, menubar=no, resizable=no, toolbar=no');
			
			var form = $("<form></form>");
			form.attr("name", "searchComCntryForm");
			form.attr("action", "/mng/common/search_post_page.do");
			form.attr("method", "post");
			form.attr("target", "searchComCntry");
			
			var cntry_nm = "<input name='cntryCdNm' value='"+ $("#s_cntry_nm").val() +"' />";
			var pop = "<input name='pop' value='Y' />";
			form.appendTo("body");
			form.append(cntry_nm);
			form.append(pop);
			form.submit();
		}
		
		
	}
	
	//국가코드 지정
	function goSelectZip(nationInfo, gubun) {
		
		$("#s_cntry_cd").val(nationInfo.cntryCd);
		$("#s_cntry_nm").val(nationInfo.cntryCdNm);
		$("#s_cntry_nm1").val(nationInfo.cntryCdNm);	
		_MODAL_FOR_CNTRY.close();
	}
	//지정된 국가코드 삭제
	function deleteComCntry(){
		$("#s_cntry_cd").val("");
		$("#s_cntry_nm").val("");
	}
	

	//고객조회
	var _MODAL_FOR_CUST = new AXModal();
	function searchTargetCust(){
		
		//파라미터정의
		var param = {
				s_cust_no:$("#s_cust_no").val(),
				s_ac_no:$("#s_ac_no").val(),
				s_cust_nm:$("#s_cust_nm").val()
		};
		
		//모달생성 및 오픈
		_MODAL_FOR_CUST.open({				
			url:"/mng/common/search_cust_page.do",
			pars:param,
			method:"post",
			width:750,
			closeByEscKey:true
		});
	}
	
	//고객 지정
	function goSelectTargetCust(s_cust_no, s_ac_no, s_cust_nm) {
		
		$("#s_cust_no").val(s_cust_no);
		$("#s_ac_no").val(s_ac_no);
		$("#s_cust_nm").val(s_cust_nm);
		_MODAL_FOR_CUST.close();
	}
	
	//지정된 고객 삭제
	function deleteTargetCust(){
		$("#s_cust_no").val("");
		$("#s_ac_no").val("");
		$("#s_cust_nm").val("");
	}
	

	//직원조회
	function searchTargetEmp(){
		
		//window.open('', 'searchTargetEmp','width=600, height=550, location=no, menubar=no, resizable=no, toolbar=no');
		/**
		var form = $("<form></form>");
		form.attr("name", "searchComEmpForm");
		form.attr("action", "/mng/common/search_emp_page.do");
		form.attr("method", "post");
		form.attr("target", "searchTargetEmp");
		
		var s_emp_no = "<input name='s_emp_no' value='"+ $("#s_emp_no").val() +"' />";
		var s_emp_nm = "<input name='s_emp_nm' value='"+ $("#s_emp_nm").val() +"' />";
		form.appendTo("body");
		form.append(s_emp_no);
		form.append(s_emp_nm);
		form.submit();
		*/
		
		var empPopup = window.open('/mng/common/search_emp_page.do', 'searchTargetEmp','width=800, height=550, location=no, menubar=no, resizable=no, toolbar=no');
		empPopup.focus();
	}
	
	//직원 지정
	function goSelectTargetEmp(emp_no, emp_nm, brch_cd, brch_nm) {
		
		$("#s_emp_no").val(emp_no);
		$("#s_emp_nm").val(emp_nm);
		$("#s_brch_cd").val(brch_cd);
		$("#s_brch_nm").val(brch_nm);
	}
	
	//지정된 직원 삭제
	function deleteTargetEmp(){
		$("#s_emp_no").val("");
		$("#s_emp_nm").val("");
		$("#s_brch_cd").val("");
		$("#s_brch_nm").val("");
	}
	
	
	
</script>
