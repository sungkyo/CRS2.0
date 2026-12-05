<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/include/common.jsp" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
	<!-- Resource 영역 -->
	<%@ include file="/WEB-INF/jsp/include/common_css.jsp" %>
	
	<!-- Page Script 영역 -->
	<script type="text/javascript">
		
		//전역에서 객체 정의
		var _GRID1 = null;
	
		//JQuery Ready
		$(document).ready(function() {
			//console.log("JQuery Ready!");
			
			//$("#rpt_Ym option:eq(2)").attr("selected", "selected");
			//$("#s_rpt_trty_dscd option:eq(1)").attr("selected", "selected");
		
			//그리드생성
			_GRID1 = createGrid1();
		});
	
		//그리드 생성
		function createGrid1() {
			
			//컬럼정의			
			var getColGroup = function(){
                return [
                		{key:"rprt_clsn_yn", 			label:"",  		width:"7", align:"center", formatter:"checkbox", sort:false
                			, disabled:function(){
                				if(this.value != "Y"){
                					return true;	
                				}
                			}
                		},   
                		{key:"rpt_ym",					label:"보고년월"	, 	width:"20",	 align:"center", display:false},
                		{key:"rpt_trty_dscd_nm",		label:"보고조약<br>구분", 	width:"20",	 align:"center"},
                		{key:"cntry_cd",				label:"국가코드"	, 	width:"20",	 align:"center",
        		      		formatter: function(){  
        		      			if(this.item.cntry_cd=='-'){
        		      				return this.item.cntry_cd;
        		      			}else{
        		      				return	  "<a href='#' onclick='viewAccNo(\""+ this.item.rpt_trty_dscd +"\", \"" + this.item.cntry_cd +"\", \"" + this.item.msg_no_yn +"\", \"" + this.item.cntry_nm +"\", \"" + this.item.trty_dscd +"\");'>"+this.item.cntry_cd+"</a>";
        		      			}
        		      		}},
                		{key:"cntry_nm",				label:"국가명"	, 	width:"30", align:"left",
        		      		formatter: function(){  
        		      			if(this.item.cntry_nm=='-'){
        		      				return this.item.cntry_nm;
        		      			}else{
        		      				return	  "<a href='#' onclick='viewAccNo(\""+ this.item.rpt_trty_dscd +"\", \"" + this.item.cntry_cd +"\", \"" + this.item.msg_no_yn +"\", \"" + this.item.cntry_nm +"\", \"" + this.item.trty_dscd +"\");'>"+this.item.cntry_nm+"</a>";
        		      			}
        					}},                	
                		{key:'act', label:'보고서', width:'30', align:'center',
        		      		formatter: function(){
        						if(this.item.rprt_clsn_yn=='N'){
        							return "<button type='button' class='AXButtonSmall Sky' disabled>보고서다운</button>";
        						}else if(this.item.act=='-'){
        							return this.item.act;
        						}else{
        							return "<button type='button' onclick='whenDownRprt(\""+ this.item.rpt_trty_dscd +"\", \"" + this.item.cntry_cd +"\", \"" + this.item.msg_no_yn +"\", \"" + this.item.cntry_nm +"\", \"" + this.item.trty_dscd +"\");return false;' class='AXButtonSmall Sky'>보고서다운</button>";
        						}					
        					}	
        				},
        				{key:"cls_yn",					label:"마감<br>여부"	, 	width:"18",	 align:"center"},
        				{key:"rpt_crt_yn",				label:"보고서<br>생성<br>여부"	, 	width:"18",	 align:"center"},
                		{key:"rpt_yn",				label:"보고완료"	, 	width:"20", align:"center",
        		      		formatter: function(){  
        		      			if(this.item.rpt_yn=='-'){
        		      				return this.item.rpt_yn;
        		      			}else{
        		      				return	  "<a href='#' onclick='viewAccNo(\""+ this.item.rpt_trty_dscd +"\", \"" + this.item.cntry_cd +"\", \"" + this.item.msg_no_yn +"\", \"" + this.item.cntry_nm +"\", \"" + this.item.trty_dscd +"\");'>"+this.item.rpt_yn+"</a>";
        		      			}
        		      		}},
                		{key:"pnum1",					label:"고객수"	, 	width:"20",	align:"center",
        		      		formatter: function(){  
        		      			if(this.item.rpt_yn=='-'){
        		      				return this.item.pnum1;
        		      			}else{
        		      				return	  "<a href='#' onclick='viewAccNo(\""+ this.item.rpt_trty_dscd +"\", \"" + this.item.cntry_cd +"\", \"" + this.item.msg_no_yn +"\", \"" + this.item.cntry_nm +"\", \"" + this.item.trty_dscd +"\");'>"+this.item.pnum1+"</a>";
        		      			}
        		      		}
        				},
                		{key:"pnum2", 					label:"보고계좌수",	width:"25",	align:"center"},
                		{key:"pnum3", 					label:"오류고객수",	width:"25", align:"center"},
                		{key:"cnum1",					label:"고객수"	, 	width:"20",	align:"center"},
                		{key:"cnum2", 					label:"보고계좌수",	width:"25",	align:"center"},
                		{key:"cnum3", 					label:"오류고객수",	width:"25", align:"center"},
                		{key:"msg_no", 					label:"오류고객수",	width:"25", align:"center", display:false},
                		{key:"trty_dscd", 				label:"오류고객수",	width:"25", align:"center", display:false}
                ];
            };
            var getColHead = function(){
                return {
	                heights: [30,30],
                    rows: [
                        [
                            {key:"rprt_clsn_yn", 		rowspan:2, valign:"middle"},
                            {key:"rpt_ym", 				rowspan:2, valign:"middle"},
                            {key:"rpt_trty_dscd_nm", 	rowspan:2, valign:"middle"},
                            {key:"cntry_cd", 			rowspan:2, valign:"middle"},
                            {key:"cntry_nm", 			rowspan:2, valign:"middle"},
                            {key:"act", 	     		rowspan:2, valign:"middle"},
                            {key:"cls_yn",				rowspan:2, valign:"middle"},
                            {key:"rpt_crt_yn",			rowspan:2, valign:"middle"},
                    		{key:"rpt_yn",				rowspan:2, valign:"middle"},
                            {colSeq:null, 				colspan:3, label:"개인", align:"center", valign:"middle"},
                            {colSeq:null, 				colspan:3, label:"법인", align:"center", valign:"middle"}
                        ],
                        [	
                    		{key:"pnum1"},
                    		{key:"pnum2"},
                    		{key:"pnum3"},
                    		
                    		{key:"cnum1"},
                    		{key:"cnum2"},
                    		{key:"cnum3"},
                    		{key:"msg_no"},
                    		{key:"trty_dscd"}
                        ]
                    ],
                    onclick: function(){
                        //toast.push(Object.toJSON({index:this.index, r:this.r, c:this.c, colHead:this.colHead, page:this.page}));
                    }
                };
            };

			
			//그리드 속성설정
			var axConfig = {
				targetID: '_GRID1'		//그리드을 생성할 element id 지정
				//, colGroup: colGroup	//컬럼정의
				, colGroup    	: getColGroup()
				, colHead		: getColHead()
                , colHeadTool: true 	//컬럼 tool 사용여부
                , sort: true 			//컬럼 정렬여부
                , fitToWidth: true 		//너비에 자동 맞춤
				, height: '600'			//높이지정
				, page: {				//페이지 정의(페이지 미사용시 삭제)
					display: false,
					paging: false,
					status:{formatter: null},
					onchange: function (pageNum){
						//그리드 페이징 처리
						//console.log("page.onchange", pageNum);
						whenSubmit(pageNum);
					}
				}
				, body: {
					//이벤트 핸들러 정의
					onclick: function(e) {
						//console.log("onclick!", e);
					},
					ondblclick: function(e){
						//console.log("ondblclick!", e);
                    }
				}
			};
			
			//그리드 생성
			var grid = createGrid(axConfig);
			return grid;
		}		
		
		//조회
		function whenSubmit(pageNum){			
			
			if(!$("#rpt_Ym").val()){
				alert("보고년월을 선택하세요!");
				$("#rpt_Ym").focus();
				return;
			}
			/*
			if(!$("#s_rpt_trty_dscd").val()){
				alert("보고조약구분을 선택하세요!");
				$("#s_rpt_trty_dscd").focus();
				return;
			}
			*/
			//$("input:checkbox[name='checkAll']").prop("checked", false);
			
			$("#form1").ajaxForm({
            	type:"post",
            	url:"/report/make/rprtClsnYn.do",
            	async: false,
                dataType: 'JSON',
            	success: function(result){            		          
            		if(result.rprt_clsn_yn == undefined){
            			$("#rprtClsnYn").val("");
            		}else{            		
            			$("#rprtClsnYn").val(result.rprt_clsn_yn);
            		}
            	},
            	error:function(request, status, error){
    				//alert("code:"+request.status+"\n"+"message:"+request.responseText+"\n"+"error:"+error);				
    			}
            });
            $("#form1").submit();
            
          //그리드 데이타 로드
            _GRID1.setList({        		
				ajaxUrl:"/report/make/makeList.do", 
				ajaxPars: FormParam($("#form1")), 
				onLoad:function(){
					//console.log("Data Load");
				}
			});			
		}
		
		//보고서다운로드 및 보고생성
		function validateReport(viliDscd) {
			
			var list_cnt = _GRID1.page.listCount;
			var err_cnt = 0;
			
			if(!$("#rpt_Ym").val()){
				alert("보고년월을 선택하세요!");
				$("#rpt_Ym").focus();
				return false;
			}
			
			if(!$("#s_rpt_trty_dscd").val()){
				alert("보고조약구분을 선택하세요!");
				$("#s_rpt_trty_dscd").focus();
				return false;
			}
			
			if(list_cnt <1){
				alert("데이터가 없습니다!");
				return false;
			}
    		
			
			if(viliDscd == "Y"){
				for (i = 0; i < _GRID1.getCheckedList(1).length; i++){
					
					for (ii = 0; ii< _GRID1.page.listCount; ii++){
						if(_GRID1.list[ii].cntry_cd == _GRID1.getCheckedList(1)[i].cntry_cd){
							err_cnt += parseInt(_GRID1.list[ii].cnum3);
							err_cnt += parseInt(_GRID1.list[ii].pnum3);
						}
					}
				}
				
				if(err_cnt > 0 ){
					alert("오류 고객수가 존재합니다.");
					return false;
				}	
			}
			
		}
		
		function whenReportEnd(){
			//유효성 검사
			if (validateReport("Y") == false) {
				return;
			}
			
			if($("#rprtClsnYn").val() == "Y"){
				alert("이미 마감처리를 하였습니다.");
				return;
			}
			
			if(confirm("보고서 마감을 하시겠습니까?")){
				$("#rprtClsnYn").val('Y');
				
				$("#form1").ajaxForm({
                	type:"post",
                	url:"/report/make/rprtClsnYnUpdateExecute.do",
                	async: false,
                    dataType: 'JSON',
                	success: function(result){				

        				if(result.resultCode == "true"){
        					//성공
        					alert(result.resultMsg);
        					whenSubmit(1);
        					
        				}else{
        					//실패
        					alert(result.resultMsg);
        					$("#rprtClsnYn").val('');
        				}
        				
                	}
                });
                $("#form1").submit();
			}
			
		}
		
        function whenReportStart(){
        	//유효성 검사
			if (validateReport("N") == false) {
				return;
			}
			
			if($("#rprtClsnYn").val() == "N"){
				alert("이미 마감해제가 되었습니다.");
				return;
			}
			
			if(confirm("보고서 마감해제를 하시겠습니까?")){
				$("#rprtClsnYn").val('N');
				
				$("#form1").ajaxForm({
                	type:"post",
                	url:"/report/make/rprtClsnYnUpdateExecute.do",
                	async: false,
                    dataType: 'JSON',
                	success: function(result){				

        				if(result.resultCode == "true"){
        					//성공
        					alert(result.resultMsg);
        					whenSubmit(1);
        					
        				}else{
        					//실패
        					alert(result.resultMsg);
        					$("#rprtClsnYn").val('');
        				}
        				
                	}
                });
                $("#form1").submit();
			}
		}
        
		function whenCreateRprt(){//보고서 생성버튼 클릭
			//유효성 검사
			if (validateReport("Y") == false) {
				return;
			}
			
			if($("#rprtClsnYn").val() == "N"){
				alert("보고서 마감 후 데이터 생성이 가능합니다.");
				return;
			}
			document.form2.trty_dscd.value=document.form1.trty_dscd.value;
		//	alert("trty_dscd="+document.form1.trty_dscd.value);
		//	alert("trty_dscd="+document.form2.trty_dscd.value);
			// 보고완료 된 데이타만 정정보서 생성 가능 
			if(document.form2.trty_dscd.value=="02"){
				for (i = 0; i < _GRID1.getCheckedList(0).length; i++){ 

					if(_GRID1.getCheckedList(0)[i].rpt_yn=="N"){
						alert("보고완료 된 국가만 정정보고를 할 수 있습니다.");
						return;
					}
				}
				
			}
			
			if(_GRID1.getCheckedList(0).length ==0){
				alert("선택 된 국가가 없습니다.");
				return;
			}
			
			if(confirm("보고서 데이타를 생성 하시겠습니까?")){

				//한글전달 위해 인코딩(필수)
				var update_data = Object.toJSON(_GRID1.getCheckedList(0)).enc();
				
				
				
				$("#update_data").val(update_data);
				
				//데이타 저장
				$("#form1").ajaxForm({
	            	type:"post",
	            	url:"/report/make/insertCreateRport.do",
	            	async: false,
	                dataType: 'JSON',
	            	success: function(result){				
	
	    				if(result.resultCode == "true"){
	    					//성공
	    					alert(result.resultMsg);
	    					$("#update_data").val("");
	    					whenSubmit(1);
	    					
	    				}else{
	    					//실패
	    					alert(result.resultMsg);
	    				}
	            	}
	            });
	            $("#form1").submit();
			}
		}

		function whenSendYn(){// 보고완료버튼 클릭 
			//유효성 검사
			if (validateReport("Y") == false) {
				return;
			}
			
			if($("#rprtClsnYn").val() == "N"){
				alert("보고서 마감 후 데이터 생성이 가능합니다.\n이후 보고서 다운로드, 국세청 보고 완료여부 확인 후 보고완료 처리 해 주십시오.");
				return;
			}
			
			if(_GRID1.getCheckedList(0).length ==0){
				alert("선택 된 국가가 없습니다.");
				return;
			}
			
			if(confirm("보고완료 처리 하시겠습니까?")){

				//한글전달 위해 인코딩(필수)
				var update_data = Object.toJSON(_GRID1.getCheckedList(0)).enc();
				
				
				
				$("#update_data").val(update_data);
				
				//데이타 저장
				$("#form1").ajaxForm({
	            	type:"post",
	            	url:"/report/acno/rptSendYn.do",
	            	async: false,
	                dataType: 'JSON',
	            	success: function(result){				
	
	    				if(result.resultCode == "true"){
	    					//성공
	    					//alert(result.resultMsg);
	    					$("#update_data").val("");
	    					whenSubmit(1);
	    					
	    				}else{
	    					//실패
	    					alert(result.resultMsg);
	    				}
	            	}
	            });
	            $("#form1").submit();
			}
		}
		//보고서 다운
		function whenDownRprt(rpt_trty_dscd, cntry_cd, msg_no_yn, cntry_nm, trty_dscd){			
			
			
			//alert("trty_dscd="+trty_dscd);
			//유효성 검사
			if (validateReport("Y") == false) {
				return;
			}
			//alert(msg_no_yn);
			if(msg_no_yn == "N"){
				alert("보고서생성 버튼 클릭 후 보고서 다운을 해주세요.");
				return;
			}
			
			if($("#rprtClsnYn").val() == "N"){
				alert("보고서 마감을 후 데이터 생성이 가능합니다.");
				return;
			}
			
			if(!confirm("보고서 다운 받으시겠습니까?")){
				return;
			}
			document.form2.trty_dscd.value=document.form1.trty_dscd.value;
			$("#s_rpt_Ym").val($("#rpt_Ym").val());
			$("#rpt_trty_dscd").val(rpt_trty_dscd);
			$("#cntry_cd").val(cntry_cd);
		//	$("#trty_dscd").val(trty_dscd);
			$("#form2").attr("action","/report/make/makeReport.do");
			$("#form2").submit();
			
		}
	function viewAccNo(rpt_trty_dscd, cntry_cd, msg_no_yn, cntry_nm, trty_dscd){  
		$("#s_rpt_Ym").val($("#rpt_Ym").val());
		$("#rpt_trty_dscd").val(rpt_trty_dscd);
		$("#cntry_cd").val(cntry_cd);
		$("#cntry_nm").val(cntry_nm);
		$("#trty_dscd").val(trty_dscd);
		$("#form2").attr("action","/report/acno/listAcno.do");
		$("#form2").submit();
		 
	}	
	</script>
