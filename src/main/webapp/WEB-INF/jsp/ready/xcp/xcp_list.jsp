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
		var _MODAL1 = new AXModal();
		
	
		//JQuery Ready
		$(document).ready(function() {
			//console.log("JQuery Ready!");	
			$("#s_rpt_ym").val("${rmap.param.s_rpt_ym}");
			$("#s_rpt_trty_dscd").val("${rmap.param.s_rpt_trty_dscd}");
			$("#s_cust_no").val(decodeURI("${rmap.param.s_cust_no}"));
			$("#s_cust_nm").val(decodeURI("${rmap.param.s_cust_nm}"));
			//지점CS팀장, 
			if("${rmap.param.in_all_authrcd }" == "STF_CM" || "${rmap.param.in_all_authrcd }" == "STF_BR" || "${rmap.param.in_all_authrcd }" == "MNG_BR"){
				$("#s_ddlg_brch_cd").attr("disabled", true);	
				$("#s_ddlg_brch_cd").val("${rmap.param.in_all_brchcd}");
			}else{
				$("#s_ddlg_brch_cd").val("${rmap.param.s_ddlg_brch_cd}");
				$("#s_ddlg_brch_cd").attr("disabled", false);	
			}
			$("#s_rpt_yn").val(decodeURI("${rmap.param.s_rpt_yn}"));
			
			
			if("${rmap.param.in_all_authrcd }" == "STF_IT" || "${rmap.param.in_all_authrcd }" == "MNG_RP" || "${rmap.param.in_all_authrcd }" == "STF_RP"){
			//	$("#xcp_btch_create").show();	//예외법인생성 배치실행
			}else{
			//	$("#xcp_btch_create").hide();	//예외법인생성 배치실행	
			}
			
			//숫자만 입력
	    	$("#s_cust_no").on("keyup keydown", function(e) {
	    		var s_cust_no = ($(this).val()).replace(/[^0-9]/gi, "").left(15);
	    		$(this).val(s_cust_no);
	    	});
			//고객조회
			$("#s_cust_no, #s_cust_nm").on('keydown', function(e) {
				if (e.keyCode == 13) {
					searchTargetCust();
				}
			});
			
			//그리드생성
			_GRID1 = createGrid1();
			
		});
	
		
		//그리드 생성
		function createGrid1() {
			
			//컬럼정의
			var colGroup = [
				 {key:'status', width:'30', align:'center', formatter:"checkbox", formatterLabel:""}
				,{key:"tno", label:"순번", width:"60", align:"center"} 
				,{key:"rpt_ym", label:"보고년월코드", width:"100", align:"center", display:false} 
				,{key:'rpt_trty_dscd', label:'보고조약구분코드', width:'100', align:'center', display:false}
				
				,{key:"rpt_ym_nm", label:"보고년월", width:"80", align:"center"} 
				,{key:'rpt_trty_dscd_nm', label:'보고조약구분', width:'90', align:'center'}
				,{key:"dpt_nm", label:"할당지점", width:"100", align:"left"} 
				,{key:"cust_no", label:"고객번호", width:"100", align:"center", display:false} 
				,{key:"cust_nm", label:"법인명", width:"200", align:"left"} 
				,{key:'fin_yn', label:'금융기관여부', width:'100', align:'center'}
				,{key:"gov_yn", label:"국가기관여부", width:"100", align:"center"} 
				,{key:'lst_yn', label:'상장법인여부', width:'100', align:'center'}
				,{key:'rpt_yn', label:'제외여부', width:'100', align:'center',
					formatter:function(){
						
						var obj = "";
						if(this.item.dfn_yn != "Y"){
							//미확정
							obj = "<select id='rpt_yn_"+ (this.index) +"' class=\"AXSelect W80\" onchange='afterSelectUpdate("+ this.index +");return false;'>";
							obj += "<option value=\"Y\" "+ ((this.item.rpt_yn == "Y") ? "selected='selected'" : "") +">Y</option>";
							obj += "<option value=\"N\" "+ ((this.item.rpt_yn == "N") ? "selected='selected'" : "") +">N</option>";
							obj += "</select>";
						}else{
							//확정
							obj = "<select id='rpt_yn_"+ (this.index) +"' class=\"AXSelect W80\" disabled='disabled'>";
							obj += "<option value=\"Y\" "+ ((this.item.rpt_yn == "Y") ? "selected='selected'" : "") +">Y</option>";
							obj += "<option value=\"N\" "+ ((this.item.rpt_yn == "N") ? "selected='selected'" : "") +">N</option>";
							obj += "</select>";
						}
						
						return obj;
					}
				}
				,{key:'dfn_yn', label:'확정여부', width:'100', align:'center'}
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
					display: true,
					paging: true,
					status:{formatter: null},
					onchange: function (pageNum){
						//그리드 페이징 처리
						//console.log("page.onchange", pageNum);
						whenSubmit(pageNum);
					}
				}
			};
			
			//그리드 생성
			var grid = createGrid(axConfig);
			return grid;
		}
		
		//셀렉트 박스 변경시 
		function afterSelectUpdate(idx){
			
			_GRID1.checkedColSeq(0, true, idx);	//체크박스 선택
			_GRID1.updateItem(0, 12, idx, $("#rpt_yn_" + idx).val());//그리드 Item값 변경
		}

	
		//조회
		function whenSubmit(pageNum){
			
			if($.trim($("#s_rpt_ym").val()) == ""){
				alert("보고년월을 선택하세요");
				$("#s_rpt_ym").focus();
				return;
				
			}/* else if($.trim($("#s_rpt_trty_dscd").val()) == ""){
				alert("보고조약구분을 선택하세요");
				$("#s_rpt_trty_dscd").focus();
				return;
				
			} */
			
			//페이지지정 (페이지 미사용시 생략가능)
			_GRID1.page.pageNo = pageNum; 	//생략가능 (Default : 1) 
			_GRID1.page.pageSize = 50;		//생략가능 (Default : 20) 
			$("#pageNum").val(pageNum);
			
			
			
			//그리드 데이타 로드
			_GRID1.setList({        		
				ajaxUrl:"/ready/xcp/listData.do", 
				ajaxPars: FormParam($("#form1")), 
				onLoad:function(){
					//console.log("Data Load");
				}
			});
			
		}

		
		//수정처리
		function whenUpdate(){
			
			var row_cnt = _GRID1.getCheckedList(0).length;
			if(row_cnt < 1){
				alert("저장 대상이 없습니다!");
				return;
			}
			
			if(confirm("저장 하시겠습니까?")){

				//한글전달 위해 인코딩(필수)
				var update_data = Object.toJSON(_GRID1.getCheckedList(0)).enc();
				$("#update_data").val(update_data);
				
				//데이타 저장
				$("#form1").ajaxForm({
	            	type:"post",
	            	url:"/ready/xcp/updateExecute.do",
	            	async: false,
	                dataType: 'JSON',
	            	success: function(result){				
	
	    				if(result.resultCode == "true"){
	    					//성공
	    					alert(result.resultMsg);
	    					$("#update_data").val("");
	    					
	    					whenSubmit($("#pageNum").val());
	    				}else{
	    					//실패
	    					alert(result.resultMsg);
	    				}
	            	}
	            });
	            $("#form1").submit();
			}
		}
		
		//수정처리
		function whenUpdateClose(dfn_yn){
			
			if($.trim($("#s_rpt_ym").val()) == ""){
				alert("보고년월을 선택하세요");
				$("#s_rpt_ym").focus();
				return;
				
			} else if($.trim($("#s_rpt_trty_dscd").val()) == ""){
				alert("보고조약구분을 선택하세요");
				$("#s_rpt_trty_dscd").focus();
				return;
				
			}
			
			var rpt_ym = $("#s_rpt_ym :selected").text();
			var brch_nm = "";
			var msg = "";
			if($("#s_ddlg_brch_cd").val() != ""){
				brch_nm = $("#s_ddlg_brch_cd :selected").text();
				msg = "보고년월 " + rpt_ym + " (" + brch_nm + ") ";
			}else{
				msg = "보고년월 " + rpt_ym + " ";
			}
			
			if(dfn_yn == "N"){
				msg = msg + "대한 실사예외 법인을 \n일괄 확정 취소 처리 하시겠습니까?";
			}else{
				msg = msg + "대한 실사예외 법인을 \n일괄 확정 처리 하시겠습니까?";	
			}
			
			if(confirm(msg)){
				$("#rpt_ym").val($("#s_rpt_ym").val());
				$("#dfn_yn").val(dfn_yn);
				$("#update_data").val("");
				
				//데이타 저장
				$("#form1").ajaxForm({
	            	type:"post",
	            	url:"/ready/xcp/dfn/updateExecute.do",
	            	async: false,
	                dataType: 'JSON',
	            	success: function(result){				
	
	    				if(result.resultCode == "true"){
	    					//성공
	    					alert(result.resultMsg);
	    					$("#update_data").val("");
	    					
	    					whenSubmit($("#pageNum").val());
	    				}else{
	    					//실패
	    					alert(result.resultMsg);
	    				}
	            	}
	            });
	            $("#form1").submit();
			}
			
			
		}
		

		
		//배치 호출
		function whenBatchCall(){
			
			if($.trim($("#s_rpt_ym").val()) == ""){
				alert("보고년월을 선택하세요");
				$("#s_rpt_ym").focus();
				return;
				
			} else if($.trim($("#s_rpt_trty_dscd").val()) == ""){
				alert("보고조약구분을 선택하세요");
				$("#s_rpt_trty_dscd").focus();
				return;
				
			}
			
			if(confirm("예외법인생성 배치를 하시겠습니까?")){
				
				 $("#form1").attr("action","/ready/xcp/creatBathExecute.do");
		         $("#form1").submit();     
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
		<form name="form1" id="form1" method="post" action="/ready/xcp/list.do">
			<input type="hidden" name="pageNum" id="pageNum" value="" />
			<input type="hidden" name="update_data" id="update_data" value="" />
			<input type="hidden" name="rpt_ym" id="rpt_ym" value="" />
			<input type="hidden" name="dfn_yn" id="dfn_yn" value="" />
			
			
			<div class="searchWrap">
				<table class="w100">
					<tr>
					 <td>
						<table>
							<tr>
								<th class="condition">보고년월</th>
								<td>
									<fc:rptYm id="s_rpt_ym" name="s_rpt_ym" cssClass="AXSelect" style="width:100px;" firstOption="<option value=''>:: 선택 ::</option>" />
								</td>
								<th class="condition">보고조약구분</th>
								<td>
									<fc:code upperCd="GD_M_DDLG.RPT_TRTY_DSCD" id="s_rpt_trty_dscd" name="s_rpt_trty_dscd" cssClass="AXSelect" style="width:100px;" firstOption="<option value=\"\">:: ALL ::</option>" />
								</td>
								<th>고객조회</th>
								<td>
									<input type="text" name="s_cust_no" id="s_cust_no" value="" class="AXInput W50" title="고객번호" hidden="true" />&nbsp;
									<input type="text" name="s_cust_nm" id="s_cust_nm" value="" class="AXInput W100" title="고객명" />&nbsp;
									<input type="text" name="s_ac_no" 	id="s_ac_no"   value="" title="계좌번호" hidden="true" />
									<a href="#" onclick="searchTargetCust();return false;"><img src="/images/common/btn_search.gif"></a>&nbsp;
									<button class="AXButtonSmall Gray" type="button" onclick="deleteTargetCust();">삭제</button>
								</td>
							</tr>
							<tr>
								<th>할당지점</th>
								<td>
									<fc:brch id="s_ddlg_brch_cd" name="s_ddlg_brch_cd" cssClass="AXSelect" style="width:100px;" firstOption="<option value=''>:: ALL ::</option>" />
								</td>	
								<th>제외여부</th>
								<td colspan="3">
									<select id="s_rpt_yn" name="s_rpt_yn" class="AXSelect" style="width:100px;"  >
										<option value="">:: ALL ::</option>
										<option value="Y" >Y</option>
										<option value="N" >N</option>
									</select>
								</td>
							</tr>
						</table>
					 </td>
					 <td class="middleRight">
					 	<button class="AXButton Blue" type="button" onclick="whenSubmit(1);return false;">검색</button>
				 		<button class="AXButton Blue" type="button" onclick="whenUpdate();return false;">저장</button>
					 </td>
					 </tr>
				 </table>
			</div>
		 </form>
		<!-- //검색영역 -->

		<!-- 버튼영역 -->
		 <div>
			<div style="float:right; margin:10px 0 10px 0;">
				<button class="AXButton Blue" type="button" onclick="whenUpdateClose('Y');return false;">확정</button>
				<button class="AXButton Red" type="button" onclick="whenUpdateClose('N');return false;">확정취소</button>
				<!-- <button class="AXButton Sky" type="button" id="xcp_btch_create" onclick="whenBatchCall();return false;" style="display:none">예외법인생성 배치실행</button> -->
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