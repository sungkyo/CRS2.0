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
		var _GRID2 = null;		
		var _MODAL1 = new AXModal();
	
		//JQuery Ready
		$(document).ready(function() {
			
			$("#rpt_Ym option:eq(1)").attr("selected", "selected");
			$("#s_rpt_trty_dscd option:eq(0)").attr("selected", "selected");
			
			$("#custKnd").val(1);
			
			//지점CS팀장, 
			if("${rmap.param.in_all_authrcd }" == "STF_CM" || "${rmap.param.in_all_authrcd }" == "STF_BR" || "${rmap.param.in_all_authrcd }" == "MNG_BR"){
				$("#s_brch_cd").attr("disabled", true);
				$("#s_brch_cd").val("${rmap.param.in_all_brchcd}");
			}else{
				$("#s_brch_cd").val("${rmap.param.s_ddlg_brch_cd}");
				$("#s_brch_cd").attr("disabled", false);	
			}
			
			//그리드생성
			_GRID1 = createGrid1();
			_GRID2 = createGrid2();
			
			$('#tab1').on('click', function () {
				
				$("#custKnd").val(1);
				
				$('#_GRID1').show();
				$('#_GRID2').hide();
				
				$('#tab1').addClass('selected');
				$('#tab2').removeClass('selected');
				
				_GRID1.windowResize();
				_GRID2.windowResize();
			});
			
			$('#tab2').on('click', function () {
				
				$("#custKnd").val(2);
				
				$('#_GRID1').hide();
				$('#_GRID2').show();
				
				$('#tab1').removeClass('selected');
				$('#tab2').addClass('selected');	
				
				_GRID1.windowResize();
				_GRID2.windowResize();
			});
			
		});
		
		
		//개인 그리드 생성
		function createGrid1() {
			
			//컬럼정의
			var colGroup = [
				{key:'status', width:'20', align:'center', formatter:'checkbox', formatterLabel:'' }
				, {key:"rn", label:"순번", width:"40", align:"center"}
				,{key:'cust_no', label:'고객번호', width:'80',align:'center',
		       		formatter: function(){
		       			//이벤트연결
		       			return '<font color="blue" onclick="whenUpdate(\''+this.item.rpt_ym+'\', \''+this.item.rpt_trty_dscd+'\', \''+this.item.cntry_cd+'\', \''+this.item.cust_no+'\');">'+this.item.cust_no+'</font>';
		       		}
				}
				,{key:'ac_no', label:'계좌번호', width:'80', align:'center',
		       		formatter: function(){
		       			//이벤트연결
		       			return '<font color="black" onclick="whenUpdate(\''+this.item.rpt_ym+'\', \''+this.item.rpt_trty_dscd+'\', \''+this.item.cntry_cd+'\', \''+this.item.cust_no+'\');">'+this.item.ac_no+'</font>';
		       		}
				}
				,{key:'rpt_trty_dscd_nm', label:'보고조약구분', width:'100', align:'center',display:false}
				,{key:'cntry_nm', label:'국가명', width:'60', align:'center'}
				,{key:'cust_nm', label:'고객명', width:'100', align:'center'}
				,{key:'rpt_obj_nm', label:'실사결과구분', width:'100', align:'center', display:false}
				,{key:'cust_fs_nm', label:'영문이름(FirstName)', width:'100', align:'center'}
				,{key:'cust_ls_nm', label:'영문이름(lastName)', width:'100', align:'center'}
				,{key:'osa_adr_cntry_nm', label:'영문주소국가', width:'80', align:'center'}
				,{key:'osa_adr', label:'영문주소', width:'150', align:'center'}
				,{key:'tin_no', label:'납세자번호', width:'100', align:'center'}
				,{key:'birth_dt', label:'생년월일', width:'100', align:'center'}
        		,{key:"rpt_ym",					label:"보고년월"	, 	width:"20",	 align:"center", display:false}
        		,{key:"rpt_trty_dscd",				label:"조약구분"	, 	width:"0",	 align:"center", display:false}
        		,{key:"cntry_cd",				label:"국가코드"	, 	width:"15",	 align:"center", display:false}
        		,{key:'cust_knd', label:'구분', width:'0', align:'center' , display:false }
			];
			
			//그리드 속성설정
			var axConfig = {
				targetID: '_GRID1'		//그리드을 생성할 element id 지정
				, colGroup: colGroup	//컬럼정의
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
		
		//법인 그리드 생성
		function createGrid2() {
			
			//컬럼정의
			var colGroup = [
				 {key:"status", label:"상태", width:"20", align:"center"}
				,{key:"rn", label:"순번", width:"50", align:"center"}
				,{key:'cust_no', label:'고객번호', width:'100',align:'center',
		       		formatter: function(){
		       			//이벤트연결
						return '<font color="blue" onclick="whenUpdate(\''+this.item.rpt_ym+'\', \''+this.item.rpt_trty_dscd+'\', \''+this.item.cntry_cd+'\', \''+this.item.cust_no+'\', \''+this.item.cust_no+'\');">'+this.item.cust_no+'</font>';
		       		}
				}
				,{key:'ac_no', label:'계좌번호', width:'100', align:'center',
		       		formatter: function(){
		       			//이벤트연결
		       			return '<font color="black" onclick="whenUpdate(\''+this.item.rpt_ym+'\', \''+this.item.rpt_trty_dscd+'\', \''+this.item.cntry_cd+'\', \''+this.item.cust_no+'\');">'+this.item.ac_no+'</font>';
		       		}
				}
				,{key:'cntry_nm', label:'국가명', width:'60', align:'center'}
				,{key:'cust_nm', label:'법인명', width:'100', align:'center'}
				,{key:'rpt_obj_nm', label:'실사결과구분', width:'100', align:'center'}
				,{key:'cust_eng_nm', label:'영문법인명', width:'100', align:'center'}
				,{key:'osa_adr_cntry_nm', label:'영문주소국가', width:'80', align:'center'}
				,{key:'osa_adr', label:'영문주소', width:'130', align:'center'}
				,{key:'tin_no', label:'납세자번호', width:'100', align:'center'}
        		,{key:"rpt_ym",					label:"보고년월"	, 	width:"20",	 align:"center", display:false}
        		,{key:"rpt_trty_dscd",				label:"조약구분"	, 	width:"0",	 align:"center", display:false}
        		,{key:"cntry_cd",				label:"국가코드"	, 	width:"15",	 align:"center", display:false}
        		,{key:'cust_knd', label:'구분', width:'0', align:'center' , display:false }
			];
			
			//그리드 속성설정
			var axConfig = {
				targetID: '_GRID2'		//그리드을 생성할 element id 지정
				, colGroup: colGroup	//컬럼정의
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
			
			/* alert(FormParam($("#form1")));
			
			//페이지지정 (페이지 미사용시 생략가능)
			_GRID1.page.pageNo = pageNum; 	//생략가능 (Default : 1) 
			_GRID1.page.pageSize = 20;		//생략가능 (Default : 20) 
			$("#pageNum").val(pageNum); */
			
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
			//그리드 데이타 로드			
			//개인
			if ($("#custKnd").val() == '1') {
				_GRID1.setList({        		
					ajaxUrl:"/report/eng/psnrList.do", 
					ajaxPars: FormParam($("#form1")), 
					onLoad:function(){
						//console.log("Data Load");
					}
				});
			}
			
			//법인
			if ($("#custKnd").val() == '2') {
				_GRID2.setList({        		
					ajaxUrl:"/report/eng/corpList.do", 
					ajaxPars: FormParam($("#form1")), 
					onLoad:function(){
						//console.log("Data Load");
					}
				});
			}
			
		}
		
		//수정화면
		function whenUpdate(rpt_ym, rpt_trty_dscd, cntry_cd, cust_no){
			//파라미터지정
		 	$("#rptYm").val(rpt_ym);
		 	$("#rptTrtyDscd").val(rpt_trty_dscd);
		 	$("#cntryCd").val(cntry_cd);
		 	$("#custNo").val(cust_no);
		 	
			//파라미터추출
			var param = FormParam($("#form1"));
			
			//모달생성 및 오픈
			//개인
			if ($("#custKnd").val() == '1') {
				_MODAL1.open({				
					url:"/report/eng/psnrUpdate.do",
					pars:param.queryToObject(),
					method:"post",
					width:600,
					closeByEscKey:true
				});		 
			}
			
			//법인
			if ($("#custKnd").val() == '2') {
				_MODAL1.open({				
					url:"/report/eng/corpUpdate.do",
					pars:param.queryToObject(),
					method:"post",
					width:600,
					closeByEscKey:true
				});	
			}
		}
	    
	    /**
	     * 엑셀파일 다운로드
	     */
	    function fncExcelDownLoad(){
	        
	        $("#rptYm").val($("#rpt_Ym").val());
	        
            //개인
            if ($("#custKnd").val() == '1') {
                $("#form1").attr({
                    action  : "/report/eng/psnrList_edata.do",
                    target  : "_self",
                    method  : "post"
                }).submit();
            }
            
            //법인
            if ($("#custKnd").val() == '2') {
                $("#form1").attr({
                    action  : "/report/eng/corpList_edata.do",
                    target  : "_self",
                    method  : "post"
                }).submit();
            }
            
        }
 
		//일괄 영문주소 변경
		function convertEngArry(arg){ 
	 
			var over_cnt = 0;
			$("#act").val(arg);
			var list =  _GRID1.getCheckedListWithIndex(0);
			for(var i = 0; i < list.length; i++){
				var idx = list[i].index;
				var item = list[i].item;
				 
			}

			var row_cnt = _GRID1.getCheckedList(0).length;
			if(row_cnt < 1){
				alert("선택 대상이 없습니다!");
				return;
			}
			//한글전달 위해 인코딩(필수) 
				var update_data = Object.toJSON(_GRID1.getCheckedList(0)).enc();
				
			//	alert("###TEST 01 :" + update_data);
				
				$("#update_data").val(update_data); 

				//데이타 저장
				$("#form1").ajaxForm({
	            	type:"post",
					url: '/report/acno/convertEngArry.do',
	            	async: false,
	                dataType: 'JSON',
	            	success: function(result){				
	
	    				if(result.resultCode == "true"){
	    					//성공
	    					whenSubmit(1);
	    				}else{
	    					//실패
	    					alert("서버접속이 원활 하지 않습니다!");
	    				}
	            	}
	            });
	            $("#form1").submit();
	             
	}			
	
	function xmlValidationCheck(){

		//데이타 저장
		$("#form1").ajaxForm({
        	type:"post",
			url: '/report/acno/xmlValidationCheck.do',
        	async: false,
            dataType: 'JSON',
        	success: function(result){				

        		
				if(result.resultCode == "true"){ 
					whenSubmit(1);
				}else{
					//실패
					alert("서버접속이 원활 하지 않습니다!");
				}
        	}
        });
	}
	function messageAlert(){
		 
	
			if($('input[name=chkValidYn]:checked').val()=="Y"){
				var msg="유효값은 \n이름 2글자 이하 또는 공백(개인 FirstName LastName 포함)"
				+" \n영문주소 10글자 이하 와 주소첫글자 숫자"
				+" \n납세번호 4글자 이하 "
				+" \n한글(이름,주소)포함 고객 데이타만을 찾습니다";
				alert(msg);
			}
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

		<!-- 검색영역 -->
		<form name="form1" id="form1" method="post" action="/samples/list.do">
			<input type="hidden" name="pageNum" id="pageNum" value="" />			
			<input type="hidden" name="custKnd" id="custKnd" value="" />
			<input type="hidden" name="rptYm" id="rptYm" value="" />
			<input type="hidden" name="rptTrtyDscd" id="rptTrtyDscd" value="" />
			<input type="hidden" name="cntryCd" id="cntryCd" value="" />
			<input type="hidden" name="custNo" id="custNo" value="" />
			<input type="hidden" name="update_data" id="update_data" value="" />
			<input type="hidden" name="acc_no" id="acc_no" value="" />
			<input type="hidden" name="act" id="act" value="convert" />
			
						
			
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
									<th>국가</th>
									<td>
										<input type="text" name="s_cntry_cd" id="s_cntry_cd" value="" class="AXInput W50" readonly/>&nbsp;
										<input type="text" name="s_cntry_nm" id="s_cntry_nm" value="" class="AXInput W100" />&nbsp;
										<a href="#" onclick="searchComCntry();return false;"><img src="/images/common/btn_search.gif"></a>&nbsp;
										<button class="AXButtonSmall Gray" type="button" onclick="deleteComCntry();">삭제</button>
									</td>
									<th>유효값 체크</th>
									<td>
										<input type="checkbox" name="chkValidYn" id="chkValidYn" value="Y" class="AXInput W50" onclick="messageAlert();" readonly/>&nbsp;
									</td>
								</tr>
							</table>
					 	</td>
					 	<td class="middleRight"></td>
					</tr>
					<tr>
						<td>
							<table>
								<colgroup><col width="100px" /><col/><col width="100px" /><col/><col width="100px" /><col/></colgroup>
								<tr>
									<th>관리지점</th>
									<td>
										<fc:brch id="s_brch_cd" name="s_brch_cd" cssClass="AXSelect" style="width:100px;" firstOption="<option value=''>:: ALL ::</option>" />
									</td>
									<th>고객번호</th>
									<td>
										<input type="text" name="s_cust_no" id="s_cust_no" value="" class="AXInput W90 search" numberOnly />
									</td>									
									<th>고객명</th>
									<td>
										<input type="text" name="s_cust_nm" id="s_cust_nm" value="" class="AXInput W150 search" />
									</td>									
								</tr>
							</table>
					 	</td>
					 	<td class="middleRight">
					 		<button class="AXButton Blue" type="button" onclick="whenSubmit(1);return false;">
						 		<!-- 검색 -->
						 		<spring:message code='button.search' />
					 		</button>
					 		<!-- button class="AXButton Red" type="button" id="btn_valiCheck" onclick="xmlValidationCheck();">유효값 체크</button -->
					 		<%-- <button class="AXButton Blue" type="button" onclick="myGridSave();return false;">
					 			<!-- 저장 -->
					 			<spring:message code='button.save' />
					 		</button> --%>
					 	</td>
					</tr>
				 </table>
			</div>
		 </form>
		<!-- //검색영역 -->
         
         
         
         <div>
            <div style="float:right; margin:10px;">
            	<button class="AXButton Sky" type="button" id="btn_convert" onclick="convertEngArry('convert');">영문주소 변환</button>
            	<button class="AXButton DGray" type="button" id="btn_sort" onclick="convertEngArry('sort');">정렬 변환</button>
                
                <button class="AXButton Green" type="button" id="btnExcel" onclick="fncExcelDownLoad()">엑셀다운로드</button>
            
            </div>
        </div>



		<!-- 단락 간격 -->
		<div class="mt40"></div>
		
		<div class="subTab" style="position:relative;">
			<ul class="tabMenu">
				<li id="tab1" style="min-width:80px; text-align:center;" class="selected"><a href="#" onclick="return false;">개인</a></li>
				<li id="tab2" style="min-width:80px; text-align:center;"><a href="#" onclick="return false;">기업</a></li>				
			</ul>	
		</div>
		<!-- 그리드 영역 -->
		<div id="_GRID1" class="gridWrap" style="clear:both;"></div>
		<div id="_GRID2" class="gridWrap" style="clear:both;display:none"></div>
		
		
		<!-- //Coding Area End -->
		<!-- ############################################################ -->
	</div>
	<!-- //Content 영역 -->



	<!-- Footer 영역-->
	<%@ include file="/WEB-INF/jsp/include/common_footer.jsp" %>			
	
	
</body>
</html>