</head>
<body>
	<!-- GNB 영역 -->			
	<%@ include file="/WEB-INF/jsp/include/common_gnb.jsp" %>				
	
	<!-- LNB 영역 -->
	<%@ include file="/WEB-INF/jsp/include/common_lnb.jsp" %>		

	<!-- Content 영역 -->
	<div class="content">
		<!-- 타이틀 영역 -->
		<jsp:include page="/WEB-INF/jsp/include/line_map.jsp" flush="true"/>
		<!-- ############################################################ -->
		<!-- Coding Area Start -->
        
        <form name="form2" id="form2" method="post" action="/samples/list.do">
			<input type="hidden" name="rpt_Ym" id="s_rpt_Ym" value="" />
			<input type="hidden" name="rpt_trty_dscd" id="rpt_trty_dscd" value="" />
            <input type="hidden" name="cntry_cd" id="cntry_cd" value="" />
            <input type="hidden" name="trty_dscd" id="trty_dscd" value="" />
            <input type="hidden" name="cntry_nm" id="cntry_nm" value="" />
        </form>
        
		<!-- 검색영역 -->
		<form name="form1" id="form1" method="post" action="/samples/list.do">
			<input type="hidden" name="pageNum" id="pageNum" value="" />
			<input type="hidden" name="rprtClsnYn" id="rprtClsnYn" value="" />			
			<input type="hidden" name="update_data" id="update_data" value="" />
			
			<div class="searchWrap">
				<table class="w100">
					<tr>
						<td>
							<table>
								<colgroup><col width="100px" /><col/><col width="100px" /><col/><col width="100px" /><col/></colgroup>
								<tr>
									<th class="condition">보고년월</th>
									<td>
										<fc:rptYm id="rpt_Ym" name="rpt_Ym" cssClass="AXSelect" style="width:100px;" firstOption="<option value=''>:: ALL ::</option>" />
									</td>
									<th class="condition">보고조약구분</th>
									<td>
										<fc:code upperCd="GD_M_DDLG.RPT_TRTY_DSCD" id="s_rpt_trty_dscd" name="s_rpt_trty_dscd" cssClass="AXSelect" style="width:100px;" firstOption="<option value=''>:: ALL ::</option>" />
									</td>
									<th>대상국가</th>
									<td>
										<input type="text" name="s_cntry_cd" id="s_cntry_cd" value="" class="AXInput W50" readonly/>&nbsp;
										<input type="text" name="s_cntry_nm" id="s_cntry_nm" value="" class="AXInput W100" />&nbsp;
										<a href="#" onclick="searchComCntry();return false;"><img src="/images/common/btn_search.gif"></a>&nbsp;
										<button class="AXButtonSmall Gray" type="button" onclick="deleteComCntry();">삭제</button>
									</td>
								</tr>
								<tr>
									<th class="condition">보고구분</th>
									<td>
										<fc:code upperCd="GD_M_RPT_RSL.TRTY_DSCD" id="trty_dscd" name="trty_dscd" cssClass="AXSelect" style="width:100px;" />
									</td> 
								</tr>
							</table>
					 	</td>
					 	<td class="middleRight">
					 		<button class="AXButton Blue" type="button" onclick="whenSubmit(1);return false;">
						 		<!-- 검색 -->
						 		<spring:message code='button.search' />
					 		</button>
					 	</td>
					</tr>					
				 </table>
			</div>
		 </form>
		<!-- //검색영역 -->
		
		
		<!-- 버튼영역 -->
		 <div>
			<div style="float:right; margin:10px;">
				<button class="AXButton Green" type="button" id="btn_rprt_clsn_y" onclick="whenReportEnd();return false;">마감</button>
				<button class="AXButton Red" type="button" id="btn_rprt_clsn_n" onclick="whenReportStart();return false;">마감해제</button>
				<button class="AXButton Sky" type="button"  id="btn_rprt_create" onclick="whenCreateRprt();return false;">보고서 생성</button>
				<button class="AXButton Sky" type="button"  id="btn_rprt_create" onclick="whenSendYn();return false;">보고완료</button>
			</div>
		</div>
		
		
		<!-- 그리드 영역 -->
		<div id="_GRID1" class="gridWrap" style="clear:both;"></div>
		
		<!-- //Coding Area End -->
		<!-- ############################################################ -->
	</div>
	<!-- //Content 영역 -->

	<!-- Footer 영역-->
	<%@ include file="/WEB-INF/jsp/include/common_footer.jsp" %>			
</body>
</html>